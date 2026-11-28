#!/usr/bin/env bash
#
# 02-install-schemes.sh -- install every Scheme system Fedora packages.
#
# The book's code is run with Chez Scheme (the authors tested it and ship an
# init file for it). The others are here so a result can be compared across
# systems, and Gambit because supporting it is this project's next task.
# The list is the one place to read which systems the image carries; each
# line names the command the package installs.
#
# Not packaged for Fedora 45, so absent: Scheme 48, MIT Scheme, Larceny, SCM.
#
# Host-runnable, like 01-install-base.sh.
set -uo pipefail

if ! command -v dnf >/dev/null 2>&1; then
    echo "02-install-schemes.sh: needs 'dnf' (this installs Fedora packages), not found." >&2
    exit 1
fi

# bigloo          bigloo
# chez-scheme     scheme, petite
# chibi-scheme    chibi-scheme
# chicken         csi, csc
# gambit-c        gsi, gsc
# gauche          gosh
# guile30         guile3.0
# kawa            kawa
# racket          racket
# sigscheme       sscm
dnf install -y \
    bigloo \
    chez-scheme \
    chibi-scheme \
    chicken \
    gambit-c \
    gauche \
    guile30 \
    kawa \
    racket \
    sigscheme
