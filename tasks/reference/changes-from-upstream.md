# Every difference between the copy (`src/`, `tests/`) and the authors' files (`upstream/`)

**Reference document.** `upstream/` holds the authors' files as imported and is never
edited. `src/` and `tests/` hold a copy this repository edits (made 2026-11-28, byte for
byte). This document lists every place the copy departs from the original, with the
reason, so that a reader comparing the code with the book knows what is not the
authors', and so that the authors can be shown exactly what was changed. Keep it
complete: a change to a file in `src/` or `tests/` is not finished until it has an entry
here.

**To see the differences themselves:** `make diff-upstream` lists each file of the copy
as same, changed or new; `bash tools/diff-against-upstream.sh -u` adds a unified diff of
each changed file.

**Section numbers** (§4.1.1 and the like) are those of the review that found the defect,
`tasks/review/2026/11/28/repo-review.md`.

## Files not copied

The authors' five init files (`chez-init.scm`, `larceny-init.scm`, `pltscheme-init.scm`,
`scheme48-init.scm`, `scm-init.scm`), `README` and `index.html`. This repository's
`chez/init.scm` and `gambit/init.scm` do the init files' job for both trees.

## A file of `upstream/` that the copy holds as three

**`2-3-4.scm`** is in the copy as `src/2-3-4-list-ribs.scm`, `src/2-3-4-vector-ribs.scm`
and `src/2-3-4-lexical.scm`. The original holds three representations of environments
one after another, each redefining the one before, so that after a whole load
`extend-env` builds what `apply-env` cannot read and only `apply-env-lexical` works.
Each file of the copy is usable on its own. The definitions are the authors', unchanged;
what was added is a banner and a comment per file, and `empty-env` and
`rib-find-position` repeated where a file needs them. The first two files need
`2-3-2.scm` loaded first, as the original does; the third needs nothing. (§4.1.5;
decided by William Emerison Six <billsix@gmail.com>, 2026-11-28, over leaving the file
whole with a comment.)

| Original lines of `upstream/2-3-4.scm` | Now in |
| -- | -- |
| 4-6 (`empty-env`) | all three |
| 8-10 (`extend-env`), 12-22 (`apply-env`) | `2-3-4-list-ribs.scm` |
| 24 (`rib-find-position`) | `2-3-4-list-ribs.scm`, `2-3-4-vector-ribs.scm` |
| 28-30 (`extend-env`), 32-42 (`apply-env`) | `2-3-4-vector-ribs.scm` |
| 44-46 (`extend-env`), 48-57 (`apply-env-lexical`) | `2-3-4-lexical.scm` |

## Changed files

### `src/sllgen.scm`

- **A character that begins no token is an error** (`process-buffer` in
  `sllgen:scanner-outer-loop`): "No token begins with the character #@ on line 1",
  reported through `sllgen:error` in phase `scanning`. The original took an empty buffer
  to mean the end of the input, so the scanner stopped without a word at the first such
  character and the parser saw a shorter program: `(run "+(1,2) @ junk ((")` gave 3.
  Every language of the book shares the scanner. (§4.1.1)

### `src/3-5.scm`, `src/3-6-basis.scm`, `src/3-7.scm`, `src/3-8name.scm`, `src/3-8need.scm`, `src/3-8ref.scm`, `src/4-2.scm`, `src/4-3.scm`, `src/4-4.scm`, `src/5-3.scm`, `src/6-interp.scm`, `src/7-1.scm`, `src/7-2a.scm`, `src/7-2b.scm`, `src/7-3.scm`, `src/7-4.scm`, `src/7-5.scm`

- **A procedure called with the wrong number of arguments is reported**
  (`apply-procval`): "wrong number of arguments to procedure (x)", through `eopl:error`,
  the check and message `src/3-9.scm` has in the original. Without it, extra arguments
  were dropped (`(proc (x) x 1 2)` gave 1) and too few ended in the Scheme system's
  `list-ref` or `vector-ref` error, which the harness cannot catch. In `7-3.scm`, the
  register machine, the check wraps the three register assignments. The typed languages
  of chapters 4 and 6 need it too: their type checker rejects such a call, but their
  groups also run each program unchecked, and the book's own test of it
  (`wrong-no-of-args`) is marked not to run. (§4.2.7 F1)

### `src/5-4-1.scm`, `src/5-4-2.scm`, `src/5-4-3.scm`, `src/5-4-4.scm`

- **A method called with the wrong number of arguments is reported** (`apply-method`):
  "wrong number of arguments to method (x)", the same check. (§4.2.7 F1)

### `src/6-interp.scm`

- **The message for a cast that fails names the class and the object** (`cast-exp` in
  `eval-expression`). The original's message had two `~s` and no arguments, so reporting
  the error failed in `car`, an error of the Scheme system that the harness cannot
  catch. (§4.2.3)

- **A translated method call evaluates its arguments once** (`apply-method-indexed-exp`
  in `eval-expression`). The original bound the evaluated arguments to `args`, did not
  use it, and evaluated the operands a second time, so a side effect in an argument
  happened twice in a translated program and once in an interpreted one. (§4.1.2)

### `src/4-3.scm`, `src/4-4.scm`

- **Two abstract types never share an internal name** (`fresh-type`). The name is the
  program's name for the type followed by a serial number; the original joined them
  directly, so `a1` with number 1 and `a` with number 11 were both `a11`, and a value of
  one type was accepted as the other. A name that ends in a digit now gets `%` before
  the number, a character no identifier of the language can hold. Names that do not end
  in a digit are formed as before, so the suite's expected types still match. (§4.1.3)

### `src/7-6.scm`

- **A name made for a rule's variable differs from every variable of the query, and
  names start afresh for each query** (`used-syms`, the new `start-query!`,
  `fresh-id/instantiate`, both definitions of `solve-terms`). The original kept the
  names it had made in a variable private to `fresh-id/instantiate`, never looked at the
  query's own variables, and never cleared the list. A query whose variables were named
  like renamed rule variables got wrong answers: asked for the ways to split a
  two-element list, with variables `x0` and `z0`, a fresh system gave one answer of the
  three, and gave all three when asked again. The file's own three examples are not
  affected, and their recorded output is unchanged. (§4.2.1; the review rated it a wrong
  message, and it is a wrong answer.)

### `src/7-4.scm`

- **A handler that is not a procedure is reported** ("Exception handler not a procedure:
  2"). The original named a variable that does not exist, `handler-val`, in the message,
  so the report was the Scheme system's "variable handler-val is not bound". (§4.2.2)

### `src/7-3.scm`

- **"Attempt to apply non-procedure" names the value that was applied**
  (`eval-rands-cont`). The original printed the machine's `proc` register, which still
  held the procedure of the previous call. (§4.2.4)

### `src/3-9.scm`, `src/8-4danvy.scm`

- **Errors are reported with `eopl:error`**, four in `3-9.scm` and one in
  `8-4danvy.scm`. The original called `error`, which is not in R5RS and which the
  harness cannot catch, so a test expecting one of these errors would have ended its
  group. (§4.2.5)

### `src/8-4.scm`, `src/8-4danvy.scm`, `src/8-5.scm`, `src/8-5print.scm`, `src/8-5set.scm`

- **A generated name differs from every identifier of the program being converted** (new
  in each file: `reserved-names`, `reserve-names!`, `first-unreserved-name`,
  `identifiers-of-string`, and a `gensymbol` that passes over reserved names; `cps`, or
  `run` in `8-5.scm`, calls `reserve-names!` first). The continuation variable `k-id` is
  chosen per program: the first of `k1`, `k2`, … that the program does not use. The
  original always used `k1` and numbered the rest from 1, so `(k1 3)` converted to
  `(lambda (k1) (k1 3 k1))`, taking the program's `k1` for the continuation. A program
  that uses no such name converts to the same term as before, with one exception: a name
  generated with the prefix `k` inside a term (only `throw` with a value that is not
  simple does this) no longer repeats `k1`. (§4.2.6)

### `src/define-datatype.scm`

- **The file's own examples can be run**: the third example named a predicate that does
  not exist (`blist?` for `define-datatype:test:blist?`), and the procedure that walks
  the examples was called `do-all-tests`, the name `all-tests.scm` gives its own driver;
  it is now `define-datatype:do-all-tests`. (§4.2.9)

### `src/8-5print.scm`, `src/8-5.scm`

- **`throw` works when its value or its continuation is not a simple expression**
  (`cps-of-throw-exp` and its two helpers). The original tested the continuation where
  it meant the value, and built a `throw-exp` from a bare symbol where an expression was
  needed, so every such `throw` stopped with an error. The correction follows
  `8-5set.scm`, which the authors had already put right. (§4.1.4)
- **Left as it is:** `src/8-4.scm` holds the same three procedures, with the same fault.
  They cannot be reached there, because the `throw` production of that file's grammar is
  commented out, so no test can show a fix.

### `tests/test-harness.scm`

- **A test is known by its group and its name** (`add-to-all-tests!`). The original
  keyed a test on its name alone, so a later test of the same name replaced an earlier
  one in another group: of the 162 tests `test-suite.scm` writes, 147 were stored, and
  nine of chapter 5's 17 object tests never ran. All 162 are now stored. (§6.1)
- **`run-test` reports a name that no test has, or that two groups use**, through
  `eopl:error`; the new `run-test-in-group` takes the group as well, and the new helper
  `tests-named` lists the tests of a name. The original took the first test of the name,
  and failed in `list-ref` on an unknown one. (§6.1)
- **`equal-up-to-gensyms?` compares booleans, strings and characters**, which the
  original called different from themselves (`(equal-up-to-gensyms? #t #t)` was `#f`).
  (§4.2.8)
- **`analyze-symbols` matches a symbol made only of digits with itself alone.** The
  original matched any two such symbols. The old body is now
  `analyze-symbols-with-roots`. (§4.2.8)

### `tests/test-suite.scm`

- **The second of two `lang8-4` tests named `cps-8` is now `cps-8-letrec`.** The two are
  different programs; under one name the second replaced the first. (§6.1)

### `src/8-4danvy.scm`

- **`equal-external-reps?` is `equal-up-to-gensyms?`**, and `cps-all` runs group
  `lang8-4danvy`. The original compared with a procedure that returned `#t` whatever the
  answer ("check only for completion, sorry"), against the answers of `lang8-4`, which
  are `8-4.scm`'s terms and not this converter's. (§6.2)

## New files

- **`tests/added-tests.scm`**: tests this repository adds to the book's suite, in the
  book's harness. Group `lang8-4danvy`: the nine programs of `lang8-4` with the one-pass
  converter's own terms as answers, each read and found to be a correct conversion
  before it was recorded.
- **`tests/check.scm`**: `check`, which compares the value of a Scheme expression with
  an expected value and prints what the harness prints for a test. The harness itself
  runs only programs of the book's languages.
- **`tests/added-groups.scm`**: the group procedures for this repository's checks,
  beside those of `all-tests.scm`.
- **`tests/check-harness.scm`**: 22 checks of how the harness stores, looks up and
  compares tests.
- **`tests/check-fresh-type.scm`**: three checks that abstract types keep apart, run
  after `4-3.scm` and again after `4-4.scm`.
- **`tests/check-2-3-4.scm`**: 15 checks of the three environment representations.
- **`tests/check-1.scm`, `tests/check-2-2.scm`, `tests/check-2-3.scm`,
  `tests/check-2-4.scm`**: 74 checks of the chapter 1 and 2 files, which the book's
  suite does not test. The expected values were worked out from the definitions, not
  copied from a run.
- **`tests/check-8-5.scm`**: 16 checks of `8-5.scm`, which the book's driver leaves out:
  the nine programs of group `lang8-4` against that group's own answers, five of
  `throw`, and the two examples with `letcc` in the file itself.
- **In `tests/added-tests.scm`:** two tests of the scanner and two of a procedure called
  with an argument too many or too few in group `lang3-5`; two of the same for a method
  in group `oop` and two in group `lang4-2`; one of the method call and one of a failing
  cast in group `lang6`; five of `throw` in group `lang8-5print`; three of generated
  names in each of `lang8-4`, `lang8-4danvy` and `lang8-5set`; one of a handler that is
  not a procedure in `lang7-4`; four of the statement language's errors in `lang3-9`.
- **`tests/check-7-6.scm`**: five checks that a query's answers do not depend on its
  variables' names or on earlier queries.
- **`tests/check-7-3.scm`**: two checks, judged by recorded output, which holds the
  error message.
- **`tests/check-define-datatype.scm`**: 23 checks, one per example
  `define-datatype.scm` carries for itself: the five uses give a value and the 18
  misuses are refused.

## Changes that are not in a copied file

- **`chez/init.scm` and `gambit/init.scm` define `host:value-or-error`**, which calls a
  procedure and returns its value, or the symbol `error` if the Scheme system raised an
  error. R5RS has no way to catch one; some of `define-datatype.scm`'s misuse examples
  are refused by the system and not by `define-datatype`.
- **`test3-9` is judged by its recorded output** (`expected-output/copy/test3-9.txt`).
  `run` in `3-9.scm` returns `#t` whatever the program printed and the suite's five
  tests expect `#t`, so the harness's verdict says nothing; the gate compares everything
  the group prints, the printed values included. `src/3-9.scm` is unchanged. (§6.3)
