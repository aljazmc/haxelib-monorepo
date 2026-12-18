#!/bin/bash

## Haxe and haxelib of haxelib-monorepo, in Docker (aljazmc/heaps-buildforlinux, as in the CI):
##
##   ./project.sh test <library>     test it with utest, interpreted and on HashLink
##   ./project.sh build <library>    check it and pack it into build/<library>-<version>.zip
##   ./project.sh check [library]    test every library, or one, against its package, as the
##                                   release workflow does
##   ./project.sh lint               check the shell scripts with ShellCheck, as the CI does
##   ./project.sh haxe <args>        run Haxe, e.g. ./project.sh haxe --version
##   ./project.sh haxelib <args>     run haxelib on .haxelib/, e.g. ./project.sh haxelib list
##   ./project.sh clean [-n]         remove build/ and .haxelib/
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

## check [package]: packs every library of .github/packages.sh, or the one given, and
## tests it, installed from its package, interpreted and on HashLink, as the
## release workflow does
check() {
    local packages=() package
    if [ -n "${1:-}" ]; then
        .github/packages.sh path "$1" > /dev/null
        packages=("$1")
    else
        mapfile -t packages < <(.github/packages.sh list)
    fi
    for package in "${packages[@]}"; do
        run ./test.sh "$package"
        echo "$package: ok"
    done
}

clean() {

    ## Removes build/ and the haxelib repository of test.sh, .haxelib/, after
    ## stopping the containers: ./project.sh clean [-n], -n listing them only;
    ## without -n it prints nothing unless something fails. It works in the
    ## repository of this script whichever directory it runs from, and removes
    ## only files git ignores and does not track, so never a committed file, a
    ## secret or the editor's and Claude's files.
    local dry=""
    case "${1:-}" in
        "") ;;
        -n | --dry-run) dry=1 ;;
        *)
            echo "usage: ./project.sh clean [-n]" >&2
            exit 1
            ;;
    esac

    local root
    root=$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")
    cd "$root" || exit 1
    if [[ "$(git rev-parse --show-toplevel 2> /dev/null)" != "$root" ]]; then
        echo "clean: $root is not the root of a git repository, nothing removed" >&2
        exit 1
    fi

    # whole folders, each only if git ignores it and tracks nothing in it
    local folders=(build .haxelib) folder
    local file

    local remove=()
    for folder in "${folders[@]}"; do
        [[ -e "$folder" ]] || continue
        if ! git check-ignore -q "$folder/"; then
            echo "clean: keeping $folder, git does not ignore it" >&2
        elif [[ -n "$(git ls-files -- "$folder")" ]]; then
            echo "clean: keeping $folder, git tracks files in it" >&2
        else
            remove+=("$folder")
        fi
    done

    if [[ -n "$dry" ]]; then
        if docker info > /dev/null 2>&1; then
            echo "would stop and remove the containers and the network"
        fi
        for file in "${remove[@]}"; do
            echo "would remove $file"
        done
        return 0
    fi

    if docker info > /dev/null 2>&1; then
        docker compose --progress quiet down --volumes --remove-orphans
    fi
    for file in "${remove[@]}"; do
        rm -rf -- "$file"
    done

}

case "${1:-}" in
    test) need test "${2:-}"; run ./test.sh "$2" ;;
    build) need build "${2:-}"; run haxe --run Build "$2" ;;
    check) check "${2:-}" ;;
    lint) run shellcheck project.sh test.sh ;;
    haxe) shift; run haxe "$@" ;;
    haxelib) shift; run haxelib "$@" ;;
    shell) run bash ;;
    clean) shift; clean "$@" ;;
    *)
        sed -n '3,/^$/s/^## \{0,1\}//p' "$0"
        exit 1
        ;;
esac
