# Desktop operation and measurement

The two launchers share [app.txt](app.txt), [keys.txt](keys.txt), the [scene](../shared/scene.txt), the [Canary renderer](../core/render.txt) and [statistics](../shared/results.txt). The operating-system adapter owns the window, clock, input queue and final transfer of pixels.

## Presentation

**Linux** uses the [SDL2 adapter](linux/platform.txt) with a 32-bit texture and a logical viewport. **Windows** uses the [Win32 adapter](windows/platform.txt) with a top-down DIB and GDI. System handles remain in the platform gate. The lab uses the original 640 × 360 raster. Resizing changes its presentation size and maps pointer coordinates back to the raster. The initial size depends on the available work area. A fitted window can introduce bars or interpolation.

The geometry test **B** presents the lab with its counters. The resolution test **R** allocates a fresh color and depth target per frame, draws the dense centered gold mesh and submits the complete raster to the window system. The window title indicates the current size. A 3840 × 2160 frame uses 66,355,200 bytes for the two planes alone. A backend unable to allocate or show a target can terminate the test. The program does not change desktop resolution or refresh rate.

## Automatic modes

| Flag | Behavior |
| --- | --- |
| `--self-test` | Exercise event delivery, the timing panel, all six scenes and display readback without requiring a visible interactive session. A functioning display backend is needed. |
| `--benchmark` | Run 42 frames per scene in order 1, 5, 2, 3, 6, 4. Each starts at angle 426, advances by seven and resets the material offset to zero. |
| `--resolutions` | Run 12 angles per size, starting at 426 with a step of five. Widths and heights are 640 × 360, 1280 × 720, 1920 × 1080, 2560 × 1440, 2560 × 1600 and 3840 × 2160. |

Use one flag at a time. Keep the benchmark windows open and leave the controls alone until completion. A normal user close can return success before the test finishes. Check the completion record, frame count and order. A display-open failure returns 10. A failed render-target setup or presentation returns 11.

### Linux

```sh
./Heliograph --benchmark 2>run.log
./Heliograph --resolutions 2>>run.log
./bin/helio run tailorbird/check-log.txt run.log tests/reference.tsv tests/resolution.tsv =desktop
./bin/helio run shared/profile.txt run.log =desktop --output timing.csv
```

Use a fresh log name for a new pair. The first command overwrites its log. The [included sample](../review/linux.log) used `SDL_VIDEODRIVER=offscreen SDL_RENDER_DRIVER=software` for both runs. Its [CSV](../review/linux.csv) records measurements on a virtualized Linux host with other activity. It is a format example, not a performance target. For the visible Linux and Wine tests see the guest evidence in the separate evidence archive.

### Windows

From a terminal in a writable copy, run `.\Verify-Windows.cmd`. It performs the geometry and arithmetic tests, self-test and both automatic runs, checks the 324 records, then emits a timing CSV. It creates a fresh directory under the current release. This also avoids relying on an interactive terminal to wait for a GUI executable. The check does not install software.

On Microsoft Windows, the remaining platform acceptance test should also cover a normal launch from Explorer, a visible window, T, material and scene switches, resize, minimize, restoration, display scaling and Escape. A successful hidden self-test alone misses normal-window behavior.

### Guest serial logs

Use the complete B then R log supplied with this release or capture a new log from Tailorbird.

```sh
./bin/helio run tailorbird/check-log.txt tailorbird/evidence/benchmark.log tests/reference.tsv tests/resolution.tsv
./bin/helio run shared/profile.txt tailorbird/evidence/benchmark.log =tailorbird --output guest.csv
cmp guest.csv review/tailorbird.csv
```

The first program verifies both test sequences, nine counters per frame and the timing sums. The second accepts one or more uninterrupted complete tests, up to 128 per log. It verifies record order and arithmetic, then applies the on-screen statistics. It does not establish the source of the values or check counter values against the references. Select the appropriate log format. Desktop and guest end markers differ.

## Reading the measurements

| Field | Meaning |
| --- | --- |
| `tier` | Scene number minus one. The order is 0, 4, 1, 2, 5, 3. |
| `source`, `tris` | Triangles at source density and triangles submitted after the detail selection |
| `culled`, `transformed` | Triangles skipped by whole-instance culling and vertices transformed |
| `raster`, `sampled`, `zpass_tris` | Triangles reaching rasterization, covering at least one pixel, and passing depth at least once |
| `covered`, `zpass_px` | Covered samples and successful depth writes, including repeated writes to the same pixel |
| `render_us`, `present_us` | Draw and presentation elapsed microseconds |
| `total_us` | Sum for that frame. The input pump, target reconfiguration, logging and frame-pacing delay are outside the interval. |

The report removes the first two frames of each group. It takes integer medians independently for draw, presentation and their sum. It also sorts the totals and takes nearest-rank p95 and maximum. With 40 retained geometry frames p95 is the 38th value in ascending order. With 10 resolution frames it is the 10th. In either test the report is replaced only on completion.

The original PCP-OS driver switched display modes, used page-flip markers and paused between sizes. This port records per-frame times in the program, includes allocation in the R draw interval and fits the output into a window. Tailorbird also generates a preview during draw. Physical scanout is unmeasured. Neither direct comparisons to original host marker timings nor comparisons between emulators and physical hardware are supported.

## Replay and pixel comparison

```sh
bash desktop/replay.sh Heliograph-Replay.mp4
./bin/helio run shared/difference.txt assets/heliograph.pack =426 =stats --allow functions
./bin/helio run shared/difference.txt assets/heliograph.pack =426 =map --allow functions --output difference.bgra
```

The optional video script pipes 1,024 generated frames to FFmpeg. It uses a nominal 40 frames per second, nearest-neighbor doubling and silent H.264. It requires FFmpeg with libx264, ffprobe and a new output path. It is an offline render. The [difference program](../shared/difference.txt) emits statistics or 640 × 360 raw BGRX. Amber means exactly one depth plane has an object. Teal intensity uses four times the largest absolute RGB channel difference at shared foreground pixels, clamped to 255. The guide stores lossless PNGs of this map and both input frames.
