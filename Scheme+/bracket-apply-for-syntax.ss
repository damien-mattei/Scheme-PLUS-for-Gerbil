;; Translated from Scheme+ for Larceny (bracket-apply-for-syntax.sls) for Gerbil.
;; Translated from Scheme+ for Chez Scheme (bracket-apply.scm) for Loko Scheme.
;; The procedures used by the macros of (Scheme+ bracket-apply) at expansion time (meta in Chez).

prelude: :gerbil/core
package: Scheme+

(export typed-indexes)

(import (for-syntax (only-in :Scheme+/gerbil-syntax syntax))
	:Scheme+/gerbil-syntax
	(only-in :Scheme+/gerbil-names fxquotient)
	:Scheme+/gerbil-compat
	:Scheme+/parse-square-brackets
	:Scheme+/for-next-step
	:Scheme+/array
	:Scheme+/slice
	:Scheme+/overload
	:Scheme+/block)


  

;; the indexes between [ ] , parsed as by $bracket-apply-vector$ (an infix expression in [ ] : {v[i + 1]})
  (define (typed-indexes arg-brackets)
    (parse-square-brackets-arguments-lister-syntax arg-brackets
                                                   (list (cons '* #'fx*)
                                                         (cons '- #'fx-)
                                                         (cons '+ #'fx+)
                                                         (cons '/ #'fxquotient))))
