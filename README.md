# Essentials of Programming Languages, 2nd edition: the book's code

The Scheme code of *Essentials of Programming Languages*, second edition (Friedman, Wand
and Haynes, MIT Press, 2001), kept to run and study.

- [`upstream/`](upstream/): the authors' files, unmodified, as published at
  <https://www.ccs.neu.edu/home/wand/eopl/mirror/>; their own notes are
  [`upstream/README`](upstream/README).
- [`src/`](src/) and [`tests/`](tests/): a copy of those files that this repository
  corrects. Every difference from the authors' text, with its reason, is in
  [`tasks/reference/changes-from-upstream.md`](tasks/reference/changes-from-upstream.md).
  The commands below run the copy.

## Run it

```sh
make image      # [HOST] build the image: Fedora 45 with every Scheme system it packages (2.5 GB)
make test       # [HOST] run all of the book's code under Chez Scheme and Gambit; the last line per system gives the counts
make scheme     # [HOST] a Chez Scheme prompt with the book's infrastructure loaded
make gambit     # [HOST] the same with Gambit Scheme
make shell      # [HOST] a bash prompt in the container, repository mounted
make versions   # [HOST] print the version of each Scheme system in the image
make test-upstream  # [HOST] run the same tests on the authors' unmodified files
make diff-upstream  # [HOST] list which files of the copy differ from the authors'
```

At either prompt, load a chapter's file and run a program in the language it defines:

```scheme
(load "3-5.scm")
(run "let f = proc (x) -(x,1) in (f 10)")   ; => 9
(run-all)                                    ; that chapter's tests
```

> Load `chez/init.scm` or `gambit/init.scm`, as the two targets do, not the authors'
> `upstream/chez-init.scm` directly: current Chez Scheme needs one adjustment the
> authors' file predates, and the authors have no init file for Gambit. Why:
> [`tasks/reference/chez-scheme-notes.md`](tasks/reference/chez-scheme-notes.md),
> [`tasks/reference/gambit-scheme-notes.md`](tasks/reference/gambit-scheme-notes.md).

`make test-chez` and `make test-gambit` run one system.

## What to type, chapter by chapter

Each row is typed at a fresh `make scheme` or `make gambit` prompt: load the file (two
files where two are named, in that order), then type the line. Both systems give the
answer shown (checked 2026-11-28). The entry differs by chapter: `run` for the
interpreters, `type-check` in chapters 4 and 6, `cps` in chapter 8.

| Section | Load | Type | Gives |
| -- | -- | -- | -- |
| 3.5 procedures | `3-5.scm` | `(run "let f = proc (x) -(x,1) in (f 10)")` | `9` |
| 3.6 `letrec` | `3-6-basis.scm`, `3-6-letrec1.scm` | `(run "letrec sum(n) = if zero?(n) then 0 else +(n, (sum sub1(n))) in (sum 4)")` | `10` |
| 3.7 assignment | `3-7.scm` | `(run "let x = 1 in let y = set x = 5 in x")` | `5` |
| 3.8 call by name | `3-8name.scm` | `(run "let f = proc (x) 7 in (f (g 1))")` | `7`: the argument, which calls an unbound `g`, is never evaluated |
| 3.8 call by need | `3-8need.scm` | the same line | `7` |
| 3.8 call by reference | `3-8ref.scm` | `(run "let a = 3 bump = proc (x) set x = add1(x) in begin (bump a); a end")` | `4`: the procedure changed the caller's `a` |
| 3.9 statements | `3-9.scm` | `(run "var x; {x = 3; print(+(x,4))}")` | prints `7`, returns `#t` |
| 4.2 type checking | `4-2.scm` | `(type-check "proc (int x) add1(x)")` | `(int -> int)` |
| 4.2, a type error | `4-2.scm` | `(type-check "add1(zero?(1))")` | "Types didn't match: bool != int" |
| 4.3 type abstraction | `4-3.scm` | `(type-check "lettype money = int money cents (int n) = n in (cents 5)")` | `money1`: the abstract type, not `int` |
| 4.4 type inference | `4-4.scm` | `(type-check "proc (? x) add1(x)")` | `(int -> int)` |
| 5 objects | `5-3.scm`, `5-4-1.scm` | `(run "class a extends object method initialize() 0 method who() 1 class b extends a method who() 2 let o = new b() in send o who()")` | `2`: the subclass's method |
| 6 typed objects | `6-top.scm` | `(type-check "class c extends object method int initialize() 0 method int two() 2 send new c() two()")` | `int`; `run` on the same program gives `2` |
| 7.1 continuations | `7-1.scm` | `(run "let f = proc (x) -(x,1) in (f 10)")` | `9` |
| 7.4 exceptions | `7-4.scm` | `(run "try add1(raise 5) handle proc (e) +(e,100)")` | `105`: the handler's value replaces the `try` |
| 7.5 threads | `7-5.scm` | `(run "let x = 0 in let t = spawn set x = 7 in letrec wait() = if x then x else (wait) in (wait)")` | `7`, once the spawned thread has run |
| 7.6 logic programming | `7-6.scm` | `(test1)` | prints the one list that, appended to `(3 4)`, gives `(1 2 3 4)` |
| 8.4 conversion to continuation-passing style | `8-4.scm` | `(cps "(f (g x))")` | `(lambda (k1) (g x (lambda (v1) (f v1 k1))))` |
| 8.5 `letcc` and `throw` | `8-5print.scm` | `(cps "letcc j in add1(throw 3 to j)")` | `(lambda (k1) (let ((j k1)) (j 3)))`: the `add1` is dropped |
| 8.5 assignment | `8-5set.scm` | `(cps "let x = 1 in set x = add1(x)")` | `(lambda (k1) (let ((x 1)) (derefc x (lambda (v2) (let ((v1 (add1 v2))) (setc x v1 k1))))))` |

`(run-all)` after a load runs that file's tests (`(check-all)` for the type checkers,
`(cps-all)` in chapter 8). The other files of each chapter, what each needs loaded
first, and the chapter 1 and 2 procedures are in
[`tasks/reference/upstream-file-inventory.md`](tasks/reference/upstream-file-inventory.md).

## Licence

The code in `upstream/` is the authors', and `src/` and `tests/` are copies of it with
corrections. The authors state no licence for it; what is known is in
[`tasks/reference/upstream-code-licence.md`](tasks/reference/upstream-code-licence.md).
