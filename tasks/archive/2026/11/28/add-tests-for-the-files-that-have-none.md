# Add tests for the chapter files that have none

**Done:** 2026-11-28

**Created:** 2026-11-28 (William Emerison Six <billsix@gmail.com>: "absolutely, write
tasks for work after we have copied the code to our folders")

**Source:** tasks/review/2026/11/28/repo-review.md §2.2, §5.2, §6.5 F3, F4

**Followed:** `tasks/archive/2026/11/28/make-the-test-suite-run-every-test-it-writes.md`
and `tasks/archive/2026/11/28/fix-the-defects-that-give-wrong-answers.md`.

## Why

Nine files were in the gate only as "loads without an error": the eight of chapters 1
and 2, and `8-5.scm`. One of them, `2-3-3.scm`, loaded and could not run, because the
gate did not load `2-3-2.scm` before it.

## What was done

1. **Chapters 1 and 2: 74 checks in four files**, written with `check`
   (`tests/check.scm`, from the test-suite task), each group in a process of its own:
   - `tests/check-1.scm` (28): every procedure of `1.scm`, each with an empty or
     smallest input and a nested one, and `nth-elt` past the end of its list.
   - `tests/check-2-2.scm` (14): `2-2-1.scm` (`leaf-sum`, the predicates, constructors
     refusing a bad field) and `2-2-2.scm` (`parse-expression`, `unparse-expression`,
     `occurs-free?`).
   - `tests/check-2-3.scm` (16): the same five lookups against `2-3-2.scm`'s
     environments and against `2-3-3.scm`'s, the latter loaded after `2-3-2.scm`;
     `list-find-position` and `list-index`.
   - `tests/check-2-4.scm` (16): the queue of `2-4.scm` through a sequence of
     operations, and `2-unify.scm`: terms that unify, constants that clash, lengths that
     differ, the occurs check.
   - `2-3-4.scm`'s three files already had `tests/check-2-3-4.scm`, from the
     wrong-answers task.
2. **The expected values were worked out from the definitions before the first run**,
   and all 74 matched on that run under Chez Scheme, then under Gambit. So the chapter 1
   and 2 files had no defect that these checks reach.
3. **`8-5.scm`: 16 checks in `tests/check-8-5.scm`.**
   - Nine reuse the book's own tests: the file's language includes that of section 8.4,
     so it must convert each program of group `lang8-4` to that group's answer, up to
     generated names. It does.
   - Five of `throw`, with the programs of the wrong-answers task. Its answers could not
     be shared with `8-5print.scm`'s: that file restarts its numbering per program and
     so reuses the name `k1` inside a term, while `8-5.scm` numbers across programs; a
     comparison up to generated names rightly refuses to match one name against two. The
     answers here use distinct names.
   - Two for the file's own examples with `letcc` (`pgm4`, `pgm10`). The agent read each
     converted term against its program before recording it; the reasoning is in a
     comment above each.
   - `check-up-to-gensyms` was added to `tests/check.scm` for these.
4. **The gate** lists the copy's groups and the authors' tree's separately. The copy has
   no `load:` group left; `make test-upstream` keeps its nine, since `upstream/` has no
   checks to run.

## Not covered

`variable` in `2-unify.scm`, which calls `gensym` (not in R5RS) and which nothing in the
file uses. The ten programs of `8-5.scm`'s own `test-all` are covered by content (nine
are the `lang8-4` programs, the tenth is `pgm4`); `test-all` itself, which only prints,
is not called.

## Result

`make test`, each system: 1051 tests in 37 groups, 965 compared, 86 skipped, none
incorrect. `make test-upstream`: unchanged.
