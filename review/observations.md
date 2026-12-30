> **Historical evidence** from the original desktop and guest port. See [the current build review](../review/current/README.md) for the newer renderer.

# Independent checks of Heliograph

The Linux command-line renderer matched the [PCP-OS library at 181b7fce](https://github.com/KirtusJ/pcp-os/tree/181b7fce1d4117778918cec441925fda9271fabf/store/engines/heliograph) on **18,432 of 18,432 laboratory scenes**. The comparison covered all six modes, every yaw from 0 through 1,023 and all three materials. For each draw it compared the raw 640 × 360 color and reciprocal-depth planes and nine 32-bit counters before the overlay and host scaling. That is 33,974,525,952 bytes checked directly.

Both implementations use the same authored assets. The reference driver linked the original Rust library independently of the Canary and Humboldt port. The six upstream library tests passed. Agreement on this input grid can preserve defects common to both implementations.

## Evidence and limits

| Claim | Check | Observed result |
|---|---|---|
| The bundled tests reproduce the original scenes | Regenerate the [306 fixtures](../tests/reference.tsv) from the pinned checkout and cross-check the eight counters available in each of the 252 archived geometry rows. | All rows agreed. The port matched nine counters and two SHA-256 digests on each fixture. These 306 cases are a subset of the full grid. |
| Adaptive detail reproduces the original tradeoff | Compare full and adaptive galleries at six poses using the depth masks and absolute RGB differences. | Both implementations reported 553,946 union pixels, 9,129 silhouette disagreements and a summed RGB difference of 13,326,415. |
| The resolution probe scales correctly | Run twelve frames per size and compare the two complete plane digests and all counters. Check the two available counters in each archived row. | All 60 original cases and 12 extension cases matched the [resolution table](../tests/resolution.tsv). The [original driver rejected 3840 × 2160](https://github.com/KirtusJ/pcp-os/blob/181b7fce1d4117778918cec441925fda9271fabf/store/engines/heliograph/evidence/TESTING.md). Only those 12 cases use a separate reference copy with the focal limit raised from 2,048 to 4,096 to admit 2,664. |
| Failure tests can detect wrong results | Alter arguments, mesh data, material bytes, pose order, counter values and expected digests in temporary copies. | All 19 negative controls exited with status 1, the expected diagnostic and no stdout. A correctly sized, zeroed gold material passed structural admission and failed the image comparison. |
| The packaged desktops execute the workloads | Launch Linux through SDL2 and the Windows executable through Wine. Run both full benchmarks, then compare order, nine counters and timing sums. | Each completed 252 geometry and 72 resolution records. The separate interactive trials also started and cancelled both series. The Windows command emitted the expected 921,600-byte gold frame. |

## What the early builds missed

* A preview passed the first studio comparison but dropped a triangle crossing the near plane. With vertex depths 160, 210 and 220, the corrected renderer produces two clipped triangles and 426 writes. [Direct checks](../tests/checks.txt) also cover both shared diagonals, reversed and equal depths, offscreen culling and the other clipping cases.
* An early Windows build passed a hidden-window drawing check yet stayed hidden during normal launch. The original launch arguments accidentally requested a hidden window. The corrected executable explicitly shows and updates the window. Each final desktop passed its hidden readback, produced a viewable 1280 × 720 client and exited normally on Escape.
* The visible tests checked 23 captures per client. They exercised pause, material changes, swatches, rotation, function keys, the overlay, the timing panel, gallery selection and focus loss with a held arrow. The scene stopped turning when focus left and remained still after focus returned.

For each client, comparison with the original renderer matched all 748,800 displayed RGB pixels outside the title and footer rectangles in the saved jade image, and all 832,000 pixels above the gallery footer. The arrow tap advanced the held yaw by four. The initial timing panels were identical across the clients.

## Scope and replay

The display trials used an offline x86-64 Linux virtual machine, a 1440 × 900 Xvfb display, software SDL2 and 64-bit Wine 10.0. Wine reported a missing 32-bit helper during setup and returned success. The tested applications are 64-bit. Native Windows, physical display behavior and hardware frame rates remain unverified by this trial. Tailorbird has separate guest evidence.

The tested Linux desktop has SHA-256 `587d8c38f57c23301c385a43740963080ab9e5740de2a9bd4cfa08a19f2083bf`. The Windows desktop has SHA-256 `03977528c9d772266cb940e8c6e53f6ed872597643f2eb471a8c7da908331c25`.

[Run the packaged checks](../tests/README.md) to repeat the fixture comparisons. The companion verification bundle contains the upstream drivers, exact commands and logs under `Oracles/reference`. Its `Oracles/guest` directory contains the virtual display setup, captures, application logs and replay instructions.
