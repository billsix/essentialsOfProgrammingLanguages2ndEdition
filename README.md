# Essentials of Programming Languages, 2nd edition: the book's code

The Scheme code of *Essentials of Programming Languages*, second edition (Friedman, Wand and Haynes, MIT
Press, 2001), kept to run and study.

- [`upstream/`](upstream/): the authors' files, unmodified, as published at
  <https://www.ccs.neu.edu/home/wand/eopl/mirror/>; their own notes are [`upstream/README`](upstream/README).
- [`src/`](src/) and [`tests/`](tests/): a copy of those files that this repository corrects. Every
  difference from the authors' text, with its reason, is in
  [`tasks/reference/changes-from-upstream.md`](tasks/reference/changes-from-upstream.md). The commands
  below run the copy.

## Run it

```sh
make image      # [HOST] build the image: Fedora 45 with every Scheme system it packages (2.5 GB)
make test       # [HOST] run all of the book's code under Chez Scheme and Gambit: 820 tests each, plus the files without tests
make scheme     # [HOST] a Chez Scheme prompt with the book's infrastructure loaded
make gambit     # [HOST] the same with Gambit Scheme
make shell      # [HOST] a bash prompt in the container, repository mounted
make versions   # [HOST] print the version of each Scheme system in the image
make test-upstream  # [HOST] run the same tests on the authors' unmodified files
make diff-upstream  # [HOST] list which files of the copy differ from the authors'
```

At either prompt, load a chapter's file and run a program in the language it defines:

```scheme
(load "3-5.scm")
(run "let f = proc (x) -(x,1) in (f 10)")   ; => 9
(run-all)                                    ; that chapter's tests
```

> Load `chez/init.scm` or `gambit/init.scm`, as the two targets do, not the authors'
> `upstream/chez-init.scm` directly: current Chez Scheme needs one adjustment the authors' file predates, and
> the authors have no init file for Gambit. Why:
> [`tasks/reference/chez-scheme-notes.md`](tasks/reference/chez-scheme-notes.md),
> [`tasks/reference/gambit-scheme-notes.md`](tasks/reference/gambit-scheme-notes.md).

`make test-chez` and `make test-gambit` run one system.

## Licence

The code in `upstream/` is the authors', and `src/` and `tests/` are copies of it with corrections. The
authors state no licence for it; what is known is in
[`tasks/reference/upstream-code-licence.md`](tasks/reference/upstream-code-licence.md).
