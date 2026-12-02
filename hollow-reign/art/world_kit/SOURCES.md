# World Builder: sources of every outside asset

All CC0 1.0 (public domain, no attribution required, commercial use allowed). Nothing was bought, no account was made.
Poly Haven licence: https://polyhaven.com/license · ambientCG licence: https://docs.ambientcg.com/license/

The untouched originals are **not in the repository** (`art/world_src/` is git-ignored). `python3 -B tools/fetch_polyhaven.py` restores every
file below from `tools/polyhaven_sources.json` (URL, size, md5 from Poly Haven's API; for ambientCG the md5 of our own download) and refuses
a file whose md5 does not match. Downloaded 2026-11-30.

| Asset | Library | Page | Authors | Licence | Resolution fetched | Files | MB | Used for |
|---|---|---|---|---|---|---|---|---|
| Metal017 | ambientCG | https://ambientcg.com/a/Metal017 | ambientCG (Lennart Demes) | CC0 1.0 | 2k | 1 | 24 | kit_bronze |
| Porcelain002 | ambientCG | https://ambientcg.com/a/Porcelain002 | ambientCG (Lennart Demes) | CC0 1.0 | 2k | 1 | 9 | kit_ceramic |
| Bark Brown 02 | Poly Haven | https://polyhaven.com/a/bark_brown_02 | Rob Tuytel | CC0 1.0 | 4k | 3 | 23 | kit_bark (forest; in the library, no piece uses it yet) |
| Cobblestone Large 01 | Poly Haven | https://polyhaven.com/a/cobblestone_large_01 | Rob Tuytel | CC0 1.0 | 4k | 3 | 29 | kit_pave (yards, passages) |
| Marble 01 | Poly Haven | https://polyhaven.com/a/marble_01 | Rob Tuytel | CC0 1.0 | 4k | 3 | 7 | kit_ashlar / kit_marble (our dressed stone, the citadel) |
| Modular Fort 01 | Poly Haven | https://polyhaven.com/a/modular_fort_01 | Rico Cilliers | CC0 1.0 | 4k | 14 | 682 | 22 modular pieces; wall, trim and plaster map sets; the unique mask |
| Rock Face 01 | Poly Haven | https://polyhaven.com/a/rock_face_01 | Dario Barresi | CC0 1.0 | 4k | 4 | 48 | cliff piece `rock_face_a`; the kit_rock map set |
| Rock Face 02 | Poly Haven | https://polyhaven.com/a/rock_face_02 | Dario Barresi, Rico Cilliers | CC0 1.0 | 4k | 4 | 49 | fetched, not used yet (a second cliff) |

Also used, from the materials pass (`art/detail_src/SOURCES.md`): the detail layers `detail_stone` (Poly Haven rock_face_03) and `detail_steel` (ambientCG Metal039), CC0.

Tools: Blender 4.2.9 LTS (GPL; official Linux build from download.blender.org, installed outside the repository at `/opt/blender`). Its licence covers the program, not what is made with it.

Our own work (ours, no outside licence): `art/world_kit/hr_kit_custom.blend` and the pieces exported from it, everything in `tools/worldkit/`, `src/world/world_kit.gd`, `kit_section.gd`, `kit_surface.gdshader`.
