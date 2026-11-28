# Essentials of Programming Languages, 2nd edition: the book's code

The Scheme code of *Essentials of Programming Languages*, second edition (Friedman, Wand and Haynes, MIT
Press, 2001), kept to run and study. The authors' files are in [`upstream/`](upstream/), unmodified, as
published at <https://www.ccs.neu.edu/home/wand/eopl/mirror/>; their own notes are
[`upstream/README`](upstream/README).

## Run it

```sh
make image      # [HOST] build the image: Fedora 45 with every Scheme system it packages (2.5 GB)
make test       # [HOST] run all of the book's code under Chez Scheme: 820 tests, plus the files without tests
make scheme     # [HOST] a Chez Scheme prompt with the book's infrastructure loaded
make shell      # [HOST] a bash prompt in the container, repository mounted
make versions   # [HOST] print the version of each Scheme system in the image
```

At the `make scheme` prompt, load a chapter's file and run a program in the language it defines:

```scheme
(load "3-5.scm")
(run "let f = proc (x) -(x,1) in (f 10)")   ; => 9
(run-all)                                    ; that chapter's tests
```

> Load `chez/init.scm`, as `make scheme` does, not the authors' `upstream/chez-init.scm` directly: current
> Chez Scheme needs one adjustment the authors' file predates. Why:
> [`tasks/reference/chez-scheme-notes.md`](tasks/reference/chez-scheme-notes.md).

Gambit Scheme support is the next task ([`tasks/support-gambit-scheme.md`](tasks/support-gambit-scheme.md)).

## Licence

The code in `upstream/` is the authors'. They state no licence for it; what is known is in
[`tasks/reference/upstream-code-licence.md`](tasks/reference/upstream-code-licence.md).
