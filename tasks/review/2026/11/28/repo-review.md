# Repository review — 2026-11-28

**What this is:** a deep, read-only review of the whole repository: the authors' code in `upstream/` (56
files, 19,049 lines), this repository's own files, its documents and its tasks. Requested by William
Emerison Six <billsix@gmail.com> on 2026-11-28 ("run the audit now"), as the task
`tasks/audit-the-source-code.md`.

**Snapshot warning:** this record is frozen. Re-check a finding against the tree before acting on it. It is
acted on through tasks that cite its sections, never by editing it.

**Baseline:** none; first review.

**The rule that governs every finding in `upstream/`:** the authors' files are not edited, and a defect in
them is told to the maintainer, not fixed or worked around (`CLAUDE.md`). Sections 4 and 6 therefore record
and propose nothing inside `upstream/`.

**Labels:** VERIFIED means the main thread ran or read the evidence itself; VERIFIED (reader) means a reader
ran it and showed the command and output, and the main thread did not repeat it; LEAD means read, not run.
The snippets are not kept in the repository; each finding gives the input, so it can be run again at
`make scheme`.

## Coverage

| # | Dimension | What was read | By |
|---|---|---|---|
| 1 | Docs ↔ docs | `CLAUDE.md`, `README.md`, the three `tasks/reference/` documents, in full | main thread |
| 2 | Docs ↔ code | every claim of those documents about a file, target or gate | main thread |
| 3 | Product content | the product is the authors' code plus the README; the README in full | main thread |
| 4 | Code quality | `upstream/`: every file in full, in three corpora (infrastructure and tests 5,600 lines; chapters 1 to 5, 6,040 lines; chapters 6 to 8, 7,400 lines). `chez/`, `gambit/` in full | three readers; main thread for `chez/`, `gambit/` and for re-running every HIGH |
| 5 | Generators and tools | `sllgen.scm` (the parser generator) in full; `entrypoint/test.sh` in full | reader; main thread |
| 6 | Tests | `test-harness.scm`, `test-suite.scm`, `all-tests.scm` in full; `make test` run on `main` at `ebb58b8` | reader; main thread |
| 7 | Proofs | N/A | |
| 8 | Build, container, CI | `Makefile`, `Dockerfile`, `.dockerignore`, `.gitignore`, `entrypoint/*.sh` in full; `shellcheck` run | main thread |
| 9 | Open-task backlog | the five open tasks; three of them (the research tasks) read at their header and BLUF only | main thread |
| 10 | Archive | both archived tasks in full | main thread |

Not covered: the code was not run under Scheme 48, Larceny, SCM or PLT Scheme 103, the systems the authors'
other init files are for (none is packaged for Fedora 45). The book itself was not consulted, so no finding
says whether the code matches the printed text.

## 1. Docs ↔ docs

- **1.1 `CLAUDE.md` lists one open task and one beside it; there are five.** "The open task" names only
  `tasks/audit-the-source-code.md`, and the licence task is named beside it. The three research tasks merged
  the same day (`tasks/research-source-code-for-the-schemer-books.md`, `tasks/research-source-code-for-sicp.md`,
  `tasks/research-source-code-for-paip.md`) are not mentioned. VERIFIED (`ls tasks/*.md`).
- **1.2 `entrypoint/02-install-schemes.sh` line 6 calls Gambit "this project's next task".** Gambit has been
  supported since the same day. VERIFIED.
- No contradiction was found between `CLAUDE.md`, `README.md` and the reference documents; they repeat the
  same counts (37 groups, 820 tests), which are discussed in §6.

## 2. Docs ↔ code

- **2.1 "`8-5.scm` has no top-level entry" is wrong.** It is said in `CLAUDE.md` ("Not in the README"),
  `tasks/reference/chez-scheme-notes.md` (§3), the header of `entrypoint/test.sh` and the archived container
  task. The file defines `run` (line 89: a program string to its converted form) and `test-all` (line 535:
  pretty-prints ten programs). What it lacks is `cps`, `cps-all` and any tie to the test harness. VERIFIED:
  after `(load "8-5.scm")`, `(run "(f (g x))")` gives `(lambda (k1) (g x (lambda (v2) (f v2 k1))))`.
- **2.2 `2-3-3.scm` also needs `2-3-2.scm`; the documents name only `2-3-4.scm`.** `upstream/2-3-3.scm:27`
  calls `list-find-position`, which only `2-3-2.scm` defines. The gate's group `load:2-3-3.scm` passes
  because loading the file calls nothing. VERIFIED: loaded alone, `(apply-env (extend-env '(x y) '(1 2)
  (empty-env)) 'y)` gives "variable list-find-position is not bound".
- **2.3 "820 tests" needs a gloss.** The number is the count of "test:" lines the harness prints across the
  27 groups. `test-suite.scm` holds 162 test forms, of which 147 survive loading (§6.1); they are run again
  by each chapter file whose language includes their group. Of the 820 lines, 86 print "test skipped" (the
  expected outcome is `dontrun`) and 734 are compared (VERIFIED (reader), one `do-all-tests` run). Nothing in
  the documents is false, but "820 tests pass" reads as 820 distinct checked tests.
- **2.4 "The other eight systems have not been given it"** (`CLAUDE.md`, the Chez notes) was true until this
  review, which gave it to them; results in §4.7.
- Every `make` target the README and `CLAUDE.md` name exists and does what they say; `make test` passed on
  `main` at `ebb58b8` (chez: 820 tests in 37 groups; gambit: the same). VERIFIED.

## 3. Product content

The README is commands-forward and correct. Its example (`(run "let f = proc (x) -(x,1) in (f 10)")` gives
9) was run for both systems when the container task was done. One gap for the reader the maintainer has in
mind (a student who should run code without typing it in): the README shows only chapter 3's `run`. The
entry points differ by chapter (`type-check` in chapter 4, `run` with classes in 5 and 6, `cps` in chapter
8, `test` in `7-6.scm`), and chapters 1 and 2 have no entry point at all, only definitions to call. A table
of "file, what to type" is in `tasks/reference/upstream-file-inventory.md`, written with this review; the
README does not link it yet.

## 4. Code quality: the authors' code

Paths in this section are under `upstream/`. Nothing here is fixed.

### 4.1 Defects that give a wrong answer (HIGH)

- **4.1.1 `sllgen.scm:1478-1481`: the scanner drops everything from the first character that starts no
  token, without an error.** `process-buffer` returns the empty stream when its buffer is empty, taking that
  to mean end of input; it is also the state when the next character matches no token class. VERIFIED: with
  `3-5.scm` loaded, `(run "+(1,2) @ junk ((")` gives 3. Every language of the book is affected, since all
  share the scanner; a program with a stray character after a complete expression runs as if the rest were
  absent.
- **4.1.2 `6-interp.scm:102-112`: a translated method call evaluates its arguments twice.** The
  `apply-method-indexed-exp` case binds `args` (line 104, never used) and evaluates `rands` again at line
  112. VERIFIED: with a class whose `bump()` increments a field and returns it, the program
  `begin send o id(send o bump()); send o bump() end` gives 2 under `(run p)` and 3 under
  `(eval-program (translate p))`. `translate-all` passes because no test has a side effect in a method
  argument.
- **4.1.3 `4-3.scm:278-286` and `4-4.scm:239-247`: two abstract types can get the same internal name.**
  `fresh-type` appends a counter to the user's name, so `a1` at counter 1 and `a` at counter 11 are both
  `a11`. VERIFIED in `4-3.scm`, fresh process: a program that declares `lettype a1 = int …`, nine dummy
  `lettype`s, then `lettype a = bool …` and passes an `a1` value where an `a` is wanted type-checks as `bool`
  and runs to 3; without the nine dummies it is rejected ("Types didn't match").
- **4.1.4 `8-5print.scm:324-354` and `8-5.scm:276-306`: `throw` works only when both operands are simple.**
  `cps-of-throw-exp` tests `cont-exp` where it means `value-exp`, and its helpers build a `throw-exp` from a
  bare symbol. VERIFIED by reading the code; VERIFIED (reader) by running: `letcc j in throw (f 1) to j`
  gives "can't call cps-of-simple-exp on non-simple expression". `8-5set.scm:333-361` has a corrected
  version. A dead copy of the wrong one is at `8-4.scm:318-348`.
- **4.1.5 `2-3-4.scm:44-46`: the file's last `extend-env` breaks its own `apply-env`.** The file holds three
  successive representations; the third `extend-env` builds a bare vector while `apply-env` (line 32) still
  expects a pair. VERIFIED: after loading, `(apply-env (extend-env '(x y) '(1 2) (empty-env)) 'y)` gives
  "#(1 2) is not a pair". Only `apply-env-lexical` works with the final definitions. This may be intended
  (three versions in one file, to be loaded piecewise); the file does not say.

### 4.2 Defects that give a wrong or missing error message (MEDIUM)

- **4.2.1 `7-6.scm:164-178`: renamed rule variables can capture a variable of the goal.** `used-syms` is
  never checked against the goal's own names and never reset. VERIFIED (reader): the same `append` query
  answers differently on its first and second asking when the goal uses the name `y0`. The file's own three
  examples are not affected (their recorded answers were checked by hand against the rules and are right).
- **4.2.2 `7-4.scm:287`: `handler-val` is unbound**, so `try 1 handle 2` ends in "variable handler-val is not
  bound" where a message of the interpreter's was meant. VERIFIED (reader).
- **4.2.3 `6-interp.scm:118-119`: the failed-cast message has two `~s` and no arguments**, so the report
  itself fails in `car`. VERIFIED (reader).
- **4.2.4 `7-3.scm:279`: the "not a procedure" message prints the register `proc`, which holds the previous
  run's closure.** VERIFIED (reader).
- **4.2.5 `3-9.scm:177`, `:209`, `:283`, `:332` and `8-4danvy.scm:216` call `error`, not `eopl:error`.** The
  harness catches only `eopl:error`, so a test that expected one of these errors would end the group.
  VERIFIED (reader); no current test expects one.
- **4.2.6 Generated names collide with the program's own in every chapter 8 converter** (`8-4.scm:137` and
  siblings): `proc(k1) (k1 3)` converts to a form that binds `k1` twice. VERIFIED (reader).
- **4.2.7 No arity check on procedure calls in chapters 3 to 5** (only `3-9.scm:330` checks):
  `(proc(x) x 1 2)` gives 1 in `3-5.scm`; too few arguments give a raw `list-ref` or `vector-ref` error the
  harness cannot catch. VERIFIED (reader).
- **4.2.8 `test-harness.scm:167-195`: `equal-up-to-gensyms?` says two equal booleans, or two equal strings,
  differ**, and says any two all-digit symbols are equal. VERIFIED: `(equal-up-to-gensyms? #t #t)` gives
  `#f`. It is the comparison `4-3.scm`, `4-4.scm`, `8-4.scm` and `8-5set.scm` use.
- **4.2.9 `define-datatype.scm:524`, `:621`, `:680`: the file's own self-test, `define-datatype:test-all`,
  stops at its fourth example** (an unbound `blist?`), and cannot start once `all-tests.scm` has replaced
  `do-all-tests`. VERIFIED (reader).

### 4.3 Sibling files that differ where they should agree

- `3-7.scm:35-69` has `set` and no `begin`, which its neighbours all have: `(run "begin 1; 2 end")` is a
  parse error there. VERIFIED (reader).
- `5-4-3.scm:24-37` and `5-4-4.scm:25-37` need a superclass declared before its subclass; `5-4-1.scm` and
  `5-4-2.scm` do not. VERIFIED (reader).
- `5-4-2.scm:78`, `5-4-3.scm:96` and `5-4-4.scm:124` replace `rib-find-position` of `5-3.scm` with a search
  from the end, so a duplicated `let` name gives 1 under `5-4-1` and 2 under the others, and `5-3.scm` must
  be loaded again before `5-4-1.scm` in one session. VERIFIED (reader).
- `2-2-1.scm:12` and `:26` define the datatype `s-list` twice; the first version's constructors remain bound
  and build values the second rejects. VERIFIED (reader).
- `7-2a.scm` against `7-2b.scm`: only the intended difference.

### 4.4 Global state a reader at the prompt will meet

The gate runs each group in a fresh process and never sees this; a student at one prompt does.

- `7-3.scm:92-98` defines globals named `exp`, `env`, `cont`, `rands`, `val`, `proc`, `args`. They stay bound
  for whatever is loaded next.
- After `8-5.scm` is loaded on top of another chapter 8 file, the earlier file's `cps` and `cps-all` are
  still bound and now mix two files. `8-5.scm`'s fresh-name counter cannot be reset: the same program gives
  `v2`, then `v3`. VERIFIED.
- `7-6.scm:165` `used-syms` only grows (cause of 4.2.1). `7-5.scm:176` `the-final-answer` keeps the previous
  run's value after a run that errors. `4-3.scm` and `4-4.scm` keep the type counter across runs (cause of
  4.1.3's dependence on history).
- The registry of `define-datatype` (`define-datatype.scm:79`) persists across loads, by design.

### 4.5 Dead code, stale comments, banners (LOW)

Listed in full in the readers' reports; the ones a reader of the code is most likely to trip on:

- Banners that do not name their file: the four `3-6-*.scm` files print "3-6.scm", "letrec1.scm",
  "letrec2.scm", "letrec3.scm"; `6-grammar.scm` prints "grammar.scm"; `6-interp.scm` prints "six-interp.scm";
  `8-5.scm` prints "eight-4.scm" (known).
- Code that fails if called: `3-6-letrec2.scm:61-64` (`close-proc-decl`, an undefined datatype);
  `8-4danvy.scm:493-503` (`test-all` calls an undefined `run`); `7-5.scm:119-161` (commented-out schedulers).
- Defined and never used, in many files: `difference`, `iota` in `3-5.scm`, `init-env` in `5-3.scm`, the set
  helpers in every `8-*.scm`, `expval?` in `7-2a.scm` and `7-2b.scm`.
- Duplicated definitions inside one file: `gensymbol` three or four times in each `8-*.scm`; `solve-terms`
  twice in `7-6.scm`; `class-name->super-name` twice in `6-interp.scm`; four names twice in `sllgen.scm`.
- Wrong name in an error message: `4-4.scm:334`, `4-3.scm:517`, `4-3.scm:382`, `4-4.scm:550`,
  `6-translator.scm:82`, `6-checker.scm:486`, `2-3-4.scm:51-53` (reports the depth minus one).
- `sllgen.scm:296` (the inner check of a `separated-list` is never applied) and `:1102-1116` (a `case` with
  no `else`, so a malformed regexp is accepted and fails later in `car`). VERIFIED (reader).
- `r5rs.scm:9`, `:18`: `eopl:printf` fails in `car` or `string-ref` on a call with too few arguments or a
  trailing `~`.
- `README`: does not list `8-5.scm`; lines 15-21 are out of order; the tested-systems list omits SCM, for
  which `scm-init.scm` exists. `pltscheme-init.scm:30` defines `sllgen:error-stop`, a name nothing reads
  (LEAD: PLT Scheme 103 was not available to run it).

### 4.6 Where the code steps outside R5RS

Collected in `tasks/reference/scheme-portability.md`, written with this review. In short: `eval` with
`(interaction-environment)` (how `sllgen:make-define-datatypes` defines the datatypes); macros that must
outlive `load`; top-level redefinition of names a system may bind (`iota`, `remove`, `subst`, `exp`, `remv`,
`environment`, `environment?`, `list-index`, `union`); `error`, `gensym`, `add1`, `(void)`; `make-vector`
with no fill; and results that depend on the order of evaluation of arguments (operands through `map` in
chapters 3, 5 and 6; fresh-name numbering in chapters 4 and 8).

### 4.7 The other eight Scheme systems (first trial)

Each was given a plain init (the five infrastructure loads, `eopl:error-stop` set to raise, `all-tests.scm`)
and the 28 groups of `all-tests.scm`, one process per group. VERIFIED, run by the main thread.

| System | Result | What it needed or where it stopped |
|---|---|---|
| Chicken 5.4.0 (`csi -q -b`) | all pass: 820 lines, none incorrect, 7.6 output as recorded | nothing |
| Gauche 0.9.12 (`gosh -I.`) | all pass, the same | `-I.`, since `load` searches a path |
| Guile 3.0.11 | all pass, the same | the init fed on standard input: `load` inside a file is relative to that file |
| Racket 9.3 (`plt-r5rs`) | 27 of 28 groups | `7-3.scm:92` defines `exp`, which is a constant there |
| Bigloo 4.7b (`bigloo -i`) | stops in the first group | `3-5.scm:220` defines `iota`, read-only there |
| Chibi 0.10.0 | stops loading `sllgen.scm` at line 2109 | "no expansion for: (define-datatype …)"; cause not looked into (LEAD) |
| Kawa 3.1.1 | stops in `define-datatype.scm` | reads `a:b` names as a lookup of `b` in `a` |
| SigScheme 0.9.5 | cannot run it | no `define-syntax` |

The three that pass did so without an init folder of their own; that is a lead for an easy third and
fourth supported system, not a decision.

### 4.8 This repository's Scheme files

`chez/init.scm`, `chez/run-group.scm`, `gambit/init.scm`, `gambit/run-group.scm` read in full: no defect
found. `run-group:split-at-commas` is duplicated between the two `run-group.scm` files (26 lines); they
cannot share a file without one more load, so this is noted, not proposed.

## 5. Generators and tools

- `sllgen.scm` is covered in §4.1.1 and §4.5; how it works is `tasks/reference/upstream-infrastructure.md`.
  One fact that changes how its output should be read: the parser never calls the datatype constructors. It
  builds the list `(variant field …)` directly (`sllgen:generic-node-constructor`, lines 1933-1938), which
  happens to be `define-datatype`'s representation, so no field predicate runs on a parsed tree.
- **5.1 `entrypoint/test.sh` can pass a group in which nothing was compared.** A harness group passes when
  it exits 0, printed at least one "test:" line and no "incorrect". A group whose every test printed "test
  skipped" would pass. No group is in that state today (LEAD; severity low).
- **5.2 The nine `load:` groups prove only that the forms evaluate** (§2.2 shows one that loads and cannot
  run). The header of `test.sh` says "passes when it loads without an error", which is accurate.

## 6. Tests

- **6.1 Fifteen of the suite's 162 tests are silently replaced before any runs.**
  `test-harness.scm:70` keys a test on its name alone, whatever its group, and a later test of the same
  name replaces the earlier one. VERIFIED: 162 `add-test!`/`add-typed-test!` forms in `test-suite.scm`; 147
  entries in `all-tests` after loading; group `oop` holds 8 (17 written), `lang6` holds 30 (35 written).
  Lost from `oop` to same-named `lang6` tests: `test-self-1`, `chris-1`, `for-book-1`, `odd-even-via-self`,
  `inherit-1`, `inherit-3`, `chris-2`, `for-book-2`, `sum-leaves`. So most of chapter 5's inheritance tests
  never run against the four chapter 5 implementations, although `make test` reports `test5-1` to `test5-4`
  as passing. Lost from `lang6`: the five typed versions of `create-empty-class`, `create-class-with-method`,
  `create-object`, `send-msg-1`, `send-msg-2`. One `lang8-4` test, `cps-8`, is written twice.
- **6.2 `test8-4danvy` cannot fail on an answer.** `8-4danvy.scm:24-26` defines the comparison to return
  `#t` always (its comment says "check only for completion, sorry"). VERIFIED by reading; VERIFIED (reader)
  by replacing `cps` with a procedure returning garbage: every test still printed "correct". Its 9 tests are
  among the 820.
- **6.3 `test3-9` cannot fail on an answer.** `run` in `3-9.scm` returns `#t` whatever was printed, and all
  five tests expect `#t` (the suite's own comment calls them useless).
- **6.4 An expected `error` passes on any `eopl:error`**, a parse error included; and by §4.1.1 a test
  program with trailing junk still passes.
- **6.5 No tests at all:** chapters 1 and 2, `8-5.scm`, and `7-6.scm` beyond the recorded output. A reader
  exercised chapters 1 and 2 by hand; they behave as their names promise on well-formed input, and 15 calls
  with their actual output are in `tasks/reference/upstream-file-inventory.md`.
- **6.6 Untested behaviour behind each HIGH of §4.1:** no test has a stray character, a side effect in a
  method argument, twelve `lettype`s, or a `throw` with a non-simple operand.

## 7. Proofs

N/A.

## 8. Build, container, CI

- The `Makefile`, `Dockerfile`, `.dockerignore` and scripts conform to the maintainer's container template:
  `PODMAN_RUN_FLAGS`, install scripts bind-mounted into `RUN`, no `-it` on batch targets, `shell-exec`,
  every script executable in the index (`git ls-files -s`). VERIFIED.
- **8.1 `shellcheck` reports two items, both intended:** SC2054 on the `groups=(…)` array of `test.sh` (the
  commas are inside group names such as `load:2-3-2.scm,2-3-4.scm`) and SC2016 on the SigScheme line of
  `scheme-versions.sh`. Neither carries a `# shellcheck disable` with its reason. LOW.
- **8.2 There is no CI workflow and no `format`/`lint` target.** For a repository whose own code is five
  shell scripts and four Scheme files this may be deliberate; recorded so the choice is explicit.
- **8.3 Every run target depends on `image`**, so a nested `make test` runs the build first (all steps
  cached here: the review's run took the cached path).
- `upstream/scm-init.scm` has CRLF line endings, alone among the 56 files; `upstream/index.html` is the
  authors' directory page. Both are as imported.

## 9. Open-task backlog

Ranked as the documents read (priority, then difficulty):

1. `tasks/audit-the-source-code.md` (4 / 5): this review is its steps 1 to 4; step 5 (tasks from the
   findings) waits for the maintainer.
2. `tasks/research-source-code-for-the-schemer-books.md` (5 / 3), `tasks/research-source-code-for-sicp.md`,
   `tasks/research-source-code-for-paip.md`: proposed, need a go-ahead. They concern other repositories and
   live here only because this is where they were asked for.
3. `tasks/decide-how-to-handle-the-missing-upstream-licence.md` (5 / 2 or 4): the maintainer's choice among
   four options. This review adds one fact to it: all three readers looked for a notice in every file and
   found none, which confirms `tasks/reference/upstream-code-licence.md`. Two attributions that document did
   not list: `3-9.scm:5-7` says the file is adapted from one by Will Clinger, and `scm-init.scm:1` carries an
   RCS id naming `leavens`.

No task is already done, overlapping or overturned.

## 10. Archive

Both archived tasks are done-records in one past-tense voice, cite no commit id, and every path they cite
exists. One statement in `tasks/archive/2026/11/28/run-the-code-in-a-scheme-container.md` is now known to be
wrong ("`8-5.scm` has no top-level entry", §2.1); the archive is history and is left as written.

## Suggested follow-ups

- [F1] **Required:** decide what to do with the defects in the authors' code, per the maintainer's standing
  word ("let me know, we will figure it out then") (§4.1, §4.2, §6.1). See open question 1.
- [F2] **Recommended:** correct this repository's documents where the review found them wrong or stale:
  `8-5.scm`'s entry points, `2-3-3.scm`'s need of `2-3-2.scm`, the gloss on "820 tests", the open-task list,
  the other eight systems, the "next task" comment (§1.1, §1.2, §2.1, §2.2, §2.3, §2.4). Done in the same
  sitting as this record, in the documents only; the comment in `entrypoint/02-install-schemes.sh` and the
  header of `entrypoint/test.sh` are left for a task.
- [F3] **Recommended:** load `2-3-3.scm` after `2-3-2.scm` in the gate, as `2-3-4.scm` already is, and fix
  the two script comments of F2 (§2.2, §1.2, §2.1). Matters when someone trusts the `load:` groups to show a
  file is usable.
- [F4] **Recommended:** give the gate checks of its own, outside `upstream/`, for what the book's suite does
  not check: recorded output for chapters 1 and 2 and for `8-5.scm`'s `test-all`, as `test7-6` has; and a
  report line saying how many of the "test:" lines were compared and how many skipped (§5.1, §6.2, §6.3,
  §6.5, §2.3). Matters before anyone relies on "make test passes" as evidence about those files.
- [F5] **Optional:** add Chicken, Gauche and Guile to the gate, since all three pass with no adjustment
  (§4.7). Matters only if a wider cross-check is wanted; costs gate time.
- [F6] **Optional:** a README table of what to type for each chapter, taken from
  `tasks/reference/upstream-file-inventory.md` (§3). Matters for the student-facing purpose the maintainer
  stated.
- [F7] **Optional:** `# shellcheck disable` lines with reasons for the two intended reports, and a decision
  on CI (§8.1, §8.2).
- [F8] **Optional:** find out why Chibi stops at `sllgen.scm:2109` (§4.7).

## Open questions for the maintainer

1. The authors' code has five defects that give wrong answers and nine that give wrong errors (§4.1, §4.2),
   and their test suite loses 15 tests to name clashes (§6.1). Which handling: (a) record only, as this
   review does; (b) record, and add checks of this repository's own that pin today's behaviour so a change
   is noticed; (c) also write to the authors, in the same message as the licence question if option 1 of
   the licence task is chosen? The reviewer recommends (b), and (c) if he writes to them anyway.
2. Should the gate grow from two Scheme systems to five (F5)? The reviewer recommends not yet: two systems
   that agree are enough until F4 is done.
3. May the reviewer write the tasks for F3, F4 and F6 (`proposed — needs go-ahead`)? Recommended: yes.
