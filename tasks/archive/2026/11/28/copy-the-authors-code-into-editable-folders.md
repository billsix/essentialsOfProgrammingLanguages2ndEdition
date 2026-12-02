# Copy the authors' code into `src/` and `tests/`, so it can be edited while `upstream/` stays as imported

**Done:** 2026-11-28

**Created:** 2026-11-28 (William Emerison Six <billsix@gmail.com>: "make a task to make
a copy of the source code so that upstream stays the same. maybe 'src', 'tests', etc.
Then, we can edit the code as we see fit. I know I will still need to ask upstream
copyright holders. I will deal with that later.")

**Source:** tasks/review/2026/11/28/repo-review.md §1.2, §2.1, §4.1, §4.2, §6.1 F1, F3

**Go-ahead:** William Emerison Six <billsix@gmail.com>, 2026-11-28, for this task and
the five that depend on it, with leave to commit on a branch.

## Why

The review of 2026-11-28 found five defects in the authors' code that give wrong
answers, nine that give wrong or missing error messages, and a test harness that drops
15 of its 162 tests. The maintainer chose to keep `upstream/` as the unmodified record
of what the authors published and to fix a copy.

## What was done

1. **The copy, byte for byte, as a commit of its own** ("Copy the authors' code into
   src/ and tests/, byte for byte"): 46 files in `src/` (`r5rs.scm`, `sllgen.scm`,
   `define-datatype.scm`, the 43 chapter files) and 3 in `tests/` (`test-harness.scm`,
   `test-suite.scm`, `all-tests.scm`), each checked with `cmp`. Every later change to
   the copy therefore shows in git as a diff against the authors' text.
2. **One setting chooses the tree:** the environment variable `EOPL_TREE`, read at the
   top of `chez/init.scm` and `gambit/init.scm`. `upstream` means the authors' folder;
   anything else, or unset, means the copy. The init file makes the chapter files'
   folder the current directory and binds `eopl-tree:tests-folder` to the prefix of the
   test files (`../tests/` or the empty string), which the two `run-group.scm` files use
   to load `all-tests.scm`.
3. **No copied file needed an edit.** With the current directory at `src/`, the loads
   inside the copied files (`all-tests.scm` loading chapter files, `6-top.scm` loading
   its parts) resolve as they did.
4. **`chez/init.scm` no longer loads `upstream/chez-init.scm`.** It does that file's
   loads and sets the three pretty-printers itself, as `gambit/init.scm` already did, so
   the loads can come from either tree. Its scan for names that Chez Scheme binds reads
   the test folder too.
5. **`make test-upstream`** runs the same gate on `upstream/` under both systems;
   **`make diff-upstream`** (`tools/diff-against-upstream.sh`) lists each file of the
   copy as same, changed or new.
6. **Documents:** `tasks/reference/changes-from-upstream.md` (new, with no changes
   listed yet); `CLAUDE.md` and `README.md` (the layout and the rule for editing the
   copy); a note in three reference documents that their line numbers are `upstream/`'s;
   `tasks/reference/chez-scheme-notes.md`.
7. **Two stale comments the review found** were corrected: the "next task" line of
   `entrypoint/02-install-schemes.sh`, and the header of `entrypoint/test.sh` on
   `8-5.scm`. Editing the install script changes a file the image build mounts, so the
   next `make image` on the host rebuilds the layer that installs the Scheme systems.

## Result

`make test` on the copy and `make test-upstream` on the original gave the same report
under each system: 820 test lines in 37 groups, all passing. Both prompts
(`make scheme`, `make gambit`) load `3-5.scm` from the copy and run a program.
`tools/diff-against-upstream.sh` reported 49 same, 0 changed, 0 new.

## Decisions

- **Fix the defects in a copy; keep `upstream/` as imported** (William Emerison Six
  <billsix@gmail.com>, 2026-11-28). The review's question offered three ways to handle
  the defects: record them only; record them and add checks that pin today's behaviour
  (the agent's recommendation); or also write to the authors. He chose none of the three
  and asked for an editable copy, which made pinning checks unnecessary: a defect gets a
  test and a fix.
- **The layout is `src/` and `tests/`**, his suggestion. The agent chose what goes
  where: the three infrastructure files sit with the chapter files because the chapter
  files load nothing without them, and `tests/` holds only what exists to test.
- **The authors' init files were not copied**, the agent's choice: three of the five are
  for systems the image does not carry, and `chez/` and `gambit/` already do that job.
- **`make test-upstream` is not part of `make test`**, the agent's choice: the original
  cannot change, so it needs running only when the image's Scheme systems change. It
  takes about ten seconds.
- **Asking the copyright holders comes later**, his decision, made knowing the copy adds
  to what must be asked (`tasks/decide-how-to-handle-the-missing-upstream-licence.md`).

## What followed

`tasks/make-the-test-suite-run-every-test-it-writes.md`,
`tasks/fix-the-defects-that-give-wrong-answers.md`,
`tasks/add-tests-for-the-files-that-have-none.md`,
`tasks/fix-the-wrong-and-missing-error-messages.md`,
`tasks/readme-table-of-what-to-type-per-chapter.md`.
