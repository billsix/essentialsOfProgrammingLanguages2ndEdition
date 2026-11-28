# Add tests for the chapter files that have none

**Status:** proposed — needs go-ahead
**Priority:** 4
**Difficulty:** 3
**Created:** 2026-11-28 (William Emerison Six <billsix@gmail.com>: "absolutely, write tasks for work after we
have copied the code to our folders")
**Source:** tasks/review/2026/11/28/repo-review.md §2.2, §5.2, §6.5 F3, F4
**Depends on:** `tasks/archive/2026/11/28/copy-the-authors-code-into-editable-folders.md`; after
`tasks/archive/2026/11/28/make-the-test-suite-run-every-test-it-writes.md`.

## BLUF

Nine files are in the gate only as "loads without an error": the eight of chapters 1 and 2, and `8-5.scm`.
One of them, `2-3-3.scm`, loads and cannot run, because the gate does not load `2-3-2.scm` before it. Give
each of the nine tests that call what it defines and compare the answers, in `tests/`. Done means the gate
has no `load:` group left, every procedure the inventory lists for those files is called by at least one
test, and both systems pass.

## Context

**Read first:** `tasks/reference/upstream-file-inventory.md`: its first table lists what each chapter 1 and
2 file defines and needs, and below it are 12 calls with the output Chez Scheme gave on 2026-11-28, which
are the first tests. `8-5.scm` has `run` and `test-all` (ten programs, pretty-printed, nothing compared).

**What the gate does today:** `entrypoint/test.sh` runs `load:1.scm`, `load:2-2-1.scm`, `load:2-2-2.scm`,
`load:2-3-2.scm`, `load:2-3-3.scm`, `load:2-3-2.scm,2-3-4.scm`, `load:2-4.scm`, `load:2-unify.scm` and
`load:8-5.scm`, each passing when the load ends without an error.

## Plan

1. **Chapters 1 and 2:** a test file per chapter file under `tests/`, written with the book's harness
   where a value is compared (`add-test!` takes a program string for a language, so these need a small
   form of their own that takes a Scheme expression and its expected value; put it in a file of this
   repository's beside the harness, not in the harness). Cover each procedure of the inventory's table,
   with an empty input, a one-element input and a nested one where the procedure recurses.
2. **`2-3-3.scm`:** loaded after `2-3-2.scm`, with tests of `apply-env` on its datatype.
3. **`2-3-4.scm`:** depends on what `tasks/fix-the-defects-that-give-wrong-answers.md` decides (split in
   three, or left whole); test each representation that task leaves usable.
4. **`2-4.scm` and `2-unify.scm`:** the queue's four selectors through a sequence of operations; unification
   of terms that unify, that clash, and that fail the occurs check.
5. **`8-5.scm`:** its ten `test-all` programs against recorded output compared up to generated names, plus
   a `letcc`/`throw` program once the `throw` fix is in.
6. **Gate:** replace the nine `load:` groups with the new test groups; the `load:` kind can go from
   `entrypoint/test.sh` and the two `run-group.scm` files if nothing uses it.
7. **Documents:** `CLAUDE.md` and `README.md` (the gate's description and counts),
   `tasks/reference/chez-scheme-notes.md` (how the gate reads results),
   `tasks/reference/upstream-file-inventory.md` (the gate-group column).

## Open questions

None.
