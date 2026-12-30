# Heliograph in Tailorbird OS 2.0.0

The live image starts the normal Tailorbird desktop. Press **Super**, type **Heliograph** and press **Enter**. The launcher opens a single Humboldt application. Its Canary renderer runs locally in Tailorbird’s shared runtime, called the Hall.

![Adaptive gallery running on the live Tailorbird desktop](../review/current/Gallery.png)

## Controls

Press **1** or **5** for the single knot, **2**, **3** or **4** for the 24-knot gallery, and **6** for adaptive detail. **M** cycles materials. **Space** pauses and the arrow keys rotate. Click the footer labels or the swatches in either single-knot scene. Click the image to hold or resume it. **Esc** closes the window.

**B** runs 42 poses per scene, in order 1, 5, 2, 3, 6, 4. **R** renders 12 poses per size, from 640 × 360 through 3840 × 2160. The first two frames in each group remain in the log and are excluded from the statistics. **T** opens help or the last completed timing report. A scene key cancels an active run. Switching away pauses it, and interrupted runs preserve the last complete report.

R allocates a full color and depth target for each sample. The window displays a 640 × 360 preview and preserves the 16∶10 target’s aspect ratio. The last 12 samples are a [4K extension](../tests/README.md) beyond the original working focal limit. The guest does not switch display modes. Window resizing uses exact copies at 1×, nearest-neighbor replication for integer zooms and the system scaler for fractional zooms. The system scaler switches to nearest sampling above 3×.

## Build from source

Use x86-64 Linux, a shell, Git, tar and GNU coreutils. Run from the Heliograph root. The three pinned source trees can be existing local clones. The output directory must be new.

```sh
git clone https://github.com/KirtusJ/Tailorbird-OS ../Tailorbird-OS
git -C ../Tailorbird-OS checkout 8af82692479d54d6aa11be3a46fb4cc280439885
git clone https://github.com/KirtusJ/Humboldt ../Humboldt
git -C ../Humboldt checkout 32e42db79d6a222f8ee434e8cf417022855d6b6c
git clone --branch compiled https://github.com/KirtusJ/Canary ../Canary
git -C ../Canary checkout 40454ed08d8c0da3f647e7894f0ff05c27acad36
sh tailorbird/build.sh ../Tailorbird-OS ../Humboldt ../Canary ../guest-build
sha256sum ../guest-build/os/made.iso
```

The expected SHA-256 of the 101,732,352-byte image is `72555d4b6459f87b0700b41a711f69415c3808ac67cc08f8fb38b3df684fcb71`. The image is built locally.

The wrapper takes Git archives of tracked commits. It leaves local edits in the three upstream repositories untouched. [stage.txt](stage.txt) adds the app, icon, asset pack, shared sources and two manifest entries to the private build tree. [heliograph.txt](heliograph.txt) handles the window, input, pacing, screen copies and telemetry. The scene, timing panel and rasterizer come from the same sources as the desktop ports.

Tailorbird pins the machine code it loads. Adding the 29 renderer functions and the packed rectangle copy helper changes the Hall. The staging program requires Tailorbird’s original pin and substitutes the fixed digest of this extended Hall. The kernel pin is unchanged. A future renderer change requires reviewing and rebuilding the extended Hall. Tailorbird’s [approval tool](https://github.com/KirtusJ/Tailorbird-OS/blob/8af82692479d54d6aa11be3a46fb4cc280439885/tools/approve_modules.py) can produce a separate proposal. The build never derives a replacement pin from its current output.

After the stock build finishes, the wrapper checks the three exported entry points. It recompiles the guest program separately and [checks the image catalogue](check-image.txt) for the resulting Humboldt bytecode, Emperor executable code, nine source and asset files, and the launcher and system entries.

## Boot without installing

Run from the Heliograph root after the build above. This command uses Debian-style 4 MiB OVMF firmware paths, a disposable virtual disk and no network device. Changes disappear on exit. Use a fresh log filename to preserve an earlier run.

```sh
qemu-system-x86_64 -machine q35 -m 1024 -smp 2 -cpu max -accel tcg,thread=multi \
  -drive if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE_4M.fd \
  -drive if=pflash,format=raw,snapshot=on,file=/usr/share/OVMF/OVMF_VARS_4M.fd \
  -drive if=none,id=hg,format=raw,snapshot=on,file=../guest-build/os/made.iso \
  -device virtio-blk-pci,drive=hg,bootindex=0 \
  -vga none -device VGA,edid=on,xres=1280,yres=800,vgamem_mb=64 \
  -nic none -serial file:../guest-session.log
```

## Check a run

Run **B** and **R** once each in that order and wait for both to finish. Replace the bundled log below with `../guest-session.log` to check the new session. Extra benchmark rows, missing rows and incorrect completion markers fail the test.

```sh
./bin/helio run tailorbird/check-log.txt tailorbird/evidence/benchmark.log \
  tests/reference.tsv tests/resolution.tsv
```

The checker verifies all nine counters and the sum of draw and presentation time per frame. It also verifies the presence of system free-page readings in the guest contract. An optional fourth argument `=desktop` selects the desktop telemetry format. See [test evidence and limitations](TESTING.md) for screenshot replay, independent panel calculations and the extended Hall tests. The companion test archive contains the QEMU input driver in `Oracles/tailorbird`.
