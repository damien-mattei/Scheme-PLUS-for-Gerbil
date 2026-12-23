;; Translated from Scheme+ for Larceny (condx-for-syntax.sls) for Gerbil.
;; Translated from Scheme+ for Chez Scheme (condx.scm) for Loko Scheme.
;; The procedures used by the macros of (Scheme+ condx) at expansion time (meta in Chez).

prelude: :gerbil/core
package: Scheme+

(export named?)

(import (for-syntax (only-in :Scheme+/gerbil-syntax syntax))
	:Scheme+/gerbil-syntax
	(only-in :Scheme+/gerbil-datum syntax->datum)
	:Scheme+/gerbil-compat)


  

(define (named? id name)
  (and (identifier? id) (eq? (syntax->datum id) name)))
