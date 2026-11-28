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

There is no build system yet: no `Dockerfile`, no `Makefile`, and nothing has been run. The open tasks, in
the order they are meant to be done:

1. `tasks/run-the-code-in-a-scheme-container.md` — the container and `Makefile`, running the code and its
   tests with Chez Scheme.
2. `tasks/support-gambit-scheme.md` — the same with Gambit Scheme.
3. `tasks/audit-the-source-code.md` — a full audit of the code, once it runs.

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
  Scheme 103. **There is no init file for Gambit.**
- **Running the tests:** load an init file, then `all-tests.scm`, then call `(do-all-tests)`. It loads each
  chapter file (or group) in turn and runs that chapter's tests (`run-all`, `check-all`, `interpret-all`,
  `translate-all`, `cps-all`).

## Scheme system

Decided 2026-11-28 (William Emerison Six <billsix@gmail.com>): run the code first with the Scheme the agent
recommended, **Chez Scheme**, which the authors tested and ship an init file for; support for **Gambit
Scheme**, the maintainer's favourite, is the follow-up task. The image is to carry every Scheme system
Fedora 45 packages (`chez-scheme` 10.3.0, `gambit-c` 4.9.7, `guile30`, `racket`, `chicken`, `gauche`,
`chibi-scheme`, `bigloo`, `kawa`, `sigscheme`; Scheme 48, which the authors also tested, is not packaged).

What is known about Gambit and the book's macros (its manual ties `define-syntax` to the `-:s` runtime
option, and macros to `include` instead of `load`) is in `tasks/support-gambit-scheme.md`. Nothing has been
run yet under any system.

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
committing, containerized builds from a `Dockerfile` and a `Makefile` of `podman run` targets). Nothing
repo-specific has been decided beyond "do not edit `upstream/`".
