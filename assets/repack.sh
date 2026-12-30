#!/bin/sh
# Optional authoring check. Only the original PCP-OS baker uses rustc.
set -eu
if [ "$#" -ne 4 ]; then
    echo 'Usage: sh assets/repack.sh PCP_OS HUMBOLDT TAILORBIRD_OS NEW_DIRECTORY' >&2
    exit 2
fi
pcp=$(realpath "$1")
hb=$(realpath "$2")
tb=$(realpath "$3")
d=$(realpath -m "$4")
check() {
    test "$(git -C "$1" rev-parse HEAD)" = "$2" || {
        echo "Expected $1 at $2" >&2
        exit 1
    }
}
check "$pcp" 181b7fce1d4117778918cec441925fda9271fabf
check "$hb" 32e42db79d6a222f8ee434e8cf417022855d6b6c
check "$tb" 8af82692479d54d6aa11be3a46fb4cc280439885
cd "$(dirname "$0")/.."
mkdir "$d"
mkdir "$d/baked" "$d/icon"
git -C "$pcp" show HEAD:store/engines/heliograph/build.rs > "$d/original.rs"
git -C "$hb" show HEAD:humboldt > "$d/humboldt"
chmod +x "$d/humboldt"
rustc --version
rustc -O --edition 2021 "$d/original.rs" -o "$d/baker"
(cd "$d" && OUT_DIR="$d/baked" ./baker)
"$d/humboldt" run assets/pack.txt --read "$d/baked" --output "$d/heliograph.pack"
for part in icon draw font; do
    git -C "$tb" show "HEAD:lib/$part.txt" > "$d/icon/$part.txt"
done
cp assets/icon-bake.txt "$d/icon/"
"$d/humboldt" run "$d/icon/icon-bake.txt" tailorbird/heliograph.icon --output "$d/icons.bgra"
for item in heliograph.pack icons.bgra; do
    cmp "$d/$item" "assets/$item"
    sha256sum "assets/$item"
done
