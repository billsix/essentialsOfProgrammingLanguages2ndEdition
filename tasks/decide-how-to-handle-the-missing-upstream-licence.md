# Decide how the repository handles the authors' code, which has no stated licence

**Status:** proposed — needs the maintainer's choice among four options; put off by him on 2026-11-28
**Priority:** 5 (it blocks no task; the maintainer chose to start the edited copy before settling it)
**Difficulty:** 2 for options 1, 3 and 4; 4 for option 2 (a fetch script and a changed layout)
**Created:** 2026-11-28 (William Emerison Six <billsix@gmail.com>: "make a follow up task with those 4
options. I want to be in compliance, but I highly doubt they will have a problem with the extra stuff I'm
doing to make an environment")

## BLUF

The code in `upstream/` is the book's authors', and neither their web pages nor any file states a licence
for it, so there is no licence to comply with and no stated permission to redistribute it. The repository
is published on GitHub, and an edited copy of the code is planned. The maintainer wants to be in
compliance. Done means he has chosen one of the four
options below, the choice is carried out, and `tasks/reference/upstream-code-licence.md`, `CLAUDE.md` and
`README.md` record the outcome.

## Context

**Read first:** `tasks/reference/upstream-code-licence.md`: what was searched on 2026-11-28 (the authors'
pages, all 56 files, the third edition's site, Racket's `eopl` package), what each source says, and what
could not be read.

**The maintainer's position (2026-11-28):** he wants to comply, and he does not expect the authors to mind
the environment he is building around their code (a container, a `Makefile`, init files, documents). That
expectation is about his own added files. The open point is the other half: the repository also carries
and publishes the authors' 56 files, unmodified.

**The edited copy (2026-11-28).** The review of that day found defects in the authors' code, and the
maintainer decided to copy the code into `src/` and `tests/` and fix the copy, leaving `upstream/` as imported
(`tasks/archive/2026/11/28/copy-the-authors-code-into-editable-folders.md`). He knew what that adds: "I know I will still need to
ask upstream copyright holders. I will deal with that later" (William Emerison Six <billsix@gmail.com>). Asked
for the choice among the four options the same day, he answered "we will deal with that later". Two
consequences for the options below: a request to the authors (option 1) has to cover publishing modified
versions as well as the unmodified files, and fetching at build time (option 2) no longer removes the authors'
text from the repository unless the copy becomes a set of patches. The list of modifications to show the
authors is `tasks/reference/changes-from-upstream.md`, which the copy task creates.

**What the repository does already, whatever is chosen:** `upstream/` is unmodified and its origin is
stated; the repository has no `LICENSE` file; nothing claims rights over the authors' code; the maintainer's
own files are separate files.

## The options

1. **Ask the authors.** Mitchell Wand maintains both the second edition's mirror and the third edition's
   GitHub repository (github.com/mwand/eopl3), so he is the person to ask what terms the second edition's
   code is under.
   - For: it is the only option that produces an actual permission, and the answer could be recorded for
     anyone else who mirrors the code. The third edition's code is CC BY-NC 3.0, so a similar answer is
     plausible.
   - Against: it depends on a reply; until one comes the repository stays as it is.
   - Work: the maintainer sends the request (a draft is below); the agent records the answer and adds
     whatever notice the answer calls for.
2. **Do not carry the files.** Replace `upstream/` with a script that downloads the authors' archive
   (`https://www.ccs.neu.edu/home/wand/eopl/mirror/code.tar`) at a recorded checksum into a gitignored
   folder, as the maintainer's github.com/billsix/impo fetches OpenStax content.
   - For: the repository then holds only the maintainer's files, so the question of redistribution goes
     away without anyone's answer.
   - Against: the build depends on the authors' server staying up (a page of the original Indiana site is
     already gone); the files are no longer browsable in the repository; the two commits that imported them
     stay in the published history unless the history is rewritten, which is the maintainer's call alone.
   - Work: the fetch script and checksum, the layout change, and updates to every task and document that
     says `upstream/`.
3. **Keep the repository private.**
   - For: no redistribution; nothing else changes.
   - Against: the work is not shared, which is part of why the maintainer publishes his repositories.
   - Work: a setting on GitHub, the maintainer's.
4. **Leave it as it is.**
   - For: the authors published the code for readers to download and use, and Racket has redistributed a
     derivative of `sllgen.scm` under Apache-2.0 or MIT for years without a stated permission.
   - Against: it rests on an expectation, not a permission.
   - Work: none; record the decision and its reasons.

**The agent's recommendation:** option 1, with the repository left as it is while waiting (which is option
4 in the meantime). It matches what the maintainer said he wants, costs one message, and keeps option 2 in
reserve if the answer is no or never comes.

## A draft of the request (option 1), for the maintainer to edit and send

> Subject: Licence of the EOPL second edition code
>
> Dear Professor Wand,
>
> I keep a copy of the second edition's code from your mirror
> (https://www.ccs.neu.edu/home/wand/eopl/mirror/) in a public repository,
> unmodified, in a folder of its own, with a container and Makefile of mine beside it so the code and its test
> suite run on current Scheme systems. Beside it I keep a second copy in which I have fixed a few defects I
> found while reading the code; the list of changes is attached, in case it is of use to you. I could not find
> a licence for the second edition's code on the site or in the files. The third edition's code is under CC
> BY-NC 3.0. Would you tell me what terms apply to the second edition's code, or whether I may keep
> redistributing it, and the corrected copy, with attribution?
>
> Thank you for the book.

No address is given here on purpose: take it from his current university page. The sentence about the
second copy is true only once the copy task and at least one fix are done; drop it if the request goes out
before then, and attach `tasks/reference/changes-from-upstream.md` if it goes out after.

## Plan

1. The maintainer chooses an option (and, for option 1, sends the request).
2. Carry it out: for 1, record the reply verbatim in `tasks/reference/upstream-code-licence.md` and add the
   notice it calls for; for 2, write the fetch script and move every reference; for 3 and 4, record the
   decision.
3. Decide, in the same sitting, what licence the maintainer's own files carry, and say in the `LICENSE`
   file or the README that it covers those files only.

## Open questions

1. Which option: 1 (ask the authors), 2 (fetch at build time), 3 (private) or 4 (leave as it is)?
2. What licence do the files written for this repository carry? (name one, or "decide later")
