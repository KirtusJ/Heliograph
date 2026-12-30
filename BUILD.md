# Build Heliograph

Use an x86-64 Linux host. All commands below start from the extracted Heliograph directory. Choose unused output paths. The two cross-builds read tracked archives from pinned Git commits. They do not apply patches to those repositories. The release includes the already-baked assets, so it can be rebuilt without a Rust installation.

| Input | Required commit | Use |
| --- | --- | --- |
| [Humboldt](https://github.com/KirtusJ/Humboldt) | `32e42db79d6a222f8ee434e8cf417022855d6b6c` | Pinned host compilers, receivers and platform gate sources |
| [Canary, compiled branch](https://github.com/KirtusJ/Canary/tree/compiled) | `40454ed08d8c0da3f647e7894f0ff05c27acad36` | Rebuild the checker and compiler used by both desktop and guest builds |
| [Tailorbird OS](https://github.com/KirtusJ/Tailorbird-OS) | `8af82692479d54d6aa11be3a46fb4cc280439885` | Guest image, operating system and optional icon repaint |
| [PCP-OS](https://github.com/KirtusJ/pcp-os) | `181b7fce1d4117778918cec441925fda9271fabf` | Reference code and optional original asset bake |

## Desktop

The build uses a POSIX shell, Git, GNU tar, coreutils, grep, sed, GNU binutils with x86-64 support and the SDL2 runtime. It invokes the pinned Humboldt executable included in the Humboldt repository. No MinGW SDK, C compiler, Python application or external model files are needed. Existing local clones at these commits also work.

```sh
git clone https://github.com/KirtusJ/Humboldt ../Humboldt
git -C ../Humboldt checkout --detach 32e42db79d6a222f8ee434e8cf417022855d6b6c
git clone --branch compiled https://github.com/KirtusJ/Canary ../Canary
git -C ../Canary checkout --detach 40454ed08d8c0da3f647e7894f0ff05c27acad36
sh desktop/build.sh ../Humboldt ../Canary ../desktop-out
```

Compare all five products from a fresh build to this snapshot. A different linker or host can affect binary layout. Investigate any difference before using the recorded test results for changed binaries.

```sh
for item in Heliograph Heliograph.exe bin/helio bin/helio.exe bin/render.canary
do
    cmp "$item" "../desktop-out/$item" || exit 1
done
sh verify.sh all
```

The [build log](review/current/build.log) records the SHA-256 values. The [checker listing](review/current/renderer.txt) shows 29 accepted functions. Canary reports that each ends and gives a stack bound of 1,000 bytes for the top-level draw. The builder omits some internal helpers from Humboldt’s public argument adapter because they accept more than three arguments. They remain available to direct Canary calls. The build checks all three public entry points.

### What the linker receives

1. [Canary source](core/render.txt) becomes an accepted `render.canary` module. Binding it to Humboldt produces the two optional command executables.
2. The builder stages [the application](desktop/app.txt), shared library and one platform adapter side by side. It emits Humboldt HB03 and executable code, then runs the matching EH02 receiver before packaging.
3. [The archive writer](desktop/gate/archive.txt) embeds the receiving runtime, scene code, asset pack, bound functions and icon. [Gate preparation](desktop/gate/prep.txt) and [binding generation](desktop/gate/bindings.txt) specialize the stock x86-64 Humboldt gate for the two lists of system calls. Assembly and linker syntax occur at this platform boundary. The generator and Windows PE writer are Humboldt programs.
4. Linux links a position-independent executable to SDL2. The Windows path lays out imports and writes a PE32+ GUI image with a five-size icon tree. There is no extra desktop language runtime to install.

The Canary check applies to the renderer module. It does not validate operating-system implementations, foreign calls, the image writer, the generator, asset authorship or benchmark accuracy.

### Optional Debian package

```sh
sh desktop/linux/package.sh ../deb-out
cmp desktop/linux/heliograph-lab_0.1.0-2_amd64.deb ../deb-out/heliograph-lab_0.1.0-2_amd64.deb
```

This requires `dpkg-deb` and `desktop-file-validate`. It uses the executable at the release root, sets a fixed source epoch, extracts the candidate package in a new directory and runs the extracted app’s self-test. No maintainer script is used. An actual package-manager installation and desktop menu refresh remain untested.

## Tailorbird

```sh
git clone https://github.com/KirtusJ/Tailorbird-OS ../Tailorbird-OS
git -C ../Tailorbird-OS checkout --detach 8af82692479d54d6aa11be3a46fb4cc280439885
sh tailorbird/build.sh ../Tailorbird-OS ../Humboldt ../Canary ../guest-build
sha256sum ../guest-build/os/made.iso
```

Expect `72555d4b6459f87b0700b41a711f69415c3808ac67cc08f8fb38b3df684fcb71`. In the build directory the overlay registers a launcher entry, stages the shared scene and pack, and extends the Hall shared function set. The original kernel remains pinned. The new Hall has its own fixed expected digest. Changes to these functions require reviewing and rebuilding that component. See [the guest guide](tailorbird/README.md) for local QEMU arguments and [the guest trials](tailorbird/TESTING.md) for coverage.

## Optional authoring and external trials

[ASSETS.md](assets/ASSETS.md) describes rebuilding the asset pack and multi-size icon. The separate evidence archive includes Rust reference drivers, Python and shell test harnesses, logs and replay instructions. These external tools are not linked into the applications. The [reference tests](tests/README.md) included here run with the packaged Humboldt commands.
