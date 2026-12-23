;; Translated from Scheme+ for Larceny (int.sls) for Gerbil.
;; Translated from Scheme+ for Chez Scheme (int.scm) for Loko Scheme.
;; Translated from Scheme+ for Racket (int.rkt) for Guile.

prelude: :gerbil/core
package: Scheme+

(export int)

(import :Scheme+/gerbil-compat
	(for-syntax (only-in :Scheme+/gerbil-syntax syntax)))


  


  


;; (int -3.7)
;; -3
(define (int x)
  (inexact->exact (truncate x)))
