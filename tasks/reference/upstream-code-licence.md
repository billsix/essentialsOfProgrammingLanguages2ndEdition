# The licence of the book's code: none is stated

**Reference document.** What could be established on 2026-11-28 about the licence of the
code in `upstream/`, where it was looked for, and what follows for this repository. It
states facts and the agent's reading of them; it is not legal advice. Update it in place
when something new is learned (an answer from the authors, a notice found in a file).

## Bottom line

**No licence, permission or terms of use are stated for the second edition's code**, on
the authors' pages or in any of the 56 files. The authors publish the code for download
and say nothing about copying, changing or redistributing it. There is therefore no
upstream licence to comply with. In the agent's reading, code published without a
licence remains under its authors' copyright with no rights granted beyond what the law
allows anyway. The careful course is to keep the files unmodified, say whose they are
and where they came from, and claim nothing over them, which is how `upstream/` is kept;
the only way to get real permission is to ask the authors. The maintainer keeps an
edited copy as well and has decided to ask later (see "What follows for this
repository").

## Where it was looked for, and what was there

| Source | Result |
| -- | -- |
| `https://www.ccs.neu.edu/home/wand/eopl/` (the book's page at Northeastern, read in full) | "Collected code for the book [tar, zip, directory]." No terms. |
| `https://www.ccs.neu.edu/home/wand/eopl/mirror/` (the second edition's page, read in full) | "**Copyright:** 2001" in the book's bibliographic block, with no holder named and no terms; "**Code:** in tar, zip, and directory formats." No terms for the code. |
| The code directory listing linked from that page | File names, dates and sizes only. |
| Every file in `upstream/` (`grep -i 'copyright\|license\|licence\|permission'` over all 56, and a full read of every file by three readers during the review of 2026-11-28) | No notice. The one match is a commented-out MzScheme start-up banner in `sllgen.scm` ("Copyright (c) 1995-98 PLT"), which is about MzScheme. |
| `upstream/README` | Describes the files; no terms. It ends "Contributions of additional \*-init.scm files are welcomed." |
| `https://www.cs.indiana.edu/eopl/` (the book's original site) | Gone: it redirects to a department page. An archived copy could not be fetched. |
| MIT Press's pages for the book | Could not be fetched (HTTP 403). |

**Who wrote what, from the files' own comments** (authorship, not licence): `sllgen.scm`
carries Mitchell Wand's time-stamp and "based on suggestions by Will Clinger";
`define-datatype.scm` carries Daniel Friedman's time-stamp, "This version goes back to
Erik Hilsdale, I think", and a note of fixes by Will Clinger; the chapter files carry
Friedman's or Wand's time-stamps; `3-9.scm` (lines 5-7) says it is adapted from a file
by Will Clinger; `scm-init.scm` carries an RCS id naming `leavens`.

## Two related licences that do not settle it

- **The third edition's code is under CC BY-NC 3.0.** `https://eopl3.com/code.html`:
  "This work is licensed under a Creative Commons Attribution-Noncommercial 3.0 Unported
  License." That is a different code base (it targets Racket), and nothing on that page
  or in `https://github.com/mwand/eopl3` extends the licence to earlier editions. It
  does show what terms the authors chose when they chose some: attribution,
  non-commercial.
- **Racket's `eopl` package is under Apache-2.0 or MIT**
  (`https://github.com/racket/eopl`, its `LICENSE`), and its `private/sllgen.rkt` is
  visibly derived from the second edition's `sllgen.scm` (the same banner and
  time-stamp). Neither the package nor its documentation says by what permission, so it
  is evidence that the code has been reused in the open for years, not a licence for
  anyone else.

## What follows for this repository

- **`upstream/` stays unmodified**, with its origin stated (`CLAUDE.md`, `README.md`).
  No `LICENSE` file at the repository root claims anything over it.
- **The repository also holds an edited copy, which widens what has to be asked.** After
  the review of 2026-11-28 found defects in the authors' code, the maintainer decided to
  copy it into `src/` and `tests/` and fix the copy (William Emerison Six
  <billsix@gmail.com>, 2026-11-28: "I know I will still need to ask upstream copyright
  holders. I will deal with that later"; the task is
  `tasks/archive/2026/11/28/copy-the-authors-code-into-editable-folders.md`). The copy
  was made and 16 of its files changed the same day, so the repository holds modified
  versions of the authors' files as well as the originals. In the agent's reading that
  needs the authors' permission as much as redistribution does. The copy carries no
  licence and no claim of rights, and every change to it is listed in
  `tasks/reference/changes-from-upstream.md` so the authors can be shown exactly what
  was changed.
- **Files written for this repository** (the container, the init files, the documents)
  are the maintainer's and can carry any licence he chooses; they are separate files, so
  the choice does not depend on the upstream code's status. Until he chooses, they carry
  none. If he adds one, the `LICENSE` file or the README must say that it covers those
  files only and not `upstream/`.
- **Publishing the repository is redistribution of the authors' files without a stated
  permission.** The repository has a `github` remote since 2026-11-28. The maintainer
  wants to be in compliance (2026-11-28). He has not chosen among the four ways to be on
  firmer ground, and on 2026-11-28 put the choice off ("we will deal with that later");
  the choice, with the case for and against each, is
  `tasks/decide-how-to-handle-the-missing-upstream-licence.md`. In short:
  1. **Ask the authors.** Mitchell Wand maintains both the mirror and the third
     edition's GitHub repository; a short request for the terms of the second edition's
     code would settle it.
  2. **Do not carry the files.** Replace `upstream/` with a script that downloads the
     authors' archive (`https://www.ccs.neu.edu/home/wand/eopl/mirror/code.tar`) at a
     recorded checksum into a gitignored folder, the way the maintainer's impo
     repository fetches OpenStax content. The repository then holds only his own files,
     as long as it has no edited copy; with one, the copy would have to become a set of
     patches applied after the download.
  3. **Keep the repository private.**
  4. **Leave it as it is**, on the view that the authors published the code for readers
     to use and have let Racket redistribute a derivative for years.
