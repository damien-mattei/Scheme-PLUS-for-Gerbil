;; Translated from Scheme+ for Larceny (sweet-infix2prefix4larceny.sps) for Gerbil.
;; Translated from Scheme+ for Chez Scheme (sweet-infix2prefix4chez.scm) for Loko Scheme.
;; sweet-infix2prefix4gerbil.sps

;; The parser of Scheme+ for Gerbil for the programs written in sweet-expressions (SRFI 110 : the indentation gives
;; the parenthesis , with the curly infix , the neoteric expressions and all of Scheme+ : infix with precedence , [ ] ,
;; superscripts , postfix , pragmas , type annotations). The code written with parenthesis gives the same forms as with
;; curly-infix2prefix4gerbil. It writes the program in prefix Scheme on the standard output.
;; As specified by SRFI 110 , a parsing directive written alone at the beginning of a line (not at the beginning of the
;; file) changes the reading from the next datum : #!curly-infix reads the rest of the file with the rules of SRFI 105 ,
;; #!sweet goes back to the sweet-expressions , #!no-sweet reads with the read of Gerbil.
;; An empty line ends an expression.
;; Gerbil has no reader that a library can replace (as #lang reader SRFI-105 in Racket) : the program is converted by
;; this parser , then the converted file is run by gerbil , or compiled by compile-gerbil.
;; The converted code is made for Gerbil by the final pass of (SRFI-105 parser-common) : the imports of (rnrs) ...
;; without the names of (Scheme+) , the expressions of a body before its definitions put in definitions , the vector
;; literals quoted.

;; usage , from the directory of Scheme+ for Gerbil (the script sweet-infix2prefix4gerbil runs this program) :
;;   ./sweet-infix2prefix4gerbil [--verbose] program-sweet+.scm > program.sps

;; Translated from sweet-infix2prefix4chez.scm (Scheme+ for Chez) for Gerbil , as curly-infix2prefix4gerbil.sps.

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

(export main)

(import (only-in :Scheme+/gerbil-names get-string-all guard)
	(only-in :Scheme+/gerbil-names command-line-arguments display-condition getenv)
	(only-in :Scheme+/gerbil-compat error string-prefix? register-port-text!)
	(for-syntax (only-in :Scheme+/gerbil-syntax syntax))
	:SRFI-110/kernel
	(only-in :SRFI-105/annot+ remove-annotation-markers)
	:SRFI-105/parser-common
	(only-in :Scheme+/parser-declarations verify-if-declaration-for-parser-then-store-it reset-declarations-for-parser!)
	(only-in :Scheme+/care-of-quotes process-care-of-quotes))


(define version "3.4") ; the version of SRFI 110 for Racket that this parser follows
(define scheme+-version "23.0")

(define stderr (current-error-port))
(define stdout (current-output-port))

(define verbose #f)

;; the type annotation , the final pass of Gerbil , the check of the assignments and the header of the file are in
;; (SRFI-105 parser-common) , shared with the parser of SRFI 110


;; the writer of the converted code (write-form) : the pretty-print of Gerbil , the code readable by Racket , in
;; (SRFI-105 parser-common) , shared with the parser of SRFI 110


;; read all the forms of the file , the pragmas and the declarations for the parser are processed (not kept)
(define (read-forms in src)
  (let loop ((acc '()))
    ;; the directives #!curly-infix , #!sweet , #!no-sweet of SRFI 110 change the reader of the file from the next datum
    (let ((result (read-with-directives in src)))
      (cond ((eof-object? result) (reverse acc))
	    ((begin
	       (process-annotation-pragma result)
	       (or (process-strict-pragma result) ; BEGIN-STRICT-SRFI-105-REGION / END-STRICT-SRFI-105-REGION
		   (verify-if-declaration-for-parser-then-store-it result))) ; a declaration of postfix operators
	     (loop acc))
	    (else (loop (cons result acc)))))))


(define (convert-file src)
  (set-annot-flag! #f) ; the pragmas act only on the file where they are written
  (set-annot-on-read! #f)
  (reset-srfi-strict!)
  (reset-declarations-for-parser!)
  (enable-sweet) ; SRFI 110 : a file starts in the indentation (sweet-expression) mode
  (when verbose
    (display (string-append "SRFI 110 Curly Infix , Neoteric and Sweet expressions v" version " for Scheme+ v"
			    scheme+-version " (Gerbil) by Damien Mattei.")
	     stderr)
    (newline stderr)
    (display "(based on code from David A. Wheeler and Alan Manuel K. Gloria.)" stderr) (newline stderr) (newline stderr))
  (let*-values (((text) (call-with-input-file src get-string-all))
		((code flag-r6rs) (skip-header text))
		;; the lines of the header , skipped , are given back as empty lines : the reader counts the lines of the
		;; file (Gerbil can not set the line of a port)
		((lines) (string-append (make-string (count-lines (substring text 0 (- (string-length text) (string-length code))))
						     #\newline)
					code))
		((in) (open-input-string lines)))
    (register-port-text! in lines) ; the line and the column of the positions , for the messages of the reader
    (if (and flag-r6rs (getenv "SCHEME_PLUS_GERBIL_NO_FINAL")) ; for the oracles ; Gerbil has no mode R6RS
	(let ((result (read-with-directives in src)))
	  (when (eof-object? result)
	    (error "ERROR: EOF : End Of File : " result))
	  (display "#!r6rs") (newline)
	  (write-form (remove-annotation-markers result) stdout)
	  (newline))
	(let ((result (read-forms in src)))
	  (when (null? result)
	    (error "ERROR: Empty program."))
	  (when verbose
	    (display (if (get-annot-on-read) "type annotation : on" "type annotation : off") stderr) (newline stderr))
	  (let ((converted (annotate-or-remove-types (process-care-of-quotes result) (get-annot-on-read))))
	    (check-assignments converted "sweet-infix2prefix4gerbil")
	    (write-forms converted stdout))))))


(define (main . options)
  (when (member "--help" options)
    (display "sweet-infix2prefix4gerbil documentation:") (newline) (newline)
    (display "./sweet-infix2prefix4gerbil [options] file2parse.scm") (newline)
    (display "  (from the directory of Scheme+ for Gerbil)") (newline)
    (newline) (newline)
    (display "options:") (newline) (newline)
    (display "  --verbose : display information on stderr") (newline) (newline)
    (exit 0))
  (when (member "--verbose" options)
    (set! verbose #t))
  (when (null? options)
    (display "sweet-infix2prefix4gerbil : a file name is needed (see --help)" stderr) (newline stderr)
    (exit 1))
  (let ((file-name (car (reverse options))))
    (when (string-prefix? "--" file-name)
      (error "filename start with -- ,this is confusing with options."))
    ;; an error (of reading , of parsing) : its message only , without the stack trace of Gerbil
    (guard (e (#t (display-condition e stderr) (newline stderr) (exit 1)))
      (convert-file file-name))))

