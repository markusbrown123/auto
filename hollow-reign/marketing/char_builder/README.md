# Character Builder: review set (2026-12-03)

Three proof characters from the free pipeline (`docs/CHARACTER_BUILDER.md`). Everything here is rendered in Godot
4.6, Mobile renderer, software Vulkan, 1280x720, from the dev stage (`src/dev/char_stage.tscn`). Regenerate with
`tools/charbuilder/evidence.sh`.

## Files

| Character | Stills | Sheets | Comparisons | In a scene |
|---|---|---|---|---|
| Orren Calder, 40 | `orren_40_face.png`, `_bust.png`, `_full.png` | `orren_40_closeups.png`, `_turntable.png`, `_expressions.png`, `_lod1.png` | `orren_40_vs_concept.png`, `orren_40_vs_current_full.png`, `_vs_current_bust.png` | Lamphouse: `orren_lamphouse_wide.png`, `orren_lamphouse_speaking.png`, clip `orren_lamphouse_line.mp4` (line `orren_intro_01`, lip sync, blinks) |
| Orren at 18 / 40 / 64 | `orren_ages_faces.png`, `orren_ages_busts.png` | | `orren_64_vs_concept.png` (the concept sheet shows him old, so this is the fair comparison) | |
| The Forgotten Monarch | `monarch_face.png`, `_bust.png`, `_full.png` | `monarch_closeups.png`, `_turntable.png`, `_expressions.png`, `_lod1.png` | `monarch_vs_concept.png`, `monarch_vs_current_full.png`, `_vs_current_bust.png` | Throne hall: `monarch_hall_wide.png`, `monarch_hall_speaking.png`, clip `monarch_hall_line.mp4` (line `monarch_intro_01`) |
| Elin Marrek | `elin_face.png`, `_bust.png`, `_full.png` | `elin_closeups.png`, `_turntable.png`, `_expressions.png`, `_lod1.png` | `elin_vs_concept.png`, `elin_vs_current_full.png`, `_vs_current_bust.png` | Combat on the knights' rig: `elin_combat_sheet.png`, clip `elin_combat.mp4` (guard, walk, four cuts, three parries, dodge, roll, hurt) |

## Numbers (from the files; nothing has run on a phone)

| Character | LOD0 tris | LOD1 tris | Draw calls LOD0 / LOD1 | Face shapes | Shape data | Texture memory hero / phone / low | GLB LOD0 / LOD1 | Texture files on disk |
|---|---|---|---|---|---|---|---|---|
| orren_18 | 39,409 | 9,988 | 16 / 11 | 36 | 7.4 MB | 59 / 35 / 21 MB | 5.2 / 0.5 MB | 17 MB |
| orren_40 | 41,576 | 9,990 | 16 / 11 | 36 | 10.2 MB | 59 / 35 / 21 MB | 7.0 / 0.5 MB | 18 MB |
| orren_64 | 41,611 | 10,095 | 16 / 11 | 36 | 10.0 MB | 59 / 35 / 21 MB | 7.0 / 0.5 MB | 18 MB |
| monarch | 46,078 | 10,042 | 12 / 8 | 36 | 6.3 MB | 35 / 31 / 18 MB | 5.3 / 0.8 MB | 16 MB |
| elin | 46,934 | 9,991 | 11 / 8 | 36 | 3.4 MB | 32 / 28 / 15 MB | 4.5 / 0.9 MB | 11 MB |

- Texture memory assumes 8 bits per texel plus mipmaps (ASTC 4x4 or ETC2). Tiers are set by
  `tools/charbuilder/import_settings.py`: hero keeps every set as built, phone halves body and cloth, low caps
  everything at 1024.
- For scale: each current model (`merchant_v1`, `forgotten_monarch`, `knight_f_v3`) is one mesh of 25,000 to 32,000
  triangles with three 2048 maps, about 16 MB at 2048 or 4 MB at the project's default 1024 cap, and one draw call.
- Draw calls are one per mesh as exported, before shadow passes. Orren's 16 is too many for a phone scene with
  several characters: meshes that share a material are not merged yet (shirt, trousers and boots share one set and
  would become one call; about 10 after merging).
- Shape data is high on Orren because 8,000 beard-card vertices carry 29 face shapes. Keeping only the jaw-driven
  shapes on the beard would cut it to about 4 MB.
- Hair: Orren 4,000 beard + 3,600 scalp card triangles; Monarch 6,400; Elin 5,518 (MakeHuman mesh). Cards use
  alpha scissor, not blending, so overdraw is bounded by depth testing.
- Targets asked for: LOD0 35,000 to 50,000 (met), LOD1 8,000 to 12,000 (met), hair 3,000 to 6,000 (Orren 7,600 and
  Monarch 6,400 are over).

## Verdict against "realistic"

Not there. These read as competent mid-2000s game characters, not as realistic humans.

- **Orren**: the best of the three in his scene. In the Lamphouse's warm light the build, apron, beard and working
  pose read as the smith, and the mouth follows the line. In a neutral close-up the face is a generic MakeHuman
  face, the beard is visibly made of flat cards, the cap is a skull-cap, and the shirt is skin-tight.
- **Monarch**: the gaunt, stern head and the jaw seam work at conversation distance; ivory and gold reads in the
  hall. The armour is the existing ornate regal suit recoloured, not the plain cuirass, tabard and full cloak of
  the concept; the hair cards look like flakes close up; the eyes are dull; the cloak is a flat panel; the idle
  pose is the unarmed knight idle, wrong for a statesman.
- **Elin**: practical plate (the male garrison suit refitted to an athletic female frame), flat boots, no breaking
  in guard, walk, cuts, parries, dodge and roll at gameplay distance. The hair is a MakeHuman bob with a back
  plait, not the braided crown of the concept; the face is plausible but not her; the neck join shows.
- **None of the faces is a likeness** of its concept sheet. Compare the `*_vs_concept.png` files.
- Against the **current in-game models** the gain is real where it matters for dialogue: a face that blinks, looks,
  speaks and changes expression, eyes and teeth as separate parts, and ages from one file. The current models
  still win on costume fidelity to the concepts and on cost (one draw call each).
