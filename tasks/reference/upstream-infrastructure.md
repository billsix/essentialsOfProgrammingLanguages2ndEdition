# The book's infrastructure: `sllgen.scm`, `define-datatype.scm`, the test harness

**Reference document.** How the three pieces every chapter file depends on work, at the
level needed before changing an init file, the gate, or adding a test of this
repository's own. All paths are under `upstream/`, which is not edited. Written
2026-11-28 from a full read of the files (the review
`tasks/review/2026/11/28/repo-review.md` holds the defects found on the way; a few that
change how to use the code are repeated here).

> Line numbers and paths here are those of `upstream/`. The copy in `src/` and `tests/`
> has the same files; once a file there has been changed
> (`tasks/reference/changes-from-upstream.md`), cite it by procedure name, not by these
> line numbers.

## `sllgen.scm`: the scanner and LL(1) parser generator (2,310 lines)

**Entry points (lines 44-161).** All take `(scanner-spec grammar)` except the last.

| Procedure | Returns |
| -- | -- |
| `sllgen:make-string-parser` | string to tree; errors "Symbols left over" unless the next token is the end marker |
| `sllgen:make-string-scanner` | string to list of tokens (`sllgen:make-stream-scanner` is the stream form) |
| `sllgen:make-stream-parser` | character stream to a lazy stream of trees |
| `sllgen:make-rep-loop prompt eval-fn stream-parser` | a thunk that reads standard input and writes `(eval-fn tree)` |
| `sllgen:make-define-datatypes` | nothing; it builds `define-datatype` forms and defines them with `(eval form (interaction-environment))` (line 100) |
| `sllgen:list-define-datatypes`, `sllgen:show-define-datatypes` | those forms, returned or pretty-printed |

**Scanner specification.** A list of `(class-name (regexp …) action)`. A regexp is a
string, a character, one of `letter digit whitespace any`, `(not char)`, `(or r …)`,
`(concat r …)` or `(arbno r)`. The actions are `skip`, `symbol`, `number`, `string` (and
the older spellings `make-symbol`, `make-number`, `make-string`, which `3-9.scm` still
uses). Every string literal in the grammar becomes a token class of its own, placed in
front.

**Scanning.** All classes run in parallel; the longest match wins, and a tie goes to the
first action in `sllgen:action-preference-list` (line 1251: strings, then symbols, then
numbers, then skip), so a keyword beats an identifier of the same length. A token is
`(class datum line)`; a location is a line number only.

> Gotcha, in `upstream/` only: the scanner stops without an error at the first character
> that starts no token, and the parser then sees end of input.
> `(run "+(1,2) @ junk ((")` gives 3. (Review §4.1.1.) In the copy it is an error: "No
> token begins with the character #@ on line 1".

**Grammar.** A list of `(lhs (rhs-item …) variant-name)`; the first `lhs` is the start
symbol. An rhs-item is a string (a keyword; no field), a symbol (a non-terminal if some
production has it as `lhs`, otherwise a token class), `(arbno item …)` or
`(separated-list item … separator)`.

**Pipeline (`sllgen:make-parser`).**

1. `sllgen:grammar-check-syntax`.
2. `sllgen:eliminate-arbnos-from-productions`: each `arbno` becomes a generated
   non-terminal with an `(emit-list)` production and a `(goto nt)` production; a
   `separated-list` becomes three.
3. `sllgen:first-table` and `sllgen:follow-table`, computed as fixpoints.
4. `sllgen:productions->parsing-table`: per non-terminal, a list of
   `(steering-items action …)` with the actions `(term c)`, `(string s)`,
   `(non-term n)`, `(arbno n count)`, `(goto n)`, `(emit-list)`, `(reduce name)`.
5. `sllgen:check-table`, which reports "Grammar not LL(1): Shift conflict detected for
   class …".

**Parsing.** `sllgen:find-production` picks the alternative whose steering items hold
the token's class (or its datum, for a keyword); `sllgen:apply-actions` interprets the
actions in continuation-passing style with one token of lookahead.

**The tree.** `(reduce name)` builds `(cons name fields)`
(`sllgen:generic-node-constructor`, lines 1933-1938). The parser never calls the
datatype's constructors: it builds the list that is `define-datatype`'s representation,
so no field predicate runs on a parsed tree.

**Generated datatypes.** One `define-datatype nt nt?` per non-terminal and one variant
per production. A field's predicate is `nt?` for a non-terminal,
`symbol?`/`string?`/`number?` by the token class's action, wrapped in `(list-of …)` per
`arbno` level. Field names are generated, and their numbering depends on the system's
order of evaluation.

**Errors.** `sllgen:error` (line 2123) prints "Error reported by sllgen during <phase>:"
and calls `eopl:error-stop`. Phases: `parser-generation`, `scanner-generation`,
`scanning`, `parsing`, `defining-datatypes`.

## `define-datatype.scm`: `define-datatype` and `cases` (735 lines)

Both are `syntax-rules` macros, so a system must keep a macro defined in one loaded file
visible in the next (`tasks/reference/gambit-scheme-notes.md` for the one system here
that does not).

**`(define-datatype T T? (V (field pred?) …) …)`** expands (line 321) into:

- a call that registers the type and its variants and checks them (names that are not
  symbols, a repeated variant, a variant another type owns);
- `T`, bound to a description of the variants;
- `T?`: true of a pair whose `car` is one of the variant names;
- one constructor per variant, which checks the argument count and each
  `(pred? argument)` ("Bad f field (pred? v) ==> #f.") and returns the list
  `(V argument …)`.

**A value** is therefore the list `(V field …)`, and `T?` looks only at its first
element.

**`(cases T expression clause …)`** expands (line 380) into a check of the clauses, the
`T?` test, and an `eq?` chain on the `car` that applies `(lambda (field …) body)` to the
`cdr`. The clause check (missing, duplicated or unknown variants, wrong field count,
`else` not last) runs **each time the `cases` is evaluated**, not at expansion.

**Helpers the chapter files use:** `list-of` (line 427; `2-2-1.scm` redefines it),
`always?`.

**State:** the registry of types and variants (line 79) persists across loads;
`define-datatype:reset-registries` clears it.

## `test-harness.scm` and `test-suite.scm`

**Storage.** One global list, `all-tests`. A test is `(name group program outcomes)`.
`(add-test! group name program answer)` stores one outcome;
`(add-typed-test! group name program type answer)` stores the answer and the type.

> Gotcha, in `upstream/` only: a test is keyed on its **name alone**, and a later test
> with the same name replaces the earlier one whatever its group. `test-suite.scm`
> writes 162 tests and 147 remain; group `oop` keeps 8 of its 17. (Review §6.1.) The
> copy keys a test on group and name and stores all 162.

**Groups.** Eighteen: `lang3-1`, `lang3-5`, `lang3-6`, `lang3-7`, `lang3-8ref`,
`lang3-8name`, `lang3-8need`, `lang3-9`, `lang4-2`, `lang4-3`, `lang4-4`, `lang6`,
`oop`, `lang7-4`, `lang7-5`, `lang8-4`, `lang8-5print`, `lang8-5set`.

**Drivers live in the chapter files, not the harness.** Each chapter file defines
`run-all`, `check-all` or `cps-all` (`6-top.scm` also `interpret-all` and
`translate-all`) as `(run-experiment experiment selector groups all-tests)`, naming the
groups its language includes, and defines the comparison `equal-external-reps?`:
`equal?` in most files, `equal-up-to-gensyms?` where the answer holds generated names,
and a constant `#t` in `upstream/8-4danvy.scm` (the copy compares up to generated names,
against a group of its own, `lang8-4danvy`).

**What `run-experiment` prints, per test in a selected group:** "test: NAME" and the
program; then either "test skipped" (the expected outcome is the symbol `dontrun`) or
"correct outcome: X", "actual outcome:", the value, and "correct" or "incorrect" on a
line of its own. At the end, "no bugs found" or "incorrect answers on tests: (…)". The
gate (`entrypoint/test.sh`) counts the "test: " and "incorrect" lines.

**`host:value-or-error`**, from this repository's init files and not the book's, calls a
procedure and gives its value, or `error` if the Scheme system itself raised an error. A
check that must survive such an error uses it (`tests/check-define-datatype.scm`).

**An expected error** is the outcome `error`. `safely-run-experiment-on-program` swaps
`eopl:error-stop` for an escape (under `dynamic-wind`), so any `eopl:error` or
`sllgen:error` yields `error`, a parse error included. An error raised by the Scheme
system itself is not caught and ends the run.

**`stop-after-first?`** (default true): after "incorrect" the harness calls the real
`eopl:error-stop`. This repository's init files set it to false.

**`(run-test experiment name)`** runs one test by name. In the copy a name two groups
use is refused, and `(run-test-in-group experiment group name)` says which.

**`equal-up-to-gensyms?`** compares two answers up to the numbers at the end of
generated names, renamed consistently. In `upstream/` it calls two equal booleans or
strings different (review §4.2.8); the copy compares them.

## What this repository adds in `tests/`

- **`added-tests.scm`**: more tests in the book's harness (`add-test!`), loaded after
  `test-suite.scm` by both init files. Put a new test of a program in one of the book's
  languages here, not in `test-suite.scm`, so the authors' tests and this repository's
  stay apart.
- **`check.scm`**: `(check 'name expected (lambda () expression))` for a test that is a
  Scheme expression (the chapter 1 and 2 files and the harness define procedures, not
  languages). It prints the harness's lines, so the gate counts both kinds alike; an
  `eopl:error` inside the expression gives the value `error`.
- **`added-groups.scm`**: one procedure per group of checks (`check-harness`, …), each
  loading `check.scm` and a file of checks. Both `run-group.scm` files load it after
  `all-tests.scm`; the gate's list of groups is in `entrypoint/test.sh`.

**Which group procedure of `all-tests.scm` loads what:**

| Procedure | Files | Drivers | Test groups |
| -- | -- | -- | -- |
| `test3-5` | `3-5.scm` | `run-all` | lang3-1, lang3-5 |
| `test3-6-1`, `-2`, `-3` | `3-6-basis.scm` + `3-6-letrec{1,2,3}.scm` | `run-all` | lang3-1, 3-5, 3-6 |
| `test3-7` | `3-7.scm` | `run-all` | those + lang3-7 |
| `test3-8-1`, `-2`, `-3` | `3-8name.scm`, `3-8need.scm`, `3-8ref.scm` | `run-all` | those + the file's own group |
| `test3-9` | `3-9.scm` | `run-all` | lang3-9 |
| `test4-2`, `test4-3`, `test4-4` | `4-2.scm`, `4-3.scm`, `4-4.scm` | `run-all`, `check-all` | lang4-2; + 4-3; + 4-4 |
| `test5-1` to `test5-4` | `5-3.scm` + `5-4-{1,2,3,4}.scm` | `run-all` | lang3-5, 3-6, 3-7, oop |
| `test6` | `6-top.scm` (loads the other `6-*.scm`) | `interpret-all`, `check-all`, `translate-all` | lang4-2, lang6 |
| `test7-1` | `7-1.scm` | `run-all` | lang3-5, 3-6 |
| `test7-2a`, `test7-2b`, `test7-3` | the file of that name | `run-all` | lang3-5, 3-6, 3-7 |
| `test7-4` | `7-4.scm` | `run-all` | those + lang7-4 |
| `test7-5` | `7-5.scm` | `run-all` | those + lang7-5 |
| `test7-6` | `7-6.scm` | the file's own `run-all`, which only prints | none |
| `test8-4`, `test8-4danvy` | the file of that name | `cps-all` | lang8-4 |
| `test8-5print` | `8-5print.scm` | `cps-all` | lang8-4, lang8-5print |
| `test8-5set` | `8-5set.scm` | `cps-all` | lang8-5set |

## The authors' init files

All load `r5rs.scm`, `sllgen.scm`, `define-datatype.scm`, `test-harness.scm`,
`test-suite.scm`, in that order. `r5rs.scm` leaves `eopl:error-stop` bound to a string
and the three pretty-printers (`sllgen:pretty-print`, `eopl:pretty-print`,
`define-datatype:pretty-print`) to `write` plus a newline; it copies the printer by
value, so an init file must set all three.

| File | Pretty-printers | `eopl:error-stop` |
| -- | -- | -- |
| `chez-init.scm` | all three, Chez's | `break` |
| `larceny-init.scm` | only `sllgen:pretty-print` | `break` |
| `pltscheme-init.scm` | all three | not set (it defines `sllgen:error-stop`, which nothing reads) |
| `scm-init.scm` | all three | not set |
| `scheme48-init.scm` | none | not set |
