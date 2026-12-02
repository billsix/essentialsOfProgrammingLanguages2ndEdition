# Audit the book's source code, once it runs

**Done:** 2026-11-28

**Created:** 2026-11-28 (William Emerison Six <billsix@gmail.com>: "make a second task,
for after that's done, to do a full repo audit of the source code")

**Followed:** `tasks/archive/2026/11/28/run-the-code-in-a-scheme-container.md` and
`tasks/archive/2026/11/28/support-gambit-scheme.md`.

## What was asked

A read of all of the code in `upstream/` (56 files, about 19,000 lines) and of this
repository's own files, written up as a dated, frozen review record, with the reference
documents a reader needs to find their way around the code, and a task for each finding
that needs work. One question was settled when the task was written: what to do on
finding a defect in the authors' code. The maintainer's answer was "if that happens, let
me know, we will figure it out then".

## What happened, in order (all 2026-11-28)

1. **Go-ahead.** The maintainer merged the container branch and the research-tasks
   branch, rebased, and said "read to double check. run the audit now". The rebased
   commit had the same content as the original and no document cited a commit id, so
   nothing needed repair.
2. **The gate first.** `make test` passed on the merged `main`: 820 test lines in 37
   groups under Chez Scheme and under Gambit.
3. **The read.** Three readers took `upstream/` in three corpora of 8,000 to 10,000
   lines (about 657,000 subagent tokens in all). The main thread read the repository's
   own files and re-ran every finding the readers rated highest; all reproduced.
4. **The other eight Scheme systems.** Each was given the suite once. The first attempt
   failed for three of them on the command line alone (Guile resolves `load` against the
   loading file, Gauche needs its load path set, Chibi has no `load` without an option);
   a second attempt with the command corrected gave the results in
   `tasks/reference/scheme-portability.md`.
5. **The record:** `tasks/review/2026/11/28/repo-review.md`. Its main findings:
   - five defects in the authors' code that give wrong answers (§4.1) and nine that give
     wrong or missing error messages (§4.2);
   - 15 of the suite's 162 tests replaced by name clashes before any run (§6.1), and two
     test groups that cannot fail on an answer (§6.2, §6.3), so "820 tests pass" means
     734 compared answers;
   - two statements in this repository's documents that were wrong, both written by the
     agent in the container task: that `8-5.scm` has no top-level entry (it has `run`
     and `test-all`), and that only `2-3-4.scm` needs `2-3-2.scm` (`2-3-3.scm` does too)
     (§2.1, §2.2).
6. **Documents.** New: `tasks/reference/upstream-infrastructure.md`,
   `tasks/reference/upstream-file-inventory.md`,
   `tasks/reference/scheme-portability.md`. Corrected: `CLAUDE.md`,
   `tasks/reference/chez-scheme-notes.md`, `tasks/reference/upstream-code-licence.md`
   (all three readers confirmed that no file carries a licence notice). Nothing in
   `upstream/` was changed.
7. **The defects were reported to the maintainer** with three questions; his answers are
   below.
8. **Six tasks were written** from the record and his answers, and two further questions
   those tasks raised were answered ("go with your recommendations").

## The maintainer's decisions (William Emerison Six <billsix@gmail.com>, 2026-11-28)

1. **Defects in the authors' code.** The question offered: record only; also add checks
   that pin today's behaviour (the agent's recommendation); or also write to the
   authors. He chose a fourth course: "make a task to make a copy of the source code so
   that upstream stays the same. maybe 'src', 'tests', etc. Then, we can edit the code
   as we see fit. I know I will still need to ask upstream copyright holders. I will
   deal with that later."
2. **Chicken, Gauche and Guile in the gate:** "not yet", as recommended.
3. **Tasks from the record's follow-ups:** "absolutely, write tasks for work after we
   have copied the code to our folders."
4. **The licence choice:** "we will deal with that later"
   (`tasks/decide-how-to-handle-the-missing-upstream-licence.md` stays open).
5. **`2-3-4.scm`**, which holds three environment representations of which only the last
   works after a whole load: split into three files in the copy, as recommended, over
   leaving it whole with a comment.
6. **Calls with the wrong number of arguments in chapters 3 to 5:** add a check to each
   interpreter unless the book sets it as an exercise, as recommended. The agent cannot
   read the book, so the task has it ask him once before that defect.

## The tasks written from the record

| Task | Record sections |
| -- | -- |
| `tasks/copy-the-authors-code-into-editable-folders.md` | F1, part of F3; the other five depend on it |
| `tasks/make-the-test-suite-run-every-test-it-writes.md` | §6.1 to §6.4, §4.2.8, §5.1, §2.3 |
| `tasks/fix-the-defects-that-give-wrong-answers.md` | §4.1 |
| `tasks/add-tests-for-the-files-that-have-none.md` | §6.5, §2.2; F3, F4 |
| `tasks/fix-the-wrong-and-missing-error-messages.md` | §4.2 |
| `tasks/readme-table-of-what-to-type-per-chapter.md` | §3; F6 |

**No task:** F5 (more systems in the gate: not yet, by decision 2); F7 (shellcheck
annotations, a decision on CI) and F8 (why Chibi stops), which were offered as optional
and not taken up; and the record's §4.3 to §4.5 (sibling files that differ, global
state, dead code and banners), offered as a possible task once the copy exists and not
answered.
