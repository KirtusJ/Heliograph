# Geometry, materials and launcher art

The release includes the original PCP-OS geometry and lighting. The application reads fixed byte arrays. The desktop build embeds those bytes so moving the launcher away from this directory does not affect the lab. The command-line tools take the pack as a file argument.

## Rebuild from the upstream authoring program

From the port root, use the exact source revisions in [BUILD.md](../BUILD.md). Supply the location of three local Git repositories and a new directory. This optional check is the only step in the port directory that needs Rust. The interactive programs, desktop cross-build, live-image build and built-in tests use the completed pack.

```sh
sh assets/repack.sh ../pcp-os ../Humboldt ../Tailorbird-OS ../recreated-assets
```

The script obtains the original [build.rs](https://github.com/KirtusJ/pcp-os/blob/181b7fce1d4117778918cec441925fda9271fabf/store/engines/heliograph/build.rs) from the pinned commit. It runs the upstream authoring code, then [pack.txt](pack.txt) checks the file lengths, sine table and sampled geometric errors of 48, 9 and 0 model units. The final comparison checks every byte. Compiler and math-library differences during baking could change a table entry. An unexpected hash needs investigation before changing any reference images.

## HG01 layout

Byte offsets are zero-based. All multi-byte fields use little-endian order.

| Offset | Bytes | Contents |
| ---: | ---: | --- |
| 0 | 4 | ASCII magic HG01 |
| 4 | 2,048 | 1,024 signed Q14 sine samples over a turn |
| 2,052 | 65,536 | Gold material |
| 67,588 | 65,536 | Jade material |
| 133,124 | 65,536 | Titanium material |
| 198,660 | 12,108 | Low mesh, 576 vertices and 1,152 triangles |
| 210,768 | 64,524 | Medium mesh, 3,072 vertices and 6,144 triangles |
| 275,292 | 516,108 | Dense mesh, 24,576 vertices and 49,152 triangles |

Each material is a 128 × 128 view-space light capture. Indexed vertex normals address that map. Highlights can jump between adjacent texels as the model turns. The floor shadow is a separate soft ellipse. The scene does not compute reflections between objects. The [mesh contract](../core/README.md) describes each mesh record. The program checks its dimensions, radius and indices at startup.

## Icons

[The source drawing](../tailorbird/heliograph.icon) belongs to the Tailorbird overlay. [icon-bake.txt](icon-bake.txt) calls the pinned OS painter on black and white backgrounds, converts the result to straight BGRA and concatenates 16, 32, 48, 64 and 128 pixel squares. Linux loads the 64-pixel image. Windows has a five-size icon resource. The optional Debian package transforms the same drawing into a scalable launcher icon.

The 791,400-byte pack and the 96,256-byte icon strip were both regenerated. See [the recorded hashes](../review/assets.log) and [origin notices](../notices/Origin.md).
