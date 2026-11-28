;;; check-1.scm -- the procedures of chapter 1 (1.scm).

(load "1.scm")

;; count-nodes: a tree is a number or (symbol tree tree).

(check 'count-nodes-of-a-leaf 1
  (lambda () (count-nodes 7)))

(check 'count-nodes-of-a-nested-tree 5
  (lambda () (count-nodes '(a 1 (b 2 3)))))

(check 'list-of-numbers?-of-the-empty-list #t
  (lambda () (list-of-numbers? '())))

(check 'list-of-numbers?-of-numbers #t
  (lambda () (list-of-numbers? '(1 2 3))))

(check 'list-of-numbers?-with-a-symbol #f
  (lambda () (list-of-numbers? '(1 a 3))))

(check 'nth-elt-first 'a
  (lambda () (nth-elt '(a b c) 0)))

(check 'nth-elt-last 'c
  (lambda () (nth-elt '(a b c) 2)))

(check 'nth-elt-beyond-the-list 'error
  (lambda () (nth-elt '(a b c) 3)))

(check 'remove-from-the-empty-list '()
  (lambda () (remove 'b '())))

(check 'remove-every-occurrence '(a c)
  (lambda () (remove 'b '(a b c b))))

(check 'remove-a-symbol-that-is-absent '(a c)
  (lambda () (remove 'b '(a c))))

(check 'subst-in-the-empty-list '()
  (lambda () (subst 'a 'b '())))

(check 'subst-in-a-nested-list '((a c) (a () d))
  (lambda () (subst 'a 'b '((b c) (b () d)))))

(check 'notate-depth-of-the-empty-list '()
  (lambda () (notate-depth '())))

(check 'notate-depth-of-a-nested-list
  '((a 0) ((b 1) () (c 1)) (((d 2))) (e 0))
  (lambda () (notate-depth '(a (b () c) ((d)) e))))

(check 'list-sum-of-the-empty-list 0
  (lambda () (list-sum '())))

(check 'list-sum-of-three 6
  (lambda () (list-sum '(1 2 3))))

(check 'partial-vector-sum-of-the-first-two 3
  (lambda () (partial-vector-sum '#(1 2 3 4) 2)))

(check 'vector-sum-of-the-empty-vector 0
  (lambda () (vector-sum '#())))

(check 'vector-sum-of-four 10
  (lambda () (vector-sum '#(1 2 3 4))))

(check 'occurs-free?-the-variable-itself #t
  (lambda () (occurs-free? 'x 'x)))

(check 'occurs-free?-another-variable #f
  (lambda () (occurs-free? 'x 'y)))

(check 'occurs-free?-bound-by-the-lambda #f
  (lambda () (occurs-free? 'x '(lambda (x) x))))

(check 'occurs-free?-under-another-binder #t
  (lambda () (occurs-free? 'x '(lambda (y) (x y)))))

(check 'occurs-bound?-a-bare-variable #f
  (lambda () (occurs-bound? 'x 'x)))

(check 'occurs-bound?-bound-and-used #t
  (lambda () (occurs-bound? 'x '(lambda (x) x))))

(check 'occurs-bound?-bound-and-not-used #f
  (lambda () (occurs-bound? 'x '(lambda (x) y))))

(check 'occurs-bound?-in-the-operator-of-an-application #t
  (lambda () (occurs-bound? 'x '((lambda (x) x) x))))
