#!/bin/sh
# install.sh - install or uninstall "oh my unix cmd".
#
# This is a thin wrapper around the manager: it only needs a POSIX shell,
# then "omuc init" does the real work (copying the framework, writing the
# per-user AutoRun hook and linking the manager into PATH).
#
# Usage:
#   ./install.sh         install the framework
#   ./install.sh remove  uninstall the framework completely
#   ./install.sh remove -f  uninstall without the confirmation prompt
set -u

cd "$(dirname -- "$0")" || exit 1

case "${1:-}" in
    remove|--remove|uninstall)
        shift
        ./bin/omuc remove "$@"
        ;;
    *)
        ./bin/omuc init
        ;;
esac
