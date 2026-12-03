# The book's code runs with Gambit Scheme too

**Done 2026-11-28** (agent. Created the same day by William Emerison Six
<billsix@gmail.com>: "start off with whatever scheme you recommend, and make a follow up
task to support gambit"; done under his go-ahead to "do the work you can do without my
actions being needed". He likes Gambit Scheme.)

## How the task came about

The maintainer first asked for the book's code to run with Gambit Scheme. Reading
Gambit's manual showed that its macros do not travel through `load` and that the authors
ship no init file for it, so he chose to get the code running first on a system the
authors tested (Chez Scheme,
`tasks/archive/2026/11/28/run-the-code-in-a-scheme-container.md`) and to make Gambit
this follow-up. The image built by that task already installed Gambit 4.9.7.

## What was built

- **`gambit/init.scm`**, modelled on the authors' `upstream/chez-init.scm`: loads the
  infrastructure, points the pretty-printers at Gambit's `pp`, and sets the batch
  behaviour as `chez/init.scm` does.
- **`gambit/run-group.scm`**, the twin of the Chez one.
- **`entrypoint/test.sh` takes the system as its argument** (`chez` or `gambit`), and
  the `Makefile` has `test-chez`, `test-gambit` and `gambit` (the prompt); `make test`
  runs both systems.
- **`expected-output/`** moved out of `chez/`, since the recorded output of section 7.6
  is the same under both.

## What Gambit needed

One thing; the account is `tasks/reference/gambit-scheme-notes.md`. A macro defined in
one loaded file is not visible in the next, with or without the `-:s` option, and the
book's `define-datatype` and `cases` depend on that. The init file binds `load` to a
loader that evaluates a file's forms one at a time at top level, where a macro
definition is global.

Two things the task expected to matter did not: `define-syntax` works in the packaged
version with no option, and the seven names that collide with Chez's primitives need no
handling under `gsi`.

## Result

`make test-gambit`: exit 0; 37 groups pass, 820 tests, no "incorrect"; the same counts
as Chez, group by group. Section 7.6's output is byte-for-byte Chez's. At the prompt
started as `make gambit` starts it, `(load "3-5.scm")` then
`(run "let f = proc (x) -(x,1) in (f 10)")` gives 9. `git status` shows no change under
`upstream/`. `make gambit` was not tried interactively (no terminal in the sandbox).
Compiling the book's files with `gsc` was not tried.

## The open question, not needed

"If a chapter's tests fail under Gambit for a reason that is Gambit's, known-failure
list or must every group pass?" No group fails, so it was never put to the maintainer
for a decision and the gate has no such list.

## Recorded

`tasks/reference/gambit-scheme-notes.md`, `CLAUDE.md`, `README.md`.
