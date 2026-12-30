# Heliograph catalogue

**30 December 2026 · Emperor family · x86-64**  
Kirtus Justus’s Heliograph is a CPU renderer and interactive material laboratory. This snapshot combines the three-platform port with the Canary rasterizer and Humboldt text drawing used by the Sunskip 64 Palace build. The upstream PCP-OS application is version 0.1.0. The Debian revision is 0.1.0-2. These identifiers refer to different components.

## Source map

| Component | Implementation | Start here |
| --- | --- | --- |
| Renderer | Canary, CN02 | [Triangle processing and XRGB expansion](core/render.txt) · [buffer layouts and contracts](core/README.md) |
| Scene and shading inputs | Humboldt | [Meshes and poses](shared/scene.txt) · [lab state](shared/lab.txt) · [HUD](shared/hud.txt) |
| Measurements | Humboldt | [Resolution suite](shared/probe.txt) · [reports](shared/results.txt) |
| Assets | HG01 pack and icon data | [Baking and provenance](assets/ASSETS.md) · [offline visual guide](Guide.html) |
| Desktop | Humboldt program compiled to Emperor EH02, platform gates and system libraries | [Entry point](desktop/app.txt) · [Linux](desktop/linux/platform.txt) · [Windows](desktop/windows/platform.txt) |
| Tailorbird OS | Humboldt application and shared Canary module | [Guest entry](tailorbird/heliograph.txt) · [overlay](tailorbird/stage.txt) · [copy helper](tailorbird/swift.txt) |
| Verification | Humboldt fixtures and host scripts | [Reference tests](tests/README.md) · [current results](review/current/README.md) · [file hashes](SHA256SUMS) |

## Use the engine

Bind the checked Canary module to a Humboldt command as described in [BUILD.md](BUILD.md), or use the included Linux [runner](bin/helio) or [Windows runner](bin/helio.exe). Call the functions with the Humboldt functions capability enabled.

| Public function | Contract |
| --- | --- |
| `helio_validate(mesh)` | Validate the indexed mesh before reuse. Keep the accepted bytes unchanged. |
| `helio_draw(frame, cache, mesh)` | Draw into caller-owned colour and reciprocal-depth planes. The cache contains the transform, working storage and counters. |
| `helio_twice(dst, src, config)` | Expand XRGB pixels twofold on both axes. Pack pitch, width and height as specified in the [API](core/README.md#game-rendering). |

The game uses the expansion path for a 320 × 180 scene before drawing text. The lab exercises independently selected raster sizes. The guest-only `sun_copy` helper belongs to the pinned Tailorbird Hall and is outside the three-function renderer API.

## Run or reproduce

- [Linux desktop](Heliograph) and [Windows desktop](Heliograph.exe) contain their scene, assets and renderer. The [Debian package](desktop/linux/heliograph-lab_0.1.0-2_amd64.deb) adds desktop integration.
- [Tailorbird build and boot](tailorbird/README.md) produces a local live image from pinned dependencies. The repository contains the integration source and verification evidence. No OS disk is checked in.
- [Sunskip 64](https://github.com/KirtusJ/Sunskip-64) is a separate game consumer. This repository contains no game levels or game executable.
- [Source and rights](notices/Origin.md) records the original project, author and dependency licences. The MIT notices cover their respective components. No new licence is assigned to Heliograph.

