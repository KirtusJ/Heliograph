# Heliograph

[Catalogue](CATALOGUE.md) · [Build](BUILD.md) · [Renderer API](core/README.md) · [Claim review](review/current/README.md) · [Rights](notices/Origin.md)

A port of [Kirtus Justus’s PCP-OS material lab](https://github.com/KirtusJ/pcp-os/tree/181b7fce1d4117778918cec441925fda9271fabf/store/engines/heliograph) for x86-64 Windows, Linux and Tailorbird OS. Canary draws the triangles. Humboldt drives the scenes, input, measurements and windows.

![Opening frame of the Heliograph studio](guide/Studio.png)

**Start with [Guide.html](Guide.html)** for an offline visual tour. It includes a switch between the full and adaptive galleries and a pixel difference map. All images come from the renderer. The application itself runs directly on each platform.

## Run

Clone the repository or extract the source ZIP before launching. For the two desktop versions, the single executable contains its own meshes, lighting, icons, renderer and scene program. The other files support export, verification and development.

| System | Start | What was exercised |
| --- | --- | --- |
| Windows x64 | Double-click `Heliograph.exe`. If Explorer hides extensions, choose the item whose type is Application. Only system DLLs are imported. | Cross-built, unsigned. The earlier build ran under Wine 10. This build awaits Windows testing. |
| Linux x86-64 | Run `./Heliograph` in this directory. The loader needs `libSDL2-2.0.so.0`. | Rebuilt and tested with SDL2 dummy video. |
| Tailorbird OS 2.0.0 | Follow the [build and boot instructions](tailorbird/README.md). Press Super, type Heliograph, then press Enter. | QEMU with OVMF. The image adds the application and its renderer to the guest. Copying the desktop executable into stock Tailorbird will not install it. |

If a Linux extractor discarded file modes, run `chmod +x Heliograph bin/helio`. The optional [local Debian package](desktop/linux/heliograph-lab_0.1.0-2_amd64.deb) supplies a desktop entry, icon and `heliograph-lab` command. It was tested by extraction. On Debian systems the portable app and the package use the SDL2 runtime from `libsdl2-2.0-0`.

## Try the material lab

Press **Space** to pause. Press **M** twice to compare jade and titanium with the gold surface. Switch between **1** and **5** to inspect the same pose at different mesh densities. Then alternate **4** and **6** with the scene paused. The gallery stays in place while the tessellation changes.

| Key | Scene or action |
| --- | --- |
| 1 · 5 | Single knot with 6,144 or 49,152 triangles |
| 2 · 3 · 4 | Gallery of 24 knots with 27,648, 147,456 or 1,179,648 submitted triangles |
| 6 | Gallery with mesh detail chosen from projected geometric error |
| M | Cycle the material. In the gallery this shifts the sequence across all 24 knots. |
| Space · ← · → | Pause or resume, turn left or turn right |
| B · R | Run the geometry sequence or the resolution sweep |
| T | Open or close timing help and the most recent complete report |
| H | Hide or restore the overlay on Windows and Linux |
| Esc | Close the lab |

The studio swatches and footer labels accept clicks. Clicking the subject toggles rotation. During a measurement use **1–6** to leave the test. A cancelled test leaves the last complete timing report intact.

![Adaptive gallery of 24 gold, jade and titanium knots](guide/Gallery.png)

## Export and verify

Run these examples from the port root. On Windows replace `./bin/helio` with `.\bin\helio.exe`. Keep the equals signs on literal arguments.

```sh
./bin/helio run shared/capture.txt assets/heliograph.pack =lab1 =426 =0 --allow functions --output Studio.bmp
./bin/helio run shared/capture.txt assets/heliograph.pack =4k =426 =1 --allow functions --output Jade.bmp
```

Choose `1` through `6` for clean 640 × 360 scenes. Add `lab` to include the labels. Use `hd`, `qhd` or `4k` for a single centered dense knot at 1920 × 1080, 2560 × 1440 or 3840 × 2160. Yaw ranges from 0 to 1023. Material indices are gold 0, jade 1 and titanium 2. The Windows and Linux command programs contain the same Canary module.

- **Windows** · Run `.\Verify-Windows.cmd` from a terminal in a writable copy. Leave both automatic windows open until they finish. A new `Windows-run-…` directory receives the checks, raw log and timing CSV.
- **Linux** · Run `sh verify.sh` for a quick check or `sh verify.sh all` for all 378 fixtures, full desktop sequences and failure controls. The script also checks the release manifest when present.
- **Tailorbird** · See [guest verification](tailorbird/TESTING.md) for the boot trace, displayed pixel checks, screenshots and benchmark counters.

## Evidence and limits

The [current verification](review/current/README.md) covers the Sunskip renderer, all 378 reference fixtures, the desktop controls and a Tailorbird boot. Run `sh verify.sh all` for the Linux suite.

The earlier Linux command renderer agreed with the original Rust implementation on **every 640 × 360 laboratory state** in the six-mode, 1,024-angle, three-material grid. This covers both image planes and nine counters before labels and scaling. The [comparison record](review/observations.md) distinguishes that test from the individual platform checks.

The resolution test changes render size and leaves the monitor alone. The original reference admitted five sizes. The port also renders 4K, evaluated separately against the same reference with its focal-length limit increased. Timings measure the work done by this port and its presentation backend. They cannot be used as PCP-OS page-flip rates.

The original nearest material lookup can sparkle in motion. At some angles the studio footer covers a few bottom pixels of the knot. Use **H** on desktop or export a clean image to see them. The gallery intentionally extends to the left edge. The programs target x86-64, and the desktop runtime reserves roughly 48 GiB of virtual address space. This can fail under a restrictive address-space quota even with enough physical memory.

[Build instructions](BUILD.md) · [Desktop and timing notes](desktop/README.md) · [Tailorbird integration](tailorbird/README.md) · [Renderer API](core/README.md) · [Assets](assets/ASSETS.md) · [Reference tests](tests/README.md) · [Source and rights](notices/Origin.md)

Copyright © 2026 Kirtus Justus. See [component notices](notices/Origin.md) for the applicable terms.
