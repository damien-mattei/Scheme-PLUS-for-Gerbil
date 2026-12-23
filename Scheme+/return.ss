;; Translated from Scheme+ for Larceny (return.sls) for Gerbil.
;; Translated from Scheme+ for Chez Scheme (return.scm) for Loko Scheme.
;; Translated from Scheme+ for Racket (return.rkt) for Guile.

prelude: :gerbil/core
package: Scheme+

(export return return-rec current-return current-return-rec)

(import :Scheme+/gerbil-compat
	(for-syntax (only-in :Scheme+/gerbil-syntax syntax)))


  

(define err-string "can only be used inside def or lambda+")

;; Gerbil has no fluid-let-syntax (Chez binds return and return-rec with it). def and lambda+ bind return and return-rec
;; with let-syntax on their body (the name made by datum->syntax in the context of the form) : a return written in the
;; body is this local binding (a call of the continuation). A return written in the template of another macro used in
;; the body is this global one : so def and lambda+ also put their continuation in the parameters current-return and
;; current-return-rec , and the global return calls it (as MIT Scheme). Out of def and lambda+ the parameter is #f : an
;; error , when the return is called (as in Chez).

(define current-return (make-parameter #f))
(define current-return-rec (make-parameter #f))

(define-syntax return-rec
  (syntax-rules ()
     ((_ v ...)
      (let ((k (current-return-rec)))
	(if k
	    (k v ...)
	    (raise-syntax-error 'return-rec "can only be used inside def")))))) ; def+ and rec+ are deprecated

(define-syntax return
  (syntax-rules ()
     ((_ v ...)
      (let ((k (current-return)))
	(if k
	    (k v ...)
	    (raise-syntax-error 'return err-string))))))
