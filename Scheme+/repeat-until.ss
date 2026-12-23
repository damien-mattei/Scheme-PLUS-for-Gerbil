;; Translated from Scheme+ for Larceny (repeat-until.sls) for Gerbil.
;; Translated from Scheme+ for Chez Scheme (repeat-until.scm) for Loko Scheme.
;; compared by its name (syntax-case , named?).

;; Translated from Scheme+ for Racket (repeat-until.rkt) for Guile.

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

(export repeat)

(import (for-syntax (only-in :Scheme+/gerbil-syntax syntax syntax-case))
	:Scheme+/gerbil-compat
	(for-syntax (only-in :Scheme+/gerbil-compat when))
	:Scheme+/nfx
	(for-syntax (only-in :Scheme+/repeat-until-for-syntax named?)))


  

	

  	


;; scheme@(guile-user)> (define i 5)
;; scheme@(guile-user)> (repeat (display i) (newline) (set! i (- i 1)) until (< i 0))
;; 5
;; 4
;; 3
;; 2
;; 1
;; 0

;; Chez : a literal of syntax-rules that is bound nowhere (exec , until , to , step) does not match in script mode (the
;; identifier of the program and the one of the library have not the same binding) : it is compared by its name , as
;; Racket and Guile compare two unbound identifiers
;; (meta ...) moved to (Scheme+ repeat-until-for-syntax)

	(define-syntax repeat
	  
	  (lambda (stx)
	    (syntax-case stx ()
	    
	      ((repeat b1 ...
		       until pred)
	       (named? #'until 'until)
	       ;;until pred e1 ...) ; ellipsis not allowed here ! was to try to allow direct infix expressions too
	       ;; this can only be done the way i made it for 'if' : with-syntax and parser
	     
	       #'(let loop ()
		   b1
		   ...
		   (when (not pred) ;;(not ($nfx$ pred e1 ...))
		     (loop)))))))


	
	    
	    

	


 ; end library
