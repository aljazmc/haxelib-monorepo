#!/bin/bash

## Haxe and haxelib of haxelib-monorepo, in Docker (aljazmc/heaps-buildforlinux, as in the CI):
##
##   ./project.sh test <library>     test it with utest, interpreted and on HashLink
##   ./project.sh build <library>    check it and pack it into build/<library>-<version>.zip
##   ./project.sh lint               check the shell scripts with ShellCheck, as the CI does
##   ./project.sh haxe <args>        run Haxe, e.g. ./project.sh haxe --version
##   ./project.sh haxelib <args>     run haxelib on .haxelib/, e.g. ./project.sh haxelib list
##   ./project.sh shell              a shell in the container

set -euo pipefail

cd "$(dirname "$0")"

export HOST_UID HOST_GID
HOST_UID=$(id -u)
HOST_GID=$(id -g)

run() {
    docker compose --progress quiet run --rm haxe "$@"
}

## need <command> <library>: stops with the usage when no library is given
need() {
    [ -n "${2:-}" ] || { echo "usage: ./project.sh $1 <library>" >&2; exit 1; }
}

case "${1:-}" in
    test) need test "${2:-}"; run ./test.sh "$2" ;;
    build) need build "${2:-}"; run haxe --run Build "$2" ;;
    lint) run shellcheck project.sh test.sh ;;
    haxe) shift; run haxe "$@" ;;
    haxelib) shift; run haxelib "$@" ;;
    shell) run bash ;;
    *)
        sed -n '3,/^$/s/^## \{0,1\}//p' "$0"
        exit 1
        ;;
esac
