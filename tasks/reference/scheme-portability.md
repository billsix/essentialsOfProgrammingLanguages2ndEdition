# Portability of the book's code: where it leaves R5RS, and ten Scheme systems

**Reference document.** What the code in `upstream/` asks of a Scheme system beyond
R5RS, and what each of the ten systems in the image did with it on 2026-11-28. Read it
before adding a system to the gate. Chez Scheme and Gambit, the two the gate uses, have
their own notes: `tasks/reference/chez-scheme-notes.md` and
`tasks/reference/gambit-scheme-notes.md`.

> Line numbers and paths here are those of `upstream/`. The copy in `src/` and `tests/`
> has the same files; once a file there has been changed
> (`tasks/reference/changes-from-upstream.md`), cite it by procedure name, not by these
> line numbers.

## What the code assumes

- **One mutable top-level namespace, with names resolved when a form runs.** Chapter
  files use a predicate in a `define-datatype` before defining it (`environment?` in
  eleven files), redefine names a system may already bind (`iota` in eleven files,
  `remove` and `subst` in `1.scm`, `remv` in `5-4-4.scm`, `exp` as a global in
  `7-3.scm`, `environment`, and the SRFI-1 names `list-index` and `union`), and redefine
  each other's procedures when loaded in one session. A system that compiles a reference
  against its own primitive (Chez), or makes a primitive read-only (Bigloo, Racket for
  `exp`), needs help.
- **A macro defined in one loaded file is visible in the next.** `define-datatype`,
  `cases` and the `gentest` macro of `all-tests.scm` depend on it. Gambit's `load` does
  not do this.
- **`load` with a relative name resolves against the current directory**, which must be
  `upstream/`. Guile resolves it against the loading file; Gauche searches a path.
- **`(eval form (interaction-environment))`**, with the `define-datatype` macro visible
  to it: `sllgen.scm:100` and `:1957`, `define-datatype.scm:726`. This is how
  `sllgen:make-define-datatypes` defines a grammar's datatypes.
- **Names outside R5RS:** `error` (`3-9.scm`, `8-4danvy.scm:216`), `gensym`
  (`2-unify.scm:117`), `add1` (`define-datatype.scm:303`), `(void)` (`8-5set.scm:488`);
  and in the init files `printf`, `pretty-print`, `break`.
- **`make-vector` with no fill** for object fields (chapters 5 and 6) and some
  environment ribs: an unset field reads as whatever the system puts there.
- **Colons in identifiers** (`eopl:error`, `sllgen:…`). Kawa reads `a:b` as a lookup.
- **Symbols keep the case they were written in** is not assumed either way; one error
  message in `define-datatype.scm` (lines 349, 355) prints a literal `type-name` on a
  case-sensitive system.

## Where a result depends on the order of evaluation of arguments

- Operands of the defined languages are evaluated through `map`, and the operator and
  operands in one `let`: `3-7.scm:113-127`, the three `3-8*.scm` files, `3-9.scm:199`,
  `5-3.scm:165-208`, `6-interp.scm:36-142`. With `set` in an operand the answer is the
  host's: under Chez, `let x = 1 in +(set x = 5, x)` gives 6. Chapter 7 sequences
  operands itself.
- Numbering of generated names: type variables in `4-4.scm`, fresh names in every
  chapter 8 converter, field names in `sllgen.scm:2114-2117`. The tests hide the numbers
  with `equal-up-to-gensyms?`, except `8-5print.scm`, which compares with `equal?`; no
  current test there has two non-simple siblings.

## The ten systems

Chez Scheme and Gambit run everything through their init folders (`make test`). The
other eight were given a plain init (the five infrastructure loads, `eopl:error-stop`
set to raise an error, `stop-after-first?` false, `all-tests.scm`) and the 28 groups of
`all-tests.scm`, each in a process of its own, with the current directory at
`upstream/`.

| System | Command | Result | What it needed, or where it stopped |
| -- | -- | -- | -- |
| Chez Scheme 10.3.0 | `scheme` | all pass | `chez/init.scm`: names that are now primitives (seven in `upstream/`) |
| Gambit 4.9.7 | `gsi` | all pass | `gambit/init.scm`: a loader that keeps macros |
| Chicken 5.4.0 | `csi -q -b FILE` | all pass, 820 test lines, 7.6 output as recorded | nothing |
| Gauche 0.9.12 | `gosh -I. FILE` | all pass, the same | `-I.` |
| Guile 3.0.11 | `guile3.0 --no-auto-compile < FILE` | all pass, the same | the init on standard input, so `load` is relative to the current directory |
| Racket 9.3 | `plt-r5rs FILE` | 27 of 28 groups | `test7-3`: `7-3.scm:92` defines `exp`, a constant there |
| Bigloo 4.7b | `bigloo -i FILE` | stops in the first group | `3-5.scm:220` defines `iota`, read-only there |
| Chibi 0.10.0 | `chibi-scheme -xscheme.r5rs FILE` | stops loading `sllgen.scm` at line 2109 | "no expansion for: (define-datatype …)"; cause not looked into. Without `-xscheme.r5rs` it has no `load` |
| Kawa 3.1.1 | `kawa -f FILE` | stops in `define-datatype.scm` | colon names |
| SigScheme 0.9.5 | `sscm FILE` | cannot run it | no `define-syntax` |

The trials for the eight ran `upstream/` on 2026-11-28, before the copy existed, and
have not been repeated on the copy. They were one attempt each plus one correction of
the command line; none has an init folder or a place in the gate. Scheme 48, Larceny,
SCM and PLT Scheme 103, for which the authors ship init files, are not packaged for
Fedora 45 and were not tried.
