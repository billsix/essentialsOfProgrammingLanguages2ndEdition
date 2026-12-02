# Fix the defects in the book's code that give a wrong or missing error message

**Done:** 2026-11-28, except one defect split off to
`tasks/check-the-number-of-arguments-in-procedure-calls.md`

**Created:** 2026-11-28 (William Emerison Six <billsix@gmail.com>: "absolutely, write
tasks for work after we have copied the code to our folders")

**Source:** tasks/review/2026/11/28/repo-review.md §4.2 F1

**Followed:** the four tasks archived beside this one on 2026-11-28 (the copy, the test
suite, the wrong answers, the untested files).

## Why

The review of 2026-11-28 found nine places where the authors' code reported the wrong
error, failed while reporting, or reported nothing. One (`equal-up-to-gensyms?`) was
fixed in the test-suite task. Seven are fixed here, in the copy. One waits for the
maintainer.

## What was done

Each defect was run against `upstream/` and against the copy with the same probe program
(`EOPL_TREE=upstream` and unset); the first column of results is the original's.

| § | File | Original | Copy |
| -- | -- | -- | -- |
| 4.2.1 | `src/7-6.scm` | a fresh system gave 1 of the 3 answers to a query with variables named `x0` and `z0`, and all 3 when asked again | 3 answers, each time |
| 4.2.2 | `src/7-4.scm` | `try 1 handle 2`: the Scheme system's "variable handler-val is not bound" | "Exception handler not a procedure: 2" |
| 4.2.3 | `src/6-interp.scm` | a failing cast: the report itself failed in `car` | "Can't cast object to type c2:" and the object |
| 4.2.4 | `src/7-3.scm` | `(3 4)` after another call: "Attempt to apply non-procedure" followed by the previous call's closure | "Attempt to apply non-procedure 3" |
| 4.2.5 | `src/3-9.scm`, `src/8-4danvy.scm` | `error`, which the harness cannot catch | `eopl:error` |
| 4.2.6 | the five chapter 8 converters | `(k1 3)` converted to `(lambda (k1) (k1 3 k1))` | `(lambda (k2) (k1 3 k2))` |
| 4.2.9 | `src/define-datatype.scm` | the file's own examples stopped at the third, and could not start once `all-tests.scm` was loaded | all 23 run and are judged |

Notes on the ones that took a decision:

- **§4.2.1 is a wrong answer, not a wrong message.** The review's reader had seen
  "answers differently on its first and second asking"; the probe showed the first
  asking loses two of three answers. The fix sets the list of names in use to the
  query's own variables at the start of each query (`start-query!`). The file's three
  examples print the same as before, so `expected-output/copy/test7-6.txt` did not
  change.
- **§4.2.6, generated names.** Two ways were open: names no identifier can equal (a
  character outside the identifier syntax), or passing over the program's own names. The
  first would have changed every generated name, and `8-5print.scm` compares its answers
  with `equal?`, so all twelve of the book's tests there would have needed new answers.
  The second leaves every existing answer as it was. The program's identifiers are read
  from its text with each file's own scanner (`just-scan`). The only existing answers
  that changed were two of this repository's own `throw` tests from the wrong-answers
  task, where an inner generated `k1` had repeated the continuation's name and is now
  `k2`.
- **§4.2.9, the datatype file's examples.** Making them run to the end needed more than
  the two repairs in the file: some of the 18 misuse examples are refused by the Scheme
  system itself (an unbound variable), which R5RS gives no way to catch. Each init file
  now defines `host:value-or-error` for that, and `tests/check-define-datatype.scm`
  judges every example: the five uses give a value and the 18 misuses are refused, under
  both systems.
- **§4.2.4** has no value the harness could compare, since the fix is the text of a
  message. Its group, `check-7-3`, is judged by recorded output, which holds the
  message.
- **§4.2.5 in `8-4danvy.scm`** has no test: the error is an internal check ("Only
  procedures are simple") that no program was found to reach.

## Left out: §4.2.7, calls with the wrong number of arguments

The decision (William Emerison Six <billsix@gmail.com>, 2026-11-28) was to add the check
unless the book sets it as an exercise, and to ask him once before starting. He was away
while this batch ran, so the defect has a task of its own, blocked on that one answer:
`tasks/check-the-number-of-arguments-in-procedure-calls.md`.

## Result

`make test`, each system: 1103 tests in 40 groups, 1017 compared, 86 skipped, none
incorrect. `make test-upstream`: unchanged. Each change is in
`tasks/reference/changes-from-upstream.md`.
