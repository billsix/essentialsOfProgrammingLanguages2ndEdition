# Make the test suite run every test it writes, and compare every answer

**Done:** 2026-11-28

**Created:** 2026-11-28 (William Emerison Six <billsix@gmail.com>: "absolutely, write
tasks for work after we have copied the code to our folders")

**Source:** tasks/review/2026/11/28/repo-review.md §2.3, §4.2, §5.1, §6.1, §6.2, §6.3,
§6.4 F1, F4

**Followed:** `tasks/archive/2026/11/28/copy-the-authors-code-into-editable-folders.md`.

## Why

The review of 2026-11-28 found that the book's test harness dropped 15 of its 162 tests
before any run, that two groups could not fail on a wrong answer, and that the
comparison used for generated names called two equal booleans different. "820 tests
pass" meant 734 compared answers, some of them compared with nothing.

## What was done, in order

1. **A test is keyed on its group and its name** (`add-to-all-tests!` in
   `tests/test-harness.scm`). The two `lang8-4` tests both named `cps-8` are different
   programs, so the second became `cps-8-letrec`. All 162 tests are stored. `run-test`
   now refuses a name two groups use and names the groups; `run-test-in-group` takes the
   group.
2. **The 15 recovered tests ran for the first time here, and all pass** under both
   systems, in every chapter file that includes them: the nine inheritance and self
   tests of chapter 5 against its four implementations, the five typed tests of chapter
   6, and the second `cps-8`. The gate's count of test lines went from 820 to 874 with
   no wrong answer, so the step raised no new finding.
3. **`equal-up-to-gensyms?`** compares booleans, strings and characters, and a symbol
   made only of digits matches itself alone. The four files that compare with it
   (`4-3.scm`, `4-4.scm`, `8-4.scm`, `8-5set.scm`) still pass.
4. **`8-4danvy.scm` has a real comparison.** Its nine answers were first compared, up to
   generated names, with those of group `lang8-4`: all nine differed, because the
   one-pass converter builds a different term for the same program (it names each
   continuation with a `let` and wraps a continuation variable in a `lambda`). So it got
   a group of its own, `lang8-4danvy` in the new `tests/added-tests.scm`: the same nine
   programs with the converter's own terms as answers. The agent read each term against
   its program and found each a correct conversion before recording it. The numbering of
   generated names differs between Chez Scheme and Gambit; the comparison up to
   generated names absorbs that.
5. **`test3-9` is judged by recorded output**, `expected-output/copy/test3-9.txt`, the
   same under both systems. `src/3-9.scm` was left alone: making `run` return what was
   printed would have changed the book's interpreter for the sake of the test, and the
   gate already had the recorded-output mechanism.
6. **Expected errors:** the mechanism is unchanged (any `eopl:error` satisfies an
   expected `error`). The gate now counts such tests per group and in total, so the
   weaker answers are visible. A check of which error was left out of this task.
7. **`entrypoint/test.sh`** prints, per group and in total, the tests started, the
   answers compared, the tests skipped and the tests that expect only an error, and
   fails a harness group in which nothing was compared. Recorded output moved to a
   folder per tree (`expected-output/copy/`, `expected-output/upstream/`), since the
   copy's changes can change what a group prints.
8. **A form for tests that are Scheme expressions**, `check` in the new
   `tests/check.scm`, with group procedures in `tests/added-groups.scm`. The harness
   changes of steps 1 and 3 needed tests, and the harness only runs programs of the
   book's languages. `tests/check-harness.scm` has 22 checks, in the gate as the group
   `check-harness`.

## Proof that the changes do something

- `tests/check-harness.scm` against the authors' harness (the edited file set aside for
  one run): six checks failed and the run then stopped in `list-ref`, where the old
  `run-test` met an unknown name. Against the edited harness all 22 pass.
- `8-4danvy.scm` with `cps` replaced by a procedure returning a wrong term: nine of nine
  "incorrect" (before the change: nine "correct").
- `test3-9` with one program's `+` changed to `-`: its output differs from the recorded
  file at the printed value.

## Result

`make test`, each system: 896 tests in 38 groups, 810 compared (97 of them expect only
an error), 86 skipped, none incorrect. `make test-upstream`: 820 tests in 37 groups, 734
compared, 86 skipped, as before.

## Where the detail is

Every change to a copied file is in `tasks/reference/changes-from-upstream.md`. What
this repository adds in `tests/` and how to use it is in
`tasks/reference/upstream-infrastructure.md` ("What this repository adds in `tests/`").
