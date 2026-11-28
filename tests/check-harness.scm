;;; check-harness.scm -- checks of test-harness.scm: how tests are stored,
;;; looked up and compared.

;; Those of a list of tests that are in a group.
(define check-harness:in-group
  (lambda (group tests)
    (cond
      ((null? tests) '())
      ((eqv? (test->group (car tests)) group)
       (cons (car tests) (check-harness:in-group group (cdr tests))))
      (else (check-harness:in-group group (cdr tests))))))

;; Run a procedure on an empty test list, then put the suite back.
(define check-harness:with-empty-suite
  (lambda (thunk)
    (let ((saved all-tests))
      (set! all-tests '())
      (let ((value (thunk)))
        (set! all-tests saved)
        value))))

;;; test-suite.scm gives fourteen names to a test in group oop and to
;;; another in group lang6. Both tests of each name are stored.

(check 'names-used-in-two-groups-keep-both-tests
  '(2 2 2 2 2 2 2 2 2 2 2 2 2 2)
  (lambda ()
    (map (lambda (name) (length (tests-named name)))
      '(test-self-1 chris-1 for-book-1 odd-even-via-self inherit-1
        inherit-3 chris-2 for-book-2 sum-leaves
        create-empty-class create-class-with-method create-object
        send-msg-1 send-msg-2))))

;;; The two tests of group lang8-4 once both named cps-8 are both stored.

(check 'both-tests-once-named-cps-8-are-kept '(1 1)
  (lambda ()
    (map (lambda (name)
           (length
             (check-harness:in-group 'lang8-4 (tests-named name))))
      '(cps-8 cps-8-letrec))))

;;; A test is known by its group and its name.

(check 'same-name-in-two-groups-keeps-both '((t g1 "1" (1)) (t g2 "2" (2)))
  (lambda ()
    (check-harness:with-empty-suite
      (lambda ()
        (add-test! 'g1 't "1" 1)
        (add-test! 'g2 't "2" 2)
        all-tests))))

(check 'same-name-in-one-group-replaces '((t g1 "2" (2)))
  (lambda ()
    (check-harness:with-empty-suite
      (lambda ()
        (add-test! 'g1 't "1" 1)
        (add-test! 'g1 't "2" 2)
        all-tests))))

(check 'run-test-finds-a-name-used-once "1"
  (lambda ()
    (check-harness:with-empty-suite
      (lambda ()
        (add-test! 'g1 't "1" 1)
        (run-test (lambda (program) program) 't)))))

(check 'run-test-refuses-a-name-two-groups-use 'error
  (lambda ()
    (check-harness:with-empty-suite
      (lambda ()
        (add-test! 'g1 't "1" 1)
        (add-test! 'g2 't "2" 2)
        (run-test (lambda (program) program) 't)))))

(check 'run-test-refuses-an-unknown-name 'error
  (lambda ()
    (check-harness:with-empty-suite
      (lambda ()
        (run-test (lambda (program) program) 't)))))

(check 'run-test-in-group-picks-the-group "2"
  (lambda ()
    (check-harness:with-empty-suite
      (lambda ()
        (add-test! 'g1 't "1" 1)
        (add-test! 'g2 't "2" 2)
        (run-test-in-group (lambda (program) program) 'g2 't)))))

;;; equal-up-to-gensyms?: equal except for the numbers at the end of
;;; generated names, renamed consistently.

(check 'gensyms-equal-booleans #t
  (lambda () (equal-up-to-gensyms? #t #t)))

(check 'gensyms-different-booleans #f
  (lambda () (equal-up-to-gensyms? #t #f)))

(check 'gensyms-equal-strings #t
  (lambda () (equal-up-to-gensyms? "ab" "ab")))

(check 'gensyms-different-strings #f
  (lambda () (equal-up-to-gensyms? "ab" "ac")))

(check 'gensyms-equal-numbers #t
  (lambda () (equal-up-to-gensyms? 3 3)))

(check 'gensyms-different-numbers #f
  (lambda () (equal-up-to-gensyms? 3 4)))

(check 'gensyms-same-root-different-number #t
  (lambda () (equal-up-to-gensyms? 'k1 'k7)))

(check 'gensyms-root-with-and-without-number #t
  (lambda () (equal-up-to-gensyms? 'foo 'foo8)))

(check 'gensyms-different-roots #f
  (lambda () (equal-up-to-gensyms? 'k1 'v1)))

(check 'gensyms-renaming-must-be-consistent #f
  (lambda () (equal-up-to-gensyms? '(k1 k1) '(k2 k3))))

(check 'gensyms-consistent-renaming #t
  (lambda ()
    (equal-up-to-gensyms?
      '(lambda (k1) (f x (lambda (v2) (k1 v2))))
      '(lambda (k1) (f x (lambda (v5) (k1 v5)))))))

(check 'gensyms-all-digit-symbols-match-only-themselves #f
  (lambda ()
    (equal-up-to-gensyms? (string->symbol "12") (string->symbol "34"))))

(check 'gensyms-different-shapes #f
  (lambda () (equal-up-to-gensyms? '(a b) '(a b c))))
