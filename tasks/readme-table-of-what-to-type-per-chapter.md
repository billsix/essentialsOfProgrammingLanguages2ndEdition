# README: a table of what to type for each chapter

**Status:** proposed — needs go-ahead
**Priority:** 5
**Difficulty:** 2
**Created:** 2026-11-28 (William Emerison Six <billsix@gmail.com>: "absolutely, write tasks for work after we
have copied the code to our folders")
**Source:** tasks/review/2026/11/28/repo-review.md §3 F6
**Depends on:** `tasks/archive/2026/11/28/copy-the-authors-code-into-editable-folders.md` (the README describes the folders it
creates). Best done last of the five tasks that follow the copy, so the table shows the code as fixed.

## BLUF

`README.md` shows one example, chapter 3's `run`. A reader with the book open at chapter 4, 6 or 8 has to
find out that the entry there is `type-check`, `translate` or `cps`. Add a table to the README: one row per
chapter (or per group of files), the file to load and one line to type, each line run and its answer
checked under Chez Scheme and Gambit. Done means the table is in `README.md`, every line in it was run
under both systems on the day it was written, and the README stays commands-first.

## Context

**Read first:** `tasks/reference/upstream-file-inventory.md`, which already has the per-file "Try" column
and the files that must be loaded together (`3-6-basis.scm` plus one `3-6-letrec` file; `5-3.scm` plus one
`5-4` file; `6-top.scm`). The README table is a shorter cut of it for a reader, not a second copy: per
chapter, the file or pair a newcomer should load first, and one program.

## Plan

1. Pick one row per chapter section that defines a language (about 15 rows), with a program that shows
   the feature the section adds (`letrec`, `set`, call by need, a type error, a class with inheritance, an
   exception, two threads, a converted program).
2. Run each line at `make scheme` and `make gambit`; put the answer in the table.
3. Write the programs afresh. Do not take examples from the book's text; the test suite's programs are the
   authors' too, so prefer new ones.
4. Link `tasks/reference/upstream-file-inventory.md` under the table for the full list.

## Open questions

None.
