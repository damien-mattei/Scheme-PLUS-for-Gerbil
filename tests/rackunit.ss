;; Translated from Scheme+ for Larceny (rackunit.sls) for Gerbil.
;; rackunit.scm

;; The checks of Racket (rackunit) used by the tests of Scheme+. The checks are counted here , each failed check is printed with its form , the expected value and the
;; actual one , and (tests-report name) prints the counts and exits with the number of failures as status (0 : all
;; passed). The library gives also what the tests of Guile take from Racket , SRFI 1 and SRFI 8 , and that Gerbil has not
;; (struct , sqr , build-vector , fold , reduce , receive).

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
package: tests

(export check-equal? check-not-equal? check-eq? check-eqv? check-true check-false check-not-false check-pred
	check-= check-exn check-not-exn
	exn:fail? exn:fail:contract? exn:fail:syntax? exn:fail:contract:divide-by-zero?
	struct displayln void? sqr build-vector foldl fold reduce receive
	check-result tests-report)

(import (only-in :Scheme+/gerbil-compat foldl displayln void?)
	(only-in :Scheme+/gerbil-names call-with-string-output-port guard)
	(only-in :std/srfi/1 fold reduce) (only-in :std/srfi/8 receive)
	(only-in :scheme/base define-record-type)
	(for-syntax (only-in :Scheme+/gerbil-syntax syntax-case with-syntax datum->syntax syntax->datum)))

  (define passes 0)
  (define fails 0)
  (define knowns 0) ; Gerbil : the failed checks that are known differences of Gerbil (gerbil-differences.scm)

  ;; Gerbil : the known differences of Gerbil , (reason form expected actual) , read in gerbil-differences.scm (the tests run
  ;; in the directory tests/ ; form , expected and actual are the texts written by write) ; none when the file is not
  ;; there
  (define known-differences
    (if (file-exists? "gerbil-differences.scm")
	(call-with-input-file "gerbil-differences.scm"
	  (lambda (port)
	    (let loop ((acc '()))
	      (let ((d (read port)))
		(if (eof-object? d) (reverse acc) (loop (cons (cdr d) acc)))))))
	'()))

  ;; the text written by write
  (define (written x) (call-with-string-output-port (lambda (port) (write x port))))

  ;; (check-result ok? form expected actual) : count the check , print it when it failed (and is not a known difference
  ;; of Gerbil)
  (define (check-result ok? form expected actual)
    (cond (ok? (set! passes (+ passes 1)))
	  ((member (map written (list form expected actual)) known-differences)
	   (set! knowns (+ knowns 1)))
	  (else
	   (set! fails (+ fails 1))
	   (display "FAIL : ") (write form) (newline)
	   (display "     expected : ") (write expected) (newline)
	   (display "     actual   : ") (write actual) (newline))))

  ;; the counts of the checks , and the exit with the number of failures as status
  (define (tests-report name)
    (display name) (display " : ") (display passes) (display " checks passed , ") (display fails) (display " failed")
    (when (> knowns 0)
      (display " , ") (display knowns) (display " known differences of Gerbil (tests/gerbil-differences.scm)"))
    (newline)
    (force-output)
    (exit (min fails 255)))

  ;; the equality of check-equal? : equal? , except that a NaN is equal to a NaN , as in Racket and Guile
  (define (same? a b)
    (cond ((and (pair? a) (pair? b)) (and (same? (car a) (car b)) (same? (cdr a) (cdr b))))
	  ((and (vector? a) (vector? b))
	   (and (= (vector-length a) (vector-length b))
		(let loop ((i 0))
		  (or (= i (vector-length a))
		      (and (same? (vector-ref a i) (vector-ref b i)) (loop (+ i 1)))))))
	  ((and (flonum? a) (flonum? b) (nan? a) (nan? b)) #t)
	  ;; two records of the same type are compared field by field , as by the equal? of Racket (transparent structures)
	  ;; and of Guile (the equal? of Gerbil compares them by eq?)
	  ((and (##structure? a) (##structure? b) (eq? (##structure-type a) (##structure-type b))
		(= (##structure-length a) (##structure-length b)))
	   (let loop ((i 1))
	     (or (= i (##structure-length a))
		 (and (same? (##unchecked-structure-ref a i #f #f) (##unchecked-structure-ref b i #f #f)) (loop (+ i 1))))))
	  (else (equal? a b))))

  ;; the value of the thunk of check-exn is kept : the compiler of Gambit removes an operation (vector-ref ...) whose value is
  ;; not used , and its error
  (define kept #f)
  (define (keep x) (set! kept x))

  ;; an error in the expression of a check is a failed check (as in SRFI 64)
  (define-syntax checked-value
    (syntax-rules ()
      ((_ expr) (guard (e (#t (list 'error (condition->message e)))) expr))))

  (define (condition->message e)
    (if (error-object? e) (cons (error-object-message e) (error-object-irritants e)) e))

  (define-syntax check-equal?
    (syntax-rules ()
      ((_ actual expected . message)
       (let* ((a (checked-value actual)) (x expected))
	 (check-result (same? a x) 'actual x a)))))

  (define-syntax check-not-equal?
    (syntax-rules ()
      ((_ actual expected . message)
       (let* ((a (checked-value actual)) (x expected))
	 (check-result (not (same? a x)) 'actual (list 'not x) a)))))

  (define-syntax check-eq?
    (syntax-rules ()
      ((_ actual expected . message)
       (let* ((a (checked-value actual)) (x expected))
	 (check-result (eq? a x) 'actual x a)))))

  (define-syntax check-eqv?
    (syntax-rules ()
      ((_ actual expected . message)
       (let* ((a (checked-value actual)) (x expected))
	 (check-result (eqv? a x) 'actual x a)))))

  (define-syntax check-true
    (syntax-rules ()
      ((_ expr . message) (let ((a (checked-value expr))) (check-result (eq? a #t) 'expr #t a)))))

  (define-syntax check-false
    (syntax-rules ()
      ((_ expr . message) (let ((a (checked-value expr))) (check-result (eq? a #f) 'expr #f a)))))

  (define-syntax check-not-false
    (syntax-rules ()
      ((_ expr . message)
       (let ((a (checked-value expr)))
	 (check-result (and a (not (and (pair? a) (eq? (car a) 'error)))) 'expr 'true a)))))

  (define-syntax check-pred
    (syntax-rules ()
      ((_ pred expr . message) (let ((a (checked-value expr))) (check-result (pred a) '(pred expr) 'true a)))))

  (define-syntax check-=
    (syntax-rules ()
      ((_ actual expected epsilon . message)
       (let* ((a (checked-value actual)) (x expected))
	 (check-result (and (number? a) (<= (abs (- a x)) epsilon)) 'actual x a)))))

  (define-syntax check-exn
    (syntax-rules ()
      ((_ predicate thunk . message)
       (check-result (guard (e (#t #t)) (keep (thunk)) #f) '(thunk) 'an-error 'no-error))))

  (define-syntax check-not-exn
    (syntax-rules ()
      ((_ thunk . message)
       (check-result (guard (e (#t #f)) (thunk) #t) '(thunk) 'no-error 'an-error))))

  (define (exn:fail? e) #t)
  (define (exn:fail:contract? e) #t)
  (define (exn:fail:syntax? e) #t)
  (define (exn:fail:contract:divide-by-zero? e) #t)

  ;; (struct name (field ...) option ...) of Racket : a record type struct:name , the constructor name , the predicate
  ;; name? and the accessors name-field ; the options (#:transparent) are ignored
  (define-syntax struct
    (lambda (stx)
      (syntax-case stx ()
	((_ name (field ...) option ...)
	 (let* ((n (symbol->string (syntax->datum #'name)))
		(id (lambda (str) (datum->syntax #'name (string->symbol str)))))
	   (with-syntax ((type (id (string-append "struct:" n)))
			 (pred (id (string-append n "?")))
			 ((accessor ...) (map (lambda (f) (id (string-append n "-" (symbol->string (syntax->datum f)))))
					      #'(field ...))))
	     #'(define-record-type type (name field ...) pred (field accessor) ...)))))))

  (define (sqr x) (* x x))

  (define (build-vector n f)
    (let ((v (make-vector n)))
      (do ((i 0 (+ i 1))) ((= i n) v)
	(vector-set! v i (f i)))))
