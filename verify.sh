#!/bin/sh
# Exercise the contents of an extracted x86-64 Linux release.
# No installation, network access or changes to the source directory.
set -eu
cd "$(dirname "$0")"
mode=smoke
if [ "$#" -eq 1 ]; then mode=$1; fi
if [ "$#" -gt 1 ] || { [ "$mode" != smoke ] && [ "$mode" != all ]; }; then
    echo 'Usage: sh verify.sh [smoke|all]' >&2
    exit 2
fi
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
trap 'exit 1' HUP INT TERM
if [ -f SHA256SUMS ]; then
    sha256sum -c --quiet SHA256SUMS
    echo "PASS  release file checksums"
fi
cp shared/*.txt tests/*.txt "$work/"
for suite in compare sweep; do
    ./bin/helio make "$work/$suite.txt" --output "$work/$suite.hb"
    cmp "tests/$suite.hb" "$work/$suite.hb"
done
echo "PASS  both fixture readers rebuilt from source"
./bin/helio run tests/checks.txt --allow functions
./bin/helio run core/extremes.txt --allow functions
./bin/helio run tests/check-scale.txt --allow functions --steps 200000000
./bin/helio run shared/check-results.txt
./bin/helio run desktop/check-keys.txt
sh desktop/tests/check.sh
./bin/helio run "$work/compare.hb" assets/heliograph.pack tests/reference.tsv "=$mode" --allow functions --steps 15000000000
./bin/helio run "$work/sweep.hb" assets/heliograph.pack tests/resolution.tsv "=$mode" --allow functions --steps 15000000000
export SDL_VIDEODRIVER=dummy
./Heliograph --self-test
if [ "$mode" = all ]; then
    ./Heliograph --benchmark 2>"$work/rows"
    ./Heliograph --resolutions 2>>"$work/rows"
    verify_rows() {
        ./bin/helio run tailorbird/check-log.txt - tests/reference.tsv tests/resolution.tsv =desktop
    }
    verify_rows < "$work/rows"
    # Require a discrepancy on a deliberately changed triangle count.
    sed '0,/ source=[0-9]*/s// source=0/' "$work/rows" > "$work/changed"
    if verify_rows < "$work/changed" >"$work/control" 2>&1; then
        echo 'FAIL  log reader accepted a changed triangle count' >&2
        exit 1
    fi
    grep -q 'Expected' "$work/control" || { cat "$work/control" >&2; exit 1; }
    echo 'PASS  rejected a changed triangle count'
    if SDL_VIDEODRIVER=heliograph-invalid ./Heliograph --self-test > "$work/errors" 2>&1; then
        echo 'FAIL  startup succeeded without the requested display backend' >&2
        exit 1
    else
        test "$?" -eq 10
        echo 'PASS  failed display initialization returned 10'
    fi
fi
echo "PASS  $mode"
