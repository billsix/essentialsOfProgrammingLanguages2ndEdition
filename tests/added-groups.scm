;;; added-groups.scm -- the groups this repository adds to all-tests.scm's.
;;;
;;; all-tests.scm defines one procedure per group of the book's tests (test3-5,
;;; test6, ...). The procedures here are the groups of checks written for this
;;; repository; each loads check.scm and one file of checks. The group runners
;;; (chez/run-group.scm, gambit/run-group.scm) load this file after
;;; all-tests.scm, with the current directory at the chapter files' folder.

(define added-groups:run
  (lambda (files)
    (load "../tests/check.scm")
    (for-each load files)
    (check:report)))

;; The test harness itself: how tests are stored and compared.
(define check-harness
  (lambda ()
    (added-groups:run '("../tests/check-harness.scm"))))
