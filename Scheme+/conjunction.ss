;; Translated from Scheme+ for Larceny (conjunction.sls) for Gerbil.
;; Translated from Scheme+ for Chez Scheme (conjunction.scm) for Loko Scheme.
;; Translated from Scheme+ for Racket (conjunction.rkt) for Guile.

prelude: :gerbil/core
package: Scheme+

(export &&)

(import :Scheme+/gerbil-compat
	(for-syntax (only-in :Scheme+/gerbil-syntax syntax)))


  

	

	(define (&& f . r)
	     
	   (cond ((null? r) f)
		 (f (apply && r))
		 (else #f)))
	



 ;  end library
