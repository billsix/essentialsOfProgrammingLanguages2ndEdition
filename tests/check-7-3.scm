;;; check-7-3.scm -- the register machine of section 7.3 (7-3.scm) names the
;;; value that is not a procedure when a program applies one.
;;;
;;; The group is judged by its recorded output, which holds the message. The
;;; first program leaves a procedure in the machine's proc register; the
;;; message of the second must show the number 3, not that procedure.

(load "7-3.scm")

(check 'apply-a-procedure 2
  (lambda () (run "let f = proc (x) add1(x) in (f 1)")))

(check 'apply-a-number 'error
  (lambda () (run "(3 4)")))
