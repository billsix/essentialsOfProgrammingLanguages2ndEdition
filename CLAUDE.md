# Essentials of Programming Languages, 2nd edition: the book's code

This repository holds the Scheme code that accompanies *Essentials of Programming Languages*, second
edition, by Daniel P. Friedman, Mitchell Wand and Christopher T. Haynes (MIT Press, 2001, ISBN
0-262-06217-8). The book teaches programming languages by writing interpreters for them, in Scheme: each
chapter adds a feature to a small language and shows the interpreter, type checker or program
transformation that gives the feature its meaning. The maintainer keeps the code here to run it and study
it. The repository is github.com/billsix/essentialsOfProgrammingLanguages2ndEdition.

## What is here

- **`upstream/`** — the authors' code, as imported on 2026-05-25 from
  `https://www.ccs.neu.edu/home/wand/eopl/mirror/` (56 files, about 19,000 lines), moved into this folder
  on 2026-11-08. **It is unmodified. Do not edit it.** A change the code needs to run on a Scheme system
  goes in a file outside `upstream/` (an init file, a wrapper), the way the authors' own `*-init.scm` files
  adapt it to each system.
- **`tasks/`** — task documents (`tasks/*.md`), reference documents (`tasks/reference/`), archived tasks
  (`tasks/archive/<YYYY>/<MM>/<DD>/`) and one-off scripts (`tasks/adhoc/<task>/`).
- **`chez/`** — what current Chez Scheme needs in front of the authors' code: `init.scm` (load this, not
  `upstream/chez-init.scm` directly) and `run-group.scm` (runs one test group and exits).
- **`gambit/`** — the same two files for Gambit Scheme, for which the authors have no init file.
- **`expected-output/`** — the recorded output of section 7.6's examples, the same under both systems.
- **`Dockerfile`, `Makefile`, `entrypoint/`** — the container: Fedora 45 with every Scheme system Fedora
  packages. `make image`, `make test` (the gate; `test-chez` and `test-gambit` are its halves), `make scheme`
  and `make gambit` (a Chez or Gambit prompt with the book's infrastructure loaded), `make shell`,
  `make versions`.

**`make test` is the gate.** It runs all of the book's code under Chez Scheme and then under Gambit Scheme,
each group in a process of its own: the 27 groups of the book's test harness (820 tests), the examples of section 7.6 against their
recorded output, and a plain load of the nine files that have no tests. Both systems pass as of 2026-11-28.
What Chez 10 needed, and how the gate reads results: `tasks/reference/chez-scheme-notes.md`; what Gambit
needed: `tasks/reference/gambit-scheme-notes.md`.

The open task:

1. `tasks/audit-the-source-code.md` — a full audit of the code.

Beside them, blocking none: `tasks/decide-how-to-handle-the-missing-upstream-licence.md`.

## How the upstream code is laid out (from `upstream/README`)

- **Chapter files** are named for the chapter and section whose code they hold: `1.scm`, `2-2-1.scm` …
  `8-5set.scm`. By the files' own banners: chapter 3 is the interpreters (`3-5.scm` a language with
  procedures, `3-6-*` `letrec`, `3-7.scm` variable assignment, `3-8name`/`need`/`ref` call by name, by need
  and by reference, `3-9.scm` statements); chapter 4 type checking, type abstraction and type inference;
  chapter 5 four implementations of an object-oriented language; chapter 6 a typed object-oriented language
  (grammar, interpreter, checker, translator, loaded by `6-top.scm`); chapter 7 continuation-passing
  interpreters, with exceptions and threads; chapter 8 conversion to continuation-passing style.
- **Some files are loaded in groups:** `3-6-basis.scm` plus one of `3-6-letrec{1,2,3}.scm`; `5-3.scm` plus
  one of `5-4-{1,2,3,4}.scm`; `6-top.scm` loads the other `6-*.scm` files.
- **Infrastructure, loaded before any chapter file:** `r5rs.scm` (`eopl:printf`, `eopl:error`,
  `eopl:pretty-print` in plain R5RS), `sllgen.scm` (the scanner and LL(1) parser generator, 2,310 lines),
  `define-datatype.scm` (the `define-datatype` and `cases` forms, written with `define-syntax` and
  `syntax-rules`), `test-harness.scm` and `test-suite.scm` (the test cases for the whole book, 1,972 lines).
- **Init files, one per Scheme system:** `chez-init.scm`, `pltscheme-init.scm`, `larceny-init.scm`,
  `scheme48-init.scm`, `scm-init.scm`. Each loads the infrastructure and adapts pretty-printing and error
  handling. The README says the code was tested on Chez Scheme 6.1, Scheme 48 0.36, Larceny 0.50 and PLT
  Scheme 103. They have no init file for Gambit; this repository's is `gambit/init.scm`.
- **Running the tests:** load an init file, then `all-tests.scm`, then call `(do-all-tests)`. It loads each
  chapter file (or group) in turn and runs that chapter's tests (`run-all`, `check-all`, `interpret-all`,
  `translate-all`, `cps-all`). Its last line, "no bugs found", is printed whatever happened, so
  this repository's gate does not use it.
- **Not in the README:** `2-3-4.scm` needs `2-3-2.scm` loaded first; `8-5.scm` has no top-level entry and no
  tests; the chapter 1 and 2 files have no tests; `7-6.scm` prints its examples' answers without checking
  them.

## Scheme system

Decided 2026-11-28 (William Emerison Six <billsix@gmail.com>): run the code first with the Scheme the agent
recommended, **Chez Scheme**, which the authors tested and ship an init file for; support for **Gambit
Scheme**, the maintainer's favourite, is the follow-up task. The image is to carry every Scheme system
Fedora 45 packages (`chez-scheme` 10.3.0, `gambit-c` 4.9.7, `guile30`, `racket`, `chicken`, `gauche`,
`chibi-scheme`, `bigloo`, `kawa`, `sigscheme`; Scheme 48, which the authors also tested, is not packaged).

Both run all of the book's code (2026-11-28). The other eight systems in the image have not been given it.

## Licence

**No licence is stated for the code**, on the authors' pages or in any file of `upstream/`; the book is
copyright 2001. What was checked, the two related licences that do not settle it (the third edition's code
is CC BY-NC 3.0; Racket's `eopl` package is Apache-2.0 or MIT) and the maintainer's options are in
`tasks/reference/upstream-code-licence.md`; the choice among them is the task
`tasks/decide-how-to-handle-the-missing-upstream-licence.md`. Until he decides: `upstream/` stays unmodified
with its origin stated, the repository has no `LICENSE` file, and no file claims rights over the authors'
code.

**If something in the authors' code looks wrong, tell the maintainer; do not fix it or work around it**
(2026-11-28).

## Conventions

The maintainer's cross-project conventions apply (task documents, reference documents, staging without
committing, containerized builds from a `Dockerfile` and a `Makefile` of `podman run` targets).
Repo-specific: do not edit `upstream/`; a Scheme system's adjustments live in a folder named for it
(`chez/`, `gambit/`); the image and the in-container path are named for the repository,
`essentialsofprogramminglanguages2ndedition`.
