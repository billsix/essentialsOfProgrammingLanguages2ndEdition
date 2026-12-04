;;; added-tests.scm -- tests this repository adds to the book's suite.
;;;
;;; The book's own tests are in test-suite.scm. The tests here were written
;;; for this repository, each for a reason given with it. They use the book's
;;; harness (add-test!, add-typed-test!) and are loaded after test-suite.scm
;;; by chez/init.scm and gambit/init.scm.

;;;;;;;;;;;;;;;; section 8.4, converting in one pass (8-4danvy.scm) ;;;;;;;;;;;;;;;;

;; The programs of group lang8-4 with the answers of the one-pass converter.
;; It builds a different term from 8-4.scm's for the same program (it names
;; each continuation with a let and wraps a continuation variable in a
;; lambda), so the answers of lang8-4 do not fit it. These are the
;; converter's own output, each read and found to be a correct conversion
;; before it was recorded. The comparison is up to the numbering of the
;; generated names.

(add-test! 'lang8-4danvy 'cps-1
"letrec
  fact(x) = if zero?(x) then 1 else *(x, (fact sub1(x)))
in (fact 6)"
'(lambda (k1)
  (let ((k1 (lambda (v1) (k1 v1))))
    (letrec ((fact (lambda (x k1)
                     (let ((k1 (lambda (v3) (k1 v3))))
                       (if (zero? x)
                           (k1 1)
                           (fact (sub1 x) (lambda (v4) (k1 (* x v4)))))))))
      (fact 6 (lambda (v2) (k1 v2)))))))

(add-test! 'lang8-4danvy 'cps-2
"letrec
         even(x) = if zero?(x) then 1 else (odd sub1(x))
         odd(x)  = if zero?(x) then 0 else (even sub1(x))
       in (odd 13)"
'(lambda (k1)
  (let ((k1 (lambda (v1) (k1 v1))))
    (letrec ((even (lambda (x k1)
                     (let ((k1 (lambda (v3) (k1 v3))))
                       (if (zero? x)
                           (k1 1)
                           (odd (sub1 x) (lambda (v4) (k1 v4)))))))
             (odd (lambda (x k1)
                    (let ((k1 (lambda (v5) (k1 v5))))
                      (if (zero? x)
                          (k1 0)
                          (even (sub1 x) (lambda (v6) (k1 v6))))))))
      (odd 13 (lambda (v2) (k1 v2)))))))

(add-test! 'lang8-4danvy 'cps-3
"
letrec even(odd,x) =  if zero?(x) then 1 else (odd sub1(x))
   in letrec  odd(x)  = if zero?(x) then 0 else (even odd sub1(x))
   in (odd 13)"
'(lambda (k1)
  (let ((k1 (lambda (v1) (k1 v1))))
    (letrec ((even (lambda (odd x k1)
                     (let ((k1 (lambda (v6) (k1 v6))))
                       (if (zero? x)
                           (k1 1)
                           (odd (sub1 x) (lambda (v7) (k1 v7))))))))
      (let ((k1 (lambda (v2) (k1 v2))))
        (letrec ((odd (lambda (x k1)
                        (let ((k1 (lambda (v4) (k1 v4))))
                          (if (zero? x)
                              (k1 0)
                              (even
                                odd
                                (sub1 x)
                                (lambda (v5) (k1 v5))))))))
          (odd 13 (lambda (v3) (k1 v3)))))))))

(add-test! 'lang8-4danvy 'cps-4
"
add1(if (f zero?(x)) then 1 else *(x, (fact sub1(x))))"
'(lambda (k1)
  (let ((k1 (lambda (v1) (k1 (add1 v1)))))
    (f (zero? x)
       (lambda (v2)
         (if v2
             (k1 1)
             (fact (sub1 x) (lambda (v3) (k1 (* x v3))))))))))

(add-test! 'lang8-4danvy 'cps-5
"
let a = (f x) b = (g x) c = (h (i (j (t x))))
in cons(a,cons(b,cons(c,emptylist())))"
'(lambda (k1)
  (let ((k1 (lambda (v1) (k1 v1))))
    (f x
       (lambda (v2)
         (g x
            (lambda (v3)
              (t x
                 (lambda (v7)
                   (j v7
                      (lambda (v6)
                        (i v6
                           (lambda (v5)
                             (h v5
                                (lambda (v4)
                                  (let ((a v2) (b v3) (c v4))
                                    (k1 (cons
                                          a
                                          (cons
                                            b
                                            (cons
                                              c
                                              (empty)))))))))))))))))))))

(add-test! 'lang8-4danvy 'cps-6
"
proc(f) let foo = proc(foo,ls) 
                   if null?(ls)
                   then emptylist()
                   else cons((f car(ls)), (foo foo cdr(ls)))
        in proc(ls)(foo foo ls)"
'(lambda (k1)
  (k1 (lambda (f k1)
        (let ((k1 (lambda (v1) (k1 v1))))
          (let ((foo (lambda (foo ls k1)
                       (let ((k1 (lambda (v2) (k1 v2))))
                         (if (null? ls)
                             (k1 (empty))
                             (f (car ls)
                                (lambda (v3)
                                  (foo foo
                                       (cdr ls)
                                       (lambda (v4)
                                         (k1 (cons v3 v4)))))))))))
            (k1 (lambda (ls k1)
                  (foo foo ls (lambda (v5) (k1 v5)))))))))))

(add-test! 'lang8-4danvy 'cps-7
"
 (f let f = 3 in add1(f))"
'(lambda (k1)
  (let ((k1 (lambda (v2) (f v2 (lambda (v1) (k1 v1))))))
    (let ((f 3)) (k1 (add1 f))))))

(add-test! 'lang8-4danvy 'cps-8
"(k (g let g=3 in (f g x)))"
'(lambda (k1)
  (let ((k1 (lambda (v3)
              (g v3 (lambda (v2) (k v2 (lambda (v1) (k1 v1))))))))
    (let ((g 3)) (f g x (lambda (v4) (k1 v4)))))))

(add-test! 'lang8-4danvy 'cps-8-letrec
"(even
  letrec
    even(x) = if zero?(x) then 1 else (odd sub1(x))
    odd(x)  = if zero?(x) then 0 else (even sub1(x))
  in (odd 13))"
'(lambda (k1)
  (let ((k1 (lambda (v2) (even v2 (lambda (v1) (k1 v1))))))
    (letrec ((even (lambda (x k1)
                     (let ((k1 (lambda (v4) (k1 v4))))
                       (if (zero? x)
                           (k1 1)
                           (odd (sub1 x) (lambda (v5) (k1 v5)))))))
             (odd (lambda (x k1)
                    (let ((k1 (lambda (v6) (k1 v6))))
                      (if (zero? x)
                          (k1 0)
                          (even (sub1 x) (lambda (v7) (k1 v7))))))))
      (odd 13 (lambda (v3) (k1 v3)))))))

;;;;;;;;;;;;;;;; the scanner (sllgen.scm) ;;;;;;;;;;;;;;;;

;; A character that begins no token is an error wherever it stands. In the
;; group of section 3.5 so that every language that includes that group
;; tries it.

(add-test! 'lang3-5 'character-that-begins-no-token-after-a-program
  "+(1,2) @ junk ((" 'error)

(add-test! 'lang3-5 'character-that-begins-no-token-inside-a-program
  "+(1, @ 2)" 'error)

;;;;;;;;;;;;;;;; procedure calls (apply-procval) ;;;;;;;;;;;;;;;;

;; A procedure called with more or fewer arguments than it has parameters is
;; an error, reported through eopl:error (src/3-9.scm checks it; the other
;; interpreters of chapters 3 to 5 now do too). In the group of section 3.5,
;; like the scanner tests above.

(add-test! 'lang3-5 'procedure-call-with-an-argument-too-many
  "(proc (x) x 1 2)" 'error)

(add-test! 'lang3-5 'procedure-call-with-an-argument-too-few
  "(proc (x, y) y 1)" 'error)

;; The same in the typed languages of chapter 4. The type checker rejects
;; these programs too, but the groups also run them, unchecked; the book's own
;; test of this, wrong-no-of-args, is marked not to run.

(add-typed-test! 'lang4-2 'procedure-call-with-an-argument-too-many
  "(proc (int x) x 1 2)" 'error 'error)

(add-typed-test! 'lang4-2 'procedure-call-with-an-argument-too-few
  "(proc (int x, int y) y 1)" 'error 'error)

;; The same for a method (apply-method in src/5-4-1.scm to src/5-4-4.scm).

(add-test! 'oop 'method-call-with-an-argument-too-many "
class c1 extends object
  method initialize() 0
  method id(x) x
let o1 = new c1() in send o1 id(1, 2)"
  'error)

(add-test! 'oop 'method-call-with-an-argument-too-few "
class c1 extends object
  method initialize() 0
  method second(x, y) y
let o1 = new c1() in send o1 second(1)"
  'error)

;;;;;;;;;;;;;;;; chapter 6, the translated method call (6-interp.scm) ;;;;;;;;;;;;;;;;

;; The argument of a method call has a side effect: it must happen once,
;; whether the program is interpreted or translated first.

(add-typed-test! 'lang6 'method-argument-evaluated-once "
class c extends object
  field int n
  method void initialize() set n = 0
  method int bump() begin set n = add1(n); n end
  method int id(int x) x

let o = new c()
in begin
     send o id(send o bump());
     send o bump()
   end"
  'int 2)

;;;;;;;;;;;;;;;; section 8.5, throw (8-5print.scm) ;;;;;;;;;;;;;;;;

;; throw when the value, the continuation, or both are not simple
;; expressions: the value is computed first, then the continuation, and
;; the continuation in force at the throw is dropped.

(add-test! 'lang8-5print 'throw-simple-value-to-simple-continuation
  "letcc j in throw 1 to j"
  '(lambda (k1) (let ((j k1)) (j 1))))

(add-test! 'lang8-5print 'throw-non-simple-value
  "letcc j in throw (f 1) to j"
  '(lambda (k1) (let ((j k1)) (f 1 (lambda (k2) (j k2))))))

(add-test! 'lang8-5print 'throw-to-non-simple-continuation
  "letcc j in throw 1 to (g j)"
  '(lambda (k1) (let ((j k1)) (g j (lambda (v1) (v1 1))))))

(add-test! 'lang8-5print 'throw-non-simple-value-to-non-simple-continuation
  "letcc j in throw (f 1) to (g j)"
  '(lambda (k1)
     (let ((j k1))
       (f 1 (lambda (k2) (g j (lambda (v3) (v3 k2))))))))

(add-test! 'lang8-5print 'throw-inside-an-operand
  "add1(letcc j in throw (f 1) to (g j))"
  '(lambda (k1)
     (let ((k1 (lambda (v1) (k1 (add1 v1)))))
       (let ((j k1))
         (f 1 (lambda (k2) (g j (lambda (v3) (v3 k2)))))))))

;;;;;;;;;;;;;;;; chapter 8, generated names ;;;;;;;;;;;;;;;;

;; A program may use a name the converter would generate (k1, v1). The
;; converter then takes the next name, so that the program's variable is
;; not taken for the continuation variable or for a generated one. In
;; group lang8-4, which 8-4.scm and 8-5print.scm run.

(add-test! 'lang8-4 'free-variable-named-like-the-continuation
  "(k1 3)"
  '(lambda (k2) (k1 3 k2)))

(add-test! 'lang8-4 'parameter-named-like-the-continuation
  "proc(k1) (k1 3)"
  '(lambda (k2) (k2 (lambda (k1 k2) (k1 3 k2)))))

(add-test! 'lang8-4 'variable-named-like-a-generated-name
  "(f (v1 x))"
  '(lambda (k1) (v1 x (lambda (v2) (f v2 k1)))))

;;;;;;;;;;;;;;;; section 7.4, exceptions (7-4.scm) ;;;;;;;;;;;;;;;;

;; A handler that is not a procedure is an error of the interpreter's own.

(add-test! 'lang7-4 'handler-that-is-not-a-procedure
  "try 1 handle 2" 'error)

;;;;;;;;;;;;;;;; chapter 6, a cast that fails (6-interp.scm) ;;;;;;;;;;;;;;;;

;; The checker accepts a cast down the class hierarchy; the interpreter
;; reports the object that is not of the class.

(add-typed-test! 'lang6 'cast-to-a-subclass-the-object-is-not "
class c1 extends object
  method int initialize() 1

class c2 extends c1
  method int initialize() 1
  method int m() 2

send cast new c1() c2 m()"
  'int 'error)

;;;;;;;;;;;;;;;; section 3.9, errors of the statement language (3-9.scm) ;;;;;;;;;;;;;;;;

;; The interpreter's four errors are reported the way the harness can
;; catch. The group is judged by its recorded output, which holds the
;; message of each.

(add-test! 'lang3-9 'variable-with-no-binding
  "var x; {print(y)}" 'error)

(add-test! 'lang3-9 'apply-a-number
  "var x; {x = 3; print((x 1))}" 'error)

(add-test! 'lang3-9 'primitive-with-too-many-arguments
  "var x; {print(add1(1,2))}" 'error)

(add-test! 'lang3-9 'procedure-with-too-many-arguments
  "var f; {f = proc (x) x; print((f 1 2))}" 'error)

;; The same three programs for the one-pass converter and for the converter
;; with assignment, each of which builds its own terms.

(add-test! 'lang8-4danvy 'free-variable-named-like-the-continuation
  "(k1 3)"
  '(lambda (k2) (k1 3 (lambda (v1) (k2 v1)))))

(add-test! 'lang8-4danvy 'parameter-named-like-the-continuation
  "proc(k1) (k1 3)"
  '(lambda (k2)
     (k2 (lambda (k1 k2) (k1 3 (lambda (v1) (k2 v1)))))))

(add-test! 'lang8-4danvy 'variable-named-like-a-generated-name
  "(f (v1 x))"
  '(lambda (k1)
     (v1 x (lambda (v3) (f v3 (lambda (v2) (k1 v2)))))))

(add-test! 'lang8-5set 'free-variable-named-like-the-continuation
  "(k1 3)"
  '(lambda (k2) (derefc k1 (lambda (v1) (v1 3 k2)))))

(add-test! 'lang8-5set 'parameter-named-like-the-continuation
  "proc(k1) (k1 3)"
  '(lambda (k2)
     (k2 (lambda (k1 k2) (derefc k1 (lambda (v1) (v1 3 k2)))))))

(add-test! 'lang8-5set 'variable-named-like-a-generated-name
  "(f (v1 x))"
  '(lambda (k1)
     (derefc f
       (lambda (v2)
         (derefc v1
           (lambda (v4)
             (derefc x
               (lambda (v5) (v4 v5 (lambda (v3) (v2 v3 k1)))))))))))
