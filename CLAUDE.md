# Essentials of Programming Languages, 2nd edition: the book's code

This repository holds the Scheme code that accompanies *Essentials of Programming
Languages*, second edition, by Daniel P. Friedman, Mitchell Wand and Christopher T.
Haynes (MIT Press, 2001, ISBN 0-262-06217-8). The book teaches programming languages by
writing interpreters for them, in Scheme: each chapter adds a feature to a small
language and shows the interpreter, type checker or program transformation that gives
the feature its meaning. The maintainer keeps the code here to run it and study it. The
repository is github.com/billsix/essentialsOfProgrammingLanguages2ndEdition.

## What is here

- **`upstream/`** — the authors' code, as imported on 2026-05-25 from
  `https://www.ccs.neu.edu/home/wand/eopl/mirror/` (56 files, about 19,000 lines), moved
  into this folder on 2026-11-08. **It is unmodified. Do not edit it, for any reason.**
- **`src/` and `tests/`** — a copy of the authors' Scheme files, made byte for byte on
  2026-11-28, which this repository edits: `src/` has `r5rs.scm`, `sllgen.scm`,
  `define-datatype.scm` and the 43 chapter files; `tests/` has `test-harness.scm`,
  `test-suite.scm` and `all-tests.scm`. The gate and the two prompts use the copy. **A
  change to a file there comes with a test that fails before it and passes after, an
  entry in `tasks/reference/changes-from-upstream.md`, and a run of the gate under both
  systems.** What a Scheme system needs in order to run the code still goes in that
  system's folder (`chez/`, `gambit/`), not in the copy.
- **`tools/`** — `diff-against-upstream.sh` (`make diff-upstream`): which files of the
  copy differ from their originals.
- **`tasks/`** — task documents (`tasks/*.md`), reference documents
  (`tasks/reference/`), archived tasks (`tasks/archive/<YYYY>/<MM>/<DD>/`) and one-off
  scripts (`tasks/adhoc/<task>/`).
- **`chez/`** — what current Chez Scheme needs in front of the book's code: `init.scm`
  (load this, not `upstream/chez-init.scm`; it chooses the tree, the copy unless
  `EOPL_TREE=upstream`) and `run-group.scm` (runs one test group and exits).
- **`gambit/`** — the same two files for Gambit Scheme, for which the authors have no
  init file.
- **`expected-output/copy/`, `expected-output/upstream/`** — the recorded output of the
  groups the gate judges that way, per tree, each the same under both systems.
- **`Dockerfile`, `Makefile`, `entrypoint/`** — the container: Fedora 45 with every
  Scheme system Fedora packages. `make image`, `make test` (the gate; `test-chez` and
  `test-gambit` are its halves), `make test-upstream`, `make diff-upstream`,
  `make scheme` and `make gambit` (a Chez or Gambit prompt with the book's
  infrastructure loaded), `make shell`, `make versions`.

**`make test` is the gate.** It runs the copy (`src/`, `tests/`) under Chez Scheme and
then under Gambit Scheme, each group in a process of its own:

- the groups of the book's test harness (`tests/all-tests.scm`), which run the book's
  tests (`tests/test-suite.scm`) and this repository's additions to them
  (`tests/added-tests.scm`);
- this repository's own checks (`tests/added-groups.scm`, `tests/check-*.scm`), which
  cover what the book's suite leaves out: chapters 1 and 2, `8-5.scm`, the harness,
  `define-datatype.scm`'s own examples, and the fixes that need a fresh process;
- three groups judged by their recorded output (`test7-6`, `test3-9`, `check-7-3`).

Its last line per system gives the counts: 1103 tests in 40 groups, 1017 compared and 86
skipped, as of 2026-11-28. Both systems pass. What Chez 10 needed, and how the gate
reads results: `tasks/reference/chez-scheme-notes.md`; what Gambit needed:
`tasks/reference/gambit-scheme-notes.md`; how to add a test:
`tasks/reference/upstream-infrastructure.md` ("What this repository adds in `tests/`").

`make test-upstream` runs the same gate on `upstream/` (the init files choose the tree
from the environment variable `EOPL_TREE`). It is not part of `make test`: the original
cannot change, so it needs running only when the image's Scheme systems change.

**Latest review:** `tasks/review/2026/11/28/repo-review.md` (a frozen record; act on it
through tasks that cite its sections). It found defects in the authors' code. **Decided
2026-11-28 (William Emerison Six <billsix@gmail.com>):** `upstream/` stays as imported,
and the defects are fixed in the copy. All but one are fixed (2026-11-28); each fix, and
what was left alone, is in `tasks/reference/changes-from-upstream.md`, and the six tasks
that did the work are in `tasks/archive/2026/11/28/`.

Open tasks:

1. `tasks/check-the-number-of-arguments-in-procedure-calls.md` — the one defect of the
   review not yet fixed; proposed, waiting for his go-ahead.
2. `tasks/decide-how-to-handle-the-missing-upstream-licence.md` — his choice among four
   options, put off by him on 2026-11-28 ("we will deal with that later").
3. Three research tasks about other books' code, each for a repository of its own:
   `tasks/research-source-code-for-the-schemer-books.md`,
   `tasks/research-source-code-for-sicp.md`, `tasks/research-source-code-for-paip.md`.

Reference documents: `tasks/reference/changes-from-upstream.md` (every difference
between the copy and `upstream/`, with its reason),
`tasks/reference/upstream-file-inventory.md` (each chapter file: what it defines, what
it needs loaded first, what to type), `tasks/reference/upstream-infrastructure.md` (how
`sllgen.scm`, `define-datatype.scm` and the test harness work),
`tasks/reference/scheme-portability.md` (where the code leaves R5RS, and the result on
each of the ten systems).

## How the authors' code is laid out (from `upstream/README`)

The copy has the same files under the same names, split over `src/` and `tests/`.

- **Chapter files** are named for the chapter and section whose code they hold: `1.scm`,
  `2-2-1.scm` … `8-5set.scm`. By the files' own banners: chapter 3 is the interpreters
  (`3-5.scm` a language with procedures, `3-6-*` `letrec`, `3-7.scm` variable
  assignment, `3-8name`/`need`/`ref` call by name, by need and by reference, `3-9.scm`
  statements); chapter 4 type checking, type abstraction and type inference; chapter 5
  four implementations of an object-oriented language; chapter 6 a typed object-oriented
  language (grammar, interpreter, checker, translator, loaded by `6-top.scm`); chapter 7
  continuation-passing interpreters, with exceptions and threads; chapter 8 conversion
  to continuation-passing style.
- **Some files are loaded in groups:** `3-6-basis.scm` plus one of
  `3-6-letrec{1,2,3}.scm`; `5-3.scm` plus one of `5-4-{1,2,3,4}.scm`; `6-top.scm` loads
  the other `6-*.scm` files.
- **Infrastructure, loaded before any chapter file:** `r5rs.scm` (`eopl:printf`,
  `eopl:error`, `eopl:pretty-print` in plain R5RS), `sllgen.scm` (the scanner and LL(1)
  parser generator, 2,310 lines), `define-datatype.scm` (the `define-datatype` and
  `cases` forms, written with `define-syntax` and `syntax-rules`), `test-harness.scm`
  and `test-suite.scm` (the test cases for the whole book, 1,972 lines).
- **Init files, one per Scheme system:** `chez-init.scm`, `pltscheme-init.scm`,
  `larceny-init.scm`, `scheme48-init.scm`, `scm-init.scm`. Each loads the infrastructure
  and adapts pretty-printing and error handling. The README says the code was tested on
  Chez Scheme 6.1, Scheme 48 0.36, Larceny 0.50 and PLT Scheme 103. They have no init
  file for Gambit; this repository's is `gambit/init.scm`.
- **Running the tests, the authors' way:** load an init file, then `all-tests.scm`, then
  call `(do-all-tests)`. It loads each chapter file (or group) in turn and runs that
  chapter's tests (`run-all`, `check-all`, `interpret-all`, `translate-all`, `cps-all`).
  Its last line, "no bugs found", is printed whatever happened, so this repository's
  gate does not use it.
- **Not in the README:** `2-3-3.scm` and `2-3-4.scm` need `2-3-2.scm` loaded first (the
  copy has `2-3-4.scm` as three files, one per representation of environments);
  `8-5.scm` is not in `all-tests.scm` and has no tests (its entries are `run` and
  `test-all`, not `cps`); the chapter 1 and 2 files have no tests; `7-6.scm` prints its
  examples' answers without checking them. The copy has checks of all of these
  (`tests/check-*.scm`); `make test-upstream` only loads them.
- **What the gate's "tests" counts:** the "test:" lines the harness prints.
  `test-suite.scm` writes 162 tests, and each runs under every chapter file whose
  language includes it; "skipped" are tests marked not to run. In `upstream/` only 147
  of the 162 survive loading (a later test replaces an earlier one of the same name),
  which is why `make test-upstream` reports 820 where the copy has more.

## Scheme system

The gate runs the code under two systems (decided 2026-11-28, William Emerison Six
<billsix@gmail.com>): **Chez Scheme**, which the authors tested and ship an init file
for, and **Gambit Scheme**, the maintainer's favourite. The image carries every Scheme
system Fedora 45 packages (`chez-scheme` 10.3.0, `gambit-c` 4.9.7, `guile30`, `racket`,
`chicken`, `gauche`, `chibi-scheme`, `bigloo`, `kawa`, `sigscheme`; Scheme 48, which the
authors also tested, is not packaged).

Both run all of the book's code (2026-11-28). Of the other eight, tried once each the
same day, Chicken, Gauche and Guile pass every group with no adjustment, Racket passes
all but one, and Bigloo, Chibi, Kawa and SigScheme stop early
(`tasks/reference/scheme-portability.md`). None is in the gate; asked whether to add the
three that pass, the maintainer answered "not yet" (2026-11-28).

## Licence

**No licence is stated for the code**, on the authors' pages or in any file of
`upstream/`; the book is copyright 2001. What was checked, the two related licences that
do not settle it (the third edition's code is CC BY-NC 3.0; Racket's `eopl` package is
Apache-2.0 or MIT) and the maintainer's options are in
`tasks/reference/upstream-code-licence.md`; the choice among them is the task
`tasks/decide-how-to-handle-the-missing-upstream-licence.md`. Until he decides:
`upstream/` stays unmodified with its origin stated, the repository has no `LICENSE`
file, and no file claims rights over the authors' code. The copy in `src/` and `tests/`
is a modified version of that code, published by the maintainer's decision before the
question is settled; `tasks/reference/changes-from-upstream.md` is the list of
modifications to show the authors.

**If something in the authors' code looks wrong, tell the maintainer, and never change
`upstream/`.** A fix goes in the copy (`src/`, `tests/`), through a task (2026-11-28).

## Conventions

The maintainer's cross-project conventions apply (task documents, reference documents,
staging without committing, containerized builds from a `Dockerfile` and a `Makefile` of
`podman run` targets). Repo-specific: do not edit `upstream/`; edit the copy only with a
test and an entry in `tasks/reference/changes-from-upstream.md`; a Scheme system's
adjustments live in a folder named for it (`chez/`, `gambit/`); the image and the
in-container path are named for the repository,
`essentialsofprogramminglanguages2ndedition`.
