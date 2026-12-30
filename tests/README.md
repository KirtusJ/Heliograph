# Verifying Heliograph

Run these commands from the top of the extracted port directory. These four checks use the packaged Canary functions. They do not create a window or change the display mode.

## Linux

```sh
./bin/helio run tests/checks.txt --allow functions
./bin/helio run core/extremes.txt --allow functions
./bin/helio run tests/compare.hb assets/heliograph.pack tests/reference.tsv =smoke --allow functions --steps 15000000000
./bin/helio run tests/sweep.hb assets/heliograph.pack tests/resolution.tsv =smoke --allow functions --steps 15000000000
```

## Windows PowerShell

```powershell
.\bin\helio.exe run tests/checks.txt --allow functions
.\bin\helio.exe run core/extremes.txt --allow functions
.\bin\helio.exe run tests/compare.hb assets/heliograph.pack tests/reference.tsv =smoke --allow functions --steps 15000000000
.\bin\helio.exe run tests/sweep.hb assets/heliograph.pack tests/resolution.tsv =smoke --allow functions --steps 15000000000
```

Replace `=smoke` with `=all` in the last two commands for all 306 scene and 72 resolution fixtures. A successful run prints PASS and exits with status zero. A mismatch stops at the failed check. The step allowance includes hashing two entire image planes, up to 33,177,600 bytes each. The runtime's default 256 MiB memory allowance suffices for both passes.

## Reading a result

| File | Checks | Where the expectations come from |
|---|---|---|
| `checks.txt` | Mesh admission, invalid target arguments, both shared-edge diagonals, reverse and equal depth, offscreen culling, winding and nine clipping or depth cases | [Upstream tests](https://github.com/KirtusJ/pcp-os/blob/181b7fce1d4117778918cec441925fda9271fabf/store/engines/heliograph/src/checks.rs) and additional direct draws |
| `../core/extremes.txt` | Large intermediate values, 4,096 projection samples, clipped diagonals, 4,096-pixel spans and the largest valid vertex index | Direct integer calculations, coverage and sentinel checks |
| `compare.hb` | Controls, level selection, 18 or 306 laboratory frames, six full/adaptive image pairs | `reference.tsv` and the original six-pose error totals |
| `sweep.hb` | One or twelve poses at each of six raster sizes | `resolution.tsv` from the five original sizes and the separately identified 4K extension |

The first three columns identify the case. Each row then contains nine unsigned 32-bit counters in the same order as the renderer. A reported counter index of zero means source triangles. The last two columns are SHA-256 digests of separate row-major little-endian planes. The color plane stores blue, green, red and a zero byte per pixel. The depth plane stores a signed 32-bit reciprocal depth. The scene digest includes the background and contact shadow where applicable, before the HUD or any host scaling.

Each gallery comparison first checks that the full and adaptive views describe 1,179,648 source triangles and that adaptive submission stays below one sixth of full detail. It removes the studio background using the zero-depth mask and compares angles 426, 468, 510, 552, 594 and 636. The original combined result is 553,946 union pixels, 9,129 silhouette disagreements and 13,326,415 absolute RGB channel units. A looser silhouette or color tolerance cannot conceal a mismatch in the two plane digests.

The original display driver rejected 3840 × 2160. That pose needs a focal length of 2,664, which exceeds the upstream constructor limit of 2,048. The final 12 resolution rows use a separate reference build with only that assertion raised to 4,096. They test the extension and say nothing about a monitor's available display modes.

## Rebuilding the test programs

Humboldt resolves `use` imports beside the source. Compile from a temporary directory containing the listed tests and current shared sources to ensure a local scene edit enters the test programs. The distributed bytecode contains a snapshot of the scene code. Direct geometry checks call the current bound machine code on each run.

```sh
stage=$(mktemp -d)
cp shared/scene.txt shared/probe.txt tests/compare.txt tests/controls.txt tests/digest.txt tests/fixture.txt tests/sweep.txt "$stage/"
./bin/helio make "$stage/compare.txt" --output "$stage/compare.hb"
./bin/helio make "$stage/sweep.txt" --output "$stage/sweep.hb"
cmp "$stage/compare.hb" tests/compare.hb
cmp "$stage/sweep.hb" tests/sweep.hb
```

The separate verification bundle provides a Rust driver for the original PCP-OS library and instructions to regenerate both tables. It also compares raw color, depth and counter streams directly across all six scenes, 1,024 yaw positions and three materials. The digest helper adapts [Humboldt's sums program](https://github.com/KirtusJ/Humboldt/blob/32e42db79d6a222f8ee434e8cf417022855d6b6c/programs/sums.hn) under its [MIT license](../notices/Humboldt-MIT.txt).

See [independent observations](../review/observations.md) for the actual runs, negative controls and platform limits.
