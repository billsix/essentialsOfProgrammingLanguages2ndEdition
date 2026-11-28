;;; check-2-3.scm -- environments as procedures (2-3-2.scm) and as a datatype
;;; (2-3-3.scm, which uses list-find-position of 2-3-2.scm).

;; x and y in the inner rib, z and x in the outer one: the inner x hides the
;; outer.
(define check-2-3:nested
  (lambda ()
    (extend-env '(x y) '(1 2)
      (extend-env '(z x) '(3 4)
        (empty-env)))))

(define check-2-3:by-name
  (lambda (prefix)
    (let ((name (lambda (suffix)
                  (string->symbol (string-append prefix suffix)))))
      (check (name "-first-of-inner-rib") 1
        (lambda () (apply-env (check-2-3:nested) 'x)))
      (check (name "-last-of-inner-rib") 2
        (lambda () (apply-env (check-2-3:nested) 'y)))
      (check (name "-outer-rib") 3
        (lambda () (apply-env (check-2-3:nested) 'z)))
      (check (name "-unbound-in-nested") 'error
        (lambda () (apply-env (check-2-3:nested) 'w)))
      (check (name "-unbound-in-empty") 'error
        (lambda () (apply-env (empty-env) 'x))))))

(load "2-3-2.scm")
(check-2-3:by-name "procedural")

(check 'list-find-position-of-the-last 2
  (lambda () (list-find-position 'c '(a b c))))

(check 'list-find-position-of-an-absent-symbol #f
  (lambda () (list-find-position 'd '(a b c))))

(check 'list-find-position-in-the-empty-list #f
  (lambda () (list-find-position 'a '())))

(check 'list-index-of-the-first-match 1
  (lambda () (list-index even? '(1 2 3 4))))

(load "2-3-3.scm")
(check-2-3:by-name "datatype")

(check 'environment?-of-an-environment #t
  (lambda () (environment? (check-2-3:nested))))

(check 'extend-env-refuses-a-name-that-is-not-a-symbol 'error
  (lambda () (extend-env '(1) '(2) (empty-env))))
