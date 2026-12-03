# Character Builder

A repeatable Blender-to-Godot pipeline for human characters with real faces: a parameter file in, a rigged,
textured, lip-syncing character out. It sits beside the World Builder (`docs/WORLD_BUILDER.md`) and follows the same
idea: the source of truth is a small text file and a script, never a hand-edited binary.

Owner's constraints (2026-12-03): nothing bought, free bases only (MPFB 2 / MakeHuman), every source recorded in
`art/characters/SOURCES.md`, and only CC0 or our own work committed to this public repository.

Status: **in testing, behind a dev screen**. The default game and Phone Test 03 do not load any of it.

## What it makes

| Output | Where |
|---|---|
| Parameter file (the character) | `art/characters/<name>/<name>.json` |
| Editable Blender file (base, face shapes, rig, before the game cut) | `art/characters/<name>/<id>.blend` (about 3 MB) |
| Game model, LOD0 and LOD1 | `assets/chars/<id>/<id>.glb`, `<id>_lod1.glb` |
| Texture sets | `assets/chars/<id>/<id>_*.png` |
| Manifest (materials, shapes, jaw angles, triangle counts, sources) | `assets/chars/<id>/<id>.json` |
| Lip-sync cues per voiced line | `assets/audio/vo/<line_id>.lip.json` |

`<id>` is the name plus an optional variant: `orren_18`, `orren_40`, `orren_64`, `elin`, `monarch`.

## One-time set-up

    tools/charbuilder/setup.sh

installs MPFB 2 into Blender headless, unpacks the CC0 MakeHuman asset packs into Blender's user folder (about 800 MB,
outside the repository), and installs Pillow and PocketSphinx. If a machine is rebuilt, run it again.

## Making a character

    tools/charbuilder/build.sh orren 40            # about 3 to 6 minutes at 2048
    tools/charbuilder/build.sh elin --notex        # geometry only, about 10 seconds: use this while shaping
    blender -b --python tools/charbuilder/preview.py -- assets/chars/elin/elin.glb /tmp/elin.png 0 60 180
    tools/charbuilder/stage.sh shots out/ 1.0,1.2 --char=elin --views=face,full
    python3 tools/charbuilder/lipsync.py --speaker orren

### The steps, and the module that does each

1. **Base** (`cb_human.py`). MPFB makes the human from MakeHuman's macro parameters (gender, age, muscle, weight,
   height, proportions, ethnicity) at real scale. Age is a macro: 0.5 is about 25, 0.60 about 40, 0.86 about 64, 0.34
   about 18. `create_human` must keep `detailed_helpers=True` or the rig's joint cubes are missing.
2. **Face** (`"targets"` in the parameter file). MakeHuman's detail targets (nose, cheeks, chin, brow, mouth, head
   shape; `l-`/`r-` pairs can be written once without the prefix). This is how a face is pushed toward the concept
   sheet. It is sliders, not sculpting: see the limits below.
3. **Expressions and visemes**. 22 ARKit-named face shapes (blink, squint, brows, smile, frown, press, pucker, funnel,
   jaw) and the 14 Meta visemes are loaded as shape keys, then copied to the brows, lashes and beard so they move
   with the skin. 36 shapes are exported; `EXPORT_SHAPES` is the list.
4. **Rig**. MPFB's "mixamo" rig: the same `mixamorig:*` names and hierarchy as the knights, so `SkinDriver` and
   `assets/anim/humanoid.res` drive it unchanged. Three bones are added under the head from MakeHuman's joint
   positions: `Jaw`, `LeftEye`, `RightEye`. The skeleton origin is at the floor, which `SkinDriver` needs.
5. **Parts**. Eyes, teeth, tongue, brows, lashes and optionally a MakeHuman hair mesh are fitted by MPFB. The eyes
   are bound rigidly to the eye bones, the lower teeth and tongue to the jaw bone.
6. **Head and body split**. The head and neck become their own mesh with its own 2048 UV layout (the face is the
   only place that needs fine texels); custom normals hide the cut.
7. **Clothes** (`cb_cloth.py`). Garments are grown from the body mesh itself: a region of skin is copied, pushed
   out, smoothed, its hem relaxed, and it keeps the body's skin weights. Skin that ends up covered is deleted, so
   clothes cost few triangles. Types: shirt, gambeson (optionally collar only), trousers, boots (toes pressed into
   a rounded cap, flat sole), waistcoat, belt, gloves, cap, circlet, apron, cloak.
8. **Armour** (`cb_armor.py`). An existing suit from `assets/models/` is refitted: laid over the body by a best fit
   of its joints, then every bone's segment is swung and stretched onto the body's segment and the suit is skinned
   by those transforms with its own weights. The helm (or hands, or feet) is cut off, and the skin underneath is
   deleted. The suit keeps its original texture files in place.
9. **Hair and beard** (`cb_hair.py`). Alpha cards are grown on the head inside the same masks that paint a hair base
   into the skin, so the cards thicken a painted base and LOD1 can drop them. Cards carry the skin weights and the
   face shapes of the triangle they grow from: a beard opens with the jaw.
10. **Skin** (`cb_skin.py`, `cb_tex.py`). A numpy rasteriser bakes albedo, normal and a packed map (roughness,
    thickness, cavity) from the CC0 base skin plus procedural layers in 3D: pores, age wrinkles (forehead, crow's
    feet, nasolabial, neck), redness, freckles, eye bags, stubble, reconstruction seams.
11. **Export** to GLB, then **LOD1**: one decimation to the target (10,000 triangles by default), no face shapes,
    no cards, lashes or tongue.
12. **Import settings** (`import_settings.py`). The project caps textures at 1024 by default; this raises the
    character sets by tier (hero, phone, low) in their `.import` files.

### The parameter file

    {"name": "orren", "display": "Orren Calder", "height_m": 1.80,
     "macros": {...}, "targets": {...},
     "parts": {"eyes": "low-poly", "teeth": "teeth_base", "tongue": "tongue01", "eyebrows": "eyebrow010", "eyelashes": "eyelashes01"},
     "eyes": {"color": "brown"}, "hair_color": [r, g, b],
     "skin": {"base": "middleage_caucasian_male", "age": 0.5, "tone": [..], "ruddy": .., "freckles": .., "wrinkles": ..,
              "beard": {...}, "hair_paint": {...}, "seams": [...]},
     "clothes": [{"type": "shirt"}, ...], "armor": {"suit": "assets/models/...glb", ...},
     "beard_cards": {...}, "hair_cards": {...},
     "variants": {"18": {...}, "40": {}, "64": {...}}}

A variant is merged over the base: Orren at 18, 40 and 64 is one file with three small overrides (age macro, weight,
base skin, wrinkle amount, grey share, hairline).

### Lip sync

`tools/charbuilder/lipsync.py` force-aligns the script text of a line (from `data/dialogue_v2.json`, then
`data/dialogue.json`) to its recording with PocketSphinx, phone by phone, and maps phones to the 14 visemes. Words
missing from the dictionary get a letter-to-sound guess. Where a take departs from both texts the tool falls back to
the loudness envelope (jaw on the syllables, cycling vowel shapes) and marks the file `"method": "envelope"`. Rhubarb
was the first choice; its binaries are only on GitHub, which this environment cannot reach, so it is not used. The
cue format is engine-neutral JSON and would feed an Unreal build as well.

## In Godot

- `src/chars/char_model.gd` (`CharModel`): reads the manifest, builds the materials, attaches the face.
  `CharModel.path(id, lod)`, `CharModel.dress(root, id)`, `cost()`.
- `src/chars/face_driver.gd` (`FaceDriver`): expressions (`express("warm")`), blinks, eye darts and gaze
  (`look_at_point`), lip sync (`speak(line_id)`), jaw and eye bones.
- Shaders: `src/fx/char_skin.gdshader` (wrapped diffuse with a red-shifted terminator, light through thin skin,
  two specular lobes; no screen-space pass, so it is safe on the Mobile renderer), `char_eye.gdshader`,
  `char_hair.gdshader` (alpha scissor, strand highlight, per-strand grey).
- Hooks, all inert unless a Character Builder model is asked for:
  - `FighterRig`: a look whose `skin` is a path under `res://assets/chars/` gets dressed and gains `char_model`.
  - `Orren.model_override` (static, empty by default): the dev stage sets it to show the new Orren in the Lamphouse.
- Dev stage: `src/dev/char_stage.tscn` (run as its own scene; see the header of `char_stage.gd` for modes and views).
  It is not reachable from the game.

### Proposal for a switch (not done: these files belong to the coordinator)

1. `src/main.gd`: `--screen=charbuilder` that changes scene to `res://src/dev/char_stage.tscn`, passing the other
   arguments through.
2. `src/core/game.gd`: a `Game.charbuilder` flag from `--charbuilder` (and a Settings "in testing" switch in
   `src/ui/settings_panel.gd`), read in two places only: `Orren.model_override = CharModel.path("orren_40")` when
   the sanctuary is built, and the knight's look `skin` for Elin.
3. `export_presets.cfg`: add `assets/chars/*.json, assets/audio/vo/*.lip.json` to `include_filter`. Without this an
   exported build has no manifests or cues and the characters fall back to plain materials and still mouths.

## Honest limits of the free route

- **Faces are MakeHuman faces.** Sliders move proportions; they do not sculpt a likeness. The three characters read
  as "a broad bearded man", "a gaunt older man", "a strong-jawed woman", not as the people on the concept sheets.
  A likeness needs sculpting on top of the base (hours per head by an artist) or a scan-based product.
- **Skin detail is procedural.** Pores and wrinkles are plausible at conversation distance and visibly synthetic in
  an extreme close-up: wrinkles follow rules, not this face's folds, and there is no displacement.
- **The head texture wastes space.** MakeHuman's head UVs give the scalp and the face similar area; the face gets
  about 0.26 mm per texel at 2048. A face-weighted UV layout would roughly double facial detail for free.
- **Hair is the weakest part.** Our cards are short straight strands: good for cropped hair, stubble and a short
  beard, not for long or styled hair. MakeHuman's CC0 hair meshes are few and dated; the better community hair is
  CC-BY, which the CC0-only rule excludes.
- **Expressions are 22 shapes without correctives.** Good for calm dialogue. Strong emotion, wrinkle maps that
  switch on with an expression, tongue shapes and cheek puff are missing.
- **Clothes are skin-tight by construction.** They are the body pushed outwards: fine for shirts, hose, boots,
  padded collars; aprons and cloaks are flat panels with no cloth simulation and they clip in wide strides.
- **Armour refit is a re-pose, not tailoring.** Plates stretch with the segment they ride on, the cut edges are
  not capped, and a suit designed around other proportions keeps its design.
- **Lip sync is phone timing only**: no co-articulation and no emotional layer beyond the expression preset. Nobody
  has judged it against the audio by ear.
- **Nothing here has run on a phone.** Triangle and memory figures below are measured from the files, not from a
  device.

## Human Generator for Blender (investigated, not bought)

Sources: humgen3d.com/pricing, humgen3d.com/docs/faq/license-faq, humgen3d.com/docs/process/export-to-godot,
superhivemarket.com/products/humgen3d (read 2026-12-03).

- **Price**: Personal $68, Commercial $128, both one-time, one user.
- **Games**: the licence table lists "Use in software and video games" as No for Personal and Yes for Commercial.
  A shipped, compiled game is explicitly allowed: "sharing/selling the assets within a closed format like a video
  game is allowed".
- **Public repository: not allowed.** "It's not allowed to share/sell the 3D models and/or textures of Human
  Generator to people who don't have a Human Generator license", also after customising, and "sharing/selling .fbx
  files of 3D models created with Human Generator is not allowed". The add-on code is GPL; the assets are under a
  separate "Human Generator Digital Asset License". Committing a generated GLB or its textures to this public
  repository would be exactly the open-format sharing the licence forbids.
- **Godot export**: documented. A "Godot" recipe exports one `.glb` (humanoid bone names, T-pose, root bone,
  metallic-roughness textures, OpenGL normals; face rig, expression and corrective shape keys kept) and a free
  Godot companion adds hair and skin shaders. There is also a Mixamo recipe (Mixamo bone names), which is what our
  `SkinDriver` expects. The docs do not state triangle counts or an ARKit/viseme set for the export; ARKit needs
  their "Prepare for ARKit" step.
- **What it would improve**: base mesh and skin textures (scan-derived, up to 8K), hair (a real card library),
  clothing library, a 30-control face rig. These are the three weakest areas of the free route.
- **Recommendation**: worth $128 only if the repository rule changes for it. Under the current rule it can be used
  only with its outputs kept out of git (`assets/private/`, already ignored) and pulled in at build time, which
  breaks the "clone and build" property and means every contributor and CI machine needs the files by another
  route. If the owner accepts that, it is the cheapest real step up in face, skin and hair quality and it would
  plug into this pipeline at step 1 to 5 (our clothes, armour refit, LOD, lip sync and Godot side stay). If the
  repository must stay self-contained, do not buy it: spend the effort on a sculpt pass and a face-weighted UV
  layout on the free base instead.

## Results and review set

`marketing/char_builder/README.md` lists every still, sheet, comparison and clip, the cost table and the verdict.
`tools/charbuilder/evidence.sh` renders the set again; `tools/charbuilder/report.py` prints the cost table.

Short form: the pipeline works end to end and three characters speak, blink and fight on the knights' skeleton, at
41,000 to 47,000 triangles (LOD1 10,000). They are not realistic. The faces are generic, hair is the weakest part,
and costume fidelity to the concept sheets is below the current models.

## Next steps, in order of value

1. Merge meshes that share a material at export (Orren 16 draw calls to about 10) and keep only jaw-driven shapes
   on beard cards (10 MB of shape data to about 4).
2. A face-weighted head UV layout: about twice the facial texel density for the same 2048 set.
3. A sculpt pass per hero head in the saved `.blend` (the build would then read the sculpted base instead of
   regenerating it): the only free way to a likeness.
4. Proper garment meshes for hero costumes (Orren's cap and quilted jerkin, the Monarch's cuirass, tabard and
   cloak) modelled once in Blender and fitted with the armour refit path, which already accepts any skinned mesh.
5. Conversation idles: the stage uses the knights' unarmed idle, which is wrong for a smith and a statesman.
6. Have someone watch the two dialogue clips with sound before lip sync is called acceptable.
