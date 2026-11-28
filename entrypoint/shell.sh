#!/usr/bin/env bash
# Land in the mounted repository, then hand over. With no arguments this is an
# interactive bash; with arguments (the `-c '...'` payload of `make shell-exec`,
# or the command of another Makefile target) it runs them. `set -e` covers the
# setup only: the final bash is a fresh one.
set -e
cd /essentialsofprogramminglanguages2ndedition
exec bash "$@"
