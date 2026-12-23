;; Translated from Scheme+ for Larceny (overload-runtime.sls) for Gerbil.
;; overload-runtime.sls
;; Gerbil version (Gerbil 0.18)
;; The state of the overloaded operators and procedures of (Scheme+ overload) , at run time : taken out of overload.sls
;; (Chez keeps it there) , because the code made by the macros of (Scheme+ overload-for-syntax) calls overload-add! and
;; overloaded-procedure-of. Gerbil has no weak table : the table of the states is an eq table.
;;
;; This file is part of Scheme+

;; Copyright 2026 Damien MATTEI

;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.

prelude: :gerbil/core
package: Scheme+

(export overloaded? check-arguments overloaded-procedure-of overload-add!)

(import :Scheme+/gerbil-names
	(for-syntax (only-in :Scheme+/gerbil-syntax syntax))
	(only-in :Scheme+/gerbil-names format)
	:Scheme+/gerbil-compat
	:Scheme+/srfi-9)


  

;; ---------- the state of an overloaded operator or procedure

(define-record-type <overloaded>
  (make-overloaded name kind original exact n-ary)
  overloaded-state?
  (name overloaded-name) ; the symbol , for the messages
  (kind overloaded-kind) ; operator or procedure
  (original overloaded-original) ; the original procedure , or #f for a new one
  (exact overloaded-exact set-overloaded-exact!) ; list of (funct . predicates) , exact number of arguments
  (n-ary overloaded-n-ary set-overloaded-n-ary!)) ; list of (funct . predicate) , any number of arguments

;; the overloaded procedure -> its state
(define states (make-weak-key-hash-table))

(define (overloaded? p) (and (procedure? p) (hashq-ref states p) #t))

;; the arithmetic operators keep a fast path for numbers
(define arithmetic-names '(+ - * / · ×))

;; (check-arguments (list number? string?) '(3 "a")) -> #t : as many arguments as predicates , each one satisfies its
;; predicate
(define (check-arguments pred-list args)
  (and (= (length pred-list) (length args))
       (every (lambda (pred arg) (pred arg)) pred-list args)))

;; create the overloaded procedure of name (a symbol) , with original (a procedure or #f)
(define (make-overloaded-procedure name kind original)
  (define state (make-overloaded name kind original '() '()))
  (define fast? (##first-argument (and original (eq? kind 'operator) (memq name arithmetic-names) #t) state))
  (define (overloaded . args)
    (cond
     ((and fast? (every number? args)) (apply original args))
     ((any (lambda (entry) (and (check-arguments (cdr entry) args) entry))
	   (overloaded-exact state))
      => (lambda (entry) (apply (car entry) args)))
     ((and (pair? args)
	   (any (lambda (entry) (and (every (cdr entry) args) entry))
		(overloaded-n-ary state)))
      => (lambda (entry) (apply (car entry) args)))
     ((and (eq? kind 'operator)
	   (> (length args) 2)
	   (pair? (overloaded-exact state)))
      ;; left associativity : (op a b c ...) = (op (op a b) c ...)
      (apply overloaded (cons (overloaded (first args) (second args)) (cddr args))))
     (original (apply original args))
     (else (error 'overload
		  (format #f "failed because procedure ~a can not be applied to arguments list ~a" name args)))))
  (hashq-set! states overloaded state)
  overloaded)

;; the overloaded procedure of name : current if it is already one , else a new one that falls back on current
;; (a procedure , or #f when the name was not bound)
(define (overloaded-procedure-of current name kind)
  (if (overloaded? current)
      current
      (make-overloaded-procedure name kind current)))

;; add an overload to the overloaded procedure of name , made from current if needed , and return it
;; kind of overload : exact (binary , unary , procedure) or n-ary
(define (overload-add! current name kind overload-kind funct preds)
  (define p (overloaded-procedure-of current name kind))
  (define state (hashq-ref states p))
  (case overload-kind
    ((exact) (set-overloaded-exact! state (cons (cons funct preds) (overloaded-exact state))))
    ((n-ary) (set-overloaded-n-ary! state (cons (cons funct (car preds)) (overloaded-n-ary state))))
    (else (error 'overload "unknown kind of overload" overload-kind)))
  p)
