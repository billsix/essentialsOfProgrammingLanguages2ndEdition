;;; check-2-3-4.scm -- the three representations of environments of section
;;; 2.3.4, each in a file of its own, each used right after it is loaded.

;; x and y in the inner rib, z and x in the outer one: the inner x hides the
;; outer.
(define check-2-3-4:nested
  (lambda ()
    (extend-env '(x y) '(1 2)
      (extend-env '(z x) '(3 4)
        (empty-env)))))

(define check-2-3-4:by-name
  (lambda (prefix)
    (let ((name (lambda (suffix)
                  (string->symbol (string-append prefix suffix)))))
      (check (name "-first-of-inner-rib") 1
        (lambda () (apply-env (check-2-3-4:nested) 'x)))
      (check (name "-last-of-inner-rib") 2
        (lambda () (apply-env (check-2-3-4:nested) 'y)))
      (check (name "-outer-rib") 3
        (lambda () (apply-env (check-2-3-4:nested) 'z)))
      (check (name "-unbound-in-nested") 'error
        (lambda () (apply-env (check-2-3-4:nested) 'w)))
      (check (name "-unbound-in-empty") 'error
        (lambda () (apply-env (empty-env) 'x))))))

(load "2-3-2.scm")

(load "2-3-4-list-ribs.scm")
(check-2-3-4:by-name "list-ribs")

(load "2-3-4-vector-ribs.scm")
(check-2-3-4:by-name "vector-ribs")

(load "2-3-4-lexical.scm")

(check 'lexical-depth-0-position-0 1
  (lambda () (apply-env-lexical (check-2-3-4:nested) 0 0)))

(check 'lexical-depth-0-position-1 2
  (lambda () (apply-env-lexical (check-2-3-4:nested) 0 1)))

(check 'lexical-depth-1-position-0 3
  (lambda () (apply-env-lexical (check-2-3-4:nested) 1 0)))

(check 'lexical-depth-1-position-1 4
  (lambda () (apply-env-lexical (check-2-3-4:nested) 1 1)))

(check 'lexical-depth-beyond-the-environment 'error
  (lambda () (apply-env-lexical (check-2-3-4:nested) 2 0)))
