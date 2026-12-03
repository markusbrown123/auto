# World Builder: sources of every outside asset

All CC0 1.0 (public domain, no attribution required, commercial use allowed). Nothing was bought, no account was made.
Poly Haven licence: https://polyhaven.com/license · ambientCG licence: https://docs.ambientcg.com/license/

The untouched originals are **not in the repository** (`art/world_src/` is git-ignored). `python3 -B tools/fetch_polyhaven.py` restores every
file below from `tools/polyhaven_sources.json` (URL, size, md5 from Poly Haven's API; for ambientCG the md5 of our own download) and refuses
a file whose md5 does not match. Downloaded 2026-11-30; the cliffs and boulders of version 2 on 2026-12-02; the leaf and grass scans,
the dead-wood scans and Rock Face 03 of version 3 on 2026-12-03.

| Asset | Library | Page | Authors | Licence | Resolution fetched | Files | MB | Used for |
|---|---|---|---|---|---|---|---|---|
| Metal017 | ambientCG | https://ambientcg.com/a/Metal017 | ambientCG (Lennart Demes) | CC0 1.0 | 2k | 1 | 24 | kit_bronze |
| Porcelain002 | ambientCG | https://ambientcg.com/a/Porcelain002 | ambientCG (Lennart Demes) | CC0 1.0 | 2k | 1 | 9 | kit_ceramic |
| LeafSet017 | ambientCG | https://ambientcg.com/a/LeafSet017 | ambientCG (Lennart Demes) | CC0 1.0 | 2k | 1 | 12 | v3: the ivy leaves of the card atlas kit_veg_a (`tools/worldkit/build_veg_atlas.py`) |
| Foliage001 | ambientCG | https://ambientcg.com/a/Foliage001 | ambientCG (Lennart Demes) | CC0 1.0 | 2k | 1 | 12 | v3: grass blades of the card atlas kit_veg_b |
| Foliage002 | ambientCG | https://ambientcg.com/a/Foliage002 | ambientCG (Lennart Demes) | CC0 1.0 | 2k | 1 | 9 | v3: seed heads of the dry-grass card (kit_veg_b) |
| Foliage003 | ambientCG | https://ambientcg.com/a/Foliage003 | ambientCG (Lennart Demes) | CC0 1.0 | 2k | 1 | 10 | v3: whole grass plants and weeds (kit_veg_b) |
| Bark Brown 02 | Poly Haven | https://polyhaven.com/a/bark_brown_02 | Rob Tuytel | CC0 1.0 | 4k | 3 | 23 | kit_bark: the dead trees' trunks and boughs (v3: `veg_dead_tree_a`, `_b`) |
| Rock Face 03 | Poly Haven | https://polyhaven.com/a/rock_face_03 | Dario Barresi, Rico Cilliers | CC0 1.0 | 2k | 3 | 12 | v3: the rocks' close-up layer `kit_rock_detail_512.png` (`tools/worldkit/build_rock_detail.py`) |
| Dead Tree Trunk | Poly Haven | https://polyhaven.com/a/dead_tree_trunk | Rob Tuytel | CC0 1.0 | 4k | 4 | 51 | fetched, not used (a lying log; the kit's dead trees are built: `tools/worldkit/build_veg.py`) |
| Dead Tree Trunk 02 | Poly Haven | https://polyhaven.com/a/dead_tree_trunk_02 | Jenelle van Heerden, Rico Cilliers | CC0 1.0 | 4k | 4 | 64 | fetched, not used (a thin pole) |
| Dry Branches Medium 01 | Poly Haven | https://polyhaven.com/a/dry_branches_medium_01 | Rico Cilliers | CC0 1.0 | 4k | 4 | 59 | fetched, not used |
| Cobblestone Large 01 | Poly Haven | https://polyhaven.com/a/cobblestone_large_01 | Rob Tuytel | CC0 1.0 | 4k | 3 | 29 | kit_pave (yards, passages) |
| Marble 01 | Poly Haven | https://polyhaven.com/a/marble_01 | Rob Tuytel | CC0 1.0 | 4k | 3 | 7 | kit_ashlar / kit_marble (our dressed stone, the citadel) |
| Modular Fort 01 | Poly Haven | https://polyhaven.com/a/modular_fort_01 | Rico Cilliers | CC0 1.0 | 4k | 14 | 682 | 22 modular pieces; wall, trim and plaster map sets; the unique mask |
| Rock Face 01 | Poly Haven | https://polyhaven.com/a/rock_face_01 | Dario Barresi | CC0 1.0 | 4k | 4 | 48 | cliff piece `rock_face_a` (v2: atlas kit_rocks_a) |
| Rock Face 02 | Poly Haven | https://polyhaven.com/a/rock_face_02 | Dario Barresi, Rico Cilliers | CC0 1.0 | 4k | 4 | 49 | cliff piece `rock_face_b` (v2: atlas kit_rocks_a) |
| Mountainside | Poly Haven | https://polyhaven.com/a/mountainside | Dario Barresi, Rico Cilliers | CC0 1.0 | 4k | 4 | 64 | cliff piece `cliff_mountain` (atlas kit_rocks_a) |
| Namaqualand Cliff 01 | Poly Haven | https://polyhaven.com/a/namaqualand_cliff_01 | Jenelle van Heerden, Rico Cilliers | CC0 1.0 | 4k | 4 | 55 | cliff piece `cliff_nama_a` (atlas kit_rocks_a) |
| Namaqualand Cliff 02 | Poly Haven | https://polyhaven.com/a/namaqualand_cliff_02 | Dario Barresi, Rico Cilliers | CC0 1.0 | 4k | 4 | 62 | cliff piece `cliff_nama_b` (atlas kit_rocks_b) |
| Coastal Cliff 02 | Poly Haven | https://polyhaven.com/a/coastal_cliff_02 | Rob Tuytel | CC0 1.0 | 4k | 4 | 125 | fetched, not used (1.8 million triangles, 41 m: kept for a later sea cliff) |
| Boulder 01 | Poly Haven | https://polyhaven.com/a/boulder_01 | Rico Cilliers | CC0 1.0 | 4k | 4 | 63 | boulder `boulder_a` (atlas kit_rocks_b) |
| Namaqualand Boulder 03 | Poly Haven | https://polyhaven.com/a/namaqualand_boulder_03 | Dario Barresi, Jenelle van Heerden | CC0 1.0 | 4k | 4 | 45 | boulder `boulder_b` (atlas kit_rocks_b) |
| Namaqualand Boulder 04 | Poly Haven | https://polyhaven.com/a/namaqualand_boulder_04 | Jenelle van Heerden | CC0 1.0 | 4k | 4 | 43 | boulder `boulder_c` (atlas kit_rocks_b) |

Also used, from the materials pass (`art/detail_src/SOURCES.md`): the detail layers `detail_stone` (Poly Haven rock_face_03) and `detail_steel` (ambientCG Metal039), CC0.

Tools: Blender 4.2.9 LTS (GPL; official Linux build from download.blender.org, installed outside the repository at `/opt/blender`). Its licence covers the program, not what is made with it.

Our own work (ours, no outside licence): `art/world_kit/hr_kit_custom.blend` and the pieces exported from it, everything in `tools/worldkit/`, `src/world/world_kit.gd`, `kit_section.gd`, `kit_surface.gdshader`, `kit_foliage.gdshader`; the vegetation cards and dead trees
(`art/world_kit/hr_kit_veg.blend`, built by `tools/worldkit/build_veg.py`; the twig card is drawn, not scanned); the cliff run `cliff_run_a` (the four scans of kit_rocks_a set end to end,
`tools/worldkit/build_cliff_run.py`; v4: `cliff_run_b`, `cliff_run_c`, the same four scans in other orders); the trim sheet `kit_hrtrim` (v4: bands of moulded stone made from Marble 01's maps and profiles drawn in `tools/worldkit/build_trim.py`; nothing new downloaded); the damage states, fallen lengths and loose blocks cut from Modular Fort 01's walls (`export_fort.py --broken`).
