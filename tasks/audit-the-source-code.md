# Audit the book's source code, once it runs

**Status:** proposed — needs go-ahead
**Priority:** 4
**Difficulty:** 5
**Created:** 2026-11-28 (William Emerison Six <billsix@gmail.com>: "make a second task, for after that's
done, to do a full repo audit of the source code")
**Follows:** `tasks/archive/2026/11/28/run-the-code-in-a-scheme-container.md` and
`tasks/archive/2026/11/28/support-gambit-scheme.md`, both done 2026-11-28: `make test` runs all of the code
under Chez Scheme and Gambit Scheme.

## BLUF

Read all of the code in `upstream/` (56 files, about 19,000 lines) and everything the container task
added, and write down what is there, what runs, what does not, and what the documents get wrong. The
output is a dated, frozen review record under `tasks/review/<YYYY>/<MM>/<DD>/repo-review.md`, plus the
reference documents a reader needs to find their way around the code. Done means the record exists, each
of its findings is either fixed in this repository's own files or has a task, and `CLAUDE.md` points at
the record.

## How the task came about (2026-11-28)

Asked for together with the container task, to be done after it. One question was put to the maintainer
(what to do with a defect found in the authors' code) and answered: "if that happens, let me know, we will
figure it out then". The licence, first listed here as something for the audit to establish, was researched
the same day and has its own reference document and task.

## Context

**Read first:**

- `CLAUDE.md`, `upstream/README`, `tasks/reference/upstream-code-licence.md`,
  `tasks/reference/chez-scheme-notes.md` and `tasks/reference/gambit-scheme-notes.md`. The last two already
  hold some of what this audit is to establish (the load order chapter 2 needs, the files without tests,
  the seven names that collide with Chez's primitives); start from them and do not redo that work.
- The method: the `/audit-repo deep` command and `repo-review-conventions.md` in
  github.com/billsix/runClaudeInContainer (the dimensions, the record's layout, why the record is never
  edited afterwards). This repository is small enough that the main thread can read every file itself;
  readers fanned out per chapter are optional, and the maintainer's rule on subagent cost applies.

**What an audit of this repository has to settle that a usual one does not:**

- **`upstream/` is not edited.** A finding in the authors' code is recorded, with the file and the form it
  is in; it is not fixed there, and not fixed elsewhere either. Tell the maintainer when one is found
  (William Emerison Six <billsix@gmail.com>, 2026-11-28: "if that happens, let me know, we will figure it
  out then").
- **The code is the book's.** Record only titles, section numbers, page numbers and summaries in the
  agent's own words; never copy the book's text or exercises into the repository.

## What to look at

1. **Inventory:** every file, what it defines, what it needs loaded first, and which chapter and section it
   belongs to. `upstream/README` gives the outline; check it against the files (for example, `8-5.scm` is in
   the tree and is not in `all-tests.scm`'s `do-all-tests`, and its banner calls it "eight-4.scm").
2. **What runs:** already known for Chez Scheme and Gambit (`make test`: 37 groups, 820 tests, all pass).
   The image carries eight more Scheme systems; try the suite on those that can take the code, as a
   portability check, and record what each needs. Separate a failure that is
   the Scheme system's from one that is the code's.
3. **The infrastructure:** `sllgen.scm` (the scanner and parser generator), `define-datatype.scm` (the
   macros), `test-harness.scm`: how each works, at the level a reader needs before changing or extending
   anything, written as reference documents under `tasks/reference/`.
4. **Portability:** every place the code steps outside R5RS or depends on a system's behaviour (the order
   of evaluation of arguments, `eval`, case sensitivity of symbols, `load` and macro visibility, the names
   the init files redefine), and what Chez Scheme does at each.
5. **Coverage of the book by the tests:** which chapter files have tests in `test-suite.scm` and which
   have none (`1.scm` and the chapter 2 files are not in `do-all-tests`).
6. **The repository's own files:** the `Dockerfile`, `Makefile`, scripts and any init file from the
   first task, against the maintainer's container template and shell-script conventions; and `CLAUDE.md`
   and `README.md` against what the audit found to be true.
7. **Licence:** `tasks/reference/upstream-code-licence.md` records what was found on 2026-11-28 (no licence
   stated anywhere); what to do about it is `tasks/decide-how-to-handle-the-missing-upstream-licence.md`.
   While reading every file, note any notice that search missed, and update the reference document.

## Plan

1. Run `make test` and confirm it passes.
2. Read `upstream/` in dependency order: `r5rs.scm`, `define-datatype.scm`, `sllgen.scm`, the test
   harness, then the chapter files in order.
3. Run every test group and record the results.
4. Write the review record; write or update the reference documents; correct `CLAUDE.md` and `README.md`.
5. Propose a task for each finding that needs work, grouped by unit of work, and wait for the maintainer
   before writing them (`/findings-to-tasks`).

## Open questions

None. (Asked 2026-11-28: record a defect in the authors' code only, or also fix it in a copy? Answered: tell
the maintainer when it happens.)
