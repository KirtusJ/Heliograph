#!/bin/sh
# Create a private .deb in an empty directory and verify it by extraction.
# This script never installs anything or changes package-manager state.
set -eu
if [ "$#" -ne 1 ]; then echo "usage: sh desktop/linux/package.sh NEW_DIRECTORY" >&2; exit 2; fi
root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
out=$(realpath -m "$1")
mkdir "$out"
cd "$out"
export SOURCE_DATE_EPOCH=1798611078
mkdir -p stage/DEBIAN stage/usr/bin stage/usr/share/applications
docs=stage/usr/share/doc/heliograph-lab
icons=stage/usr/share/icons/hicolor/scalable/apps
mkdir -p "$docs" "$icons"
cat >stage/DEBIAN/control <<'CONTROL'
Package: heliograph-lab
Version: 0.1.0-2
Section: graphics
Priority: optional
Architecture: amd64
Maintainer: Heliograph local build <root@localhost>
Depends: libc6, libsdl2-2.0-0
Description: Heliograph interactive 3D material lab
 Inspect a rotating torus knot and a 24-object gallery using a Canary
 software rasterizer and a Humboldt scene controller. Includes geometry
 and resolution tests with per-frame statistics.
CONTROL
install -m755 "$root/Heliograph" stage/usr/bin/heliograph-lab
install -m644 "$root/desktop/linux/heliograph.desktop" stage/usr/share/applications/heliograph-lab.desktop
"$root/bin/helio" run "$root/desktop/linux/launcher.svg.txt" "$root/tailorbird/heliograph.icon" --output "$icons/heliograph-lab.svg"
cat "$root/notices/Origin.md" "$root/notices/Humboldt-MIT.txt" "$root/notices/Canary-MIT.txt" > "$docs/copyright"
install -m644 "$root/desktop/linux/controls.txt" "$docs/README"
find stage -exec touch -d "@$SOURCE_DATE_EPOCH" {} +
dpkg-deb --root-owner-group -Zxz -z7 --build stage heliograph-lab_0.1.0-2_amd64.deb
dpkg-deb -x heliograph-lab_0.1.0-2_amd64.deb extracted
cmp extracted/usr/bin/heliograph-lab "$root/Heliograph"
desktop-file-validate extracted/usr/share/applications/heliograph-lab.desktop
SDL_VIDEODRIVER=dummy extracted/usr/bin/heliograph-lab --self-test
sha256sum heliograph-lab_0.1.0-2_amd64.deb
