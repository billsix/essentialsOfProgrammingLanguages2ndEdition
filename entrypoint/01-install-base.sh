#!/usr/bin/env bash
#
# 01-install-base.sh -- upgrade Fedora and install the few general tools this
# project's scripts use. The Scheme systems themselves are 02-install-schemes.sh.
#
# Host-runnable: the same script installs the packages on a bare Fedora host or
# guest, not only during the image build.
#
# Two dnf calls, so accumulate a non-zero exit if either fails.
set -uo pipefail

if ! command -v dnf >/dev/null 2>&1; then
    echo "01-install-base.sh: needs 'dnf' (this installs Fedora packages), not found." >&2
    echo "Run on a Fedora host/guest, or inside the project's Fedora-based image." >&2
    exit 1
fi

status=0
dnf upgrade -y || status=1
dnf install -y \
    diffutils \
    findutils \
    less \
    make \
    which || status=1
exit $status
