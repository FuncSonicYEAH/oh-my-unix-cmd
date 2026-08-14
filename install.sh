#!/bin/sh
# install.sh - install "oh my unix cmd" into the current user's home.
#
# This is a thin wrapper around the manager: it only needs a POSIX shell,
# then "omuc init" does the real work (copying the framework, writing the
# per-user AutoRun hook and linking the manager into PATH).
set -u

cd "$(dirname -- "$0")" || exit 1

./bin/omuc init