;; Translated from Scheme+ for Larceny (larceny-compat.sls) for Gerbil.
;; Translated from Scheme+ for Chez Scheme (chez-compat.scm) for Loko Scheme.
;; gerbil-compat.sls
;; Gerbil version (Gerbil 0.18)
;; The libraries of Scheme+ for Gerbil are translated from Scheme+ for Chez , itself translated from Scheme+ for Guile and
;; Scheme+ for Racket. This library gives them the forms and procedures of racket/base , of Guile and of SRFI 1 , 13 and
;; 69 they use and that R6RS does not have , or has with another meaning :
;;
;; - when , unless , cond , case and do with internal definitions in their bodies (as in Racket and Guile : R6RS refuses
;;   a define in their bodies) ; case compares with equal? , as in Racket ;
;; - error with the arguments of R7RS and Guile , (error "message" irritant ...) , and of Racket , (error 'who "message"
;;   v ...) : the error of R6RS is (error who message irritant ...) ;
;; - string-copy , string-copy! , vector-copy and vector-copy! with the arguments of R7RS : those of (scheme base) ;
;; - with-syntax , syntax->list and datum->syntax of Racket : from (Scheme+ gerbil-syntax) ; syntax? and
;;   syntax-e from (Scheme+ gerbil-datum) ; raise-syntax-error of Racket ;
;; - substring with end optional (Racket , Guile) ;
;; - the hash tables of Racket (make-hash , hash-ref with a default that can be a procedure , hash-set! ...) , of Guile
;;   (hashq-ref , hashq-set! , make-weak-key-hash-table) and of SRFI 69 (make-hash-table , hash-table? ,
;;   hash-table-ref ...) , on the hashtables of R6RS ;
;; - foldl of Racket (the procedure receives the elements then the accumulator) , for/fold , first ... fifth , last ,
;;   rest , and the procedures of SRFI 1 and 13 used by Scheme+ ;
;; - the exceptions of Racket (with-handlers , exn:fail? , exn-message) and raise-exception of Guile ;
;; - void? : the unspecified object of Gerbil ;
;; - procedure-name of Guile , from the one of Gerbil ;
;; - the keywords of Racket and Guile (#:k) read by the reader of Scheme+ : string->keyword , keyword? ,
;;   keyword->string ; a keyword is a record written #:k ;
;; - the arrays of SRFI 25 : shape , make-array , array? , array-rank , array-start , array-end , array-ref and
;;   array-set! , the indexes given one by one or in a vector ;
;; - λ and define-syntax-rule (in Racket and Guile , not in R6RS).
;;
;; The names of Chez that Gerbil lacks (add1 , format , iota , fl< , fxquotient ...) are in (Scheme+ gerbil-names).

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
package: Scheme+

(export when unless cond case do error string-copy string-copy! vector-copy vector-copy! substring syntax?
	syntax-e raise-syntax-error make-hash hash? hash-ref hash-set! hash-has-key? hash-keys
	hashq-ref hashq-set! make-weak-key-hash-table make-hash-table hash-table? hash-table-ref hash-table-ref/default
	hash-table-set! hash-table-delete! hash-table-exists? hash-table-update! hash-table-update!/default hash-table-walk
	hash-table->alist hash-table-keys hash-table-values hash-table-count foldl for/fold first second third fourth fifth
	last rest empty empty? and-map any every append-map map-in-order delete-duplicates take take-while drop span
	string-index string-contains string-contains-ci string-prefix? string-suffix? string-null? string-map displayln
	eprintf open-output-nowhere void? bytes? exact-integer? arithmetic-shift ->fl fx->fl with-handlers exn:fail?
	exn-message raise-exception procedure-name port-next-location register-port-text! port-text raise-read-error
	raise-read-eof-error force-output list->u8vector shape make-array array? array-rank array-start array-end array-ref
	array-set! λ define-syntax-rule string->keyword keyword? keyword->string)

(import :Scheme+/gerbil-names
	(only-in :Scheme+/gerbil-datum syntax? syntax-e syntax->datum)
	(only-in :Scheme+/srfi-9 define-record-type)
	(rename-in (only-in :gerbil/core cond case error substring)
		   (cond gerbil:cond) (case gerbil:case) (error gerbil:error) (substring gerbil:substring))
	(only-in :gerbil/gambit input-port-line input-port-column input-port-char-position arithmetic-shift
		 string->keyword keyword? keyword->string string-copy string-copy! ##procedure-name)
	(for-syntax :Scheme+/gerbil-syntax))


;; ---------- forms with internal definitions in their bodies

(define-syntax when
  (syntax-rules ()
    ((_ test body ...) (if test (let () body ...)))))

(define-syntax unless
  (syntax-rules ()
    ((_ test body ...) (if test (void) (let () body ...)))))

(define-syntax cond
  (syntax-rules (else =>)
    ((_) (void))
    ((_ (else body ...)) (let () body ...))
    ((_ (test => receiver) clause ...)
     (let ((t test)) (if t (receiver t) (cond clause ...))))
    ((_ (test) clause ...)
     (or test (cond clause ...)))
    ((_ (test body ...) clause ...)
     (if test (let () body ...) (cond clause ...)))))

;; case of Racket : the keys are compared with equal? (the case of Gerbil) ; definitions in the bodies
(define-syntax case
  (syntax-rules ()
    ((_ key clause ...)
     (case-clauses key () clause ...))))

(define-syntax case-clauses
  (syntax-rules (else =>)
    ((_ key (done ...)) (gerbil:case key done ...))
    ((_ key (done ...) (head => receiver) clause ...)
     (case-clauses key (done ... (head => receiver)) clause ...))
    ((_ key (done ...) (head body ...) clause ...)
     (case-clauses key (done ... (head (let () body ...))) clause ...))))

(define-syntax do
  (syntax-rules ()
    ((_ ((var init step ...) ...) (test expr ...) command ...)
     (let loop ((var init) ...)
       (if test
	   (do-body expr ...)
	   (begin
	     (do-body command ...)
	     (loop (do-step var step ...) ...)))))))

;; a body that can be empty : (void) , else (let () body ...) (R6RS wants the definitions of a body before its
;; expressions : (let () (void) body ...) would refuse a definition in the body)
(define-syntax do-body
  (syntax-rules ()
    ((_) (void))
    ((_ body ...) (let () body ...))))

(define-syntax do-step
  (syntax-rules ()
    ((_ var) var)
    ((_ var step) step)))


;; ---------- error : (error "message" irritant ...) of R7RS and Guile , (error 'who "message" v ...) of Racket : the
;; format string of Racket is formatted at once

(define (error first . rest)
  (gerbil:cond
   ((and (symbol? first) (pair? rest) (string? (car rest))) ; Racket : the message is a format string
    (gerbil:error (string-append (symbol->string first) ": " (apply format (car rest) (cdr rest)))))
   ((string? first)
    (apply gerbil:error first rest))
   (else
    (apply gerbil:error (format "~s" first) rest))))


;; ---------- strings and vectors with the arguments of R7RS

;; (substring s start [end]) : end optional , as in Racket and Guile
(define substring
  (case-lambda
    ((s start) (gerbil:substring s start (string-length s)))
    ((s start end) (gerbil:substring s start end))))

;; string-copy , string-copy! , vector-copy and vector-copy! : those of R7RS (scheme base) , exported again


;; ---------- syntax : with-syntax , syntax->list and datum->syntax are in (Scheme+ gerbil-syntax) , imported for-syntax ;
;; syntax? and syntax-e in (Scheme+ gerbil-datum)

;; (raise-syntax-error name message [expr [sub-expr]])
(define (raise-syntax-error name message . exprs)
  (apply gerbil:error (if name (format "~a: ~a" name message) message) (map syntax->datum exprs)))

;; ---------- hash tables

;; SRFI 69 : (make-hash-table [equal? [hash]]) , an equal? table by default
(define make-hash-table
  (case-lambda
    (() (make-hashtable equal-hash equal?))
    ((same?) (make-hash-table same? #f))
    ((same? hash)
     (gerbil:cond ((eq? same? eq?) (make-eq-hashtable))
		((eq? same? eqv?) (make-eqv-hashtable))
		((eq? same? string=?) (make-hashtable string-hash string=?))
		((eq? same? equal?) (make-hashtable equal-hash equal?))
		(hash (make-hashtable hash same?))
		(else (error "make-hash-table: give a hash procedure for" same?))))))

(define (hash-table? x) (hashtable? x))

(define no-value (list 'no-value)) ; a unique object

;; (hash-table-ref h key [failure [success]])
(define hash-table-ref
  (case-lambda
    ((h key) (hash-table-ref h key (lambda () (error "hash-table-ref: no value for key" key)) (lambda (v) v)))
    ((h key failure) (hash-table-ref h key failure (lambda (v) v)))
    ((h key failure success)
     (let ((v (hashtable-ref h key no-value)))
       (if (eq? v no-value) (failure) (success v))))))

(define (hash-table-ref/default h key default) (hashtable-ref h key default))
(define (hash-table-set! h key v) (hashtable-set! h key v))
(define (hash-table-delete! h key) (hashtable-delete! h key))
(define (hash-table-exists? h key) (hashtable-contains? h key))

;; (hash-table-update! h key proc [failure])
(define hash-table-update!
  (case-lambda
    ((h key proc) (hash-table-set! h key (proc (hash-table-ref h key))))
    ((h key proc failure) (hash-table-set! h key (proc (hash-table-ref h key failure))))))

(define (hash-table-update!/default h key proc default)
  (hashtable-update! h key proc default))

;; (hash-table-walk h proc) : proc receives the key and the value
(define (hash-table-walk h proc)
  (let-values (((keys values) (hashtable-entries h)))
    (vector-for-each proc keys values)))

(define (hash-table->alist h)
  (let-values (((keys values) (hashtable-entries h)))
    (map cons (vector->list keys) (vector->list values))))

(define (hash-table-keys h) (vector->list (hashtable-keys h)))
(define (hash-table-values h) (let-values (((keys values) (hashtable-entries h))) (vector->list values)))
(define (hash-table-count h) (hashtable-size h))

;; Racket : make-hash is an equal?-based mutable table ; the default of hash-ref is called when it is a procedure
(define (make-hash . assocs)
  (let ((h (make-hashtable equal-hash equal?)))
    (when (pair? assocs)
      (for-each (lambda (p) (hashtable-set! h (car p) (cdr p))) (car assocs)))
    h))

(define (hash? x) (hashtable? x))

(define (hash-ref h key . default)
  (let ((v (hashtable-ref h key no-value)))
    (gerbil:cond ((not (eq? v no-value)) v)
	       ((null? default) (error "hash-ref: no value found for key" key))
	       ((procedure? (car default)) ((car default)))
	       (else (car default)))))

(define (hash-set! h key v) (hashtable-set! h key v))
(define (hash-has-key? h key) (hashtable-contains? h key))
(define (hash-keys h) (vector->list (hashtable-keys h)))

;; Guile : hashq-ref gives #f (or the default) for a missing key ; the table is weak
(define (hashq-ref h key . default) (hashtable-ref h key (if (pair? default) (car default) #f)))
(define (hashq-set! h key v) (hashtable-set! h key v))
(define (make-weak-key-hash-table . size) (make-weak-eq-hashtable))


;; ---------- lists

;; (foldl proc init lst ...) of Racket : proc receives the elements then the accumulator
(define foldl
  (case-lambda
    ((proc init lst)
     (let loop ((acc init) (l lst))
       (if (null? l) acc (loop (proc (car l) acc) (cdr l)))))
    ((proc init . lsts)
     (let loop ((acc init) (ls lsts))
       (if (exists null? ls)
	   acc
	   (loop (apply proc (append (map car ls) (list acc))) (map cdr ls)))))))

;; (for/fold ((acc init)) ((e lst)) body ...) : the only form of for/fold used , one accumulator and one list
(define-syntax for/fold
  (syntax-rules ()
    ((_ ((acc init)) ((e lst)) body ...)
     (foldl (lambda (e acc) body ...) init lst))))

(define (first l) (car l))
(define (second l) (cadr l))
(define (third l) (caddr l))
(define (fourth l) (cadddr l))
(define (fifth l) (car (cddddr l)))
(define (last l) (car (last-pair l)))
(define (rest l) (cdr l))
(define empty '())
(define (empty? x) (null? x))
(define and-map andmap) ; Guile

;; SRFI 1
(define (any pred . lsts)
  (if (and (pair? lsts) (null? (cdr lsts)))
      (let loop ((l (car lsts)))
	(and (pair? l) (or (pred (car l)) (loop (cdr l)))))
      (let loop ((ls lsts))
	(and (not (exists null? ls)) (or (apply pred (map car ls)) (loop (map cdr ls)))))))

(define (every pred . lsts)
  (if (and (pair? lsts) (null? (cdr lsts)))
      (let loop ((l (car lsts)) (last #t))
	(if (null? l) last (let ((v (pred (car l)))) (and v (loop (cdr l) v)))))
      (let loop ((ls lsts) (last #t))
	(if (exists null? ls) last (let ((v (apply pred (map car ls)))) (and v (loop (map cdr ls) v)))))))

(define (append-map f . lsts) (apply append (apply map f lsts)))

;; map-in-order of SRFI 1 : the elements are processed from left to right (the order of map is not specified)
(define (map-in-order f . lsts)
  (if (and (pair? lsts) (null? (cdr lsts)))
      (let loop ((l (car lsts)) (acc '()))
	(if (null? l) (reverse acc) (loop (cdr l) (cons (f (car l)) acc))))
      (let loop ((ls lsts) (acc '()))
	(if (exists null? ls) (reverse acc) (loop (map cdr ls) (cons (apply f (map car ls)) acc))))))

;; (delete-duplicates lst [=]) : the first occurrence is kept
(define (delete-duplicates lst . same)
  (let ((same? (if (pair? same) (car same) equal?)))
    (let loop ((l lst) (acc '()))
      (gerbil:cond ((null? l) (reverse acc))
		 ((exists (lambda (x) (same? x (car l))) acc) (loop (cdr l) acc))
		 (else (loop (cdr l) (cons (car l) acc)))))))

(define (take l k) (list-head l k))
(define (drop l k) (list-tail l k))
(define (take-while pred l)
  (let loop ((l l) (acc '()))
    (if (and (pair? l) (pred (car l))) (loop (cdr l) (cons (car l) acc)) (reverse acc))))
;; (span pred l) : two values , the longest prefix whose elements satisfy pred , and the rest
(define (span pred l)
  (let loop ((l l) (acc '()))
    (if (and (pair? l) (pred (car l))) (loop (cdr l) (cons (car l) acc)) (values (reverse acc) l))))


;; ---------- strings : SRFI 13 and R7RS

;; (string-index s char-or-pred [start [end]]) : the index of the first character that matches , or #f
(define (string-index s c . range)
  (let ((match? (if (char? c) (lambda (x) (char=? x c)) c))
	(start (if (pair? range) (car range) 0))
	(end (if (and (pair? range) (pair? (cdr range))) (cadr range) (string-length s))))
    (let loop ((i start))
      (gerbil:cond ((>= i end) #f)
		 ((match? (string-ref s i)) i)
		 (else (loop (+ i 1)))))))

;; (string-contains s1 s2) : the index in s1 where s2 begins , or #f
(define (search s1 s2 same?)
  (let ((n1 (string-length s1)) (n2 (string-length s2)))
    (let loop ((i 0))
      (gerbil:cond ((> (+ i n2) n1) #f)
		 ((let check ((j 0)) (or (= j n2) (and (same? (string-ref s1 (+ i j)) (string-ref s2 j)) (check (+ j 1))))) i)
		 (else (loop (+ i 1)))))))
(define (string-contains s1 s2) (search s1 s2 char=?))
(define (string-contains-ci s1 s2) (search s1 s2 char-ci=?))

(define (string-prefix? prefix s)
  (let ((n (string-length prefix)))
    (and (<= n (string-length s)) (string=? prefix (substring s 0 n)))))
(define (string-suffix? suffix s)
  (let ((n (string-length suffix)) (m (string-length s)))
    (and (<= n m) (string=? suffix (substring s (- m n) m)))))
(define (string-null? s) (= (string-length s) 0))

;; (string-map proc s ...) of R7RS
(define (string-map proc s . ss)
  (list->string (apply map proc (string->list s) (map string->list ss))))


;; ---------- output and types

(define (displayln x . port) (apply display x port) (apply newline port))
(define (eprintf form . args) (display (apply format form args) (current-error-port)))
(define (open-output-nowhere) (open-output-string))
(define (void? x) (eq? x (void)))
(define (bytes? x) (bytevector? x))
(define (exact-integer? x) (and (integer? x) (exact? x)))

(define (->fl x) (inexact x))
(define-syntax fx->fl (identifier-syntax fixnum->flonum)) ; a macro : the code is in the program
(define force-output ; Guile
  (case-lambda
    (() (flush-output-port (current-output-port)))
    ((port) (flush-output-port port))))
(define (list->u8vector l) (u8-list->bytevector l)) ; SRFI 4


;; ---------- exceptions : (with-handlers ((predicate handler) ...) body ...) of Racket

(define-syntax with-handlers
  (syntax-rules ()
    ((_ ((pred handler) ...) body ...)
     (call-with-handlers (list (cons pred handler) ...) (lambda () body ...)))))

(define (handler-of handlers e) ; the handler of the first predicate true for e , or #f
  (let loop ((hs handlers))
    (gerbil:cond ((null? hs) #f)
	       (((caar hs) e) (cdar hs))
	       (else (loop (cdr hs))))))

(define (call-with-handlers handlers thunk)
  (guard (e ((handler-of handlers e) => (lambda (handler) (handler e))))
    (thunk)))

;; every exception is an exn:fail of Racket
(define (exn:fail? e) #t)
(define (exn-message e) ; the message , then the irritants written
  (if (error-object? e)
      (apply string-append (error-message e) (map (lambda (i) (format " ~s" i)) (error-irritants e)))
      (exception->string e)))

(define (raise-exception e) (raise e)) ; Guile


;; ---------- (procedure-name p) of Guile : the name of a procedure (a symbol) , #f when it is anonymous

;; Gerbil gives the name of a procedure of a module after the name of the module : module#name
(define (procedure-name p)
  (let ((name (##procedure-name p)))
    (and (symbol? name)
	 (let* ((text (symbol->string name)) (k (string-index text #\#)))
	   (if (and k (> k 0) (< (+ k 1) (string-length text)))
	       (string->symbol (substring text (+ k 1)))
	       name)))))


;; ---------- ports : (port-next-location port) gives the line (from 1) , the column (from 0) and the position (from 1) as
;; in Racket

(define (port-next-location port)
  (values (input-port-line port) (- (input-port-column port) 1) (+ 1 (input-port-char-position port))))

;; (register-port-text! port text) , for a port opened on the string text (open-input-string) : (port-text port) gives the
;; text , where the reader of SRFI 110 looks at the next characters without reading them
(define port-texts '()) ; (port . text)
(define (register-port-text! port text) (set! port-texts (cons (cons port text) port-texts)))
(define (port-text port)
  (let ((p (assq port port-texts)))
    (if p (cdr p) (error "port-text : a port given to register-port-text! is needed" port))))

;; errors of the reader (syntax/readerr of Racket)
(define (raise-read-error message source line column position span . rest)
  (error (string-append (if source (format "~a:~a:~a: " source (or line "") (or column position "")) "") message)))
(define (raise-read-eof-error message source line column position span)
  (error (string-append (if source (format "~a:~a:~a: " source (or line "") (or column position "")) "") message)))


;; ---------- the keywords : #:k of Racket and Guile , read by the reader of Scheme+ (SRFI 105 , SRFI 110) : the keywords of
;; Gerbil (string->keyword , keyword? , keyword->string) , written k:

;; ---------- the arrays of SRFI 25 : a subset , the arrays of any rank stored by rows in a vector ; (shape lo1 hi1 lo2
;; hi2 ...) gives the bounds ; (make-array shape [fill]) ; the indexes of array-ref and array-set! are given one by one
;; or in a vector , array-set! takes the value after the indexes as in Racket

(define-record-type array
  (%make-array lows highs data)
  array?
  (lows array-lows)
  (highs array-highs)
  (data array-data))

(define (shape . bounds) ; a list (lo1 hi1 lo2 hi2 ...) , checked
  (unless (even? (length bounds)) (error "shape: an even number of bounds is required" bounds))
  bounds)

(define (shape-lows s) (if (null? s) '() (cons (car s) (shape-lows (cddr s)))))
(define (shape-highs s) (if (null? s) '() (cons (cadr s) (shape-highs (cddr s)))))

(define (make-array s . fill)
  (let* ((lows (shape-lows s))
	 (highs (shape-highs s))
	 (size (apply * (map - highs lows))))
    (%make-array (list->vector lows) (list->vector highs)
		 (if (pair? fill) (make-vector size (car fill)) (make-vector size)))))

(define (array-rank a) (vector-length (array-lows a)))
(define (array-start a k) (vector-ref (array-lows a) k))
(define (array-end a k) (vector-ref (array-highs a) k))

(define (array-index a indexes) ; the position in the data vector of the indexes (a list)
  (let ((lows (array-lows a)) (highs (array-highs a)))
    (unless (= (length indexes) (vector-length lows))
      (error "array: wrong number of indexes" indexes))
    (let loop ((k 0) (is indexes) (pos 0))
      (if (null? is)
	  pos
	  (let ((i (car is)) (lo (vector-ref lows k)) (hi (vector-ref highs k)))
	    (unless (and (exact-integer? i) (<= lo i) (< i hi))
	      (error "array: index out of range" i))
	    (loop (+ k 1) (cdr is) (+ (* pos (- hi lo)) (- i lo))))))))

(define (indexes-list indexes) ; the indexes one by one or in a vector
  (if (and (= (length indexes) 1) (vector? (car indexes)))
      (vector->list (car indexes))
      indexes))

(define (array-ref a . indexes)
  (vector-ref (array-data a) (array-index a (indexes-list indexes))))

(define (array-set! a . indexes-and-value)
  (let* ((rev (reverse indexes-and-value))
	 (value (car rev))
	 (indexes (reverse (cdr rev))))
    (vector-set! (array-data a) (array-index a (indexes-list indexes)) value)))


;; ---------- forms of Racket and Guile

(define-syntax λ
  (syntax-rules ()
    ((_ . rest) (lambda . rest))))

(define-syntax define-syntax-rule
  (syntax-rules ()
    ((_ (name . pattern) template)
     (define-syntax name (syntax-rules () ((_ . pattern) template))))))
