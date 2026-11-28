# Copy the authors' code into `src/` and `tests/`, so it can be edited while `upstream/` stays as imported

**Status:** proposed — needs go-ahead
**Priority:** 2 (five other tasks depend on it)
**Difficulty:** 3
**Created:** 2026-11-28 (William Emerison Six <billsix@gmail.com>: "make a task to make a copy of the source
code so that upstream stays the same. maybe 'src', 'tests', etc. Then, we can edit the code as we see fit.
I know I will still need to ask upstream copyright holders. I will deal with that later.")
**Source:** tasks/review/2026/11/28/repo-review.md §1.2, §2.1, §4.1, §4.2, §6.1 F1, F3
**Next:** the five tasks listed under "What waits on this task".

## BLUF

Copy the authors' Scheme files from `upstream/` into two new folders, `src/` (the infrastructure and the
chapter files) and `tests/` (the test harness, the test suite and the driver), byte for byte, and point the
gate, the two prompts and the documents at the copy. `upstream/` stays exactly as imported and is still
never edited; the copy is where the defects the 2026-11-28 review found get fixed, in later tasks. Done
means `make test` runs the copy and passes with the same counts as today (820 test lines in 37 groups under
Chez Scheme and under Gambit), `make test-upstream` runs the untouched original the same way, and a
document lists every difference between the two (none yet, at the end of this task).

## Context

**Read first:** `CLAUDE.md`; `tasks/reference/upstream-infrastructure.md` (what loads what);
`tasks/reference/chez-scheme-notes.md` and `tasks/reference/gambit-scheme-notes.md` (what the two init
files do); the record `tasks/review/2026/11/28/repo-review.md` §4 and §6 for why a copy is wanted.

**Why a copy.** The review found five defects in the authors' code that give wrong answers, nine that give
wrong or missing error messages, and a test harness that drops 15 of its 162 tests. The maintainer's
decision (2026-11-28): keep `upstream/` as the unmodified record of what the authors published, and edit a
copy.

**Licence.** The authors state no licence (`tasks/reference/upstream-code-licence.md`). An edited copy is a
modified version of their code, which adds to what the maintainer will ask them; he has said he will deal
with that later (`tasks/decide-how-to-handle-the-missing-upstream-licence.md`). This task adds no `LICENSE`
file and no claim of rights. Each folder's origin is stated in `CLAUDE.md` and `README.md`.

**The state of the code today.** Everything that names the folder: `chez/init.scm` line 12 and
`gambit/init.scm` line 13 (`(current-directory "upstream")`), `chez/init.scm`'s load of
`upstream/chez-init.scm`, comments in the two `run-group.scm` files and in `entrypoint/test.sh`. The book's
files load each other by relative name with the current directory at `upstream/`: `all-tests.scm` loads
chapter files (`(load "3-5.scm")`), `6-top.scm` loads the other `6-*.scm` files, and the authors' init
files load the five infrastructure files.

## The layout

| Folder | Files | Count |
|---|---|---|
| `src/` | `r5rs.scm`, `sllgen.scm`, `define-datatype.scm`, and the chapter files `1.scm` to `8-5set.scm` | 46 |
| `tests/` | `test-harness.scm`, `test-suite.scm`, `all-tests.scm` | 3 |
| not copied | the authors' five init files (`chez-init.scm`, `larceny-init.scm`, `pltscheme-init.scm`, `scheme48-init.scm`, `scm-init.scm`), `README`, `index.html` | 7 |

- **The current directory stays the chapter files' folder** (`src/`), so no `load` inside a copied file
  needs changing: `all-tests.scm` is loaded as `../tests/all-tests.scm` and its `(load "3-5.scm")` still
  resolves. Confirm this under both systems before relying on it (Gambit's loader is this repository's
  own, in `gambit/init.scm`).
- **The authors' init files are not copied** because this repository has its own. `chez/init.scm` loads
  `upstream/chez-init.scm` today; it takes over what that file does (keep Chez's `printf` and `pretty-print`,
  load `r5rs.scm`, set the three pretty-printers, bind `eopl:error-stop`, load the other four files), as
  `gambit/init.scm` already does for Gambit.
- **Which tree a run uses** is one setting read by both init files, both `run-group.scm` files and
  `entrypoint/test.sh` (an environment variable, default the copy). `make test`, `make scheme` and
  `make gambit` use the copy; `make test-upstream` runs the same gate on `upstream/`. `make test-upstream`
  is a target of its own and not part of `make test`: `upstream/` never changes, so it needs running only
  when the image's Scheme systems change.
- **`expected-output/test7-6.txt`** serves both trees until a change to `src/7-6.scm` alters the output;
  the task that makes that change gives the upstream run a file of its own.

## Plan

1. **Copy, byte for byte.** `cp` the 49 files; check each with `cmp` against its original; stage `src/`
   and `tests/` by path. Keep this as a unit with no other change in it, so that the first commit of the
   copy equals the authors' text and every later edit shows as a diff against it.
2. **Point this repository's files at the copy:** the tree setting, `chez/init.scm` taking over the
   authors' init lines, the loads of `../tests/…`, `make test-upstream`. No copied file is edited in this
   task unless a load cannot be made to resolve otherwise; if one is, it is the first entry of the
   differences document.
3. **Gate:** `make test` and `make test-upstream` both pass, each "820 tests in 37 groups" under each
   system. `make scheme` and `make gambit` reach a prompt where `(load "3-5.scm") (run-all)` works.
4. **A check of the differences:** `tools/diff-against-upstream.sh`, which prints, for each copied file,
   whether it is the same as its original, and exits 0 either way (a report, not a gate). Its output at the
   end of this task: 49 files, all the same.
5. **Documents:**
   - `tasks/reference/changes-from-upstream.md` (new): one entry per departure of `src/` or `tests/` from
     `upstream/`, with the file, what changed, why, and the review section. Empty at the end of this task.
     It is what the maintainer sends the authors if he writes to them.
   - `CLAUDE.md`: the layout; the rule that `upstream/` is not edited and `src/`, `tests/` are; that a
     change to a copied file gets an entry in the differences document and a test.
   - `README.md`: the two folders and their origin.
   - The reference documents say "paths are under `upstream/`" and cite its line numbers. Leave those
     citations: they stay true of `upstream/`. Add one line to each saying so, and that `src/` is cited by
     procedure name once a file there has changed.
   - Two stale comments the review found: `entrypoint/02-install-schemes.sh` line 6 ("next task") and the
     header of `entrypoint/test.sh` ("`8-5.scm`, which has no top-level entry"; it has `run` and
     `test-all`).

## Rules for the copy, from this task on

- `upstream/` is not edited, by anyone, for any reason.
- A change to a file in `src/` or `tests/` comes with a test that fails before it and passes after, an
  entry in `tasks/reference/changes-from-upstream.md`, and a run of the gate under both systems.
- Comments in a changed file describe what the code does now. What it did before is in the differences
  document and in git.
- The book's prose is still not copied into the repository.

## What waits on this task

In suggested order:

1. `tasks/make-the-test-suite-run-every-test-it-writes.md`
2. `tasks/fix-the-defects-that-give-wrong-answers.md`
3. `tasks/add-tests-for-the-files-that-have-none.md`
4. `tasks/fix-the-wrong-and-missing-error-messages.md`
5. `tasks/readme-table-of-what-to-type-per-chapter.md`

## Decisions (2026-11-28)

- **Fix the defects in a copy; keep `upstream/` as imported** (William Emerison Six
  <billsix@gmail.com>). The review's question offered three
  ways to handle the defects: record them only; record them and add checks that pin today's behaviour so
  a change is noticed (the agent's recommendation); or also write to the authors. He chose none of the
  three and asked for an editable copy, which makes the pinning checks unnecessary: a defect gets a test
  and a fix.
- **The layout is `src/` and `tests/`**, his suggestion ("maybe 'src', 'tests', etc."). The agent chose
  what goes where: the three infrastructure files sit with the chapter files in `src/` because the chapter
  files load nothing without them, and `tests/` holds only what exists to test.
- **The authors' init files are not copied**, the agent's choice: three of the five are for systems the
  image does not carry, and this repository's `chez/` and `gambit/` folders already do that job.
- **`make test-upstream` stays out of `make test`**, the agent's choice: the original cannot change, so
  running it on every gate doubles the time to learn nothing new.
- **Asking the copyright holders comes later**, his decision, made knowing the copy adds to what must be
  asked.

## Open questions

None. Say so before the go-ahead if another split of the folders is wanted.
