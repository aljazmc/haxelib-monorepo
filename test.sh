#!/bin/bash

## Tests a library: the universal tests of tests/, which every library
## passes, each a class run with haxe --run <class> <library>, then its own
## tests, <library>/tests/TestMain.hx with utest, run with Haxe's
## interpreter and, when there is hl, compiled to HashLink, against the
## library installed from the package of Build.hx into the repository's own
## haxelib repository, .haxelib/, as lib.haxe.org would install it.
##
##   ./test.sh <library>

set -euo pipefail

cd "$(dirname "$0")"

library=${1:-}
[ -n "$library" ] || { echo "usage: ./test.sh <library>" >&2; exit 1; }
[ -f "$library/haxelib.json" ] || { echo "library not found: $library" >&2; exit 1; }
[ -f "$library/tests/TestMain.hx" ] || { echo "no $library/tests/TestMain.hx" >&2; exit 1; }

UTEST_VERSION=1.13.2

for test in tests/*.hx; do
    haxe -cp tests --run "$(basename "$test" .hx)" "$library"
done

[ -d .haxelib ] || haxelib newrepo > /dev/null
haxelib path utest > /dev/null 2>&1 || haxelib install utest "$UTEST_VERSION" --always > /dev/null

package=$(haxe --run Build "$library" | sed -n 's/^created: //p')
haxelib install "$package" --always > /dev/null

out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
compile=(haxe -cp "$library/tests" --main TestMain -lib utest -lib "$library")
"${compile[@]}" --interp
# HashLink is in the image of the CI, not on GitHub's ubuntu-latest
if command -v hl > /dev/null; then
    "${compile[@]}" --hl "$out/test.hl"
    hl "$out/test.hl"
else
    echo "hl not found: tested with Haxe's interpreter only"
fi
echo "$library: ok"
