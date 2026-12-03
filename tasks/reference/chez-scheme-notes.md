# Running the book's code on Chez Scheme 10: what it needed

**Reference document.** What is true of the book's code under the Chez Scheme the image
carries (10.3.0, Fedora 45's `chez-scheme`; the binaries are `scheme` and `petite`), as
found on 2026-11-28. The authors tested Chez Scheme 6.1 and ship
`upstream/chez-init.scm` for it. Read this before changing `chez/` or the test gate, and
before porting to another Scheme system: the three problems below are not Chez's alone.

## Result

With `chez/init.scm`, every file of the book loads and every test passes, in the copy
(`src/`, `tests/`) and in `upstream/` alike (the environment variable `EOPL_TREE`
chooses, as the top of `chez/init.scm` describes): the groups of the book's harness, the
examples of section 7.6, and the nine files the authors' driver does not cover (820 test
lines in `upstream/`; the copy stores the tests `upstream/` loses and has more). Nothing
in `upstream/` is changed.

## 1. Names the book defines that Chez now binds: the one real obstacle

The book's files define seven names that Chez Scheme 10 also provides as primitives:
`environment?`, `environment`, `iota`, `remv`, `subst`, `remove` and `exp` (found by
reading every top-level `define` and `define-datatype` of the book and asking Chez
whether the name is bound in `(scheme-environment)`).

Chez resolves a name when it compiles the form that mentions it. A form loaded
**before** the book's own definition of such a name is compiled against the primitive,
and a later `(define environment? …)` makes a new binding the earlier form never sees.
`upstream/3-5.scm` declares a closure's `env` field with the predicate `environment?`
fourteen lines before it defines the `environment` datatype, so every closure was
checked with Chez's `environment?` (which asks whether a value is an `eval` environment)
and rejected:

```
Error reported by closure:
 Bad env field (environment? (extended-env-record (i v x) #(1 5 10) (empty-env-record))) ==> #f.
```

Five of the 21 tests of `3-5.scm` failed that way with the authors' init file alone.
This is a change in Chez since 6.1, or a name it has added since, not a fault in the
book's code: in a Scheme with one mutable top-level namespace the forward reference is
fine.

**The fix (`chez/init.scm`):** before loading anything, read every file of the chosen
tree, and for each name it defines that Chez binds, give the name a top-level binding of
its own holding the primitive's value (`define-top-level-value`). The name is then an
ordinary variable; forms compiled earlier see the book's definition when it arrives. The
scan is general, so a name a later Chez release adds is handled without an edit.

## 2. `eopl:error-stop` and the first wrong answer

`upstream/chez-init.scm` sets `eopl:error-stop` to `break`, which waits at Chez's
`break>` prompt and reads standard input. `chez/init.scm` does not load that file: it
does the same loads and sets the three pretty-printers itself, so that the loads can
come from either tree. Two things call `eopl:error-stop`:

- **`eopl:error`**, when the book's code reports an error. Inside a test the harness has
  swapped in its own escape (`safely-run-experiment-on-program` in
  `upstream/test-harness.scm`), so a test that expects an error passes without help.
  Outside a test, `chez/init.scm` makes it a Chez error, which ends a script with a
  failing status.
- **The harness itself, after the first wrong answer**, when its variable
  `stop-after-first?` is true (the default). `chez/init.scm` sets it to `#f`, so a run
  records every wrong answer and prints them at the end ("incorrect answers on tests:
  (…)").

## 3. What the test gate reads

`do-all-tests` in `upstream/all-tests.scm` prints "no bugs found" as its last line
whatever happened, so `entrypoint/test.sh` does not call it. It runs each group in a
process of its own (`chez/run-group.scm`) and reads the harness's lines: "test: " begins
a test, "incorrect" on a line of its own marks a wrong answer; "correct" or "incorrect"
on a line of its own ends a test whose answer was compared, and "test skipped" one the
suite marks not to run. A harness group in which nothing was compared fails. The kinds
of group, and what passing means for each, are in the header of `entrypoint/test.sh`.
Recorded output is kept per tree, in `expected-output/copy/` and
`expected-output/upstream/`.

Four things about the book's files that shape the gate:

- **`7-6.scm`** (logic programming) has a `run-all` that prints the answers of its
  examples; the harness is not involved and the book supplies nothing to compare them
  with. The gate compares the output with a recorded copy,
  `expected-output/copy/test7-6.txt`, made from Chez's run on 2026-11-28 (Gambit prints
  the same). It guards against a change, and gives a second Scheme system something to
  agree with; it does not prove the answers right.
- **`8-5.scm`** is not in `all-tests.scm` and has no `cps` or `cps-all`; its entries are
  `run` and `test-all`. Its banner calls it "eight-4.scm". `make test-upstream` only
  loads it; the copy's gate has checks of it (`tests/check-8-5.scm`).
- **`2-3-3.scm` and `2-3-4.scm` need `2-3-2.scm` loaded first**, for its
  `list-find-position`: `2-3-3.scm`'s `apply-env` calls it, and `2-3-4.scm` binds
  `rib-find-position` to it. `upstream/README` lists the load groups of chapters 3, 5
  and 6 and does not mention this one. The gate loads `2-3-4.scm` after `2-3-2.scm`, and
  `2-3-3.scm` alone, which passes because loading calls nothing though a call of
  `apply-env` would fail. That is how `make test-upstream` still runs them. The copy's
  gate loads each after `2-3-2.scm` and uses it (`tests/check-2-3.scm`, and
  `tests/check-2-3-4.scm` for the three files the copy has in place of `2-3-4.scm`).
- **The chapter 1 and 2 files have no tests** in `test-suite.scm`. `make test-upstream`
  only loads them; the copy's gate has checks of each (`tests/check-1.scm`,
  `tests/check-2-*.scm`).

## Not a problem, though expected to be

- **Case sensitivity.** Chez 10 is case-sensitive and R5RS code may assume folding; no
  file needed it.
- **`define-syntax` and `load`.** A macro defined in one loaded file is visible in the
  files loaded after it, which the book relies on for `define-datatype` and `cases`.
- **`printf` and `pretty-print`**, which the authors' init file takes from Chez, still
  exist.

## The other Scheme systems in the image

`entrypoint/scheme-versions.sh` prints each one's version and is run at the end of the
image build. Commands: `bigloo`, `scheme` (Chez), `chibi-scheme`, `csi` (Chicken), `gsi`
(Gambit), `gosh` (Gauche), `guile3.0`, `kawa`, `racket`, `sscm` (SigScheme, which has no
version option). Chez and Gambit run the book's code in the gate; what each of the other
eight did with it is in `tasks/reference/scheme-portability.md`.
