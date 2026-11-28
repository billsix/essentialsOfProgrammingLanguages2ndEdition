;;; check-2-2.scm -- the datatypes of section 2.2 (2-2-1.scm, 2-2-2.scm).

(load "2-2-1.scm")

(check 'leaf-sum-of-a-leaf 3
  (lambda () (leaf-sum (leaf-node 3))))

(check 'leaf-sum-of-a-nested-tree 12
  (lambda ()
    (leaf-sum
      (interior-node 'a
        (leaf-node 3)
        (interior-node 'b (leaf-node 4) (leaf-node 5))))))

(check 'bintree?-of-a-tree #t
  (lambda () (bintree? (interior-node 'a (leaf-node 1) (leaf-node 2)))))

(check 'bintree?-of-a-number #f
  (lambda () (bintree? 5)))

(check 'interior-node-refuses-a-key-that-is-not-a-symbol 'error
  (lambda () (interior-node 1 (leaf-node 1) (leaf-node 2))))

(check 'leaf-node-refuses-a-datum-that-is-not-a-number 'error
  (lambda () (leaf-node 'a)))

;; The file defines s-list twice; the second definition, a list of symbol
;; expressions, is the one in force.

(check 's-list?-of-a-list-of-symbol-expressions #t
  (lambda ()
    (s-list?
      (an-s-list
        (list (symbol-symbol-exp 'a)
              (s-list-symbol-exp (an-s-list '())))))))

(check 'an-s-list-refuses-a-number 'error
  (lambda () (an-s-list '(5))))

(load "2-2-2.scm")

(check 'parse-expression-of-a-variable '(var-exp x)
  (lambda () (parse-expression 'x)))

(check 'parse-expression-of-a-lambda
  '(lambda-exp x (app-exp (var-exp f) (var-exp x)))
  (lambda () (parse-expression '(lambda (x) (f x)))))

(check 'parse-expression-refuses-a-number 'error
  (lambda () (parse-expression 5)))

(check 'unparse-expression-undoes-parse-expression
  '(lambda (x) (f (f x)))
  (lambda ()
    (unparse-expression (parse-expression '(lambda (x) (f (f x)))))))

(check 'occurs-free?-on-the-datatype-free #t
  (lambda ()
    (occurs-free? 'f (parse-expression '(lambda (x) (f x))))))

(check 'occurs-free?-on-the-datatype-bound #f
  (lambda ()
    (occurs-free? 'x (parse-expression '(lambda (x) (f x))))))
