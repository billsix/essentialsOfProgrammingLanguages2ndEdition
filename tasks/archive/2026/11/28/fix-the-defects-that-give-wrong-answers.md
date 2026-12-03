# Fix the five defects in the book's code that give wrong answers

**Done:** 2026-11-28

**Created:** 2026-11-28 (William Emerison Six <billsix@gmail.com>: "absolutely, write
tasks for work after we have copied the code to our folders")

**Source:** tasks/review/2026/11/28/repo-review.md §4.1, §6.6 F1

**Followed:** `tasks/archive/2026/11/28/copy-the-authors-code-into-editable-folders.md`
and `tasks/archive/2026/11/28/make-the-test-suite-run-every-test-it-writes.md`.

## Why

The review of 2026-11-28 found five places where the authors' code returned a wrong
answer without an error. Each was fixed in the copy (`src/`), with a test written first
and seen to fail.

## What was done, in order

For the first three the tests were written and the gate run before any fix: 19 harness
groups failed on the scanner test, `test6` on the method-call test (2 expected, 3 given,
in the translated run), and the two type-name groups on their first check. After the
fixes all passed.

1. **The scanner (`src/sllgen.scm`, §4.1.1).** A character that begins no token is now
   an error ("No token begins with the character #@ on line 1"). The original took an
   empty buffer in `process-buffer` to mean the end of the input; the lookahead
   character tells the two cases apart. Two tests in group `lang3-5`, which most chapter
   files include, so 19 groups run them. No program of the book's suite had relied on
   dropped text: nothing else changed its answer.
2. **The translated method call (`src/6-interp.scm`, §4.1.2).**
   `apply-method-indexed-exp` passes the arguments it has already evaluated. One typed
   test in group `lang6` with a side effect in an argument; it runs interpreted, checked
   and translated.
3. **Abstract type names (`src/4-3.scm`, `src/4-4.scm`, §4.1.3).** `fresh-type` puts `%`
   between a name that ends in a digit and the serial number.
   - Rejected: a separator in every name. The suite's expected types are written as the
     program's name (`foo`) and matched against the internal one (`foo8`) by the rule
     "same root, then digits"; a separator everywhere would have broken every such test.
   - The serial number lives for the whole process, so a harness test would depend on
     what ran before it. The checks are therefore in a file of their own,
     `tests/check-fresh-type.scm`, run in a fresh process after each of the two files
     (groups `check-fresh-type-4-3`, `check-fresh-type-4-4`).
4. **`throw` (`src/8-5print.scm`, `src/8-5.scm`, §4.1.4).** `cps-of-throw-exp` tests the
   value expression, and its helpers wrap the generated name in `var-exp`. The original
   and the copy were run side by side on five programs: the original converted only the
   one with two simple operands and stopped with an error on the other four; the copy
   converts all five. The agent read the five terms and found each correct (the value is
   computed first, then the continuation, and the continuation in force is dropped)
   before recording them as five tests in group `lang8-5print`. Both systems number the
   generated names alike here, which matters because that file compares with `equal?`.
   - Left alone: the same three procedures in `src/8-4.scm`. Its grammar's `throw`
     production is commented out, so they cannot be reached and no test could show a
     fix.
   - `8-5.scm` has the same fix and no harness; its tests are
     `tasks/add-tests-for-the-files-that-have-none.md`.
5. **`2-3-4.scm` (§4.1.5)** became three files, one per representation of environments:
   `src/2-3-4-list-ribs.scm`, `src/2-3-4-vector-ribs.scm`, `src/2-3-4-lexical.scm`
   (decided by William Emerison Six <billsix@gmail.com>, 2026-11-28, "go with your
   recommendations", over leaving it whole with a comment). The definitions are the
   authors'; each file repeats `empty-env`, and `rib-find-position` where needed.
   `tests/check-2-3-4.scm` has 15 checks, group `check-2-3-4`, which replaces the copy's
   `load:2-3-2.scm,2-3-4.scm` group. `make diff-upstream` now also lists a file of
   `upstream/` that the copy lacks ("absent").

## Result

`make test`, each system: 961 tests in 40 groups, 875 compared, 86 skipped, none
incorrect. `make test-upstream`: unchanged, 820 in 37 groups.

## Where the detail is

Each change, with what the original did, is in
`tasks/reference/changes-from-upstream.md`, which also has the table of which lines of
`2-3-4.scm` went to which file.
