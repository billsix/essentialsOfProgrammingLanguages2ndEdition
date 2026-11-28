# Run the book's code in a container, with Chez Scheme (Dockerfile and Makefile)

**Status:** ready to start on the maintainer's word (every question is answered; he said the work starts
after the tasks were rewritten, 2026-11-28)
**Priority:** 3
**Difficulty:** 3 (the authors tested Chez Scheme and ship an init file for it; the unknown is what 25
years of Chez releases changed)
**Created:** 2026-11-28 (William Emerison Six <billsix@gmail.com>)
**Next:** `tasks/support-gambit-scheme.md`, then `tasks/audit-the-source-code.md`

## BLUF

The repository holds the unmodified code of *Essentials of Programming Languages*, second edition, and
nothing to run it with. Add the maintainer's container-per-project setup (a `Dockerfile`, a `Makefile` of
`podman run` targets, `entrypoint/` scripts) with every Scheme system Fedora 45 packages installed, and run
the book's code with **Chez Scheme**. Done means `make image` and `make test` pass nested in the sandbox,
`make test` runs the book's whole test suite under Chez Scheme and fails when a test fails, `make shell`
gives a Chez prompt with the book's code loaded, `upstream/` is still byte-for-byte what was imported, and
`CLAUDE.md` and `README.md` say how to run it.

## How the task came to this shape (2026-11-28, in order)

1. The maintainer asked for the project to be initialized and for "a task to add a Dockerfile/Makefile for
   that, so that it runs with gambit scheme", naming Gambit as the Scheme he likes and Guile, Racket, Chez
   Scheme and Scheme 48 as ones he is not opposed to.
2. The agent read `upstream/` and Gambit's manual and wrote the task for Gambit, with two questions: may a
   group that fails for Gambit's own reasons be listed as a known failure, and should the image carry a
   second Scheme that the authors tested. The research had found that the authors never supported Gambit
   and that its handling of `define-syntax` and `load` differs from what the code assumes.
3. He changed the plan: "How about we start off with whatever scheme you recommend, and make a follow up
   task to support gambit", with the known-failure question moved to that follow-up and the image to carry
   "as many schemes as are available in fedora 45, including gambit even though we won't use it at first".
4. The agent recommended Chez Scheme and rewrote this task around it; the Gambit material moved to
   `tasks/support-gambit-scheme.md`. He confirmed: "chez is fine".

## Decisions (William Emerison Six <billsix@gmail.com>, 2026-11-28)

- **Start with the Scheme the agent recommends; Gambit is a follow-up task.** The agent recommends Chez
  Scheme: it is one of the four systems the authors tested (`upstream/README`: "Chez Scheme version 6.1"),
  they ship `upstream/chez-init.scm` for it, Fedora 45 packages it (`chez-scheme` 10.3.0), and it supports
  `define-syntax` and `load` the way the book's code uses them. Of the others he named, Scheme 48 was also
  tested by the authors and is not packaged for Fedora 45; Racket has dropped the old PLT interface the
  book's `pltscheme-init.scm` calls (`require-library`, `global-defined-value`); Guile and Gambit have no
  init file.
- **The image carries every Scheme system Fedora 45 packages**, "including gambit even though we won't use
  it at first". Found with `dnf repoquery` on 2026-11-28: `chez-scheme` 10.3.0, `gambit-c` 4.9.7, `guile30`
  3.0.11, `racket` 9.3, `chicken` 5.4.0, `gauche` 0.9.12, `chibi-scheme` 0.10.0, `bigloo` 4.7b, `kawa` 3.1.1
  and `sigscheme` 0.9.5. (`guile22` 2.2.7 is also packaged; install it only if it does not conflict with
  `guile30`.) Not packaged: Scheme 48, MIT Scheme, Larceny, SCM.

## Context

**Read first:**

- `CLAUDE.md` (what is in `upstream/` and the load order) and `upstream/README`.
- `upstream/chez-init.scm` (19 lines) and `upstream/all-tests.scm` (the test driver).
- The container template: `ai-coding-conventions.personal.template.md` beside the maintainer's personal
  conventions (the tier-by-tier spec of `Dockerfile`, `Makefile`, `entrypoint/`, `.dockerignore`), and the
  reference docs `nested-run-and-gates.md`, `shell-and-gate-scripts.md` and
  `build-time-bind-mounts-for-install-scripts.md` of github.com/billsix/runClaudeInContainer.

**The rule that shapes the work:** `upstream/` is not edited (`CLAUDE.md`; the licence situation in
`tasks/reference/upstream-code-licence.md` is one more reason). If modern Chez needs something
`chez-init.scm` does not do, write a new init file outside `upstream/` that does it.

**What to expect from `chez-init.scm` on Chez 10:**

- It saves Chez's `printf` and `pretty-print`, loads `r5rs.scm`, points the three pretty-printers at
  Chez's, sets `eopl:error-stop` to `break`, then loads `sllgen.scm`, `define-datatype.scm`,
  `test-harness.scm` and `test-suite.scm` by relative name, so it must run with `upstream/` as the current
  directory (or the wrapper changes directory first).
- `break` enters Chez's interactive break handler. The test harness counts a test as passed when the
  program is expected to fail and reaches `eopl:error-stop`, so under a batch `make test` that call has to
  return control to the harness, not wait at a debugger prompt. Read `upstream/test-harness.scm` to see how
  the harness expects to regain control, and supply an `eopl:error-stop` that does it.
- The code was written for case-insensitive R5RS symbols. Chez 10 is case-sensitive by default. Whether any
  file depends on case folding is not known; if one does, Chez's `case-sensitive` parameter is the lever.
- The book uses `class` and other names as ordinary variables; none is a Chez keyword as far as is known,
  but a redefinition warning is the sign to look for.

**The gate cannot trust the driver's last line.** `do-all-tests` in `upstream/all-tests.scm` ends by
printing "no bugs found" whatever happened before it. `make test` needs the harness's own per-test results.
Also, `8-5.scm` is in the tree and is not in `do-all-tests`; decide whether the gate loads it, and say so.

## Plan

1. **Probe in a throwaway container** (`podman run --rm fedora:45`, `dnf install chez-scheme`): record the
   version and the binary's name; from `upstream/`, load `chez-init.scm`, then `all-tests.scm`, then run one
   group, `(test3-5)`. Write what happened into this task before going on.
2. **The init file:** use `upstream/chez-init.scm` as it is if it works in batch; otherwise a
   `chez-init.scm` of this repository's own, outside `upstream/`, that loads the same files and differs only
   where it must (`eopl:error-stop`, case sensitivity).
3. **The container:** `Dockerfile` (Fedora 45; the ten Scheme packages above, in an install script of
   their own so the list is one place to read), `entrypoint/` install and run scripts, `.dockerignore`, and
   a `Makefile` with at least `image`, `shell` (a Chez prompt with the init file loaded), `test` and `help`;
   `PODMAN_RUN_FLAGS` as in the maintainer's other projects, no `-it` on the batch target. After the build,
   run each installed Scheme's version command once and record the output, so a package that installed
   nothing runnable is noticed.
4. **`make test` as a real gate:** a driver outside `upstream/` that runs the test groups of
   `all-tests.scm` one at a time under Chez, so one group's failure is reported and the rest still run, and
   whose exit status says whether all passed. Record, per group, how many tests ran.
5. **Prove `upstream/` is untouched:** `git status` shows no change under it and no generated file is left
   in it (Chez writes `.so` object files only if asked to compile; keep to `load`). Add what is needed to
   `.gitignore`.
6. **Docs:** `README.md` becomes the commands (image, shell, test, and how to load one chapter by hand);
   `CLAUDE.md` replaces its "nothing has been run" paragraph with what works, what does not, and why; a
   reference doc under `tasks/reference/` records what Chez 10 needed.

## If something in the authors' code turns out to be wrong

Stop and tell the maintainer; do not fix it and do not work around it silently (William Emerison Six
<billsix@gmail.com>, 2026-11-28: "if that happens, let me know, we will figure it out then").

## Open questions

None.
