# Sources of the tiling detail textures (all CC0 1.0, public domain; no attribution required)

| File prefix | Asset | Library | Page | Licence |
|---|---|---|---|---|
| steel_ | Metal039 (1K-JPG: Color, NormalGL, Roughness) | ambientCG | https://ambientcg.com/a/Metal039 | CC0 1.0 |
| leather_ | brown_leather (1k: Diffuse, nor_gl, Rough) | Poly Haven | https://polyhaven.com/a/brown_leather | CC0 1.0 |
| cloth_ | rough_linen (1k: Diffuse, nor_gl, Rough) | Poly Haven | https://polyhaven.com/a/rough_linen | CC0 1.0 |
| stone_ | rock_face_03 (1k: Diffuse, nor_gl, Rough) | Poly Haven | https://polyhaven.com/a/rock_face_03 | CC0 1.0 |

Downloaded 2026-11-30, free, unmodified here. `tools/make_detail.py` packs each family into
`assets/textures/detail/detail_<family>.png` (512 x 512: R, G the normal's x and y; B roughness about its own mean;
A the colour's brightness about its own mean).
