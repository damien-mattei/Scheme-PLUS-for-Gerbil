;; test-syntax-objects+.scm : the checks of test-curly-infix+.scm that use syntax objects at run time , run as a script only (a
;; compiled program of Gerbil has not the expander)
;; This file is part of Scheme+ for Gerbil

(import (scheme base) (scheme write) (Scheme+) (tests rackunit)
	(only-in :Scheme+/gerbil-syntax syntax quasisyntax syntax->datum datum->syntax))

ANNOTATION-ON

;; Syntax quotes are data , like quoted expressions : #'(...) and #`(...) are not parsed as infix or postfix , even inside { } ,
;; and not annotated
  (check-equal? {(syntax->datum #'(a + b))} '(a + b))
  (check-equal? {(syntax->datum #`(a + b))} '(a + b))
  (check-equal? {(syntax->datum #'(1 2 3 +))} '(1 2 3 +))
  (check-equal? {(syntax->datum #'(+ - * /))} '(+ - * /))
  (check-equal? (syntax->datum #'{a + b}) '(+ a b))                ; a syntax quoted { } is still infix
  (check-equal? {(syntax->datum #`(a + #,{1 + 2}))} '(a + 3))       ; the unsyntax part is evaluated
  (check-equal? (syntax->datum #'(+ 1 2)) '(+ 1 2))                 ; not folded to 3 by the annotation pass
  (check-equal? {(syntax->datum #'(+ 1 2))} '(+ 1 2))

(tests-report "test-syntax-objects")
