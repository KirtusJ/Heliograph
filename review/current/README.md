# Adversarial claim review · 30 December 2026

**Question.** Does this standalone port carry the renderer from the latest local Sunskip 64 Palace build, and which platform claims can be repeated?

| Possible failure | Check and result |
| --- | --- |
| An older renderer was packaged under a new name | Compared the renderer, HUD and Linux runner to the Palace inputs. All three matched byte for byte. The original standalone renderer had 22 Canary functions. This [checker listing](renderer.txt) has 29, including the expansion path. |
| Source changed while the executables stayed old | Rebuilt the desktop pair, both Humboldt runners and the CN02 module from the [pinned inputs](../../BUILD.md). The [build log](build.log) gives each digest. The [Debian package](debian.log) was extracted, compared with the standalone Linux binary and self-tested. |
| A visually similar image hides a depth or coverage error | The [Linux suite](linux.log) passed 306 poses, 60 original resolution frames and 12 additional 4K frames. Checks cover both image planes and nine counters. Expansion tests cover pitch, final rows and invalid sizes. |
| The verifier accepts bad results | It rejected a deliberately altered triangle count. A deliberately invalid SDL backend produced exit code 10. |
| Tailorbird embeds different program bytes | [Image checks](image.log) compared 13,096 bytes of HB03 and 134,145 bytes of EH02 with a separate compilation, plus nine inputs and two manifest entries. A second clean build produced an identical image. |
| The image passes a static check but cannot start the lab | QEMU with OVMF started the guest. The launcher opened Heliograph, key 6 selected the adaptive gallery, and Esc closed it. See the [serial trace](guest.log) and the capture below. |
| The cross-build establishes Windows compatibility | The x64 executable was produced. The earlier Wine run covers an older binary. This revision still needs a runtime test on Windows. |

![Rebuilt Heliograph gallery in Tailorbird OS](Gallery.png)

## Reproduction boundary

Run `sh verify.sh all` from the repository root on x86-64 Linux. Follow [the build instructions](../../BUILD.md) for the platform builds. The new guest image SHA-256 is `72555d4b6459f87b0700b41a711f69415c3808ac67cc08f8fb38b3df684fcb71`. Build paths in the logs are shortened for portability.

The [earlier exhaustive comparison](../observations.md), older files directly under `review/` and the original `tailorbird/evidence/` describe the initial port. The 18,432-state comparison and earlier platform timings were not repeated for this snapshot. No physical-hardware performance or external certification claim is made.

