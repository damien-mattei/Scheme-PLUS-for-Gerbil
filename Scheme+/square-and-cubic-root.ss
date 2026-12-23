;; Translated from Scheme+ for Larceny (square-and-cubic-root.sls) for Gerbil.
;; Translated from Scheme+ for Chez Scheme (square-and-cubic-root.scm) for Loko Scheme.
;; Translated from Scheme+ for Racket (square-and-cubic-root.rkt) for Guile.

prelude: :gerbil/core
package: Scheme+

(export √ ∛)

(import :Scheme+/gerbil-compat
	(for-syntax (only-in :Scheme+/gerbil-syntax syntax)))


  


  


  ;; (√ 2)
  ;; 1.4142135623730951
  (define √ sqrt)

  ;; (∛ 7)
  ;; 1.912931182772389
  (define ∛ (lambda (x) (expt x (/ 1 3))))
