;; Translated from Scheme+ for Larceny (not-equal.sls) for Gerbil.
;; Translated from Scheme+ for Chez Scheme (not-equal.scm) for Loko Scheme.
;; Translated from Scheme+ for Racket (not-equal.rkt) for Guile.



prelude: :gerbil/core
package: Scheme+

(export <> ≠ fx≠ fl≠)

(import (for-syntax (only-in :Scheme+/gerbil-syntax syntax syntax-case identifier?))
	(only-in :Scheme+/gerbil-names fl= fx=)
	:Scheme+/gerbil-compat)


  


   ; or flonums

  


;; not equal operator for numbers

;; scheme@(guile-user)> (<> 1 2)
;; #t
;; scheme@(guile-user)> {1 <> 2}
;; #t
;; scheme@(guile-user)> {1 <> 1}
;; #f


;; Macros : called with two arguments , the code is in the program ; as a value (or with other arguments) , the name is the procedure.
(define-syntax define-not-equal
  (syntax-rules ()
    ((_ name procedure equal)
     (begin
       (define (procedure x y)
	 (not (equal x y)))
       (define-syntax name
	 (lambda (stx)
	   (syntax-case stx ()
	     ((_ a b) #'(not (equal a b)))
	     ((_ . args) #'(procedure . args))
	     (id (identifier? #'id) #'procedure))))))))

(define-not-equal <> <>-procedure =)

(define-not-equal ≠ ≠-procedure =)

;; specialized versions of ≠ (and <>) for fixnums and flonums
(define-not-equal fx≠ fx≠-procedure fx=)

(define-not-equal fl≠ fl≠-procedure fl=)





 ; end library
