# Running the book's code on Gambit Scheme: what it needed

**Reference document.** What is true of the book's code under the Gambit the image
carries (4.9.7, Fedora 45's `gambit-c`; `gsi` is the interpreter, `gsc` the compiler),
as found on 2026-11-28. The authors ship no init file for Gambit. Companion of
`tasks/reference/chez-scheme-notes.md`, which explains the gate and what the book's
files themselves need.

## Result

With `gambit/init.scm`, every file of the book loads and every test passes under `gsi`:
the same 37 groups and 820 tests as under Chez Scheme, and the output of section 7.6's
examples is byte-for-byte the one recorded from Chez
(`expected-output/copy/test7-6.txt`). No group needed an exception. Nothing in
`upstream/` is changed.

## 1. A macro does not outlive the file that defines it: the one obstacle

The book defines `define-datatype` and `cases` in `define-datatype.scm` and uses them in
every chapter file, bringing each file in with `load`. Under Gambit a file loaded after
it does not see them:

```
$ gsi -e '(load "/tmp/m.scm") (load "/tmp/u.scm")'      # m.scm defines my-twice, u.scm uses it
*** ERROR IN "/tmp/u.scm"@1.2-1.10 -- Unbound variable: my-twice
```

This is what Gambit's manual says ("To have access to the macro definitions contained in
a file, that file must be included"), and the `-:s` option does not change it.

**The fix (`gambit/init.scm`):** a loader that reads a file's forms and evaluates each
at top level with `eval`, as typing them at the prompt would, where a macro definition
is global. `load` is then bound to that loader, so the loads the book's own files
perform (`6-top.scm`, the `gentest` macro of `all-tests.scm`) go through it as well.
`gambit/run-group.scm` loads the init file with Gambit's own `load` first, since the
init file is what rebinds it.

## 2. `define-syntax` needs no option in 4.9.7

The manual for 4.9.8 says of `define-syntax` that "This form is available only when the
runtime option '-:s' is used". In the packaged 4.9.7, `syntax-rules` macros work in
plain `gsi` with no option; the task that preceded this note had recorded the manual's
sentence as a risk.

## 3. Names the book redefines are not a problem here

Under Chez Scheme, seven names the book defines collide with primitives and needed a fix
(`tasks/reference/chez-scheme-notes.md`). Under `gsi` a top-level `define` of an
existing name replaces it for all interpreted code, so the forward reference in
`3-5.scm` works without help. This holds for the interpreter; compiling the book's files
with `gsc` was not tried and may differ.

## 4. Batch details

- **A script's arguments.** `gsi file.scm a b` loads `a` and `b` as files, and
  `(command-line)` does not hold them. `gambit/run-group.scm` takes its group from the
  environment variable `EOPL_GROUP`.
- **An error in a script** with standard input not a terminal ends `gsi` with status 70,
  which the gate reads as a failed group.
- **The prompt:** `gsi gambit/init.scm -` loads the init file and then reads from the
  terminal (the `-`).
- `eopl:error-stop` and `stop-after-first?` are set as in `chez/init.scm`; the
  pretty-printers are Gambit's `pp`.

## The question this was expected to raise

The task asked whether a group that fails for a reason of Gambit's own may be listed as
a known failure. No group fails, so the question was not put to use and the gate has no
such list.
