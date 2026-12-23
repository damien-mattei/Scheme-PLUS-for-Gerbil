;; Translated from Scheme+ for Larceny (factorial.sls) for Gerbil.
;; Translated from Scheme+ for Chez Scheme (factorial.scm) for Loko Scheme.
;; Translated from Scheme+ for Racket (factorial.rkt) for Guile.

prelude: :gerbil/core
package: Scheme+

(export !)

(import :Scheme+/gerbil-compat
	(for-syntax (only-in :Scheme+/gerbil-syntax syntax)))


  

  


(define (! n)
  (if (= n 0)
      1
      (* n (! (- n 1)))))
