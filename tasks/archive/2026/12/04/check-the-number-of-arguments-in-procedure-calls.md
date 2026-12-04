# Check the number of arguments in procedure calls, in the interpreters of chapters 3 to 5

**Created:** 2026-11-28, split from
`tasks/archive/2026/11/28/fix-the-wrong-and-missing-error-messages.md`, whose other
seven defects are fixed. **Done:** 2026-12-04, overnight batch, branch
`overnight-2026-12-04` (go-ahead: William Emerison Six <billsix@gmail.com>, 2026-12-04).

**Source:** tasks/review/2026/11/28/repo-review.md §4.2.7 F1

## What was wrong

The interpreters of chapters 3 to 5 do not check that a procedure is called with as many
arguments as it has parameters: in `src/3-5.scm`, `(proc(x) x 1 2)` gives 1, and too few
arguments end in an error of the Scheme system (`list-ref` or `vector-ref`) that the
test harness cannot catch. Only `src/3-9.scm` checks.

## Context

**Decided (William Emerison Six <billsix@gmail.com>, 2026-11-28):** add the checks, as a
task of its own. The earlier decision the same day had a condition (add them unless the
book sets the check as an exercise, and ask him first). Asked, he answered "make it a
follow up task", which settles it: the checks are wanted whatever the book leaves to the
reader, and the copy is this repository's to correct.

## What was done

- **The check** of `src/3-9.scm` (`apply-procval`: "wrong number of arguments to
  procedure ~s", through `eopl:error`) is now in `apply-procval` of `3-5`, `3-6-basis`,
  `3-7`, the three `3-8*`, `4-2`, `4-3`, `4-4`, `5-3`, `6-interp`, `7-1`, `7-2a`,
  `7-2b`, `7-3` (the register machine: the check wraps its three register assignments),
  `7-4` and `7-5`; and the same check, "wrong number of arguments to method ~s", in
  `apply-method` of `5-4-1` to `5-4-4`.
- **Beyond the plan's list:** the chapter 7 interpreters (they run group `lang3-5`, as
  the plan expected), and chapters 4 and 6. Their type checkers reject such a call, but
  their groups also run every program unchecked through `run`; the book's own test of
  this, `wrong-no-of-args`, is marked `'dontrun`. `6-interp`'s `apply-method` was left
  as it is: no test reaches it.
- **Tests, in `tests/added-tests.scm`:** an argument too many and one too few, each
  expecting an error, in groups `lang3-5`, `oop` (a method) and `lang4-2` (typed, both
  the type and the value an error). Each failed before its fix: run under Chez without
  the change, the chapter 3, 5 and 7 groups, then the chapter 4 groups, then (with only
  the methods unfixed) the chapter 5 groups stopped with an error.
- **Gate:** `entrypoint/test.sh` under Chez and under Gambit, through `make shell-exec`:
  1165 tests in 40 groups, 1079 compared, 86 skipped, no failure, on both.
- `tasks/reference/changes-from-upstream.md` has the two entries (procedures; methods)
  and the tests; `CLAUDE.md` has the new counts and drops this task from the open list.

## Open questions

None.
