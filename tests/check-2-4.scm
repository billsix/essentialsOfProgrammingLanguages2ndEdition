;;; check-2-4.scm -- the queue of section 2.4 (2-4.scm) and the terms,
;;; substitutions and unification of chapter 2 (2-unify.scm).

(load "2-4.scm")

;; Run a procedure on the four operations of a fresh queue.
(define check-2-4:with-queue
  (lambda (receiver)
    (let ((q (create-queue)))
      (receiver
        (queue-get-reset-operation q)
        (queue-get-empty?-operation q)
        (queue-get-enqueue-operation q)
        (queue-get-dequeue-operation q)))))

(check 'queue-starts-empty #t
  (lambda ()
    (check-2-4:with-queue
      (lambda (reset empty? enqueue dequeue) (empty?)))))

(check 'queue-is-first-in-first-out '(1 2 3 4 #t)
  (lambda ()
    (check-2-4:with-queue
      (lambda (reset empty? enqueue dequeue)
        (enqueue 1)
        (enqueue 2)
        (enqueue 3)
        (let* ((first (dequeue))
               (ignored (enqueue 4))
               (second (dequeue))
               (third (dequeue))
               (fourth (dequeue)))
          (list first second third fourth (empty?)))))))

(check 'queue-refuses-to-dequeue-when-empty 'error
  (lambda ()
    (check-2-4:with-queue
      (lambda (reset empty? enqueue dequeue) (dequeue)))))

(check 'queue-reset-empties-it #t
  (lambda ()
    (check-2-4:with-queue
      (lambda (reset empty? enqueue dequeue)
        (enqueue 1)
        (dequeue)
        (enqueue 2)
        (reset)
        (empty?)))))

(load "2-unify.scm")

;; In a term a symbol is a variable; a number, string, boolean or the empty
;; list is a constant; a list is an application. So "f" is a constant here
;; and f would be a variable.

;; Unify two terms and apply the substitution to a third; #f when the two do
;; not unify.
(define check-2-4:unify-then-apply
  (lambda (t u target)
    (let ((subst (unify-term (parse-term t) (parse-term u))))
      (if subst
          (unparse-term (subst-in-term (parse-term target) subst))
          #f))))

(check 'unparse-term-undoes-parse-term '("f" x 1 #t ("g" y))
  (lambda () (unparse-term (parse-term '("f" x 1 #t ("g" y))))))

(check 'parse-term-refuses-a-vector 'error
  (lambda () (parse-term '#(1))))

(check 'all-ids-lists-each-variable-once '(y x)
  (lambda () (all-ids (parse-term '(x ("f" y x))))))

(check 'unify-a-variable-with-a-constant 1
  (lambda () (check-2-4:unify-then-apply 'x 1 'x)))

(check 'unify-binds-variables-on-both-sides '(1 2)
  (lambda ()
    (check-2-4:unify-then-apply '("f" x 2) '("f" 1 y) '(x y))))

(check 'unify-carries-a-binding-to-later-arguments '(1 1)
  (lambda ()
    (check-2-4:unify-then-apply '(x y) '(y 1) '(x y))))

(check 'unify-equal-constants-binds-nothing 'x
  (lambda () (check-2-4:unify-then-apply 1 1 'x)))

(check 'unify-different-constants-fails #f
  (lambda () (check-2-4:unify-then-apply '("f" 1) '("f" 2) 'x)))

(check 'unify-applications-of-different-length-fails #f
  (lambda () (check-2-4:unify-then-apply '("f" 1) '("f" 1 2) 'x)))

(check 'unify-a-constant-with-an-application-fails #f
  (lambda () (check-2-4:unify-then-apply 1 '("f" 1) 'x)))

(check 'unify-a-variable-with-a-term-that-holds-it-fails #f
  (lambda () (check-2-4:unify-then-apply 'x '("f" x) 'x)))

(check 'unify-a-variable-with-itself 'x
  (lambda () (check-2-4:unify-then-apply 'x 'x 'x)))
