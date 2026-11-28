# Check the number of arguments in procedure calls, in the interpreters of chapters 3 to 5

**Status:** blocked
**Blocked on:** the maintainer's answer to one question: does the book set this check as an exercise?
**Recheck:** ask him; cleared when he answers yes or no.
**Priority:** 6
**Difficulty:** 3
**Created:** 2026-11-28, split from `tasks/archive/2026/11/28/fix-the-wrong-and-missing-error-messages.md`,
whose other seven defects are fixed.
**Source:** tasks/review/2026/11/28/repo-review.md §4.2.7 F1

## BLUF

The interpreters of chapters 3 to 5 do not check that a procedure is called with as many arguments as it
has parameters: in `src/3-5.scm`, `(proc(x) x 1 2)` gives 1, and too few arguments end in an error of the
Scheme system (`list-ref` or `vector-ref`) that the test harness cannot catch. Only `src/3-9.scm` checks.
Done means either each of those interpreters reports the mismatch through `eopl:error`, with a test, or
the limit is recorded as the book's intention and this task is closed without a change.

## Context

**Decided (William Emerison Six <billsix@gmail.com>, 2026-11-28, "go with your recommendations"):** add the check to every interpreter of
chapters 3 to 5 **unless the book leaves it to the reader as an exercise**. The agent cannot read the
book, and the decision told it to ask once before starting; the maintainer was away while the rest of the
batch ran, so this one defect was left out and waits here.

**Unverified, from the agent's memory of the book and not from the text:** the second edition may have an
exercise in chapter 3 asking the reader to make the interpreter report a call with the wrong number of
arguments. If it does, the unchecked call is what the book intends its code to do.

**Read first:** `tasks/reference/changes-from-upstream.md` (how a change to the copy is recorded);
`src/3-9.scm`, `apply-procval`, for the check the authors wrote themselves ("wrong number of arguments to
procedure"); `tests/added-tests.scm` for where the tests go.

## Plan, if the answer is "not an exercise"

1. Tests first, in `tests/added-tests.scm`, group `lang3-5` (which the files of chapters 3, 5 and 7
   include): a call with one argument too many and one with one too few, each expecting `error`. Run the
   gate: the first gives a wrong value and the second ends its group.
2. Add the check where each interpreter applies a closure: `apply-procval` or its equivalent in
   `src/3-5.scm`, `src/3-6-basis.scm`, `src/3-7.scm`, the three `src/3-8*.scm` files, `src/4-2.scm`,
   `src/4-3.scm`, `src/4-4.scm` and `src/5-3.scm` (method calls there too). The chapter 7 interpreters run
   the same test group, so the tests will show whether they need it as well.
3. Gate under both systems; an entry per file in `tasks/reference/changes-from-upstream.md`.

## Open questions

1. Does the book set "report a call with the wrong number of arguments" as an exercise for the
   interpreters of chapter 3? (yes: close this task and record the limit; no: add the checks)
