#!/usr/bin/env bash
#
# scheme-versions.sh -- print the version of every Scheme system the image
# carries, one line each, and fail if one of them does not run. Run at the end
# of the image build, so a package that installed nothing runnable stops the
# build, and by `make versions`.
set -uo pipefail

status=0
# report NAME COMMAND...: run the command and print its first line of output.
report() {
    local name="$1" line
    shift
    if line="$("$@" 2>&1 </dev/null | head -n 1)" && [ -n "$line" ]; then
        printf '%-14s %s\n' "$name" "$line"
    else
        printf '%-14s FAILED: %s\n' "$name" "$*"
        status=1
    fi
}

report bigloo bigloo -version
report chez-scheme scheme --version
report chibi-scheme chibi-scheme -V
report chicken csi -release
report gambit gsi -v
report gauche gosh -V
report guile guile3.0 --version
report kawa kawa --version
report racket racket --version
# SigScheme has no version option: evaluate an expression and report the
# package's version beside the answer.
report sigscheme bash -c 'answer="$(echo "(display (+ 1 2))" | sscm 2>&1)" && [ "${answer#*3}" != "$answer" ] && rpm -q sigscheme'
exit $status
