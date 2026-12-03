# Check the number of arguments in procedure calls, in the interpreters of chapters 3 to 5

**Status:** proposed — needs go-ahead

**Priority:** 6

**Difficulty:** 3

**Created:** 2026-11-28, split from
`tasks/archive/2026/11/28/fix-the-wrong-and-missing-error-messages.md`, whose other
seven defects are fixed.

**Source:** tasks/review/2026/11/28/repo-review.md §4.2.7 F1

## BLUF

The interpreters of chapters 3 to 5 do not check that a procedure is called with as many
arguments as it has parameters: in `src/3-5.scm`, `(proc(x) x 1 2)` gives 1, and too few
arguments end in an error of the Scheme system (`list-ref` or `vector-ref`) that the
test harness cannot catch. Only `src/3-9.scm` checks. Done means each of those
interpreters reports the mismatch through `eopl:error`, with tests that failed before
the change, and the gate passes under both systems.

## Context

**Decided (William Emerison Six <billsix@gmail.com>, 2026-11-28):** add the checks, as a
task of its own. The earlier decision the same day had a condition (add them unless the
book sets the check as an exercise, and ask him first). Asked, he answered "make it a
follow up task", which settles it: the checks are wanted whatever the book leaves to the
reader, and the copy is this repository's to correct.

**Read first:** `tasks/reference/changes-from-upstream.md` (how a change to the copy is
recorded); `src/3-9.scm`, `apply-procval`, for the check the authors wrote themselves
("wrong number of arguments to procedure"); `tests/added-tests.scm` for where the tests
go.

## Plan

1. Tests first, in `tests/added-tests.scm`, group `lang3-5` (which the files of chapters
   3, 5 and 7 include): a call with one argument too many and one with one too few, each
   expecting `error`. Run the gate: the first gives a wrong value and the second ends
   its group.
2. Add the check where each interpreter applies a closure: `apply-procval` or its
   equivalent in `src/3-5.scm`, `src/3-6-basis.scm`, `src/3-7.scm`, the three
   `src/3-8*.scm` files, `src/4-2.scm`, `src/4-3.scm`, `src/4-4.scm` and `src/5-3.scm`
   (method calls there too). The chapter 7 interpreters run the same test group, so the
   tests will show whether they need it as well.
3. Gate under both systems; an entry per file in
   `tasks/reference/changes-from-upstream.md`.

## Open questions

None.
