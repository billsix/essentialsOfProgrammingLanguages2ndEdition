;;; check-7-6.scm -- the logic programming system of section 7.6 (7-6.scm):
;;; a query's answers do not depend on the names of its variables, nor on the
;;; queries asked before it.
;;;
;;; Loaded after 7-6.scm in a process that has asked no query, so that the
;;; first query below is the first the system answers.

;; All the answers to a query, each the list of its goals with the answer's
;; values in place of the variables.
(define check-7-6:answers
  (lambda (goal-exps)
    (let ((goals (map parse-term goal-exps))
          (found '()))
      (start-query! goals)
      (match-terms goals (empty-subst)
        (lambda (subst failure)
          (set! found
            (cons (unparse-terms (subst-in-terms goals subst)) found))
          (failure))
        (lambda () #f))
      (reverse found))))

(define check-7-6:one-two '("cons" 1 ("cons" 2 "empty")))

;; The three ways to split the list (1 2) in two.
(define check-7-6:splits
  (list
    (list (list "append" "empty" check-7-6:one-two check-7-6:one-two))
    (list (list "append" '("cons" 1 "empty") '("cons" 2 "empty")
            check-7-6:one-two))
    (list (list "append" check-7-6:one-two "empty" check-7-6:one-two))))

;; x0 and z0 are the names the system would make for the variables x and z
;; of the append rule on its first use.

(check 'query-variables-named-like-renamed-rule-variables
  check-7-6:splits
  (lambda ()
    (check-7-6:answers (list (list "append" 'x0 'z0 check-7-6:one-two)))))

(check 'same-query-asked-again
  check-7-6:splits
  (lambda ()
    (check-7-6:answers (list (list "append" 'x0 'z0 check-7-6:one-two)))))

(check 'query-with-other-variable-names
  check-7-6:splits
  (lambda ()
    (check-7-6:answers (list (list "append" 'a 'b check-7-6:one-two)))))

(check 'query-with-no-answer '()
  (lambda ()
    (check-7-6:answers '(("likes" "food" x)))))

(check 'query-of-two-goals-that-share-a-variable
  '((("likes" "mary" "wine") ("likes" "john" "wine")))
  (lambda ()
    (check-7-6:answers '(("likes" "mary" x) ("likes" "john" x)))))
