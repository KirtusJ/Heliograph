#!/bin/sh
# Exercise the unmodified desktop control functions with scripted events.
# Staging keeps the real platform bindings and the application tree intact.
set -eu
root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
runner=${1:-"$root/bin/helio"}
work=$(mktemp -d "${TMPDIR:-/tmp}/heliograph-nav.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
trap 'exit 1' HUP INT TERM
cp "$root"/shared/*.txt "$work/"
cp "$root"/desktop/tests/platform.txt "$root"/desktop/tests/navigation.txt "$work/"
# Import the desktop as a library. The test supplies its own main function.
if [ "$(grep -c '^fn main(' "$root/desktop/app.txt")" -ne 1 ]; then
    echo "Expected one application entry point in desktop/app.txt" >&2
    exit 1
fi
sed '/^fn main(/,$d' "$root/desktop/app.txt" > "$work/controller.txt"
"$runner" run "$work/navigation.txt" "$root/assets/heliograph.pack" --allow functions
