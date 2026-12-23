;; Translated from Scheme+ for Larceny (recursive-apply.sls) for Gerbil.
;; Translated from Scheme+ for Chez Scheme (recursive-apply.scm) for Loko Scheme.
;; Translated from Scheme+ for Racket (recursive-apply.rkt) for Guile.

prelude: :gerbil/core
package: Scheme+

(export recursive-apply)

(import :Scheme+/gerbil-compat
	(for-syntax (only-in :Scheme+/gerbil-syntax syntax)))


  


	

	;;(require Scheme+/atom)


	(define (recursive-apply L)

	  (cond ((not (list? L)) L) ;;((atom? L) L)
		;; now should be a list
		((null? L) L)
		((procedure? (car L)) ; something to evaluate
		 (apply (car L)
			(map recursive-apply (cdr L))))
		(else L))) ; a simple list of data
	



 ;  end library
