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

### `tests/test-harness.scm`

- **A test is known by its group and its name** (`add-to-all-tests!`). The original keyed a test on its
  name alone, so a later test of the same name replaced an earlier one in another group: of the 162 tests
  `test-suite.scm` writes, 147 were stored, and nine of chapter 5's 17 object tests never ran. All 162 are
  now stored. (§6.1)
- **`run-test` reports a name that no test has, or that two groups use**, through `eopl:error`; the new
  `run-test-in-group` takes the group as well, and the new helper `tests-named` lists the tests of a name.
  The original took the first test of the name, and failed in `list-ref` on an unknown one. (§6.1)
- **`equal-up-to-gensyms?` compares booleans, strings and characters**, which the original called different
  from themselves (`(equal-up-to-gensyms? #t #t)` was `#f`). (§4.2.8)
- **`analyze-symbols` matches a symbol made only of digits with itself alone.** The original matched any
  two such symbols. The old body is now `analyze-symbols-with-roots`. (§4.2.8)

### `tests/test-suite.scm`

- **The second of two `lang8-4` tests named `cps-8` is now `cps-8-letrec`.** The two are different
  programs; under one name the second replaced the first. (§6.1)

### `src/8-4danvy.scm`

- **`equal-external-reps?` is `equal-up-to-gensyms?`**, and `cps-all` runs group `lang8-4danvy`. The
  original compared with a procedure that returned `#t` whatever the answer ("check only for completion,
  sorry"), against the answers of `lang8-4`, which are `8-4.scm`'s terms and not this converter's. (§6.2)

## New files

- **`tests/added-tests.scm`**: tests this repository adds to the book's suite, in the book's harness. Group
  `lang8-4danvy`: the nine programs of `lang8-4` with the one-pass converter's own terms as answers, each
  read and found to be a correct conversion before it was recorded.
- **`tests/check.scm`**: `check`, which compares the value of a Scheme expression with an expected value
  and prints what the harness prints for a test. The harness itself runs only programs of the book's
  languages.
- **`tests/added-groups.scm`**: the group procedures for this repository's checks, beside those of
  `all-tests.scm`.
- **`tests/check-harness.scm`**: 22 checks of how the harness stores, looks up and compares tests.

## Changes that are not in a copied file

- **`test3-9` is judged by its recorded output** (`expected-output/copy/test3-9.txt`). `run` in `3-9.scm`
  returns `#t` whatever the program printed and the suite's five tests expect `#t`, so the harness's
  verdict says nothing; the gate compares everything the group prints, the printed values included.
  `src/3-9.scm` is unchanged. (§6.3)
