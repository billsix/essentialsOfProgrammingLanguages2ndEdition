# The book's code runs in a container, with Chez Scheme

**Done 2026-11-28** (agent. Asked for and decided by William Emerison Six
<billsix@gmail.com> the same day; his go-ahead: "make a branch, temporarily turn of gpg
signing, do the work you can do without my actions being needed, commit, archive,
commit").

## How the task came to this shape (in order)

1. The maintainer asked for the project to be initialized and for "a task to add a
   Dockerfile/Makefile for that, so that it runs with gambit scheme", naming Gambit as
   the Scheme he likes and Guile, Racket, Chez Scheme and Scheme 48 as ones he is not
   opposed to.
2. The agent read `upstream/` and Gambit's manual and wrote the task for Gambit, with
   two questions. The research had found that the authors never supported Gambit and
   that its handling of `define-syntax` and `load` differs from what the code assumes.
3. He changed the plan: "How about we start off with whatever scheme you recommend, and
   make a follow up task to support gambit", and the image was to carry "as many schemes
   as are available in fedora 45, including gambit even though we won't use it at
   first".
4. The agent recommended Chez Scheme, one of the four systems the authors tested and one
   they ship an init file for. He confirmed: "chez is fine". The Gambit material moved
   to `tasks/support-gambit-scheme.md`.

## What was built

- **The image** (`Dockerfile`, `entrypoint/01-install-base.sh`,
  `entrypoint/02-install-schemes.sh`): Fedora 45 with the ten Scheme systems it packages
  (Bigloo 4.7b, Chez Scheme 10.3.0, Chibi 0.10.0, Chicken 5.4.0, Gambit 4.9.7, Gauche
  0.9.12, Guile 3.0.11, Kawa 3.1.1, Racket 9.3, SigScheme 0.9.5), 2.45 GB. The build
  ends by running `entrypoint/scheme-versions.sh`, which fails if any of them does not
  start. `guile22` is also packaged and was left out, since `guile30` is the current
  one. The book's code is not copied into the image; the `Makefile` mounts the
  repository.
- **`Makefile`:** `image`, `test`, `scheme`, `shell`, `shell-exec`, `versions`,
  `image-export`, `image-import`, `help`. The image and the in-container path are named
  for the repository.
- **`chez/init.scm`**, loaded in front of the authors' unchanged
  `upstream/chez-init.scm`, and `chez/run-group.scm`, which runs one group and exits.
- **The gate, `entrypoint/test.sh` (`make test`):** 37 groups, each in a process of its
  own. 27 are groups of the book's test harness (820 tests); one is section 7.6's
  examples, compared with a recorded output; nine are files the authors' driver does not
  cover, which are loaded.

## What Chez Scheme 10 needed

One real obstacle and two adjustments, all in `chez/init.scm`; the full account is
`tasks/reference/chez-scheme-notes.md`.

- **Seven names the book defines are now Chez primitives** (`environment?`,
  `environment`, `iota`, `remv`, `subst`, `remove`, `exp`). With the authors' init file
  alone, 5 of the 21 tests of `3-5.scm` failed, because a closure's `env` field was
  checked with Chez's `environment?`. The init file gives each such name a top-level
  binding of its own before anything is loaded. It finds the names by reading the book's
  files, so the list is not hard-coded.
- `stop-after-first?` is set to false, so a run reports every wrong answer and does not
  wait at Chez's break prompt after the first.
- `eopl:error-stop` outside a test raises a Chez error, so a script ends with a failing
  status.

Expected and not needed: any change for case sensitivity, `define-syntax`, or `load`.

## Found in the authors' code, and told to the maintainer

None of these is fixed or changed; the gate works with the files as they are.

- `2-3-4.scm` uses `list-find-position`, which `2-3-2.scm` defines; the README's list of
  load groups does not mention it. The gate loads the two in order.
- `8-5.scm` has no top-level entry and is not in `all-tests.scm`; its banner calls it
  "eight-4.scm".
- `do-all-tests` prints "no bugs found" as its last line whatever happened.
- `7-6.scm`'s `run-all` prints its examples' answers and checks nothing; the chapter 1
  and 2 files have no tests in the suite.

## Verification (2026-11-28, nested in the sandbox)

- `make image`: built; the ten version lines print.
- `make test`: exit 0; 37 groups pass, 820 tests, no "incorrect".
- The gate's failing paths were seen while it was being written: a group that stops with
  an error (exit 255, `2-3-4.scm` loaded alone), a group that runs no test (`test7-6`
  before its output check existed), and, with the authors' init file alone and no name
  fix, "incorrect answers on tests: (poor-mans-letrec apply-a-proc bind-a-proc
  nested-let-2 let-to-proc-1)" from the harness. The last was seen in a probe run, not
  through `test.sh`.
- At the Chez prompt started as `make scheme` starts it, `(load "3-5.scm")` then
  `(run "let f = proc (x) -(x,1) in (f 10)")` gives 9.
- `git status` shows no change under `upstream/` (56 files), and the runs leave no file
  in the repository.
- `make scheme` and `make shell` were not tried interactively (the sandbox has no
  terminal); their command lines are the tested one plus `-it`.

## Recorded

`CLAUDE.md`, `README.md`, `tasks/reference/chez-scheme-notes.md`.
