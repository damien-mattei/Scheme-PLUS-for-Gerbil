;; Translated from Scheme+ for Larceny (increment.sls) for Gerbil.
;; Translated from Scheme+ for Chez Scheme (increment.scm) for Loko Scheme.
;; Translated from Scheme+ for Racket (increment.rkt) for Guile.



prelude: :gerbil/core
package: Scheme+

(export incf add1)

(import :Scheme+/gerbil-compat
	(for-syntax (only-in :Scheme+/gerbil-syntax syntax)))


  

  
    


;; increment variable
;; this is different than add1 in DrRacket
(define-syntax incf
  (syntax-rules ()
    ((_ x)   (begin (set! x (+ x 1))
		    x))))

(define-syntax add1
  (syntax-rules ()
    ((_ x)   (+ x 1))))




 ; end library
