# Run the book's code with Gambit Scheme too

**Status:** proposed — needs go-ahead
**Priority:** 4
**Difficulty:** 5 (the authors never supported Gambit, and its macro system differs from what the code
assumes)
**Created:** 2026-11-28 (William Emerison Six <billsix@gmail.com>: "start off with whatever scheme you
recommend, and make a follow up task to support gambit". He likes Gambit Scheme.)
**Depends on:** `tasks/archive/2026/11/28/run-the-code-in-a-scheme-container.md` (ordering: it builds the image, which
already carries Gambit, and the Chez gate whose results this task compares against)

## BLUF

Make the book's test suite run under Gambit Scheme as it does under Chez Scheme: a Gambit init file outside
`upstream/`, and `make test-gambit` and `make shell-gambit` targets beside the Chez ones. Done means every
test group that passes under Chez either passes under Gambit or is accounted for as the maintainer decides
in open question 1, and a reference document records what Gambit needed.

## How the task came about (2026-11-28)

The maintainer first asked for the book's code to run with Gambit Scheme. Reading Gambit's manual showed
the two differences recorded under "Context", and that the authors ship no init file for it, so he chose to
get the code running first on a system the authors tested (Chez Scheme) and to make Gambit this follow-up.
The image built by the first task already installs Gambit.

## Context

**Read first:** `CLAUDE.md`; the reference document the container task writes about Chez (the load order
and how the gate reads the harness's results); `upstream/chez-init.scm` as the model of an init file.

**What is known about Gambit (2026-11-28, from its manual at gambitscheme.org and Fedora's package page;
nothing was run):**

- Fedora's package is `gambit-c`, version 4.9.7 on Fedora 45 (upstream is at 4.9.8). It installs `gsi` (the
  interpreter) and `gsc` (the compiler) in `/usr/bin`.
- The manual's entry for `define-syntax`: "This form is available only when the runtime option '-:s' is
  used. This option causes the loading of the `~~lib/syntax-case` support library, which is the Hieb and
  Dybvig portable `syntax-case` implementation". Its example starts the interpreter as `gsi -:s`. The
  package's file list shows `_define-syntax.scm` and `_syntax-rules-xform.scm` in `/usr/lib64/gambit-c/`,
  which suggests newer built-in support; which of the two the packaged version uses was not determined.
- The manual on macros and `load`: "To have access to the macro definitions contained in a file, that file
  must be included either directly using the `include` special form or indirectly with the `import` special
  form." The book defines `define-datatype` and `cases` in `define-datatype.scm` (with `define-syntax` and
  `syntax-rules`) and uses them in chapter files that the init file and the test driver bring in with
  `load`. `upstream/all-tests.scm` defines one more macro, `gentest`.

**So the first question to settle is this one:** after `(load "define-datatype.scm")` under Gambit, does a
later `(load "3-5.scm")` see the `define-datatype` and `cases` macros? If `load` does not carry them, the
Gambit init file has to bring the files in another way (`include`, or a small loader that reads and
evaluates each form), still without touching `upstream/`.

**Also to supply, as every init file does:** `eopl:error-stop` (it must return control to the harness in a
batch run), and the three pretty-printers (Gambit has `pp`).

## Plan

1. In the project's image: record `gsi -v`; try `define-syntax` with and without `-:s`; answer the `load`
   question above with `upstream/define-datatype.scm` and `upstream/3-5.scm`. Write the findings here.
2. Write `gambit-init.scm` outside `upstream/`, and the loader if step 1 shows one is needed.
3. Add `make test-gambit` (the same group-by-group gate as the Chez one, sharing its driver where the two
   systems allow) and `make shell-gambit`.
4. Run every group under both systems and tabulate the results side by side. A group that passes under Chez
   and fails under Gambit is a Gambit difference; find its cause.
5. Write `tasks/reference/gambit-scheme-notes.md` (the `-:s` behaviour, the macro-visibility answer, each
   difference found), and update `README.md` and `CLAUDE.md`.

## Open questions

1. If a chapter's tests fail under Gambit for a reason that is Gambit's (not the book's), is it acceptable
   for `make test-gambit` to list that group as a known failure with its reason, or must every group pass
   before the task is done? (known-failure list / all must pass)
