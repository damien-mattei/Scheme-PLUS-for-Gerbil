;; Translated from Scheme+ for Larceny (run-sweet-testsuite.sps) for Gerbil.
;; run-sweet-testsuite.sps : the test suite of the sweet-expression reader (SRFI 110) of the Readable project
;; (sweet-testsuite.txt : pairs of the expected S-expression , read by the read of Gerbil , and the sweet-expression , read
;; by the reader (SRFI-110 kernel)) , in the strict SRFI 105 mode (as the original reader) , then in the mode of Scheme+
;; (the differences come only from the curly brackets). The exit code is 1 when a test of the strict mode fails.
;; The known differences of the read of Gerbil are counted apart (known-differences) , as in Scheme+ for Chez , Kawa and
;; CHICKEN.
;; Translated from run-sweet-testsuite.ss of Scheme+ for Chez.
;; usage , in the directory of Scheme+ for Gerbil :
;;   GERBIL_LIBRARY_PATH=. gerbil --program tests/run-sweet-testsuite.sps

(import :SRFI-110/kernel
	(only-in :Scheme+/gerbil-names get-string-all get-line guard)
	(only-in :gerbil/gambit input-port-char-position)
	(only-in :Scheme+/gerbil-compat register-port-text!)
	(only-in :Scheme+/parser-declarations reset-declarations-for-parser!))

(define testsuite-file "sweet-testsuite.txt") ; the program is run in its directory

;; the file in a string port , whose positions count the characters (for the text of a failed test)
(define testsuite-text (call-with-input-file testsuite-file get-string-all))

(define (print . l) (for-each display l))

;; the tests whose expected result the read of Gerbil reads differently from Racket and Guile (the sweet-expression is
;; read as by Racket and Guile) : x: is a keyword for the read of Gerbil , a symbol , written |x:| , in Scheme+ (as in Racket ;
;; the keywords are written #:x). The read of Gerbil can not read the expected (hi \\) of the test after the 52nd : the
;; tests after it are numbered one less than in Chez.
(define known-differences
  '((389 . "x: and y: are keywords for the read of Gerbil")
    (397 . "struct: is a keyword for the read of Gerbil")))

(define (skip-to-empty-line port)
  (let loop ()
    (let ((l (get-line port)))
      (unless (or (eof-object? l)
		  (string=? l ""))
	(loop)))))

(define (run-testsuite title)
  (define port (open-input-string testsuite-text))
  (define n 0) ; tests
  (define ok 0)
  (define bad 0)
  (define unreadable 0) ; expected result not readable by read
  (define known 0) ; known differences of the read of Gerbil
  (register-port-text! port testsuite-text) ; the line and the column of the positions , for the messages of the reader
  (reset-declarations-for-parser!) ; the procedures defined by the previous run are forgotten
  (display title) (newline)
  (let loop ()
    (let ((expected (guard (e (#t 'unreadable)) (read port))))
      (cond ((eof-object? expected)
	     (print title " : " n " tests , " ok " passed , " bad " failed , " known
		    " known differences of the read of Gerbil , " unreadable " expected results not readable by read\n\n"))
	    ((eq? expected 'unreadable)
	     (set! unreadable (+ unreadable 1))
	     (get-line port) ; the end of the line of the error
	     (skip-to-empty-line port)
	     (loop))
	    (else
	     (let* ((start (input-port-char-position port))
		    (got (guard (e (#t (list 'sweet-read-error
					     (if (error-object? e) (error-object-message e) e))))
			   (sweet-read port)))
		    (end (input-port-char-position port)))
	       (set! n (+ n 1))
	       (cond ((equal? expected got)
		      (set! ok (+ ok 1)))
		     ((assv n known-differences)
		      => (lambda (k)
			   (set! known (+ known 1))
			   (print "known difference , test " n " : " (cdr k) "\n")))
		     (else
		      (set! bad (+ bad 1))
		      (print "FAILED test " n "\n  sweet-expression : ")
		      (write (substring testsuite-text start end))
		      (print "\n  expected : ") (write expected)
		      (print "\n  got      : ") (write got) (newline)))
	       (when (and (pair? got)
			  (eq? (car got) 'sweet-read-error))
		 (skip-to-empty-line port))
	       (loop))))))
  (close-input-port port)
  bad)

(sweet-read (open-input-string "BEGIN-STRICT-SRFI-105-REGION\nx\n"))
(define bad-strict (run-testsuite "Strict SRFI 105 mode (as the original reader)"))

(sweet-read (open-input-string "END-STRICT-SRFI-105-REGION\nx\n"))
(run-testsuite "Mode of Scheme+ (differences expected only for the curly brackets)")

(exit (if (= bad-strict 0) 0 1))
