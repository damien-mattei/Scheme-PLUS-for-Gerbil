;; gerbil-differences.scm : the known differences of Gerbil in the tests of Scheme+ (with Racket , the reference)
;; Each entry is (reason form expected actual) , the texts that (tests rackunit) writes for a failed check. A failed check
;; equal to an entry is counted as a known difference of Gerbil , not as a failure ; a check that fails with another value
;; is a failure.
;; This file is part of Scheme+ for Gerbil

;; (log -0.0) : the generic log of Gerbil gives the complex -inf.0+3.141592653589793i , the fllog of the annotation gives
;; -inf.0 (as Racket for both)
(fllog-of-minus-zero
 "(p43-pos -0. +nan.0)"
 "(-0. -inf.0+3.141592653589793i 0. +nan.0 +nan.0 +nan.0)"
 "(-0. -inf.0 0. +nan.0 +nan.0 +nan.0)")
