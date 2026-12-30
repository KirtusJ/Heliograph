#!/bin/sh
# Linux x86-64 cross-build of the two desktop ports. The app, binding
# generator, packer and PE writer are Humboldt. The kernel is Canary.
set -eu
if [ "$#" -ne 3 ]; then
    echo "usage: sh desktop/build.sh HUMBOLDT CANARY NEW_DIRECTORY" >&2
    exit 2
fi
humboldt=$(realpath "$1")
canary=$(realpath "$2")
dest=$(realpath -m "$3")
root=$(cd "$(dirname "$0")/.." && pwd)
mkdir "$dest"
cd "$dest"
mkdir build bin
extract() {
    test "$(git -C "$1" rev-parse HEAD)" = "$2" || {
        echo "Expected $1 revision $2" >&2
        exit 1
    }
    mkdir "$3"
    git -C "$1" archive HEAD -o "$dest/build/git.tar"
    tar -xf build/git.tar -C "$3"
    rm build/git.tar
}
extract "$humboldt" 32e42db79d6a222f8ee434e8cf417022855d6b6c build/Humboldt
extract "$canary" 40454ed08d8c0da3f647e7894f0ff05c27acad36 build/Canary
hs="$dest/build/Humboldt/src"
hb="$dest/build/Humboldt/humboldt"
cn="$dest/build/canary"
d="$root/desktop"
(
    cd build/Canary
    "$hb" run tools/build.txt --read . --allow programs --allow log --output ../canary.arc
    "$hb" run "$hs/build.hb" ../canary.arc --read "$hs" --allow programs --output "$cn" --executable
)
"$cn" make "$root/core/render.txt" -o bin/render.canary
"$cn" check bin/render.canary
"$cn" show bin/render.canary > build/contracts.txt
"$cn" humboldt bin/render.canary "$hb" -o bin/helio
"$cn" humboldt bin/render.canary "$hb.exe" -o bin/helio.exe
bin/helio functions | grep '^helio_validate('
bin/helio functions | grep '^helio_draw('
bin/helio functions | grep '^helio_twice('

cd build
"$hb" run "$d/gate/prep.txt" "$hs/gate.s" =gate --output gate.s
"$hb" run "$d/gate/prep.txt" "$hs/windows.s" =windows --output windows.s
for platform in linux windows; do
    (
        mkdir "$platform"
        cd "$platform"
        cp "$root"/shared/*.txt "$d/app.txt" "$d/keys.txt" "$d/$platform/platform.txt" .
        "$hb" make app.txt --output app.hb
        "$hb" code app.hb app.eh
        test "$("$hb" run "$hs/eh02.hb" app.eh)" = 1 || { echo "EH02 rejected $platform" >&2; exit 1; }
        "$hb" run "$d/gate/archive.txt" "$dest/bin/helio" app.eh app.hb \
            "$root/assets/heliograph.pack" --read "$root/assets" --allow programs --output app.arc
        "$hb" run "$d/gate/bindings.txt" "$d/$platform/calls.map" \
            "=$platform" --output bindings.s
        if [ "$platform" = linux ]; then
            as -I "$hs" --64 ../gate.s -o gate.o
            ld -z noexecstack -z relro -z now -pie -e _start \
                --dynamic-linker /lib64/ld-linux-x86-64.so.2 gate.o \
                -l:libSDL2-2.0.so.0 -o "$dest/Heliograph"
        else
            as -I .. --defsym WINDOWS=1 --64 ../gate.s -o gate.o
            ld -T "$d/windows/pe.ld" gate.o -o gate.elf
            objcopy -O binary -j .text gate.elf gate.bin
            objcopy -O binary -j .imports gate.elf gate.imports
            "$hb" run "$d/windows/pe.txt" app.arc gate.bin gate.imports "$root/assets/icons.bgra" \
                --output "$dest/Heliograph.exe"
        fi
    )
done
cd "$dest"
bin/helio run "$root/tests/checks.txt" --allow functions
bin/helio run "$root/core/extremes.txt" --allow functions
bin/helio run "$root/shared/check-results.txt"
bin/helio run "$d/check-keys.txt"
sh "$d/tests/check.sh" "$dest/bin/helio"
SDL_VIDEODRIVER=dummy ./Heliograph --self-test
sha256sum Heliograph Heliograph.exe bin/*

