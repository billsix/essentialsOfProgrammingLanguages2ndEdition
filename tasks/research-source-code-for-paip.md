# Find out what source code exists for Peter Norvig's *Paradigms of Artificial Intelligence Programming*

**Status:** proposed — needs go-ahead

**Priority:** 5

**Difficulty:** 3 (reading and a few trial runs; the licence question may not have a
clean answer)

**Created:** 2026-11-28 (William Emerison Six <billsix@gmail.com>: "and another one for
the peter norvig book on common lisp")

## BLUF

Find out what source code is published for *Paradigms of Artificial Intelligence
Programming: Case Studies in Common Lisp* (Peter Norvig, Morgan Kaufmann, 1992), under
what terms, and on what Common Lisp system it runs today, so that a repository like this
one could hold it. Done means a reference document answers the five questions below and
the maintainer has a recommendation to accept or decline.

## Context

**Why (William Emerison Six <billsix@gmail.com>, 2026-11-28):** "students should not be
having to type code into the computer. that's data entry, and a waste of their time.
students should be able to run code easily, that's the purpose." The model is this
repository: the authors' code kept unmodified in a folder of its own, with a container
and a `Makefile` beside it so the code runs with one command.

**The book is Common Lisp, not Scheme**, so it needs a Common Lisp system in its
container (SBCL is the usual choice; check which implementations Fedora 45 packages, as
was done for Scheme on 2026-11-28). The maintainer named the book as "the peter norvig
book on common lisp"; confirm with him that this title is the one he means if the
research turns up a second candidate.

**Read first:** `CLAUDE.md` (how this repository is laid out),
`tasks/reference/upstream-code-licence.md` (how the licence of this book's code was
researched, and what "no licence stated" led to), and
`tasks/archive/2026/11/28/run-the-code-in-a-scheme-container.md` (what running a book's
code on a current system took).

## Leads to check (unverified)

- The author is believed to publish the code, and the text of the book, in a GitHub
  repository of his own, with a licence file; the code is also believed to be on his
  personal site.
- The code is believed to load through a file of its own that defines a small
  system-loading facility.

## What to find out, for each book

1. **Is there source code published by the authors or the publisher?** Where (URL), in
   what form (an archive, a repository, files on a course page), how complete (every
   program of the book, or a part), and when it was last changed.
2. **If not, is there a faithful third-party transcription?** Who made it, how complete,
   how it was checked against the book. A transcription is a fallback and must be
   labelled as one.
3. **What licence covers the code**, quoted from the source, and whether the book's text
   has a different one. Follow the method and the caution of
   `tasks/reference/upstream-code-licence.md`: report only what a page or file states,
   name what could not be read, and do not fill a gap from memory.
4. **What it runs on:** the language and dialect the code targets, whether it runs
   unchanged on a system Fedora 45 packages, and what an init file or wrapper would have
   to supply. Try it in a throwaway container where that is cheap.
5. **Does it come with tests or expected outputs**, so a `make test` could be a real
   gate?

## Rules

- **Research only.** No repository is created and no code is imported by this task. Its
  output is a reference document, `tasks/reference/paip-source-code.md`, and a
  recommendation the maintainer can say yes or no to.
- **Never copy a book's text, exercises or figures** into a repository; titles, chapter
  numbers, page numbers and summaries in the agent's own words only.
- A lead written below is from the agent's memory, recorded on 2026-11-28 and **not
  verified**. Check each one; do not repeat it as a fact.

## Plan

1. Find and read the primary sources (authors' pages, publisher's pages, the
   repositories).
2. Fetch the code into a scratch directory, count it, and try to run a first program.
3. Write `tasks/reference/paip-source-code.md`: per book, the answers to the five
   questions, with URLs and quotes.
4. Recommend: create the repository or not, with what layout, on which Scheme or Lisp
   system, and scaffold the follow-on task (`proposed — needs go-ahead`).

## Open questions

None yet.
