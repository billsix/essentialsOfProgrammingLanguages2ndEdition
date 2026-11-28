# Fix the five defects in the book's code that give wrong answers

**Status:** proposed — needs go-ahead
**Priority:** 3
**Difficulty:** 5
**Created:** 2026-11-28 (William Emerison Six <billsix@gmail.com>: "absolutely, write tasks for work after we
have copied the code to our folders")
**Source:** tasks/review/2026/11/28/repo-review.md §4.1, §6.6 F1
**Depends on:** `tasks/archive/2026/11/28/copy-the-authors-code-into-editable-folders.md`; do
`tasks/archive/2026/11/28/make-the-test-suite-run-every-test-it-writes.md` first, so the new tests go into a harness that
keeps them.

## BLUF

The 2026-11-28 review found five places where the authors' code returns a wrong answer without an error.
Fix each in `src/`, with a test written first that fails on today's code. Done means the five tests exist
and pass under Chez Scheme and Gambit, the rest of the gate still passes, and each fix has an entry in
`tasks/reference/changes-from-upstream.md`.

## Context

**Read first:** the record's §4.1, which has for each defect the lines, the program that shows it and the
answer it gives today; `tasks/reference/upstream-infrastructure.md` for the scanner.

**The five** (line numbers are `upstream/`'s):

| § | Where | Today | Wanted |
|---|---|---|---|
| 4.1.1 | `sllgen.scm:1478-1481`, `process-buffer` | the scanner treats a character that starts no token as end of input: `(run "+(1,2) @ junk ((")` gives 3 | an `sllgen:error` in phase `scanning` naming the character and line |
| 4.1.2 | `6-interp.scm:102-112`, `apply-method-indexed-exp` | a translated method call evaluates its arguments twice: a program with a side effect in an argument gives 2 interpreted and 3 translated | use the `args` already bound at line 104 |
| 4.1.3 | `4-3.scm:278-286`, `4-4.scm:239-247`, `fresh-type` | name plus counter collides (`a1`+1 and `a`+11 are both `a11`), so one abstract type is accepted as another | a name that cannot collide (a separator no identifier of the language holds, or the counter alone as the identity) |
| 4.1.4 | `8-5print.scm:324-354`, `8-5.scm:276-306`, `cps-of-throw-exp` | `throw` with a non-simple operand stops with "can't call cps-of-simple-exp on non-simple expression" | the corrected version at `8-5set.scm:333-361`; also remove the dead copy at `8-4.scm:318-348` or leave it with a reason |
| 4.1.5 | `2-3-4.scm:44-46` | the file's third `extend-env` builds a bare vector that its `apply-env` (line 32) cannot read | split the file in three, one per representation (see Decisions) |

## Plan

For each defect, in the order above:

1. Write the test from the record's program, in `tests/`, in the group of the chapter it belongs to (a new
   group where none fits, such as for the scanner). Run it and see it fail the way the record says.
2. Fix the code in `src/`. Keep the change as small as the defect.
3. Run the whole gate under both systems. The scanner is shared by every language, so read the result of
   4.1.1 with care: a test program in `tests/test-suite.scm` that has trailing junk and passed only because
   the junk was dropped will now fail. That is a defect in the test; fix the test and note it.
4. Add the entry to `tasks/reference/changes-from-upstream.md`.

Then update `tasks/reference/upstream-file-inventory.md` (the row for `2-3-4.scm`), the gotcha about the
scanner in `tasks/reference/upstream-infrastructure.md`, and `CLAUDE.md` where it says the defects are
recorded and not fixed.

## Decisions

- **`2-3-4.scm` is split into three files, one per representation of environments, each usable on its
  own** (William Emerison Six <billsix@gmail.com>, 2026-11-28: "go with your recommendations"; the alternative was to leave it whole with a comment and a test). The file holds three
  representations one after another, each redefining the last, so after a whole load only
  `apply-env-lexical` works. Name the three files for the representation each holds, keep each needing
  `2-3-2.scm` first if it does today, and record in `tasks/reference/changes-from-upstream.md` which lines
  of the original went to which file. `upstream/2-3-4.scm` stays whole.

## Open questions

None.
