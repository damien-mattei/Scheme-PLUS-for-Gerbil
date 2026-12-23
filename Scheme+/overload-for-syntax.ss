;; Translated from Scheme+ for Larceny (overload-for-syntax.sls) for Gerbil.
;; Translated from Scheme+ for Chez Scheme (overload.scm) for Loko Scheme.
;; The procedures used by the macros of (Scheme+ overload) at expansion time (meta in Chez). Gerbil : the library names
;; and the default library of an existing name are found in the tables of the exports.
;; This file is part of Scheme+

prelude: :gerbil/core
package: Scheme+

(export already-overloaded? current-expression definition-expansion module-name? note-overloaded!
	operator-overload-kind overload-definition overload-expansion)

(import (only-in :gerbil/expander core-bound-identifier? runtime-binding? current-expander-context)
	(only-in :Scheme+/gerbil-names exists for-all guard syntax-violation)
	(for-syntax (only-in :Scheme+/gerbil-syntax syntax))
	:Scheme+/gerbil-syntax
	(only-in :Scheme+/gerbil-names void)
	(only-in :Scheme+/gerbil-known-names known-name-kind)
	(only-in :Scheme+/gerbil-library-exports library-exports-of)
	(only-in :Scheme+/overload-runtime overloaded-procedure-of overload-add! library-value)
	(only-in :Scheme+/gerbil-datum syntax->datum)
	:Scheme+/gerbil-compat
	:Scheme+/srfi-9)
 ; overloaded-identifiers is assigned : not exported

  

;; the names already overloaded (the next overloads of a name refer to the overloaded procedure already defined) : the
  ;; symbol and the context of the expander (the module , the body) where it was overloaded. Not the identifiers , compared by
  ;; free-identifier=? as for Chez : in Gerbil an identifier kept from the expansion of a macro has the mark of this
  ;; expansion , it is not resolved as the identifier of the next one
  (define overloaded-names '())

  (define (note-overloaded! id)
    (set! overloaded-names (cons (cons (syntax->datum id) (current-expander-context)) overloaded-names)))

  (define (already-overloaded? id)
    (let ((name (syntax->datum id)) (context (current-expander-context)))
      (exists (lambda (o) (and (eq? (car o) name) (eq? (cdr o) context))) overloaded-names)))

  ;; in (overload-operator proc x funct (pred ...)) , is x the name of a module rather than the list of return values ?
  ;; a name of a module : a symbol that begins with a colon (:my/module) or (since the forms of the final pass of the parser)
  ;; a string (the path of a file) ; a list of symbols naming a library of the tables , as (scheme base)
  (define (module-name? stx)
    (let ((d (syntax->datum stx)))
      (or (string? d)
	  (and (symbol? d) (char=? (string-ref (symbol->string d) 0) #\:))
	  (and (pair? d) (list? d) (for-all symbol? d) (library-exports-of d) #t))))

  ;; (scheme base) -> :scheme/base
  (define (module-path d)
    (if (pair? d)
	(string->symbol (apply string-append (map (lambda (s) (string-append (if (eq? s (car d)) ":" "/") (symbol->string s))) d)))
	d))

  ;; the name proc in the context of this library , where the procedures of the prelude of Gerbil (car , vector-append ...)
  ;; have their original value , or #f for another name : the program that overloads it defines it
  (define (original-name sym)
    (let ((id (datum->syntax #'here sym)))
      (and (core-bound-identifier? id runtime-binding?) (eq? (known-name-kind sym) 'procedure) id)))

  ;; the expression of the current procedure of the name proc-stx , and the import that it needs (or #f) :
  ;; - the name itself when it is already overloaded (the next overloads add to it , even with a module given) ;
  ;; - the name imported from the given module , renamed ;
  ;; - the original procedure of the prelude of Gerbil ;
  ;; - else the value of the name if it has one , #f for a new name
  (define (current-expression proc-stx module-stx)
    (define sym (syntax->datum proc-stx))
    (cond ((already-overloaded? proc-stx) (values proc-stx #f))
	  (module-stx
	   (let ((original (datum->syntax proc-stx (gensym sym))))
	     (values original
		     (with-syntax ((proc (datum->syntax proc-stx sym)) (original original)
				   (module (datum->syntax proc-stx (module-path (syntax->datum module-stx)))))
		       #'(import (rename-in (only-in module proc) (proc original)))))))
	  ((original-name sym) => (lambda (id) (values id #f)))
	  (else (values #'#f #f))))

  ;; a definition of proc : (define proc expr) the first time , expr alone in a definition of a new name the next times
  ;; (Chez refuses two definitions of a name in a body or a program) : expr adds the overload to the overloaded
  ;; procedure of proc , in its state , and returns it ; proc is not assigned (a library can not export an assigned
  ;; variable , a program can not assign an imported one)
  (define (overload-definition proc-stx first? expr-stx import-stx)
    (with-syntax ((proc proc-stx) (expr expr-stx) (import-form import-stx))
      (if first?
	  (if import-stx #'(begin import-form (define proc expr)) #'(define proc expr))
	  #'(define overload-dummy (begin expr (void))))))

  ;; (define proc (overload-add! <current> 'proc kind overload-kind funct (list pred ...)))
  (define (overload-expansion stx proc-stx module-stx kind overload-kind funct-stx preds-stx)
    (syntax-case preds-stx ()
      ((pred ...) #t)
      (_ (syntax-violation 'overload "expected a list of predicates" stx preds-stx)))
    (define first? (not (already-overloaded? proc-stx)))
    (let-values (((current import-stx) (current-expression proc-stx module-stx)))
      (note-overloaded! proc-stx)
      (with-syntax ((proc proc-stx) (current current) (kind (datum->syntax proc-stx kind))
		    (overload-kind (datum->syntax proc-stx overload-kind))
		    (funct funct-stx) ((pred ...) preds-stx))
	(overload-definition proc-stx first?
			     #'(overload-add! current 'proc 'kind 'overload-kind funct (list pred ...))
			     import-stx))))

  ;; the kind of an overload of an operator from its predicates : 1 predicate n-ary , 2 predicates binary
  (define (operator-overload-kind stx preds-stx)
    (syntax-case preds-stx ()
      ((pred) 'n-ary)
      ((pred1 pred2) 'exact)
      (_ (syntax-violation 'overload-operator
			   "expected 1 predicate (n-ary overload : all arguments of that type) or 2 predicates (binary overload)"
			   stx preds-stx))))

  ;; (define proc <the overloaded procedure , without overload yet>) : the first step of the old macros
  (define (definition-expansion proc-stx module-stx kind)
    (define first? (not (already-overloaded? proc-stx)))
    (let-values (((current import-stx) (current-expression proc-stx module-stx)))
      (note-overloaded! proc-stx)
      (with-syntax ((proc proc-stx) (current current) (kind (datum->syntax proc-stx kind)))
	(overload-definition proc-stx first? #'(overloaded-procedure-of current 'proc 'kind) import-stx))))
