#!/bin/sh
# Host-only build entry point. The three source repositories remain untouched.
set -eu
if [ "$#" -ne 4 ]; then
    echo "Usage: sh tailorbird/build.sh TAILORBIRD_OS HUMBOLDT CANARY NEW_DIRECTORY" >&2
    exit 2
fi
os=$(realpath "$1")
hb=$(realpath "$2")
cn=$(realpath "$3")
dest=$(realpath -m "$4")
check_rev() {
    test "$(git -C "$1" rev-parse HEAD)" = "$2" || {
        echo "Expected revision $2 in $1" >&2
        exit 1
    }
}
check_rev "$os" 8af82692479d54d6aa11be3a46fb4cc280439885
check_rev "$hb" 32e42db79d6a222f8ee434e8cf417022855d6b6c
check_rev "$cn" 40454ed08d8c0da3f647e7894f0ff05c27acad36
cd "$(dirname "$0")/.."
project=$PWD
mkdir "$dest"
# Use tracked bytes even when the caller has pending edits or local builds.
unpack() {
    mkdir "$dest/$2"
    git -C "$1" archive --format=tar HEAD > "$dest/source.tar"
    tar -xf "$dest/source.tar" -C "$dest/$2"
    rm "$dest/source.tar"
}
unpack "$os" os
unpack "$hb" humboldt
unpack "$cn" canary
s="$dest/os"
"$dest/humboldt/humboldt" run tailorbird/stage.txt "$s/system.txt" \
    "$s/assets/apps.txt" "$s/build.txt" --read . --write "$s"
cd "$s"
sh tools/make.sh ../humboldt ../canary
./hall.humboldt functions | grep '^helio_validate('
./hall.humboldt functions | grep '^helio_draw('
./hall.humboldt functions | grep '^helio_twice('
# Compile the program again outside the image builder, then compare its
# portable and executable bytes with the boot catalogue and staged inputs.
check="$dest/check"
mkdir "$check"
cp lib/*.txt programs/heliograph.txt "$check/"
h="$dest/humboldt/humboldt"
"$h" make "$check/heliograph.txt" --output "$check/program.hb"
"$h" code "$check/program.hb" "$check/program.eh"
cd "$project"
"$h" run tailorbird/check-image.txt "$s/made.iso" "$check/program.hb" \
    "$check/program.eh" --read . --memory 600000000
echo "Built $s/made.iso"
