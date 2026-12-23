;; Translated from Scheme+ for Larceny (condx.sls) for Gerbil.
;; Translated from Scheme+ for Chez Scheme (condx.scm) for Loko Scheme.
;; by its name (syntax-case , named?).

;; Translated from Scheme+ for Racket (condx.rkt) for Guile.

;; condx: cond(itionals) with optional eXecution of statements before
					

; This file is part of Scheme+

;; Copyright 2021-2024 Damien MATTEI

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

(export condx condx-begin)

(import (for-syntax (only-in :Scheme+/gerbil-syntax syntax syntax-case))
	:Scheme+/gerbil-compat
	(for-syntax (only-in :Scheme+/condx-for-syntax named?)))


  

  

 
	  
; example:
;(define x 1)
;(condx ((= x 7) 'never)
;        (exec
;          (define y 3)
;          (set! x 7))
;        ((= y 1) 'definitely_not)
;        (exec
;          (set! y 10)
;          (define z 2))
;        ((= x 7) (+ x y z))
;        (else 'you_should_not_be_here))
;
; 19

;; Chez : a literal of syntax-rules that is bound nowhere (exec , until , to , step) does not match in script mode (the
;; identifier of the program and the one of the library have not the same binding) : it is compared by its name , as
;; Racket and Guile compare two unbound identifiers
;; (meta ...) moved to (Scheme+ condx-for-syntax)

(define-syntax condx
  (lambda (stx)
    (syntax-case stx (else)
      ((_) #''()) ;; allow no else clause
      ((_ (else e ...))
       #'(let () e ...))
      ((_ (exec s ...) d1 ...)
       (named? #'exec 'exec)
       #'(let () s ... (condx d1 ...)))
      ((_ (t e ...) tail ...)
       #'(if t
	     (let () e ...)
	     (condx tail ...))))))

;; (define-syntax condx
;;  (syntax-rules (exec else)
;;    ((_)
 ;;     (error 'condx "No else clause"))
;;    ((_ (else e ...))
;;     (let () e ...))
;;    ((_ (exec s ...) d1 ...)
;;     (let () s ... (condx d1 ...)))
;;    ((_ (t e ...) tail ...)
;;     (if t
;;         (let () e ...)
;;         (condx tail ...)))))

;; warning this ones can not use inner definitions
(define-syntax condx-begin
  (lambda (stx)
    (syntax-case stx (else)
      ((_) #''()) ;; allow no else clause
      ((_ (else e ...))
       #'(begin e ...))
      ((_ (exec s ...) d1 ...)
       (named? #'exec 'exec)
       #'(begin s ... (condx-begin d1 ...)))
      ((_ (t e ...) tail ...)
       #'(if t
	     (begin e ...)
	     (condx-begin tail ...))))))


;; (define-syntax condx-begin
;;   (syntax-rules (exec else)
;;     ((_)
;;      (error 'condx-begin "No else clause"))
;;     ((_ (else e ...))
;;      (begin e ...))
;;     ((_ (exec s ...) d1 ...)
;;      (begin s ... (condx-begin d1 ...)))
;;     ((_ (t e ...) tail ...)
;;      (if t
;;          (begin e ...)
;;          (condx-begin tail ...)))))


;; (define x 1)
;; (condx ((= x 7) 'never)
;;         (exec
;;           (define y 3)
;;           (set! x 7))
;;         ((= y 1) 'definitely_not)
;;         (exec
;;           (set! y 10)
;;           (define z 2))
;;         ((= x 7) (+ x y z))
;;         (else 'you_should_not_be_here))

;; (define y 0)
;; (define z 0)
;; (set! x 1)
;; (condx-begin ((= x 7) 'never)
;;         (exec
;;           (set! y 3)
;;           (set! x 7))
;;         ((= y 1) 'definitely_not)
;;         (exec
;;           (set! y 10)
;;           (set! z 2))
;;         ((= x 7) (+ x y z))
;;         (else 'you_should_not_be_here))




 ; end library
