# Fix the defects in the book's code that give a wrong or missing error message

**Status:** proposed — needs go-ahead
**Priority:** 5
**Difficulty:** 5
**Created:** 2026-11-28 (William Emerison Six <billsix@gmail.com>: "absolutely, write tasks for work after we
have copied the code to our folders")
**Source:** tasks/review/2026/11/28/repo-review.md §4.2 F1
**Depends on:** `tasks/archive/2026/11/28/copy-the-authors-code-into-editable-folders.md`; after
`tasks/archive/2026/11/28/make-the-test-suite-run-every-test-it-writes.md` (which takes §4.2.8) and
`tasks/archive/2026/11/28/fix-the-defects-that-give-wrong-answers.md`.

## BLUF

The 2026-11-28 review found nine places where the authors' code, given a bad program or an unusual one,
reports the wrong error, fails while reporting, or reports nothing. One of the nine
(`equal-up-to-gensyms?`) belongs to the test-suite task; this task fixes the other eight in `src/`, each
with a test first. Done means eight tests exist and pass under both systems, the gate passes, and each fix
is in `tasks/reference/changes-from-upstream.md`.

## Context

**Read first:** the record's §4.2, which gives the lines and the program for each.

**The eight** (line numbers are `upstream/`'s):

| § | Where | Today | Wanted |
|---|---|---|---|
| 4.2.1 | `7-6.scm:164-178` | a renamed rule variable can capture a variable of the goal; `used-syms` is never checked against the goal's names and never reset, so the same query can answer differently on a second asking | fresh names checked against the goal's; the list reset per query |
| 4.2.2 | `7-4.scm:287` | `try 1 handle 2` ends in "variable handler-val is not bound" | the interpreter's own message, through `eopl:error` |
| 4.2.3 | `6-interp.scm:118-119` | the failed-cast message has two `~s` and no arguments, so the report fails in `car` | pass the two values |
| 4.2.4 | `7-3.scm:279` | "not a procedure" prints the register `proc`, which holds the previous run's closure | print the value that was applied |
| 4.2.5 | `3-9.scm:177`, `:209`, `:283`, `:332`; `8-4danvy.scm:216` | call `error`, which the harness cannot catch | `eopl:error` |
| 4.2.6 | `8-4.scm:137` and the same place in the other chapter 8 converters | a generated name can equal one of the program's: `proc(k1) (k1 3)` converts to a form that binds `k1` twice | generated names that no program identifier can equal, or a check against the program's names |
| 4.2.7 | procedure application in chapters 3 to 5 (only `3-9.scm:330` checks) | `(proc(x) x 1 2)` gives 1 in `3-5.scm`; too few arguments give a raw `list-ref` or `vector-ref` error | an `eopl:error` naming the procedure's parameter count and the number of arguments (see Decisions) |
| 4.2.9 | `define-datatype.scm:524`, `:621`, `:680` | the file's self-test, `define-datatype:test-all`, stops at its fourth example and cannot start once `all-tests.scm` has replaced `do-all-tests` | the self-test runs to its end, as a gate group of its own |

## Plan

Per defect: the test first (expected outcome `error` where the fix is a caught error; recorded output where
the fix is an answer, as for §4.2.1), then the fix, then the gate under both systems, then the entry in the
differences document. §4.2.1 changes the output of `7-6.scm` only if a name changes; if it does, record the
copy's output anew in `expected-output/copy/test7-6.txt` (`expected-output/upstream/test7-6.txt` stays for
`make test-upstream`).

## Decisions

- **Add an arity check to every interpreter of chapters 3 to 5, unless the book leaves it to the reader as
  an exercise** (William Emerison Six <billsix@gmail.com>, 2026-11-28: "go with your recommendations"; the recommendation was conditional in that way, and the alternative was to leave
  the interpreters as they are and record the limit). The agent cannot read the book. Before starting this
  defect, ask the maintainer once whether the book's text sets the check as an exercise; with no word from
  him that it does, add the check. Do the other seven defects first, so this question holds up nothing.

## Open questions

None before the go-ahead; the one check with the maintainer is in Decisions.
