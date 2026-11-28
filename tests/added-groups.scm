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

;; Abstract types' internal names, in the two files that make them.
(define check-fresh-type-4-3
  (lambda ()
    (load "4-3.scm")
    (added-groups:run '("../tests/check-fresh-type.scm"))))

(define check-fresh-type-4-4
  (lambda ()
    (load "4-4.scm")
    (added-groups:run '("../tests/check-fresh-type.scm"))))

;; Chapters 1 and 2, whose files define Scheme procedures and datatypes.
(define check-1
  (lambda ()
    (added-groups:run '("../tests/check-1.scm"))))

(define check-2-2
  (lambda ()
    (added-groups:run '("../tests/check-2-2.scm"))))

(define check-2-3
  (lambda ()
    (added-groups:run '("../tests/check-2-3.scm"))))

(define check-2-4
  (lambda ()
    (added-groups:run '("../tests/check-2-4.scm"))))

;; The converter of 8-5.scm, which all-tests.scm leaves out.
(define check-8-5
  (lambda ()
    (added-groups:run '("../tests/check-8-5.scm"))))

;; Section 2.3.4's three representations of environments.
(define check-2-3-4
  (lambda ()
    (added-groups:run '("../tests/check-2-3-4.scm"))))

;; The message of the register machine when a program applies a number;
;; judged by its recorded output.
(define check-7-3
  (lambda ()
    (added-groups:run '("../tests/check-7-3.scm"))))

;; Logic programming: answers do not depend on variable names.
(define check-7-6
  (lambda ()
    (load "7-6.scm")
    (added-groups:run '("../tests/check-7-6.scm"))))

;; The examples define-datatype.scm carries for itself.
(define check-define-datatype
  (lambda ()
    (added-groups:run '("../tests/check-define-datatype.scm"))))
