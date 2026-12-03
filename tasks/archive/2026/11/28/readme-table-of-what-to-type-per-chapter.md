# README: a table of what to type for each chapter

**Done:** 2026-11-28

**Created:** 2026-11-28 (William Emerison Six <billsix@gmail.com>: "absolutely, write
tasks for work after we have copied the code to our folders")

**Source:** tasks/review/2026/11/28/repo-review.md §3 F6

**Followed:** the five tasks archived beside this one on 2026-11-28, so the table shows
the code as fixed.

## Why

`README.md` showed one example, chapter 3's `run`. A reader with the book open at
chapter 4, 6 or 8 had to find out that the entry there is `type-check`, `translate` or
`cps`.

## What was done

- **A table of 20 rows in `README.md`** ("What to type, chapter by chapter"): per
  section that defines a language, the file or pair to load, one line to type, and what
  it gives, with a few words where the answer shows the section's point (an argument
  never evaluated, the caller's variable changed, the subclass's method, the dropped
  `add1`).
- **Every line was run in a fresh process under Chez Scheme and under Gambit** and gave
  the same answer under both; the table says so with the date. Three more lines were run
  and left out of the table as repeats (`7-3.scm`, the one-pass converter, `run` for
  chapter 6, which the chapter 6 row mentions).
- **The programs were written for the table.** None is taken from the book's text or
  from the authors' test suite.
- **The table is a short cut of `tasks/reference/upstream-file-inventory.md`**, which it
  links for the other files of each chapter and for chapters 1 and 2. It does not repeat
  the inventory's load rules.

## Not done

The table is not checked by the gate: a later change to the copy could make an answer in
it stale. The generated-name numbers in the chapter 8 rows (`k1`, `v1`, `v2`) are the
likeliest to move.
