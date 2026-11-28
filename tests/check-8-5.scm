;;; check-8-5.scm -- the converter of 8-5.scm: that of section 8.4 with letcc
;;; and throw added. The file has no part in the book's suite.

(load "8-5.scm")

;; Its language includes that of section 8.4, so it must convert each program
;; of the book's group lang8-4 to that group's answer.

(for-each
  (lambda (test)
    (if (eqv? (test->group test) 'lang8-4)
        (check-up-to-gensyms
          (string->symbol
            (string-append "lang8-4-" (symbol->string (test->name test))))
          (use-execution-outcome (test->outcomes test))
          (lambda () (run (test->program test))))))
  all-tests)

;; throw, when the value, the continuation, or both are not simple
;; expressions: the value is computed first, then the continuation, and
;; the continuation in force at the throw is dropped. The programs are
;; those of group lang8-5print in added-tests.scm; this converter numbers
;; its generated names across programs, so every name here is distinct.

(check-up-to-gensyms 'throw-simple-value-to-simple-continuation
  '(lambda (k1) (let ((j k1)) (j 1)))
  (lambda () (run "letcc j in throw 1 to j")))

(check-up-to-gensyms 'throw-non-simple-value
  '(lambda (k1) (let ((j k1)) (f 1 (lambda (k2) (j k2)))))
  (lambda () (run "letcc j in throw (f 1) to j")))

(check-up-to-gensyms 'throw-to-non-simple-continuation
  '(lambda (k1) (let ((j k1)) (g j (lambda (v2) (v2 1)))))
  (lambda () (run "letcc j in throw 1 to (g j)")))

(check-up-to-gensyms 'throw-non-simple-value-to-non-simple-continuation
  '(lambda (k1)
     (let ((j k1))
       (f 1 (lambda (k2) (g j (lambda (v3) (v3 k2)))))))
  (lambda () (run "letcc j in throw (f 1) to (g j)")))

(check-up-to-gensyms 'throw-inside-an-operand
  '(lambda (k1)
     (let ((k1 (lambda (v2) (k1 (add1 v2)))))
       (let ((j k1))
         (f 1 (lambda (k3) (g j (lambda (v4) (v4 k3))))))))
  (lambda () (run "add1(letcc j in throw (f 1) to (g j))")))

;; The two programs with letcc among the file's own examples (pgm4, pgm10).

;; +(1, letcc j in +(4, throw 3 to j)): the throw drops the addition of 4,
;; and j adds 1.
(check-up-to-gensyms 'letcc-and-throw-inside-operands
  '(lambda (k1)
     (let ((k1 (lambda (v2) (k1 (+ 1 v2)))))
       (let ((j k1))
         (j 3))))
  (lambda () (run pgm4)))

;; let x = 4 g = proc(n)*(n,n) in (g letcc g in (f throw x to g)): the
;; continuation of the letcc applies the outer g; the throw drops f.
(check-up-to-gensyms 'letcc-as-an-operand-with-throw-in-its-body
  '(lambda (k1)
     (let ((x 4)
           (g (lambda (n k1) (k1 (* n n)))))
       (let ((k1 (lambda (v2) (g v2 k1))))
         (let ((g k1))
           (g x)))))
  (lambda () (run pgm10)))
