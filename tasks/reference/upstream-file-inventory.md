# The book's chapter files: what each defines, what it needs, what to type

**Reference document.** One row per chapter file of `upstream/` (paths below are under
it): the language or definitions it holds, what must be loaded before it, how to try it
at the prompt of `make scheme` or `make gambit` (the infrastructure is already loaded
there), and which group of the gate runs it. Written 2026-11-28 from a full read of the
files. The infrastructure files are in `tasks/reference/upstream-infrastructure.md`.

> Line numbers and paths here are those of `upstream/`. The copy in `src/` and `tests/`
> has the same files; once a file there has been changed
> (`tasks/reference/changes-from-upstream.md`), cite it by procedure name, not by these
> line numbers.

## Chapters 1 and 2: definitions, no language, no tests of the authors'

The copy's gate checks them in the groups `check-1`, `check-2-2`, `check-2-3`,
`check-2-3-4` and `check-2-4` (`tests/check-*.scm`, which also show how each procedure
is called).

| File | Holds | Needs first |
| -- | -- | -- |
| `1.scm` | `count-nodes`, `list-of-numbers?`, `nth-elt`, `remove`, `subst`, `notate-depth`, `list-sum`, `vector-sum`, `occurs-free?`, `occurs-bound?` on S-expressions | nothing |
| `2-2-1.scm` | datatypes `bintree`, `s-list` (defined twice), `symbol-exp`; `leaf-sum` | nothing |
| `2-2-2.scm` | lambda-calculus `expression` datatype; `occurs-free?`, `parse-expression`, `unparse-expression` | nothing |
| `2-3-2.scm` | environments as procedures; `list-find-position`, `list-index` | nothing |
| `2-3-3.scm` | `environment` datatype, `apply-env` | **`2-3-2.scm`** (for `list-find-position`) |
| `2-3-4-list-ribs.scm`, `2-3-4-vector-ribs.scm`, `2-3-4-lexical.scm` (copy only) | the three representations of `2-3-4.scm`, one per file, each usable alone: ribs of two lists; ribs of a list and a vector; vectors found by depth and position (`apply-env-lexical`) | **`2-3-2.scm`** for the first two; nothing for the third |
| `2-3-4.scm` (`upstream/` only) | the same three representations in one file, each redefining the last | **`2-3-2.scm`**. After the whole file is loaded only `apply-env-lexical` works; `apply-env` belongs to the second representation |
| `2-4.scm` | a queue built from closures: `create-queue` and four selectors | nothing |
| `2-unify.scm` | `term` datatype, substitutions as procedures, `unify-term`, `parse-term`, `unparse-term` | nothing |

**Calls and their output** (Chez Scheme 10.3.0, 2026-11-28):

```
(count-nodes '(a 1 (b 2 3)))                        => 5
(nth-elt '(a b c) 2)                                => c
(remove 'b '(a b c b))                              => (a c)
(subst 'a 'b '((b c) (b () d)))                     => ((a c) (a () d))
(notate-depth '(a (b () c) ((d)) e))                => ((a 0) ((b 1) () (c 1)) (((d 2))) (e 0))
(vector-sum '#(1 2 3 4))                            => 10
(occurs-free? 'x '(lambda (y) (x y)))               => #t
(occurs-bound? 'x '(lambda (x) y))                  => #f
(leaf-sum (interior-node 'a (leaf-node 3) (interior-node 'b (leaf-node 4) (leaf-node 5)))) => 12
(unparse-expression (parse-expression '(lambda (x) (f (f x)))))  => (lambda (x) (f (f x)))
2-3-2:  (apply-env (extend-env '(x y) '(1 2) (extend-env '(z) '(3) (empty-env))) 'z) => 3
2-3-4-lexical:  (apply-env-lexical (extend-env '(x y) '(1 2) (extend-env '(z) '(3) (empty-env))) 1 0) => 3
```

## Chapters 3 to 8: one language per file

"Try" is typed after `(load "FILE")`. Every file with a harness driver also takes
`(run-all)` (or the driver named) to run its tests.

| File | Language or content | Needs first | Try | Gate group |
| -- | -- | -- | -- | -- |
| `3-5.scm` | `let`, `proc`, `if`, `begin`, primitives | nothing | `(run "let f = proc (x) -(x,1) in (f 10)")`; `(read-eval-print)` | `test3-5` |
| `3-6-basis.scm` | the same plus `letrec`, without environments | then one of `3-6-letrec{1,2,3}.scm` | `(run "letrec f(x) = if zero?(x) then 0 else (f -(x,1)) in (f 3)")` | `test3-6-1`, `-2`, `-3` |
| `3-6-letrec1.scm`, `-2`, `-3` | environments as procedures; as a datatype with a recursive rib; with circular vectors | `3-6-basis.scm` |  | as above |
| `3-7.scm` | adds `set`; has no `begin` | nothing | `(run "let x = 1 in let y = set x = 5 in x")` | `test3-7` |
| `3-8name.scm`, `3-8need.scm`, `3-8ref.scm` | call by name, by need, by reference | nothing | `(run "…")` | `test3-8-1`, `-2`, `-3` |
| `3-9.scm` | statements over the `3-7` expressions; `run` prints and returns `#t` | nothing | `(run "var x; {x = 3; print(x)}")` | `test3-9` |
| `4-2.scm` | typed `proc` and `letrec` | nothing | `(type-check "proc (int x) add1(x)")`; `(run …)`; `(check-all)` | `test4-2` |
| `4-3.scm` | adds `lettype` (type abstraction) | nothing | the same | `test4-3` |
| `4-4.scm` | type inference (`?` for an omitted type) | nothing | the same | `test4-4` |
| `5-3.scm` | classes, `new`, `send`, `super` | then one of `5-4-{1,2,3,4}.scm`; load `5-3.scm` again before switching back to `5-4-1.scm` | `(run "…")` | `test5-1` to `test5-4` |
| `5-4-1.scm` … `5-4-4.scm` | four object representations: lists of parts; flat fields; class and method records; flat method tables | `5-3.scm` |  | as above |
| `6-top.scm` | loads `6-grammar.scm`, `6-interp.scm`, `6-checker.scm`, `6-translator.scm`: the typed object-oriented language | nothing | `(type-check "…")`, `(run "…")`, `(translate "…")`; `(interpret-all)`, `(check-all)`, `(translate-all)` | `test6` |
| `7-1.scm` | continuation-passing interpreter, continuations as a datatype | nothing | `(run "…")` | `test7-1` |
| `7-2a.scm`, `7-2b.scm` | continuations as procedures; inlined | nothing | `(run "…")` | `test7-2a`, `test7-2b` |
| `7-3.scm` | register machine; defines globals `exp`, `env`, `cont`, `rands`, `val`, `proc`, `args` | nothing | `(run "…")` | `test7-3` |
| `7-4.scm` | exceptions: `try`, `raise` | nothing | `(run "…")` | `test7-4` |
| `7-5.scm` | threads: `spawn`, `lock`, `acquire`, `release` | nothing | `(run "…")`, `(run-with-quantum n "…")` | `test7-5` |
| `7-6.scm` | logic programming: unification, rules, backtracking | nothing | `(test)`, `(test1)`, `(test2)`; `(run-all)` prints all three | `test7-6` (recorded output) |
| `8-4.scm` | conversion to continuation-passing style | nothing | `(cps "(f (g x))")`; `(cps-all)` | `test8-4` |
| `8-4danvy.scm` | the same in one pass | nothing | `(cps "…")` | `test8-4danvy` |
| `8-5.scm` | the `8-4` converter plus `letcc` and `throw` | nothing | `(run "(f (g x))")`; `(test-all)` pretty-prints ten programs | `check-8-5` in the copy; loaded only in `upstream/` |
| `8-5print.scm` | adds `print`, `letcc`, `throw` | nothing | `(cps "…")` | `test8-5print` |
| `8-5set.scm` | adds `set` | nothing | `(cps "…")`, `(run "…")` | `test8-5set` |

## One prompt, several files

The gate gives every group a process of its own. At one prompt, loading a second chapter
file on top of a first mostly works, because each file redefines what it needs, with
these exceptions:

- `5-4-2.scm`, `5-4-3.scm` and `5-4-4.scm` replace a procedure of `5-3.scm`; load
  `5-3.scm` again before `5-4-1.scm`.
- After `8-5.scm` is loaded on top of another chapter 8 file, `cps` and `cps-all` are
  still the earlier file's.
- `7-3.scm`'s seven globals stay bound.
- The type-name counter of `4-3.scm` and `4-4.scm` carries over from one run to the
  next, so printed names depend on what ran before. In `upstream/` the name list of
  `7-6.scm` does too; the copy starts it afresh for each query.

## Banners that do not name their file

On loading, `3-6-basis.scm` prints "3-6.scm", the three `3-6-letrec` files print
"letrec1.scm" to "letrec3.scm", `6-grammar.scm` prints "grammar.scm", `6-interp.scm`
prints "six-interp.scm", and `8-5.scm` prints "eight-4.scm".
