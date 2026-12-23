;; The macros of Scheme+ are written for the syntax objects of R6RS : the syntax object of a list is a list of syntax
;; objects , only the identifiers are opaque. Those of Gerbil are wrapped at any level : the syntax-case of this library
;; unwraps the form (the marks of the expander are pushed down to the identifiers) , and the code of the macros is the
;; same as for Chez and Larceny. Also : quasisyntax (Gerbil does not have it) , identifier-syntax , and the
;; with-syntax and datum->syntax of Racket. This library uses the expander of Gerbil : it is imported for-syntax.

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

(export syntax syntax-case with-syntax quasisyntax identifier-syntax
	identifier? free-identifier=? bound-identifier=? syntax->datum datum->syntax syntax->list syntax? syntax-e
	generate-temporaries unwrap-syntax ->syntax-like-racket)

(import (only-in :gerbil/core/expander syntax)
	(rename-in :gerbil/expander (identifier? gerbil:identifier?) (datum->syntax gerbil:datum->syntax)
		   (syntax->datum gerbil:syntax->datum) (syntax->list gerbil:syntax->list) (syntax-e gerbil:syntax-e))
	(rename-in (only-in :gerbil/core/expander syntax-case with-syntax) (syntax-case gerbil:syntax-case) (with-syntax gerbil:with-syntax))
	(only-in :Scheme+/gerbil-datum identifier-object? syntax->datum syntax? syntax-e)
	(for-syntax :gerbil/expander
		    (rename-in (only-in :gerbil/core/expander syntax-case with-syntax) (syntax-case gerbil:syntax-case)
			       (with-syntax gerbil:with-syntax))))

(define (identifier? x) (identifier-object? x)) ; a symbol is not an identifier

;; the syntax object x , unwrapped : lists , vectors , data and identifiers
(define (unwrap-syntax x)
  (cond ((pair? x)
	 (let ((a (unwrap-syntax (car x))) (d (unwrap-syntax (cdr x))))
	   (if (and (eq? a (car x)) (eq? d (cdr x))) x (cons a d))))
	((vector? x)
	 (let* ((l (vector->list x)) (m (map unwrap-syntax l)))
	   (if (andmap eq? l m) x (list->vector m))))
	((AST? x)
	 (let ((y (stx-unwrap x)))
	   (if (AST? y) y (unwrap-syntax y))))
	(else x)))

;; (datum->syntax context datum) : the context can be any syntax object , as in Racket and Guile : the first identifier of
;; the syntax object (the keyword of a form) gives the context
(define (datum->syntax context datum)
  (let ((id (first-identifier context)))
    (let convert ((d datum)) ; the identifiers inside the datum are kept
      (cond ((symbol? d) (gerbil:datum->syntax id d))
	    ((pair? d) (cons (convert (car d)) (convert (cdr d))))
	    ((vector? d) (list->vector (map convert (vector->list d))))
	    (else d)))))

(define (first-identifier s)
  (cond ((identifier? s) s)
	((AST? s) (first-identifier (unwrap-syntax s)))
	((pair? s) (or (first-identifier (car s)) (first-identifier (cdr s))))
	((vector? s) (first-identifier (vector->list s)))
	(else #f)))

(define (generate-temporaries l) (gentemps l))

;; #f when s is not a list
(define (syntax->list s) (let ((l (unwrap-syntax s))) (and (list? l) l)))

(define-syntax syntax-case
  (syntax-rules ()
    ((_ e literals clause ...) (gerbil:syntax-case (unwrap-syntax e) literals clause ...))))

;; with-syntax of Racket : the raw symbols of a value are converted with datum->syntax , in the lexical context of the
;; with-syntax form ; the syntax objects inside the value are kept , and the lists stay lists
(define (->syntax-like-racket ctx v)
  (if (raw-symbol? v) (datum->syntax ctx v) v))

(define (raw-symbol? v)
  (cond ((symbol? v) #t)
	((pair? v) (or (raw-symbol? (car v)) (raw-symbol? (cdr v))))
	((vector? v) (raw-symbol? (vector->list v)))
	(else #f)))

(define-syntax with-syntax
  (lambda (x)
    (gerbil:syntax-case x ()
      ((k ((p e) ...) b1 b2 ...)
       #'(syntax-case (list (->syntax-like-racket #'k e) ...) ()
	   ((p ...) (let () b1 b2 ...)))))))

;; quasisyntax of R6RS : #`template with #,e and #,@e , nested levels ; each unsyntax gets a temporary , bound by
;; with-syntax
(begin-syntax
  (define (walk x level) ; -> the template , the bindings
    (gerbil:syntax-case x (unsyntax unsyntax-splicing quasisyntax)
      ((unsyntax e)
       (if (= level 0)
	   (let ((t (genident 'unsyntax))) (values t (list (list t #'e))))
	   (let-values (((n b) (walk #'e (- level 1)))) (values (list (stx-car x) n) b))))
      (((unsyntax-splicing e) . rest)
       (= level 0)
       (let-values (((r b) (walk #'rest level)))
	 (let ((t (genident 'unsyntax-splicing)))
	   (values (cons t (cons (quote-syntax ...) r)) (cons (list (list t (quote-syntax ...)) #'e) b)))))
      ((quasisyntax e)
       (let-values (((n b) (walk #'e (+ level 1)))) (values (list (stx-car x) n) b)))
      ((a . d)
       (let-values (((na ba) (walk #'a level)) ((nd bd) (walk #'d level)))
	 (values (cons na nd) (append ba bd))))
      (_ (values x '())))))

(define-syntax quasisyntax
  (lambda (stx)
    (gerbil:syntax-case stx ()
      ((_ template)
       (let-values (((t b) (walk #'template 0)))
	 (gerbil:with-syntax ((t t) (b b)) #'(with-syntax b (syntax t))))))))

(define-syntax identifier-syntax
  (syntax-rules (set!)
    ((_ (id1 e1) ((set! id2 v) e2))
     (make-setq-macro
      macro: (lambda (s)
	       (gerbil:syntax-case s (set!)
		 ((set! id2 v) #'e2)
		 ((_ . args) #'(e1 . args))
		 (id (gerbil:identifier? #'id) #'e1)))))
    ((_ e)
     (lambda (s)
       (gerbil:syntax-case s ()
	 ((_ . args) #'(e . args))
	 (id (gerbil:identifier? #'id) #'e))))))
