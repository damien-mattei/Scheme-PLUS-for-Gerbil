;; Translated from Scheme+ for Larceny (little-greater-or-equal.sls) for Gerbil.
;; Translated from Scheme+ for Chez Scheme (little-greater-or-equal.scm) for Loko Scheme.
;; Translated from Scheme+ for Racket (little-greater-or-equal.rkt) for Guile.



prelude: :gerbil/core
package: Scheme+

(export ≤ ≥)

(import :Scheme+/gerbil-compat
	(for-syntax (only-in :Scheme+/gerbil-syntax syntax)))


  


  

  ;; {3 ≤ 4}
  ;; #t

  ;; {3 ≤ 4 ≤ 5}
  ;; #t
  (define ≤ <=)

  (define ≥ >=)
