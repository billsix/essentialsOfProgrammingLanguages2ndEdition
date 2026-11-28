# Every difference between the copy (`src/`, `tests/`) and the authors' files (`upstream/`)

**Reference document.** `upstream/` holds the authors' files as imported and is never edited. `src/` and
`tests/` hold a copy this repository edits (made 2026-11-28, byte for byte). This document lists every
place the copy departs from the original, with the reason, so that a reader comparing the code with the
book knows what is not the authors', and so that the authors can be shown exactly what was changed. Keep it
complete: a change to a file in `src/` or `tests/` is not finished until it has an entry here.

**To see the differences themselves:** `make diff-upstream` lists each file of the copy as same, changed
or new; `bash tools/diff-against-upstream.sh -u` adds a unified diff of each changed file.

**Section numbers** (§4.1.1 and the like) are those of the review that found the defect,
`tasks/review/2026/11/28/repo-review.md`.

## Files not copied

The authors' five init files (`chez-init.scm`, `larceny-init.scm`, `pltscheme-init.scm`,
`scheme48-init.scm`, `scm-init.scm`), `README` and `index.html`. This repository's `chez/init.scm` and
`gambit/init.scm` do the init files' job for both trees.

## Changed files

None.

## New files

None.
