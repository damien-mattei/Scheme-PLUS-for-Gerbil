;; parser-common.ss

;; Translated from Scheme+ for Larceny (parser-common.sls) , the final pass and the writer rewritten for Gerbil.

;; What the two parsers of Scheme+ for Gerbil share : curly-infix2prefix4gerbil.ss (SRFI 105 , curly infix) and
;; sweet-infix2prefix4gerbil.ss (SRFI 110 , sweet-expressions) : the type annotation , the final pass of Gerbil , the check
;; of the assignments , the header of the file.

;; Copyright 2026 Damien MATTEI

;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.


prelude: :gerbil/core
package: SRFI-105

(export annotate-or-remove-types check-assignments skip-header count-lines write-form write-forms)

(import (only-in :Scheme+/gerbil-names exists for-all guard)
	(only-in :Scheme+/gerbil-names pretty-print)
	(only-in :Scheme+/gerbil-names call-with-string-output-port)
	(only-in :Scheme+/gerbil-names gensym? getenv list-head)
	(only-in :Scheme+/gerbil-library-exports library-exports-of scheme+-conflicts-of)
	:Scheme+/gerbil-compat
	(for-syntax (only-in :Scheme+/gerbil-syntax syntax))
	(only-in :SRFI-105/annot+ annot-and-loops init-annot-data remove-types-and-annotation-markers
	  insert-top-level-markers-in-module))


  


(define stderr (current-error-port))
(define stdout (current-output-port))

;; the tables of the type annotation , created by init-annot-data
(define ovrld-ht #f)
(define ovrld-ht-n-arity #f)
(define ovrld-ht-proc #f)
(define annot-ht-lst #f)


;; the type annotation when a pragma ANNOTATION-ON has been read in the file (annot-on-read? : get-annot-on-read of the
;; reader) , otherwise only the removal of the type forms and of the markers of the pragmas ; then the final pass of
;; Gerbil , unless the environment variable SCHEME_PLUS_GERBIL_NO_FINAL is set (the code of Racket , for the oracles)
;; the flonum and fixnum operations written by the type annotation (fl+ , fx* ...) are those of Gerbil (Gambit)
(define (annotate-or-remove-types forms-read annot-on-read?)
  (define forms (insert-top-level-markers-in-module forms-read))
  (define converted
    (cond ((null? forms) '()) ; only pragmas , no code
	  (annot-on-read?
	   (let* ((module-form? (and (null? (cdr forms)) ; the file is a single (module ...) form
				     (list? (car forms))
				     (not (null? (car forms)))
				     (eq? 'module (car (car forms)))))
		  (modul (if module-form?
			     (car forms)
			     `(module aschemeplusprogram gerbil ,@forms)))) ; the annotation parser gets a module
	     (init-annot-data ovrld-ht ovrld-ht-n-arity ovrld-ht-proc annot-ht-lst)
	     (let ((annotated (annot-and-loops modul ovrld-ht ovrld-ht-n-arity ovrld-ht-proc annot-ht-lst)))
	       (if module-form?
		   (list annotated)
		   (cdddr annotated))))) ; remove the envelope : keep the forms of the file
	  (else
	   (remove-types-and-annotation-markers forms))))
  (if (getenv "SCHEME_PLUS_GERBIL_NO_FINAL")
      converted
      (gerbil-final-pass converted)))


;; ---------- the final pass of Gerbil
;; What Gerbil needs , and that Racket and Guile do not :
;; - the imports : those of R7RS are written for a module of Gerbil , (scheme base) -> :scheme/base , (Scheme+) -> :Scheme+ ,
;;   (only (a b) x) -> (only-in :a/b x) ... The names that a module gives with another binding than :Scheme+ (define , do ,
;;   when ...) are removed (except-in) from its import : Gerbil refuses the two imports , or keeps the first one without a
;;   word. A name overloaded by the program (overload-operator , overload-procedure ...) is removed from the import that gives
;;   it (the program defines it) , and its overload form gets the module of the original ;
;; - the bodies : the compiler of Gambit , used by Gerbil , does not keep the order of the definitions of a body : the value
;;   of a "pure" definition can be computed before an effect written before it. An expression before a definition is written
;;   (define scheme+-dummy-N (begin expression (void))) , and the value v of a definition after a definition d that has an
;;   effect is written (##first-argument v d) , the same value , computed after d ;
;; - a library , (library name (export ...) (import ...) body ...) of R6RS or (define-library ...) of R7RS , is written as a
;;   module of Gerbil , in the file named by its name : (my lib) in my/lib.ss.

(define (gerbil-final-pass forms)
  (cond ((and (= (length forms) 1) (library-form? (car forms))) (final-library (car forms)))
	((and (= (length forms) 1) (pair? (car forms)) (list? (car forms)) (eq? (car (car forms)) 'define-library)
	      (>= (length (car forms)) 2))
	 (final-library (define-library->library (car forms))))
	(else (final-program forms))))

(define (library-form? f) ; (library name (export ...) (import ...) body ...)
  (and (list? f) (>= (length f) 4) (eq? (car f) 'library)
       (pair? (caddr f)) (eq? (car (caddr f)) 'export)
       (pair? (cadddr f)) (eq? (car (cadddr f)) 'import)))

;; (define-library name declaration ...) : the exports , the imports and the bodies (begin) gathered
(define (define-library->library f)
  (define (all head) (apply append (map cdr (filter (lambda (d) (and (pair? d) (eq? (car d) head))) (cddr f)))))
  (for-each (lambda (d) (unless (and (pair? d) (memq (car d) '(export import begin)))
			  (display "declaration of a library not translated : " stderr) (write d stderr) (newline stderr)))
	    (cddr f))
  `(library ,(cadr f) (export ,@(all 'export)) (import ,@(all 'import)) ,@(all 'begin)))

(define (import-form? f) (and (list? f) (pair? f) (eq? (car f) 'import)))

(define (final-program forms)
  (let* ((forms (map (lambda (f) (if (import-form? f) `(import ,@(map gerbil-import-set (cdr f))) (quote-vectors f))) forms))
	 (sets (apply append (map cdr (filter import-form? forms))))
	 (rewriting (imports-rewriting sets forms)))
    (map (lambda (f)
	   (if (import-form? f)
	       `(import ,@(map (car rewriting) (cdr f)))
	       (walk-bodies ((cdr rewriting) f))))
	 forms)))

(define (final-library lib)
  (let* ((body (map quote-vectors (cddddr lib)))
	 (sets (map gerbil-import-set (cdr (cadddr lib))))
	 (rewriting (imports-rewriting sets body))
	 (name (if (pair? (cadr lib)) (cadr lib) (list (cadr lib))))
	 (package (list-head name (- (length name) 1)))
	 (exports (map (lambda (e) ; (rename a b) of R7RS , (rename (a b) ...) of R6RS
			 (cond ((not (pair? e)) (list e))
			       ((and (eq? (car e) 'rename) (= (length e) 3) (symbol? (cadr e))) (list (cons (string->keyword "rename") (cdr e))))
			       ((eq? (car e) 'rename) (map (lambda (p) (cons (string->keyword "rename") p)) (cdr e)))
			       (else (list e))))
		       (cdr (caddr lib)))))
    `(,(string->keyword "prelude") :gerbil/core
      ,@(if (null? package) '() (list (string->keyword "package") (module-name package "")))
      (export ,@(apply append exports))
      (import ,@(map (car rewriting) sets))
      ,@(map (lambda (f) (walk-bodies ((cdr rewriting) f))) body))))


;; ---------- the imports

;; (a b) -> a/b , after the text begin
(define (module-name name begin)
  (define (text x) (if (symbol? x) (symbol->string x) (number->string x)))
  (string->symbol (apply string-append begin (text (car name)) (map (lambda (x) (string-append "/" (text x))) (cdr name)))))

;; the import set of R7RS or R6RS , written for a module of Gerbil ; those of Gerbil are kept
(define (gerbil-import-set s)
  (cond ((not (and (pair? s) (list? s))) s)
	((and (memq (car s) '(only except rename prefix for library)) (pair? (cdr s)) (or (pair? (cadr s)) (pair? (cddr s))))
	 (let ((inner (gerbil-import-set (cadr s))))
	   (case (car s)
	     ((only) `(only-in ,inner ,@(cddr s)))
	     ((except) `(except-in ,inner ,@(cddr s)))
	     ((rename) `(rename-in ,inner ,@(cddr s)))
	     ((prefix) `(prefix-in ,inner ,(caddr s)))
	     (else inner)))) ; (for set run expand) , (library name)
	((memq (car s) '(only-in except-in rename-in prefix-in for-syntax for-template group-in)) s)
	((exists (lambda (x) (not (or (symbol? x) (integer? x)))) s) s) ; another form of Gerbil
	((equal? s '(srfi 27)) ; Gerbil has not it in its library : the one of Gambit
	 '(only-in :gerbil/gambit random-integer random-real default-random-source make-random-source random-source?
		   random-source-state-ref random-source-state-set! random-source-randomize! random-source-pseudo-randomize!
		   random-source-make-integers random-source-make-reals))
	((and (eq? (car s) 'srfi) (pair? (cdr s))) ; (srfi 1) , (srfi 1 lists) : in the library std
	 (module-name (list 'srfi (cadr s)) ":std/"))
	(else (module-name s ":"))))

;; the module of an import set
(define (import-set-library s)
  (if (and (pair? s) (memq (car s) '(only-in except-in rename-in prefix-in)) (pair? (cdr s)))
      (import-set-library (cadr s))
      s))

(define (scheme+-library? lib)
  (and (symbol? lib) (let ((n (symbol->string lib))) (or (string=? n ":Scheme+") (string-prefix? ":Scheme+/" n)))))

;; the names exported by a module , #f when it is not known (the table of :Scheme+/gerbil-library-exports)
(define (library-names lib)
  (library-exports-of lib))

;; the names given by an import set , #f when unknown
(define (set-names s)
  (cond ((and (pair? s) (memq (car s) '(only-in except-in prefix-in rename-in)) (pair? (cdr s)))
	 (let ((inner (set-names (cadr s))))
	   (case (car s)
	     ((only-in) (cddr s)) ; the module can be unknown
	     ((except-in) (and inner (filter (lambda (n) (not (memq n (cddr s)))) inner)))
	     ((prefix-in) (and inner (map (lambda (n) (string->symbol (string-append (symbol->string (caddr s)) (symbol->string n))))
					  inner)))
	     ((rename-in) (and inner (map (lambda (n) (let ((r (assq n (cddr s)))) (if r (cadr r) n))) inner)))
	     (else inner))))
	((symbol? s) (or (library-names s)
			 (let ((c (scheme+-conflicts-of s))) (and (pair? c) c)))) ; a module of std : its conflicts only
	(else #f)))

;; is the name n given by the import set s under its own name (not renamed , not prefixed) ?
(define (given-as-is? s n)
  (let loop ((s s))
    (cond ((and (pair? s) (memq (car s) '(rename-in prefix-in)) (pair? (cdr s))) #f)
	  ((and (pair? s) (memq (car s) '(only-in except-in)) (pair? (cdr s))) (loop (cadr s)))
	  (else #t))))

(define overload-forms '(overload-operator overload-unary-operator overload-procedure))
(define overload-forms-previous
  '(define-overloaded-operator define-overload-existing-operator define-overload-existing-n-ary-associative-operator
    define-overload-existing-procedure define-overload-existing-n-arity-operator))
(define overload-forms-new
  '((define-overload-operator . define-overload-existing-operator)
    (define-overload-n-ary-associative-operator . define-overload-existing-n-ary-associative-operator)
    (define-overload-procedure . define-overload-existing-procedure)
    (define-overload-n-arity-operator . define-overload-existing-n-arity-operator)))
(define overload-forms-annot
  '(define-overload-existing-operator-annot define-overload-existing-n-ary-associative-operator-annot))

(define (overload-form? f)
  (and (list? f) (pair? f) (pair? (cdr f)) (symbol? (cadr f))
       (or (memq (car f) overload-forms) (memq (car f) overload-forms-previous) (assq (car f) overload-forms-new)
	   (memq (car f) overload-forms-annot))
       #t))

;; the names overloaded at the top of the forms (in their begin too)
(define (overloaded-names forms)
  (let loop ((fs forms) (names '()))
    (cond ((null? fs) (reverse names))
	  ((and (pair? (car fs)) (eq? (car (car fs)) 'begin) (list? (car fs)))
	   (loop (append (cdr (car fs)) (cdr fs)) names))
	  ((and (overload-form? (car fs)) (not (memq (cadr (car fs)) names)))
	   (loop (cdr fs) (cons (cadr (car fs)) names)))
	  (else (loop (cdr fs) names)))))

(define (library-name? x) ; :my/module or (my module)
  (or (and (symbol? x) (char=? (string-ref (symbol->string x) 0) #\:))
      (and (list? x) (pair? x) (for-all symbol? x) (library-names x) #t)))

;; the rewriting of the imports for the import sets and the forms of a program or of a library : a pair of the rewriting
;; of an import set and of the rewriting of a top form (the overload forms of the imported names get their library) (a name
;; that the program defines can stay in the imports : Gerbil accepts it)
(define (imports-rewriting sets forms)
  (let* ((names-of (map (lambda (s) (cons s (or (set-names s) '()))) sets))
	 (scheme+-sets (filter (lambda (s) (scheme+-library? (import-set-library s))) sets))
	 (scheme+-names (apply append (map (lambda (s) (cdr (assoc s names-of))) scheme+-sets)))
	 (overloaded (overloaded-names forms))
	 (providers (lambda (n) (filter (lambda (s) (memq n (cdr (assoc s names-of)))) sets)))
	 ;; the overloaded names imported : the import set that gives the original (one of (Scheme+) first)
	 (imported (filter (lambda (p) (cdr p))
			   (map (lambda (n)
				  (let ((ps (providers n)))
				    (cons n (or (find (lambda (s) (memq s scheme+-sets)) ps) (and (pair? ps) (car ps))))))
				overloaded)))
	 (renamed (filter (lambda (p) (not (given-as-is? (cdr p) (car p)))) imported)))
    (unless (null? renamed)
      (display "overload of an imported name renamed or prefixed by its import , not rewritten : " stderr)
      (write (map car renamed) stderr) (newline stderr))
    (let ((imported (filter (lambda (p) (not (memq p renamed))) imported)))
      ;; is the name n given by the import set s with the binding given by (Scheme+) ? (the same variable : fl+ ...)
      ;; Gerbil : the names of a module with another binding are in the table (scheme+-conflicts-of)
      (define (same-binding? s n)
	(not (memq n (scheme+-conflicts-of (import-set-library s)))))
      (define (rewrite-set s)
	(let* ((given (cdr (assoc s names-of)))
	       (drop (filter (lambda (n)
			       (or (and (not (memq s scheme+-sets)) (memq n scheme+-names) (not (same-binding? s n)))
				   (assq n imported)))
			     given)))
	  (cond ((null? drop) s)
		((and (pair? s) (eq? (car s) 'except-in)) `(except-in ,(cadr s) ,@(cddr s) ,@drop))
		(else `(except-in ,s ,@drop)))))
      (define (rewrite-overload f)
	(let* ((k (car f)) (n (cadr f)) (args (cddr f)) (p (assq n imported)))
	  (if (or (not p) (member (import-set-library (cdr p)) '(:scheme/base :scheme/r7rs :scheme/r5rs :scheme/inexact :scheme/complex :scheme/cxr :scheme/char :gerbil/core :gerbil/gambit)))
	      f ; a new name , or a name of the standard libraries : the defaults of (Scheme+ overload)
	      (let ((lib (import-set-library (cdr p))))
		(cond ((memq k overload-forms)
		       (if (or (= (length args) 2)
			       (and (= (length args) 3) (not (library-name? (car args)))))
			   `(,k ,n ,lib ,@args)
			   f))
		      ((memq k overload-forms-previous) (if (null? args) `(,k ,n ,lib) f))
		      ((assq k overload-forms-new) => (lambda (q) (if (null? args) `(,(cdr q) ,n ,lib) f)))
		      ((memq k overload-forms-annot) (if (= (length args) 1) `(,k ,n ,@args ,lib) f))
		      (else f))))))
      (define (rewrite-form f)
	(cond ((overload-form? f) (rewrite-overload f))
	      ((and (pair? f) (eq? (car f) 'begin) (list? f)) `(begin ,@(map rewrite-form (cdr f))))
	      (else f)))
      (cons rewrite-set rewrite-form))))


;; ---------- the bodies

(define dummy-counter 0)

(define (new-dummy)
  (set! dummy-counter (+ dummy-counter 1))
  (string->symbol (string-append "scheme+-dummy-" (number->string dummy-counter))))

(define definition-heads
  '(define define* define-values define-syntax define-record-type define-syntax-rule define+ def defun declare defvar
    <+ ⥆ :+ +> |+:| ⥅ overload-operator overload-unary-operator overload-procedure import module alias meta))

(define (definition? f)
  (and (pair? f) (symbol? (car f))
       (or (memq (car f) definition-heads)
	   (let ((s (symbol->string (car f))))
	     (and (> (string-length s) 7) (string=? (substring s 0 7) "define-")))
	   (and (eq? (car f) 'begin) (list? f) (pair? (cdr f)) (for-all definition? (cdr f))))
       #t))

;; no effect , for sure : an atom , a procedure , or a call of known procedures on such expressions
(define pure-names
  '(quote lambda λ case-lambda + - * / = < > <= >= abs min max quotient remainder modulo sqrt exp log sin cos tan atan
    exact inexact exact->inexact inexact->exact fl+ fl- fl* fl/ flsqrt flexp fllog flsin flcos fx+ fx- fx* fxquotient fxremainder
    car cdr caar cadr cdar cddr caddr cons list vector vector-length make-vector string-length length not eq? eqv? equal? null?
    pair? number? integer? string? vector? if and or ** · × ²))
(define (pure? x)
  (or (not (pair? x))
      (and (memq (car x) '(quote lambda λ case-lambda lambda+)) #t)
      (and (symbol? (car x)) (memq (car x) pure-names) (list? x) (for-all pure? (cdr x)))))

(define (contains-name? n x)
  (or (eq? n x) (and (pair? x) (or (contains-name? n (car x)) (contains-name? n (cdr x))))))

;; the value of the definition of a variable (define x v) , (<+ x v) that must be ordered , in a list ; else #f
(define (variable-definition-value f)
  (and (list? f) (= (length f) 3) (memq (car f) '(define <+ ⥆ :+)) (symbol? (cadr f))
       (not (and (pair? (caddr f)) (memq (car (caddr f)) '(lambda λ case-lambda lambda+))))
       (cddr f)))

;; the forms of a body : each expression before the last definition is put in a definition , and the definition of a variable
;; after a definition with an effect is computed after it (##first-argument)
(define (wrap-body forms)
  (let ((last (let loop ((fs forms) (i 0) (last -1))
		(cond ((null? fs) last)
		      ((definition? (car fs)) (loop (cdr fs) (+ i 1) i))
		      (else (loop (cdr fs) (+ i 1) last))))))
    ;; effect : the name of the last definition with an effect , or #f
    (let loop ((fs forms) (i 0) (effect #f) (acc '()))
      (cond ((null? fs) (reverse acc))
	    ((> i last) (append (reverse acc) fs))
	    ((not (definition? (car fs)))
	     (let ((d (new-dummy)) (e `(begin ,(car fs) (void))))
	       (loop (cdr fs) (+ i 1) d (cons `(define ,d ,(if effect `(##first-argument ,e ,effect) e)) acc))))
	    ((variable-definition-value (car fs))
	     => (lambda (v)
		  (let* ((f (car fs)) (x (car v))
			 (ordered (if (and effect (or (pair? x) (symbol? x)) (not (contains-name? effect x)))
				      `(,(car f) ,(cadr f) (##first-argument ,x ,effect))
				      f)))
		    (loop (cdr fs) (+ i 1) (if (pure? x) effect (cadr f)) (cons ordered acc)))))
	    (else (loop (cdr fs) (+ i 1) effect (cons (car fs) acc)))))))

;; the forms not walked : data , macros (their templates)
(define not-walked '(quote quasiquote syntax quasisyntax syntax-rules syntax-case define-syntax let-syntax letrec-syntax
			   er-macro-transformer))

;; (head x ... body ...) : the body from the index i
(define (with-body x i)
  (if (> (length x) i)
      (append (list-head x i) (wrap-body (list-tail x i)))
      x))

(define (clauses-bodies clauses) ; (test body ...) , (test => f) kept
  (map (lambda (c)
	 (if (and (list? c) (>= (length c) 2) (not (eq? (cadr c) '=>)))
	     (cons (car c) (wrap-body (cdr c)))
	     c))
       clauses))

(define (walk-bodies x)
  (cond ((not (pair? x)) x)
	((not (list? x)) x)
	((memq (car x) not-walked) x)
	(else
	 (let ((x (map walk-bodies x))
	       (h (car x)))
	   (cond ((not (symbol? h)) x)
		 ((and (memq h '(define define* def defun define+)) (>= (length x) 3) (pair? (cadr x))) (with-body x 2))
		 ((memq h '(lambda λ lambda+ lambda* when unless parameterize with-syntax fluid-let fluid-let-syntax
				   let* letrec letrec* let-values let*-values letrec-values while for for-each-in))
		  (with-body x 2))
		 ((eq? h 'let) (with-body x (if (and (>= (length x) 3) (symbol? (cadr x))) 3 2)))
		 ((memq h '($+> begin-def)) (with-body x 1))
		 ((eq? h 'case-lambda) (cons h (clauses-bodies (cdr x))))
		 ((memq h '(cond condx)) (cons h (clauses-bodies (cdr x))))
		 ((and (eq? h 'case) (>= (length x) 2)) (cons* h (cadr x) (clauses-bodies (cddr x))))
		 ((and (eq? h 'guard) (>= (length x) 2) (pair? (cadr x)) (list? (cadr x)))
		  (with-body (cons* h (cons (car (cadr x)) (clauses-bodies (cdr (cadr x)))) (cddr x)) 2))
		 (else x))))))


;; ---------- the vector literals : quoted

(define (quote-vectors x)
  (cond ((or (vector? x) (bytevector? x)) (list 'quote x))
	((not (pair? x)) x)
	((memq (car x) not-walked) x)
	((and (eq? (car x) 'case) (list? x) (>= (length x) 2)) ; (case key ((datum ...) body ...) ...) : the data kept
	 (cons* 'case (quote-vectors (cadr x))
		(map (lambda (c) (if (pair? c) (cons (car c) (quote-vectors (cdr c))) c)) (cddr x))))
	((and (eq? (car x) 'match) (list? x) (>= (length x) 2)) ; (match e (pattern body ...) ...) : the patterns kept
	 (cons* 'match (quote-vectors (cadr x))
		(map (lambda (c) (if (pair? c) (cons (car c) (quote-vectors (cdr c))) c)) (cddr x))))
	(else (let loop ((l x)) ; a list , or a pair with a tail
		(cond ((pair? l) (cons (quote-vectors (car l)) (loop (cdr l))))
		      (else l))))))


;; ---------- the check of the assignments
;; In Gerbil <- and := only assign (in Racket they define a name not yet bound) : an assignment to a name that is
;; defined nowhere in the program (nor in Gerbil , nor in Scheme+) is reported on stderr , the definition is written
;; with <+ (or define , declare). The test is made on the whole file : a name bound anywhere in it (definition ,
;; parameter , variable of a let or a do ...) is accepted , and a variable of an imported library of the program can not
;; be known : it is a warning , the conversion is made.

(define assignment-operators-first '(<- ← := :=> <v ⇜)) ; (<- target ... expr)
(define assignment-operators-last '(-> → |=:| v> ⇝)) ; (-> expr target ...)

(define (formals->names f) ; the names of formal parameters , with (name default)
  (cond ((symbol? f) (list f))
	((pair? f) (append (formals->names (car f)) (formals->names (cdr f))))
	(else '())))

(define (bound-names forms)
  (define names (make-hash-table))
  (define (add! l) (for-each (lambda (n) (when (symbol? n) (hash-set! names n #t))) l))
  (define (bindings->names bs) ; ((x e) ...) or (((a b) e) ...)
    (if (list? bs)
	(apply append (map (lambda (b) (if (pair? b) (formals->names (car b)) (formals->names b))) bs))
	'()))
  (let walk ((x forms))
    (when (pair? x)
      (let ((head (car x)) (args (cdr x)))
	(when (and (symbol? head) (pair? args))
	  (case head
	    ((define define* define-values define-syntax define-public define-macro def defvar <+ ⥆ :+ declare
	      define-syntax-rule define-record-type define-inline)
	     (add! (formals->names (if (memq head '(declare)) args (car args)))))
	    ((+> |+:| ⥅) (add! (formals->names (cdr args))))
	    ((lambda lambda* λ lambda+ case-lambda)
	     (if (eq? head 'case-lambda)
		 (for-each (lambda (c) (when (pair? c) (add! (formals->names (car c))))) args)
		 (add! (formals->names (car args)))))
	    ((let let* letrec letrec* let-values let*-values letrec-values do)
	     (if (symbol? (car args)) ; named let
		 (begin (add! (list (car args)))
			(when (pair? (cdr args)) (add! (bindings->names (cadr args)))))
		 (add! (bindings->names (car args)))))
	    (else #f))))
      (walk (car x))
      (walk (cdr x))))
  names)

;; a name of a library of R7RS or of (Scheme+) (a variable or a syntactic keyword)
(define known-libraries
  '(:scheme/base :scheme/case-lambda :scheme/char :scheme/complex :scheme/cxr :scheme/eval :scheme/file :scheme/inexact
    :scheme/lazy :scheme/process-context :scheme/read :scheme/time :scheme/write :Scheme+))

(define (known-binding? name)
  (exists (lambda (lib) (let ((names (library-exports-of lib))) (and names (memq name names) #t))) known-libraries))

;; parser : the name of the parser , for the messages
(define (check-assignments forms parser)
  (define names (bound-names forms))
  (define reported (##first-argument (make-hash-table) names))
  (define (check! target form)
    (for-each (lambda (n)
		(when (and (symbol? n)
			   (not (hash-ref names n #f))
			   (not (known-binding? n))
			   (not (hash-ref reported n #f)))
		  (hash-set! reported n #t)
		  (display parser stderr)
		  (display " : warning : " stderr)
		  (write n stderr)
		  (display " is assigned but defined nowhere in the program , in : " stderr)
		  (write form stderr) (newline stderr)
		  (display "  (in Gerbil <- and := only assign : define it with <+ , define or declare)" stderr)
		  (newline stderr)))
	      (cond ((symbol? target) (list target))
		    ((and (list? target) (pair? target) (not (eq? (car target) '$bracket-apply$))
			  (for-all symbol? target))
		     target) ; (a b ...) of values
		    (else '()))))
  (let walk ((x forms))
    (when (pair? x)
      (when (and (symbol? (car x)) (list? x) (>= (length x) 3))
	(cond ((memq (car x) assignment-operators-first)
	       (for-each (lambda (t) (check! t x)) (reverse (cdr (reverse (cdr x))))))
	      ((memq (car x) assignment-operators-last)
	       (for-each (lambda (t) (check! t x)) (cddr x)))))
      (unless (memq (car x) '(quote quasiquote syntax quasisyntax))
	(walk (car x))
	(walk (cdr x))))))


;; ---------- the header of the file
;; Spaces and comments ; the directives #!curly-infix , #lang reader SRFI-105 (or SRFI-110) , #reader SRFI-105 (or
;; SRFI-110) (a file written for Racket) skipped (as by curly-infix2prefix4racket.rkt of SRFI 105 and of SRFI 110) ; the
;; first line of a script of Racket (#!...racket...) kept as a comment ; the first line of another script (#!/usr/bin/env
;; gxi) kept ; #!r6rs.
;; Returns two values : the text after the header , and #t when the directive #!r6rs has been read.
(define (skip-header text)
  (define n (string-length text))
  (define (at? i s)
    (let ((k (string-length s)))
      (and (<= (+ i k) n) (string=? (substring text i (+ i k)) s))))
  (define (line-end i) ; the index after the end of the line (its newline)
    (let loop ((j i))
      (cond ((= j n) n)
	    ((char=? (string-ref text j) #\newline) (+ j 1))
	    (else (loop (+ j 1))))))
  (define (blanks-to-eol? i) ; only blanks from i to the end of the line
    (let loop ((j i))
      (cond ((= j n) #t)
	    ((char=? (string-ref text j) #\newline) #t)
	    ((memv (string-ref text j) '(#\space #\tab)) (loop (+ j 1)))
	    (else #f))))
  (define (line-contains? i s) ; s in the line from i
    (let ((e (line-end i)) (k (string-length s)))
      (let loop ((j i))
	(cond ((> (+ j k) e) #f)
	      ((string=? (substring text j (+ j k)) s) #t)
	      (else (loop (+ j 1)))))))
  (define (directive? i) ; #!curly-infix , #!sweet ... followed by a blank , a newline or a ;
    (exists (lambda (d)
	      (and (at? i d)
		   (let ((j (+ i (string-length d))))
		     (and (< j n) (memv (string-ref text j) '(#\space #\tab #\newline #\;)) #t))))
	    '("#!curly-infix" "#!sweet" "#!no-sweet" "#!fold-case" "#!no-fold-case" "#!chezscheme" "#!r6rs")))
  (let loop ((i 0) (r6rs? #f))
    (cond ((= i n) (values "" r6rs?))
	  ((char-whitespace? (string-ref text i)) (loop (+ i 1) r6rs?))
	  ((char=? (string-ref text i) #\;) (loop (line-end i) r6rs?))
	  ((and (at? i "#!curly-infix") (blanks-to-eol? (+ i 13))) (loop (line-end i) r6rs?))
	  ((or (at? i "#lang reader SRFI-105") (at? i "#lang reader SRFI-110")
	       (at? i "#reader SRFI-105") (at? i "#reader SRFI-110"))
	   (loop (line-end i) r6rs?))
	  ((and (at? i "#!") (not (directive? i)) (line-contains? i "racket")) ; a file written for Racket : kept as a comment
	   (display ";; " stdout)
	   (display (substring text i (line-end i)) stdout)
	   (loop (line-end i) r6rs?))
	  ((and (at? i "#!r6rs") (blanks-to-eol? (+ i 6)))
	   (display "Detected R6RS code: #!r6rs" stderr) (newline stderr) (newline stderr)
	   (loop (line-end i) #t))
	  ((and (at? i "#!") (not (directive? i)) (< (+ i 2) n) (memv (string-ref text (+ i 2)) '(#\space #\/)))
	   ;; the first line of a script (#!/usr/bin/env gxi) : kept
	   (display (substring text i (line-end i)) stdout)
	   (loop (line-end i) r6rs?))
	  (else (values (substring text i n) r6rs?)))))


;; ---------- the writer of the converted code
;; The pretty-print of Gerbil (Gambit) : a symbol that ends with a colon is written between bars (|+:|) , a keyword #:k of
;; Racket is written k: , the keyword of Gerbil. For the oracles only (SCHEME_PLUS_GERBIL_NO_FINAL , the code read by
;; Racket) , a symbol with a bar (|| of logiki) is written with backslashes , \|\| , and a keyword is written #:k ; the
;; characters that Racket can not read by the name written by Gambit (#\alarm , #\escape , #\delete) are written #\xHH.
;; These atoms are replaced by marker symbols before pretty-print , then the markers by their text.
(define (write-form form port)
  (define texts '()) ; (marker-name . text) ...
  (define (marker text)
    (let ((name (string-append "SCHEMEPLUSMARKER" (number->string (length texts)) "Z")))
      (set! texts (cons (cons name text) texts))
      (string->symbol name)))
  (define for-racket? (getenv "SCHEME_PLUS_GERBIL_NO_FINAL"))
  (define (symbol-text s) ; #f when written as Gerbil writes it
    (let ((name (symbol->string s)))
      (and for-racket?
	   (string-index name #\|)
	   (every (lambda (c) (or (char=? c #\|) (char-alphabetic? c) (char-numeric? c) (memv c '(#\- #\_ #\& #\+ #\*))))
		  (string->list name))
	   (apply string-append (map (lambda (c) (if (char=? c #\|) "\\|" (string c))) (string->list name))))))
  (define (mark x)
    (cond ((and (symbol? x) (gensym? x)) (marker (symbol->string x))) ; its name
	  ((and (symbol? x) (symbol-text x)) => marker)
	  ((and for-racket? (keyword? x)) (marker (string-append "#:" (keyword->string x))))
	  ((and (char? x) (memv x '(#\alarm #\escape #\delete)))
	   (marker (string-append "#\\x" (number->string (char->integer x) 16))))
	  ((pair? x) (cons (mark (car x)) (mark (cdr x))))
	  ((vector? x) (list->vector (map mark (vector->list x))))
	  (else x)))
  (let* ((marked (mark form))
	 (text (call-with-string-output-port (lambda (p) (pretty-print marked p)))))
    (display (if (null? texts) text (replace-markers text texts)) port)))

;; the text with each marker replaced by its text (the markers end by Z : no one is the beginning of another)
(define (replace-markers text texts)
  (let ((out (open-output-string)) (n (string-length text)) (k (string-length "SCHEMEPLUSMARKER")))
    (let loop ((i 0))
      (cond ((= i n) (get-output-string out))
	    ((and (<= (+ i k) n) (string=? (substring text i (+ i k)) "SCHEMEPLUSMARKER"))
	     (let find-z ((j (+ i k)))
	       (if (char=? (string-ref text j) #\Z)
		   (let ((p (assoc (substring text i (+ j 1)) texts)))
		     (display (if p (cdr p) (substring text i (+ j 1))) out)
		     (loop (+ j 1)))
		   (find-z (+ j 1)))))
	    (else (write-char (string-ref text i) out) (loop (+ i 1)))))))


(define (count-lines s)
  (let loop ((i 0) (n 0))
    (cond ((= i (string-length s)) n)
	  ((char=? (string-ref s i) #\newline) (loop (+ i 1) (+ n 1)))
	  (else (loop (+ i 1) n)))))

;; the forms of a program or of a module ; a keyword (prelude: , package:) and its value on the same line
(define (write-forms forms port)
  (cond ((null? forms) (void))
	((and (keyword? (car forms)) (pair? (cdr forms)))
	 (write (car forms) port) (display " " port) (write (cadr forms) port) (newline port)
	 (write-forms (cddr forms) port))
	(else (write-form (car forms) port) (write-forms (cdr forms) port))))
