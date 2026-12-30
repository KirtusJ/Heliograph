> **Historical evidence** from the original desktop and guest port. See [the current build review](../review/current/README.md) for the newer renderer.

# Tailorbird acceptance results

The release ISO and a clean rebuild were byte-identical. Both had SHA-256 `faa12856ab15038a34e2ef671f26ec9679a78b9a2915a745d3ebdfabcf613c45`. As a separate baseline check, rebuilding the unchanged upstream OS reproduced its own tracked image.

## Evidence by execution environment

| Check | Result | Evidence |
| --- | --- | --- |
| Image contents | The app’s 13,069-byte HB03 program and 133,813-byte EH02 executable matched a separate compilation. All nine source and asset entries and both manifest additions matched. | [Catalogue and counterexamples](evidence/controls.log) |
| Upstream build checks | Canary accepted 209 kernel and 294 Hall functions as always ending. Both fixed pins matched. The stock build-integrity tests passed. | [Modules](evidence/modules.log), [integrity](evidence/integrity.log) |
| Extended Hall on Linux | All 306 lab poses, 60 original resolution frames and 12 extended 4K frames matched nine counters and separate color and depth digests. Edge tests, extremes and all six adaptive comparisons also passed. | [Host Hall run](evidence/hall.log) |
| Booted guest output | Fourteen 1× captures and one 2× capture matched 3,744,000 displayed RGB pixels against Linux renders. Deliberately wrong yaw, material and client origin failed. | [Pixel checks](evidence/pixels.log), [adaptive scene](evidence/Gallery.png) |
| Booted guest telemetry | All 252 B and 72 R rows matched 2,916 counter values, frame order and completion markers. Every total equalled draw plus presentation. | [Serial extract](evidence/benchmark.log), [panel checks](evidence/panels.log) |
| Controls | Mouse actions, keyboard toggles, Escape, Alt+F4, reopen, cancel and return to the last completed report passed. | [Clicks](evidence/clicks.log), [panels](evidence/panels.log) |
| Repeated launch and focus | Free pages at eleven launches varied by one page. B stopped while Calculator had focus and continued after it closed. Each interruption at full gallery or 4K allowed one more sample before acceptance and none for the next two seconds. | [Stress run](evidence/stress.log) |
| Larger display | At 2560 × 1440 the driver captured the requested screen size, exercised window management keys and confirmed scene changes and exit. | [Large screen](evidence/large.log) |

The display comparisons cover 640 × 325 logical pixels above the status strip, also at double zoom. They omit timing, status and window corners. Full-client comparisons additionally check that opening and dismissing the panel leaves a paused scene intact and that cancellation preserves a completed panel. The booted guest reports counters and display pixels. The complete color and depth plane hashes were checked separately on Linux through the Hall built for that image.

The guest runs used QEMU 10.0.13 with OVMF, q35, two emulated CPUs, multi-threaded TCG, 1 GiB RAM, no network and a disposable virtio image. All except the larger-display case used 1280 × 800. These tests cover a live VM session. Physical hardware, installation and persistent user profiles remain untested. The companion test archive includes the input and counterexample drivers under `Oracles/tailorbird`.

## Timing report

The serial extract keeps lines beginning with `ready after`, `HELIOGRAPH`, `HFRAME` or `HRES` through the second completed report. Its SHA-256 is `fb60701c889cfaa58b7a291aa32f45bcc07232d0eb703f75f38716aee6823b2e`. [The table](evidence/summary.tsv) uses integer microseconds. The [geometry](evidence/Geometry.png) and [resolution](evidence/Resolution.png) panels show the same results rounded to hundredths of a millisecond.

The independent [replay program](report.txt) computes each rank by counting smaller and equal samples. The application uses insertion sort. Replay reuses the shared panel drawing code and compares each result to the captured pixels. The two warm-up samples per group are excluded. Each column has its own median. Total P95 uses nearest rank, so it equals the maximum for groups of ten.

In this one run, median total time was 34.75 ms in the studio, 80.22 ms for adaptive detail, 316.42 ms for full gallery and 464.92 ms at 4K. The largest single sample was 1,731.14 ms in low gallery. Emulation and shared host scheduling make the timings variable. Draw includes labels and, for R, reduction to the preview. Presentation covers scaling and handoff to the compositor. Input, serial logging and pacing are outside the timer.

The guest reported 203,406 free 4 KiB pages at app open and a minimum of 185,171 after measured frames, a difference of 71.23 MiB. This measures system-wide free pages at specific times. It cannot establish process memory use or peak allocation.

## Reproduce locally

Run from the Heliograph root after the [build](README.md). For the graphic checks use ImageMagick 7. These commands write to the disposable build directory. Use a Linux host with AVX2 for the extended Hall.

```sh
D=../guest-build
H="$D/os/hall.humboldt"
"$H" run tests/checks.txt --allow functions
"$H" run core/extremes.txt --allow functions
"$H" run tests/compare.hb assets/heliograph.pack tests/reference.tsv =all --allow functions --steps 15000000000
"$H" run tests/sweep.hb assets/heliograph.pack tests/resolution.tsv =all --allow functions --steps 15000000000

E=tailorbird/evidence
C="$D/check"
./bin/helio run tailorbird/check-log.txt "$E/benchmark.log" tests/reference.tsv tests/resolution.tsv
cp tailorbird/report.txt "$C/report.txt"
./bin/helio run "$C/report.txt" "$E/benchmark.log" =summary --output "$C/times.tsv"
cmp "$C/times.tsv" "$E/summary.tsv"
for key in B R
do
  name=Geometry
  if test "$key" = R
  then
    name=Resolution
  fi
  ./bin/helio run "$C/report.txt" "$E/benchmark.log" "=$key" --output "$C/$key.raw"
  magick "$E/$name.png" -depth 8 ppm:"$C/$key.ppm"
  ./bin/helio run tailorbird/check-screen.txt "$C/$key.ppm" "$C/$key.raw" =296,232 =1
done
magick "$E/Gallery.png" -depth 8 ppm:"$C/gallery.ppm"
./bin/helio run shared/still.txt assets/heliograph.pack =6 =428 =0 --allow functions --output "$C/gallery.raw"
./bin/helio run tailorbird/check-screen.txt "$C/gallery.ppm" "$C/gallery.raw" =296,232 =1
```

The optional upstream review tools use Python 3 with iced-x86 1.21.0. The icon comparison also uses Cairo, cairocffi, NumPy and Pillow. The launch icon passed the upstream comparison at five sizes on both light and dark backgrounds.

```sh
cd ../guest-build/os
python3 tools/approve_modules.py --canary ./canary.made --humboldt ../humboldt/humboldt
python3 tests/build_integrity.py --canary ./canary.made --humboldt ../humboldt/humboldt
python3 tests/icons.py ./hall.humboldt ../check/icon.png assets/icons/heliograph.icon
```
