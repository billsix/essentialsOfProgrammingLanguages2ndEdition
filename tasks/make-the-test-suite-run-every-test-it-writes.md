# Make the test suite run every test it writes, and compare every answer

**Status:** proposed — needs go-ahead
**Priority:** 3
**Difficulty:** 4
**Created:** 2026-11-28 (William Emerison Six <billsix@gmail.com>: "absolutely, write tasks for work after we
have copied the code to our folders")
**Source:** tasks/review/2026/11/28/repo-review.md §2.3, §4.2, §5.1, §6.1, §6.2, §6.3, §6.4 F1, F4
**Depends on:** `tasks/archive/2026/11/28/copy-the-authors-code-into-editable-folders.md` (the edits are to `tests/` and
`src/`, which that task creates).

## BLUF

The book's test harness drops 15 of its 162 tests before any run, two of its groups cannot fail on a wrong
answer, and its comparison for generated names calls two equal booleans different. Fix those in the copy
(`tests/test-harness.scm`, `tests/test-suite.scm`, and the two chapter files whose comparison is at fault),
and make the gate report how many tests were compared and how many skipped. Done means all 162 written
tests are stored, every stored test that is not marked `dontrun` has its answer compared with something
that can differ, the gate prints compared and skipped counts per group, and both systems pass, or each new
failure is written down as a finding for the maintainer.

## Context

**Read first:** `tasks/reference/upstream-infrastructure.md` ("`test-harness.scm` and `test-suite.scm`");
the record's §6. Do this task before the two that fix defects: they add tests, and those tests should go
into a harness that keeps them.

**What is wrong, by the record's section** (line numbers are `upstream/`'s, equal to the copy's until it
is edited):

- **§6.1** `test-harness.scm:70` keys a test on its name alone, so a later test of the same name replaces
  the earlier one whatever its group. 147 of 162 survive. Group `oop` keeps 8 of 17: nine chapter 5 tests,
  mostly inheritance, lose to same-named `lang6` tests and never run against the four chapter 5 files.
  `lang6` loses five typed tests; `cps-8` of `lang8-4` is written twice.
- **§6.2** `8-4danvy.scm:24-26` defines the comparison as a constant `#t`.
- **§6.3** `run` in `3-9.scm` returns `#t` whatever the program printed, and its five tests expect `#t`.
- **§4.2.8** `test-harness.scm:167-195`: `(equal-up-to-gensyms? #t #t)` is `#f`; two equal strings differ;
  any two all-digit symbols are equal. `4-3.scm`, `4-4.scm`, `8-4.scm` and `8-5set.scm` compare with it.
- **§6.4** an expected `error` passes on any `eopl:error`, a parse error included.
- **§5.1** `entrypoint/test.sh` passes a harness group that printed a "test:" line and no "incorrect", so a
  group whose every test was skipped would pass.
- **§2.3** "820 tests" counts "test:" lines; 86 are skipped and 734 compared.

## Plan

1. **Key a test on group and name.** After the change, loading the suite stores 162 tests (161 if the two
   `cps-8` forms are the same test; read them and decide, renaming the second if they differ). `run-test`,
   which looks a test up by name alone, needs the group too or must report an ambiguous name.
2. **Run the gate and read what the 15 recovered tests do.** They have never run here. A recovered test
   that fails is a new finding about the authors' code: record it in this task, tell the maintainer, and
   leave the fix to `tasks/fix-the-defects-that-give-wrong-answers.md` unless it is a one-line matter.
3. **`equal-up-to-gensyms?`:** equal booleans and strings compare equal; two symbols match as generated
   names only when both have the shape of one. Check the four files that use it still pass.
4. **`8-4danvy.scm`:** compare the converted program with the expected one up to generated names. If the
   one-pass converter's output legitimately differs in shape from `8-4.scm`'s (which the shared `lang8-4`
   answers describe), record expected output for this file instead, as `test7-6` has.
5. **`3-9.scm`:** capture what each of the five programs prints and compare it with recorded output.
6. **Expected errors:** leave the mechanism; add to the report of each group the number of tests whose
   expected outcome was `error`, so a reader can see how many answers are of that weaker kind. A tighter
   check (which error) is not in this task.
7. **`entrypoint/test.sh`:** per group and in total, print compared and skipped counts next to the count of
   "test:" lines; fail a harness group in which nothing was compared.
8. **Documents:** an entry per change in `tasks/reference/changes-from-upstream.md`; the new counts in
   `CLAUDE.md` and `README.md` (both say 820 today); the two gotchas in
   `tasks/reference/upstream-infrastructure.md` reworded to say they are true of `upstream/` and fixed in
   the copy.

## Open questions

None before the go-ahead. Step 2 may raise some.
