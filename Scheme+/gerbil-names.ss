;; The names of R6RS that Scheme+ uses and that Gerbil does not have , and the names of Chez and Racket (void , format ,
;; list-head ...).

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

(export fl< fl<= fl= fl> fl>= fx< fx<= fx= fx> fx>=
	eq-hashtable-ref eq-hashtable-set! make-weak-eq-hashtable
	fxquotient fxremainder fxmodulo fxabs
	add1 sub1 andmap ormap iota last-pair list-head list* rec
	format fprintf with-output-to-string display-condition exception->string
	getenv command-line-arguments gensym?
	quote-syntax void pretty-print
	exists for-all memp
	bitwise-arithmetic-shift u8-list->bytevector
	call-with-string-output-port get-line get-string-all get-string-n
	equal-hash hashtable? make-hashtable make-eq-hashtable make-eqv-hashtable hashtable-ref hashtable-set!
	hashtable-contains? hashtable-delete! hashtable-update! hashtable-keys hashtable-entries hashtable-size
	guard syntax-violation)

(import (only-in :gerbil/gambit fxquotient fxremainder fxmodulo fxabs arithmetic-shift pretty-print list->u8vector
		 uninterned-symbol? open-output-string get-output-string read-line read-string)
	(rename-in (only-in :gerbil/core getenv) (getenv gerbil:getenv)))


;; ---------- lists

(define (exists p l . ls)
  (if (null? ls)
      (let loop ((l l))
	(and (pair? l) (or (p (car l)) (loop (cdr l)))))
      (let loop ((ls (cons l ls)))
	(and (not (one-null? ls)) (or (apply p (map car ls)) (loop (map cdr ls)))))))

(define (for-all p l . ls)
  (if (null? ls)
      (let loop ((l l) (last #t))
	(if (null? l) last (let ((v (p (car l)))) (and v (loop (cdr l) v)))))
      (let loop ((ls (cons l ls)) (last #t))
	(if (one-null? ls) last (let ((v (apply p (map car ls)))) (and v (loop (map cdr ls) v)))))))

(define (one-null? ls) (and (pair? ls) (or (null? (car ls)) (one-null? (cdr ls)))))

(define (memp p l) (cond ((null? l) #f) ((p (car l)) l) (else (memp p (cdr l)))))

(define (add1 x) (+ x 1))
(define (sub1 x) (- x 1))

;; andmap and ormap of Chez : the lists have the same length
(define (andmap p l . ls) (apply for-all p l ls))
(define (ormap p l . ls) (apply exists p l ls))

;; (iota n [start [step]])
(define iota
  (case-lambda
    ((n) (iota n 0 1))
    ((n start) (iota n start 1))
    ((n start step)
     (let loop ((k (- n 1)) (acc '()))
       (if (< k 0) acc (loop (- k 1) (cons (+ start (* k step)) acc)))))))

(define (last-pair l) (if (pair? (cdr l)) (last-pair (cdr l)) l))

;; the k first elements of l
(define (list-head l k) (if (= k 0) '() (cons (car l) (list-head (cdr l) (- k 1)))))

(define (list* x . l) (apply cons* x l))

;; (rec name expr) : expr where name is bound to its value
(define-syntax rec
  (syntax-rules ()
    ((_ name expr) (letrec ((name expr)) name))))

(define (bitwise-arithmetic-shift n k) (arithmetic-shift n k))
(define (u8-list->bytevector l) (list->u8vector l))


;; ---------- the hash tables of R6RS , by the tables of Gerbil

(define (equal-hash x) 'equal-hash) ; make-hashtable chooses the table by the equality , the hash procedure is not used
(define (hashtable? x) (hash-table? x))
(define (make-eq-hashtable . size) (make-hash-table-eq))
(define (make-eqv-hashtable . size) (make-hash-table-eqv))
(define (make-weak-eq-hashtable . size) (make-hash-table-eq weak-keys: #t))
(define (make-hashtable hash same? . size)
  (cond ((eq? same? eq?) (make-hash-table-eq))
	((eq? same? eqv?) (make-hash-table-eqv))
	((or (eq? same? equal?) (eq? same? string=?)) (make-hash-table))
	(else (make-hash-table test: same? hash: hash))))
(define (hashtable-ref h key default) (hash-ref h key default))
(define (hashtable-set! h key v) (hash-put! h key v))
(define (hashtable-contains? h key) (hash-key? h key))
(define (hashtable-delete! h key) (hash-remove! h key))
(define (hashtable-update! h key proc default) (hash-put! h key (proc (hash-ref h key default))))
(define (hashtable-size h) (hash-length h))
(define (hashtable-keys h) (list->vector (hash-keys h)))
(define (hashtable-entries h)
  (let ((l (hash->list h)))
    (values (list->vector (map car l)) (list->vector (map cdr l)))))

(define (eq-hashtable-ref h key default) (hash-ref h key default))
(define (eq-hashtable-set! h key v) (hash-put! h key v))


;; ---------- exceptions

;; guard : the handler runs after the exit of the body ; without a true clause the exception is raised again
(define-syntax guard
  (syntax-rules ()
    ((_ (e clause ...) body ...)
     (with-catch (lambda (e) (guard-clauses e clause ...))
		 (lambda () body ...)))))

(define-syntax guard-clauses
  (syntax-rules (else =>)
    ((_ e) (raise e))
    ((_ e (else body ...)) (let () body ...))
    ((_ e (test => receiver) clause ...)
     (let ((t test)) (if t (receiver t) (guard-clauses e clause ...))))
    ((_ e (test) clause ...) (let ((t test)) (if t t (guard-clauses e clause ...))))
    ((_ e (test body ...) clause ...) (if test (let () body ...) (guard-clauses e clause ...)))))

;; (syntax-violation who message form [subform]) : the error of a macro
(define (syntax-violation who message form . subform)
  (apply error (if who (string-append (if (symbol? who) (symbol->string who) who) " : " message) message)
	 (map plain-datum (cons form subform))))

(define (plain-datum x)
  (cond ((AST? x) (plain-datum (AST-e x)))
	((pair? x) (cons (plain-datum (car x)) (plain-datum (cdr x))))
	((vector? x) (list->vector (map plain-datum (vector->list x))))
	(else x)))


;; ---------- input and output

(define (call-with-string-output-port proc)
  (let ((port (open-output-string))) (proc port) (get-output-string port)))

(define (get-line port) (read-line port))
(define (get-string-all port) (read-line port #f)) ; to the end of the file
(define (get-string-n port n) ; an end of file object when there is no character
  (let ((s (read-string n port)))
    (if (and (string? s) (= (string-length s) 0) (> n 0)) (eof-object) s)))

;; (format #f fmt arg ...) and (format fmt arg ...) give a string , (format #t fmt arg ...) writes on the current output ,
;; (format port fmt arg ...) on port ; ~a displays , ~s writes , ~% is a newline , ~~ a tilde
(define (format-to port fmt args)
  (let ((n (string-length fmt)))
    (let loop ((i 0) (args args))
      (if (< i n)
	  (let ((c (string-ref fmt i)))
	    (if (and (char=? c #\~) (< (+ i 1) n))
		(let ((d (char-downcase (string-ref fmt (+ i 1)))))
		  (cond ((char=? d #\a) (display (car args) port) (loop (+ i 2) (cdr args)))
			((char=? d #\s) (write (car args) port) (loop (+ i 2) (cdr args)))
			((char=? d #\%) (newline port) (loop (+ i 2) args))
			((char=? d #\~) (write-char #\~ port) (loop (+ i 2) args))
			(else (error "format : unknown directive" (string #\~ d) fmt))))
		(begin (write-char c port) (loop (+ i 1) args))))))))

(define (format first . rest)
  (cond ((string? first) (call-with-string-output-port (lambda (p) (format-to p first rest))))
	((not first) (call-with-string-output-port (lambda (p) (format-to p (car rest) (cdr rest)))))
	((eq? first #t) (format-to (current-output-port) (car rest) (cdr rest)))
	(else (format-to first (car rest) (cdr rest)))))

(define (fprintf port fmt . args) (format-to port fmt args))

;; the output of thunk , in a string
(define (with-output-to-string thunk)
  (let ((p (open-output-string)))
    (parameterize ((current-output-port p)) (thunk))
    (get-output-string p)))

;; what Gerbil displays for an exception , without the backtrace of the continuation and the last newline
(define (exception->string c)
  (let* ((text (call-with-string-output-port (lambda (p) (display-exception c p)))) (n (string-length text))
	 (mark "\n--- continuation") (k (string-length mark)))
    (let loop ((i 0))
      (cond ((>= i n) text)
	    ((and (<= (+ i k) n) (string=? (substring text i (+ i k)) mark)) (substring text 0 i))
	    ((and (= i (- n 1)) (char=? (string-ref text i) #\newline)) (substring text 0 i))
	    (else (loop (+ i 1)))))))

;; (display-condition c [port]) : the message of an error and its irritants , else what Gerbil displays for the exception
(define display-condition
  (case-lambda
    ((c) (display-condition c (current-output-port)))
    ((c port)
     (cond ((error-object? c)
	    (display "Error: " port) (display (error-message c) port)
	    (for-each (lambda (i) (display " " port) (write i port)) (error-irritants c)))
	   ((exception? c) (display (exception->string c) port))
	   (else (display "Non-condition object raised: " port) (write c port))))))


;; ---------- the system

(define (getenv name) (gerbil:getenv name #f))
(define (command-line-arguments) (cdr (command-line)))

;; a symbol made by gensym : not interned
(define (gensym? s) (uninterned-symbol? s))
