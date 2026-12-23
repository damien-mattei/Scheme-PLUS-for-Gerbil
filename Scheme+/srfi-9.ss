;; define-record-type of SRFI 9 and R7RS , by the structures of Gerbil. The fields that are not arguments of the constructor
;; are #f ; the name of the type is bound to the type descriptor , as in Guile.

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

(export define-record-type)

(import (for-syntax :Scheme+/gerbil-syntax))

(define-syntax define-record-type
  (lambda (x)
    (syntax-case x ()
      ((_ (type . _) . rest) #'(define-record-type type . rest))
      ((_ type constructor predicate field-spec ...)
       (let* ((specs (map (lambda (s) (if (identifier? s) (list s) s)) #'(field-spec ...)))
	      (fields (map car specs))
	      (name (lambda (f) (syntax->datum f)))
	      (given (syntax-case #'constructor () ; #f : no constructor
		       ((make field ...) #'(field ...))
		       (id (identifier? #'id) fields)
		       (_ #f)))
	      (make (syntax-case #'constructor () ((make . _) #'make) (id #'id)))
	      (hidden (lambda (text) (car (generate-temporaries (list text)))))
	      (accessors (map (lambda (s) (if (pair? (cdr s)) (cadr s) (hidden 'accessor))) specs))
	      (modifiers (map (lambda (s) (if (and (pair? (cdr s)) (pair? (cddr s))) (caddr s) (hidden 'modifier))) specs))
	      (member-of (lambda (f l) (let loop ((l l)) (cond ((null? l) #f) ((eq? (name f) (name (car l))) (car l)) (else (loop (cdr l))))))))
	 (for-each (lambda (f) (if (member-of f fields) #t (raise-syntax-error #f "not a field of the record" x f))) (or given '()))
	 (with-syntax (((field ...) fields) ((accessor ...) accessors) ((modifier ...) modifiers)
		       ((argument ...) (map (lambda (f) (or (and given (member-of f given)) #f)) fields))
		       ((given ...) (or given '()))
		       (make (if (identifier? make) make (hidden 'make)))
		       (predicate (if (identifier? #'predicate) #'predicate (hidden 'predicate)))
		       (id (gensym (name #'type))))
	   #'(begin
	       (defstruct-type type () make-all predicate
		 id: id
		 name: type
		 final: #t
		 slots: ((field accessor modifier) ...))
	       (define (make given ...) (make-all argument ...)))))))))
