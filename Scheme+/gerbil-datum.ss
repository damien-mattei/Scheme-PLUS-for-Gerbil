;; The syntax objects seen as data : syntax-object? , syntax->datum , syntax? and syntax-e of Racket. Only the runtime of
;; Gerbil is used , not its expander : a compiled program does not contain it. An identifier of a macro is a structure
;; (AST) , a symbol alone is not an identifier here (as in R6RS).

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

(export syntax-object? syntax-object->datum syntax-object->list identifier-object? syntax? syntax-e
	(rename: syntax-object->datum syntax->datum)) ; imported by the libraries of Scheme+

(define (identifier-object? x)
  (and (AST? x)
       (let loop ((e (AST-e x))) (if (AST? e) (loop (AST-e e)) (symbol? e)))))

;; the first symbol or identifier found in x : 'identifier , 'symbol , or #f when there is none
(define (first-name x)
  (cond ((identifier-object? x) 'identifier)
	((symbol? x) 'symbol)
	((AST? x) (or (first-name (AST-e x)) 'identifier)) ; the syntax object of a datum
	((pair? x) (or (first-name (car x)) (first-name (cdr x))))
	((vector? x) (first-name (vector->list x)))
	(else #f)))

(define (syntax-object? x) (eq? (first-name x) 'identifier))

(define (syntax-object->datum x)
  (cond ((AST? x) (syntax-object->datum (AST-e x)))
	((pair? x) (let ((a (syntax-object->datum (car x))) (d (syntax-object->datum (cdr x))))
		     (if (and (eq? a (car x)) (eq? d (cdr x))) x (cons a d))))
	((vector? x) (let ((l (map syntax-object->datum (vector->list x))))
		       (if (andmap eq? l (vector->list x)) x (list->vector l))))
	(else x)))

(define (syntax? x) (syntax-object? x))
(define (syntax-e s) (if (syntax-object? s) (syntax-object->datum s) s))
(define (syntax-object->list s)
  (let loop ((l s) (acc '()))
    (cond ((AST? l) (loop (AST-e l) acc))
	  ((pair? l) (loop (cdr l) (cons (car l) acc)))
	  ((null? l) (reverse acc))
	  (else #f))))
