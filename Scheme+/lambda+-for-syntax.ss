;; Translated from Scheme+ for Larceny (lambda+-for-syntax.sls) for Gerbil.
;; Translated from Scheme+ for Chez Scheme (lambda+.scm) for Loko Scheme.
;; The procedures used by the macros of (Scheme+ lambda+) at expansion time (meta in Chez).

prelude: :gerbil/core
package: Scheme+

(export uses-symbol?)

(import :Scheme+/gerbil-compat
	(for-syntax (only-in :Scheme+/gerbil-syntax syntax))
	:Scheme+/gerbil-syntax
	:Scheme+/return)


  

(define (uses-symbol? sym d)
	    (cond ((eq? d sym) #t)
		  ((pair? d) (or (uses-symbol? sym (car d))
				 (uses-symbol? sym (cdr d))))
		  ((vector? d) (uses-symbol? sym (vector->list d)))
		  (else #f)))
