;;; check-fresh-type.scm -- two abstract types never share an internal name.
;;;
;;; Loaded after 4-3.scm or 4-4.scm, in a process that has checked no other
;;; program: the internal name of an abstract type holds a counter, and the
;;; first program below is built for a counter that starts at zero.

;; a1 is the first abstract type and a the eleventh. Passing an a1 where an a
;; is wanted is a type error, as it is in the second program, which has no
;; types in between.

(check 'first-and-eleventh-abstract-types-differ 'error
  (lambda ()
    (type-check
      "lettype a1 = int a1 mk (int x) = x
       in lettype d2 = int in lettype d3 = int in lettype d4 = int
       in lettype d5 = int in lettype d6 = int in lettype d7 = int
       in lettype d8 = int in lettype d9 = int in lettype d10 = int
       in lettype a = bool bool use (a y) = y
       in (use (mk 3))")))

(check 'first-and-second-abstract-types-differ 'error
  (lambda ()
    (type-check
      "lettype a1 = int a1 mk (int x) = x
       in lettype a = bool bool use (a y) = y
       in (use (mk 3))")))

;; A type whose name ends in a digit still works as an abstract type.

(check 'abstract-type-named-with-a-digit 4
  (lambda ()
    (run
      "lettype a1 = int
         a1 mk (int x) = x
         int get (a1 y) = y
       in (get (mk 4))")))
