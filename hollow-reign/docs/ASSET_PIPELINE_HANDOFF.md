# Asset pipeline handoff: written instruction → concept art → 3D model → cleaned model → studio renders

For Jarvis (an agent that must generate, process and render 3D assets from a short written instruction, unattended).
Everything here comes from Hollow Reign's own pipeline: rigged characters, 21 weapons and shields, 67 scenery pieces and
3 dragons were made this way for about $56 of Tripo credits in all (`docs/SPENDING_LOG.md`); each concept image cost
3 to 5 cents. Scripts live in this repository; paths are relative to `hollow-reign/`.

**Status labels used throughout** (nothing is labelled better than it is):
- **PROVEN**: used in production for many assets; the code is in the repository.
- **TESTED 2026-12-07**: written for this handoff and run today on real game assets, results shown.
- **NOT RUN**: written or described, never executed (spending was not allowed while testing). Run it once with `--dry` or one cheap asset before trusting it.

**Three things that differ from the usual picture of this workflow (read first)**
1. **Blender is not a mandatory step for generated models.** Tripo's GLBs went to the game after a few Python fixes; Blender
   was used for other things (scanned CC0 rocks with LODs and texture atlas, the human Character Builder, skeleton
   normalisation, thumbnails). `tools/asset_kit/blender_prep.py` and `blender_render.py` are new (TESTED 2026-12-07) and
   give the generated models a proper inspect → clean → size → render stage.
2. **The game's own "professional" renders come from Godot, not Blender** (`tools/shoot.sh`, `tools/film.sh`). Blender's
   renders so far were previews and catalogue thumbnails (12 samples, CPU). `blender_render.py` is the studio-render route.
3. **Generated textures are soft.** Tripo gives a good silhouette and a plausible painted surface, not authored fine detail
   (`docs/GRAPHICS_AUDIT.md`). Plan for a detail layer (section 5.4) when a model will be seen close.

---

## 1. The pipeline at a glance

```
written instruction
   │  pick KIND (character | weapon | shield | environment | creature)           tools/asset_kit/prompts.py
   ▼
[1] Higgsfield  GPT Image 2.6  ── concept.png  (0.75–1.25 credits, priced first, free estimate)
   │  REVIEW GATE: proportions, pose, plain background, nothing held, no text      ← cheapest place to fail
   ▼
[2] Tripo  image-to-model  ── model.glb + model.json (task ids, credits)
   │      prop: 30 credits ($0.30), 6k faces        character: 110 + 25 rig = 135 credits ($1.35), Mixamo skeleton
   ▼
[3] Blender  blender_prep.py ── prep.glb + prep.json  (merge vertices, normals, decimate, size, pivot, texture cap)
   ▼
[4] Blender  blender_render.py ── 4-view sheet / turntable, review, then the engine
   ▼
[5] Engine import (Godot here): texture caps, normal-map flags, AO bake, detail layer, rig fixes
```
`python3 tools/asset_kit/pipeline.py <kind> <name> "<subject>" [--dry] [--approve]` runs 1–4 for one asset and stops at the
review gate until `--approve` is passed (NOT RUN end to end; stage 1 priced with `--dry`, stages 3–4 TESTED separately).

### Folder layout used by the game (follow it or map it)
| Path | Holds |
|---|---|
| `art/concept/<id>_v1.png` | concept images (the source of truth for a model) |
| `art/models/<id>.glb`, `<id>.json` | untouched Tripo output and its task ids and credits (never edited; fixes write elsewhere) |
| `assets/models/<id>.glb` + extracted `*_Color_*.jpg`, `*_NormalGL_*.png`, `*_ORM_*.jpg` | what the game loads |
| `art/textures_original/` | first copy of every texture before a bake (bakes always start from it) |
| `art/` has a `.gdignore` | Godot does not import it; load from it only with `GLTFDocument` |
| `docs/ASSET_MANIFEST.json` | per asset: source, method, cost (`tools/asset_manifest.py`) |
| `tools/asset_kit/` | this handoff's scripts; `docs/asset_pipeline_examples/` the tested outputs |

Naming: `w_<name>` weapons, `s_<name>` shields, `env_<region>_<piece>` scenery, `cls_<class>` enemy classes, `<boss>` bosses,
`dragon_<name>`. The same id names the concept, the model and the manifest row.

## 2. Tools, versions, credentials

| Tool | Version used | Notes |
|---|---|---|
| Higgsfield CLI `higgsfield` (aliases `higgs`, `hf`) | current build | `higgsfield auth login` once; `higgsfield account` shows credits. Image model `gpt_image_2_6` |
| Tripo API | `v3` endpoints, models in section 4 | key in the environment as `TRIPO_API_KEY` |
| Blender | **4.2.9 LTS**, run headless (`blender -b --python x.py -- args`) | Linux path here `/opt/blender/blender-4.2.9-linux-x64/blender`; set `BLENDER=` elsewhere (macOS: `/Applications/Blender.app/Contents/MacOS/Blender`, NOT RUN there) |
| Python 3 + numpy, Pillow, scipy; `trimesh`+`embreex` for AO baking | — | `tools/bake_ao.py` |
| curl, ffmpeg | — | downloads; contact sheets (`hstack`/`tile`) |
| Godot 4.6 (optional, the game's engine) | 4.6-stable | `tools/shoot.sh`, `tools/film.sh` for in-engine captures |

**Credentials: never in a file, a prompt, a log or a commit.** Tripo: `export TRIPO_API_KEY=...` in the shell that runs the
scripts (`tripo_model.py` exits if it is missing and never prints it). Higgsfield: `higgsfield auth login` stores its own token.
In the cloud sessions a network proxy injects both keys, which is why `tools/tripo.py` sends `proxy-injected`; that value
only works behind that proxy. The repository is public: commit only CC0 or self-made assets, no keys, no account or computer
names, no purchased packs.

## 3. Higgsfield: concept art that survives image-to-3D

### 3.1 Commands (PROVEN)
```
higgsfield generate cost gpt_image_2_6 --prompt "..." --aspect_ratio 9:16 --resolution 1k     # free estimate, prints "0.75 credits"
higgsfield generate create gpt_image_2_6 --prompt "..." --aspect_ratio 3:4 --resolution 2k \
    [--image-references approved.png] --wait --wait-timeout 10m                             # last stdout line is the image URL
```
Run it from a script with `stdin=subprocess.DEVNULL`: the CLI otherwise blocks waiting for input. Run four at a time at most
(`ThreadPoolExecutor(4)`), speech jobs one at a time. Download with `curl -o`. (TESTED 2026-12-07: the cost command, `0.75 credits`
for a 1k weapon image, matching the log. The create command was not run today; `tools/concepts.py` has used it 100+ times.)

| Kind | Aspect | Resolution | Credits | Why |
|---|---|---|---|---|
| character, armour variant | 3:4 | 2k | 1.25 | head to toe in one frame, faces need pixels |
| weapon | 9:16 | 1k | 0.75 | upright object, long and thin |
| shield, environment piece | 1:1 | 1k | 0.75 | one object, roughly square |
| creature (dragon) | 16:9 | 1k | 0.75 | side view, long body |

### 3.2 Prompt anatomy: `STYLE + SUBJECT + FRAME`
- **STYLE** (one line, per project, constant): sets the art direction. Ours: *"Original character design for a sci-fantasy
  action game, sleek sculpted armour with smooth surfaces and clean flowing panel lines."* Regions swap it for a regional style
  (burned cathedral: *"soot-black stone, grey ash drifts, cracked gold leaf, faint embers"*).
- **SUBJECT** (the only part that changes): silhouette first (build, height, shape), then materials with a colour each, then one or
  two signature details, then the light/glow colour. Concrete nouns, no adjectives that only say "cool".
- **FRAME** (constant per kind, in `tools/asset_kit/prompts.py`): this is the part that makes the image usable for 3D. One object,
  plain light grey background, even soft light, the whole thing in shot, nothing held, no text. **Keep it verbatim.**

Why each clause earns its place (each was a failure once or is a rig requirement):
| Clause | Prevents |
|---|---|
| "neutral A-pose, arms away from the body, legs apart, empty hands" | merged limbs; the auto-rigger refusing (`rig-check` says not riggable) |
| "no weapon, no cloak or cape" | a sword fused into the mesh, a cape skinned to the arms (both happened: `tools/fix_rigged_glb.py` exists to undo them) |
| "plain light grey background", "even soft studio lighting" | background and baked shadows leaking into the texture; delighting is easier from flat light |
| "whole figure in frame from head to toe" | cropped feet → no feet in the model |
| "straight-on front view, upright and vertical, perfectly centred" (props) | foreshortened or tilted objects, wrong scale and axis |
| "no hands, no character, no stand, no scabbard" (props) | holders and stands becoming part of the prop |
| "all four feet down, wings half folded and swept back so the legs are clearly separate" (creatures) | wings merging with legs; the quadruped rig needs separate limbs |
| "No text, no logos" | gibberish lettering baked into textures |

### 3.3 Working prompts from the game (assembled exactly as sent)
Enemy soldier (`cls_heavy`, 135 credits later as a rigged model):
> Original character design for a sci-fantasy action game, sleek sculpted armour with smooth surfaces and clean flowing panel lines. A heavy brute soldier: very broad and thick-set, bulky dull-iron armour with oversized shoulder and forearm plates, a squat flat-topped helm with a narrow amber visor slit. Full body, standing in a neutral A-pose facing the camera, arms held away from the body, legs apart, empty hands, no weapon, no cloak or cape. Even soft studio lighting, plain light grey background, whole figure in frame from head to toe, realistic materials, high detail. No text, no logos.

Weapon (`w_twin_fangs`, 30 credits as a model; its render is in `docs/asset_pipeline_examples/`):
> Original weapon design for a sci-fantasy action game, sleek futuristic-medieval style with smooth sculpted metal surfaces and clean flowing panel lines. A single short curved blade for dual wielding, blade pointing up, grip at the bottom: elegant crimson-lacquered blade curved like a fang with a mirror-bright edge, small swept guard, red silk-wrapped grip. A single object only, shown upright and vertical, perfectly centred, straight-on front view, isolated on a plain light grey background, no hands, no character, no stand, no scabbard, even soft studio lighting, realistic materials, high detail. No text, no logos.

Shield: subject starts `A knight's shield seen from the front: tall heavy tower shield of scorched blackened iron with glowing ember-orange seams and layered plates.`
Scenery: style line + `A massive ruined fortress gatehouse: a tall pointed stone archway flanked by two square buttress towers, a bent iron portcullis half raised, thin lines of faint blue light in the seams of the arch.` + environment frame (`A single isolated object, complete and fully visible, three-quarter front view, standing on nothing, plain light grey background, soft even daylight ... No people, no text, no logos.`)
Dragon: `A siege dragon with dark red and charcoal scales, heavy armoured forequarters, a blunt horned battering head, glowing orange seams between the scales as if lit from inside, scorched wing membranes.` + creature frame.
All 112 subjects are in `tools/concepts.py` (dicts `C`, `W`, `E`, `B`, `KITS`, `D`): read the nearest one and imitate its length (one or two sentences) and order.

### 3.4 Keeping a design consistent
1. **Approve one image per character, then use it as the reference.** `--image-references approved.png` plus the variant frame
   ("Keep exactly the same person, body proportions, height, build and pose as the reference image ... Change only the armour.")
   was used for 16 armour-suit concepts (8 sets × 2 bodies) so build and helm language stay the same (`tools/armor_sets.py`, PROVEN as a tool; judge each result against the reference).
2. **Keep STYLE and FRAME byte-identical across a set**; vary only the subject. A set shares one style line per region.
3. **Ask for a proportion once, in the subject**, in plain terms ("very broad and thick-set", "lean, long limbs"); judge on the
   silhouette, not the detail. `tools/silhouettes_r1.py` compares silhouettes of candidates to the game's current figures (free).
4. **Design review before any 3D spend** (section 11.1). A bad concept is 0.75–1.25 credits; a bad model is 30–135.
5. Originals only: every prompt describes an original design; never name an existing game, film, franchise or person.

### 3.5 Refusals and failures
Five of 27 weapon prompts were refused by the content filter or failed (refunded, not retried blindly): reword (drop the violent
word, describe the shape and material instead), retry once, otherwise make a recoloured alias of a similar approved asset and
record it in the manifest. The CLI prints the failure on stderr; `concept.py` returns it as `FAILED: ...`.

## 4. Tripo: image → textured GLB (→ rig)

### 4.1 Calls (PROVEN in `tools/tripo.py`; generalised in `tools/asset_kit/tripo_model.py`, NOT RUN)
| Step | Endpoint | Parameters | Credits |
|---|---|---|---|
| upload | `POST /files` (multipart `file=@img`) | returns `file_token` | 0 |
| prop | `POST /generation/image-to-model` | `model v3.1-20260211`, `face_limit 6000`, `texture true`, `pbr true` | **30** |
| character | same | `model P2-20260801`, `face_limit 30000`, `texture`, `pbr`, `delight true`, `texture_alignment original_image` | **110** |
| rig check | `POST /animations/rig-check` `{input: task_id}` | → `{riggable, rig_type}` | 0 |
| rig | `POST /animations/rig` | `model v3.0-20260909`, `rig_type biped`, `spec mixamo`, `out_format glb` (quadruped: `model v2.5-20260210`, `rig_type quadruped`) | **25** |
| status | `GET /tasks/<id>` until `success` | statuses: success, failed, cancelled, banned, expired, unknown | 0 |
Poll every 6 s. Model ids are dated and change: if the API refuses one, read Tripo's current model list and update the constants.
`tools/tripo.py`'s log for `cls_heavy`: model 110 + rig 25 = 135 credits ($1.35); rig-check `riggable: true, biped`.

### 4.2 What comes out (TESTED 2026-12-07 on two shipped files)
- `w_twin_fangs.glb`: 5,716 triangles at a 6k cap, one material (`Color`, `NormalGL`, `ORM` textures, 2048 px), the sword **1.0 m
  long**; 3.5 MB. `cls_humanoid.glb`: 31,503 triangles, one skinned mesh, textures 2048 px, **1.0 m tall** (the game scales figures
  to size in code; `rig_scale`). Assume Tripo normalises to 1 m and size assets yourself.
- Both face **+X** after a Blender import (section 6 handles it with `--front=90`).
- Skeleton for characters: Tripo's 65-joint Mixamo-named biped, 4 weights per vertex.
- PBR set: `Color` (albedo), `NormalGL` (OpenGL-convention normal), `ORM` (occlusion red, roughness green, metal blue).

### 4.3 Rules that saved money (SPENDING_LOG, PROVEN)
- Props: **standard model with `face_limit`** ($0.30). The low-poly "P" mode ($1.10) only for characters that need rigging.
- Text-to-model was tried once and was unusable (1.46 M triangles, no rig): always image-to-model from an approved concept.
- **Never regenerate to recover a failed download or a rig step.** Task ids are saved before the rig step; links expire, so
  `tripo_model.py fetch <task_id> <dir> <name>` asks for a fresh link.
- `rig-check` is free: if `riggable` is false, fix the **concept** (A-pose, limbs apart, empty hands) and generate again.
- Do one asset first, look at it (sections 6 and 11.2), then batch the rest of the set.
- Higgsfield's own image-to-3D (30 credits ≈ $1.25) cost more than Tripo standard for the same prop.

## 5. Blender: inspect, clean, size, prepare

### 5.1 `tools/asset_kit/blender_prep.py` (TESTED 2026-12-07)
```
blender -b --python tools/asset_kit/blender_prep.py -- --in=assets/models/w_twin_fangs.glb --out=out/prep.glb \
    --height=0.75 --tris=3000 --tex=512 --report=out/prep.json
```
Does: import GLB → merge vertices (< 0.01 mm) → delete loose vertices → recalculate normals outward → count non-manifold edges
(reported, not repaired) → Collapse-decimate to `--tris` → uniform scale to `--height` metres → pivot at bottom centre (`--origin=bottom|center|none`)
→ shrink textures above `--tex` px (never enlarge) → export GLB → JSON report. A **rigged** model is only inspected and
re-exported (`armature: true`), never scaled or decimated: weights would break.

Measured today (`docs/asset_pipeline_examples/*_report.json`): the Twin Fangs sword went **5,716 → 2,998 triangles, 1.0 m → 0.75 m,
textures 2048 → 512 px, 3.5 MB → 0.46 MB**, 12 non-manifold edges reported (a thin blade's open rim; harmless for a game prop). The
rigged `cls_humanoid` was reported (31,503 triangles, 3 textures 2048 → 1024) and left alone. About 45 s per file.
Blender 4.2's glTF importer adds a 2 m "Icosphere" (a bone display shape) to rigged files; the scripts delete it. Without that, a
bounds-based camera frames a figure at a fifth of its size.

### 5.2 Blender work the game did beyond generated models (PROVEN; read these as worked examples)
| Script | What it shows |
|---|---|
| `tools/worldkit/export_rocks.py` (+ `rocks.json`, `build_rocks.sh`) | Poly Haven CC0 scan → triangulate, centre on foot, **squeeze its UVs into one cell of a 2×2 texture atlas** (four rocks share one 1K map set), **three LODs** by Decimate (full, ⅓, 1/10), a convex collision proxy of ~60 faces, GLB with explicit LOD names, a JSON manifest. Batch: `tools/worldkit/build_rocks.sh` |
| `tools/import_character.py` | any rigged humanoid (Mixamo, Unreal, Godot names) → bones renamed to the game's names, face shapes renamed to ARKit names, visemes built, textures capped, GLB out, JSON report; fails loudly if a required bone is missing |
| `tools/charbuilder/*` (`build.sh`, `setup.sh`, `docs/CHARACTER_BUILDER.md`) | a human with a real face from a parameter file (MPFB 2 / MakeHuman, CC0): base, face targets, rig, hair, cloth, textures, LOD1, lip-sync |
| `tools/worldkit/fort_thumbs.py`, `tools/charbuilder/preview.py` | headless Cycles thumbnails (12 samples, CPU) of every piece for catalogues |
| `tools/gear_gen.py` | hard-surface equipment generated in pure Python (no Blender, no AI) when exact dimensions matter (grip length, guard span) |

### 5.3 Non-Blender fixes on rigged Tripo output (PROVEN)
- `tools/fix_rigged_glb.py` (+ `tools/glb_io.py`, a GLB reader/writer that keeps every other chunk byte for byte): deletes a sword
  that came fused into the mesh, re-binds a cape that was skinned to the upper arms so it swung out with every arm move
  (collar → shoulder bones and spine, the rest down the spine by height). Writes to a new file; the original stays.
- `tools/bake_ao.py`: bakes ambient occlusion from the model's own mesh into the red channel of its ORM texture (64 rays per
  sample, reach 9 % of model size, Embree via trimesh). Copies the original texture once to `art/textures_original/`; re-running
  never stacks bakes.
- `tools/texture_import.gd`: sets import options through Godot's own importer (never hand-edit `.import` files).

### 5.4 Texture quality (what the generated maps lack)
Tripo textures are soft and blotchy: no scratches, rivets, weave or edge wear at centimetre scale. Halving to 1024 costs ~37 dB
PSNR because little fine detail exists to lose. The fix that worked is a **tiling detail layer**: `tools/make_detail.py` packs CC0
sources into one 512 px texture per material family (steel, leather, cloth, stone: R,G normal xy; B roughness; A brightness), which
a shader adds on top of the model's own maps. Texel density target for a hero: ~1000 px/m; the game's knight was at 360 px/m at
1024. Cap 1024 for ordinary assets; 2048 only for what the camera is close to (a `HERO` list in `texture_import.gd`). Roughness and
metal maps need the high-quality compressed format (4-bit blocks gave 28 dB).

### 5.5 Manual or not-yet-automated checks (NOT RUN as scripts: do them by looking at the section 6 sheet)
Floating or detached pieces, holes, inverted normals (dark patches in a render), stretched UVs, a back that is nonsense because the
concept showed only the front, hands with wrong finger counts, flat feet, props that are not symmetrical when they should be.
When one of these shows, the cheapest fix is almost always a new concept with a more specific prompt (a clause added to the subject),
not Blender surgery.

## 6. Blender studio renders

### 6.1 `tools/asset_kit/blender_render.py` (TESTED 2026-12-07)
```
blender -b --python tools/asset_kit/blender_render.py -- --in=prep.glb --out=out/name \
   --views=front,three_quarter,side,back --res=400x600 --samples=32 --sheet          # PNG per view + name_sheet.jpg (ffmpeg hstack)
   [--turntable=36] [--bg=#d4d7dc|transparent] [--front=90]                            # turntable frames name_0000.png ...
```
| Setting | Value | Reason |
|---|---|---|
| Engine | Cycles, **CPU** | works headless on any machine with no display or GPU (EEVEE needs a GPU context) |
| Samples | 32 + denoiser | clean at 400×600; a 4-view sheet takes about 50 s including Blender start-up on this 4-core container; use 128 for a final, NOT RUN |
| View transform | AgX | Blender 4.2's default; keeps bright metal from clipping |
| Camera | 50 mm, framed on the model's bounding sphere with 12 % margin; views from yaw 0/35/90/180 degrees, pitch 10 degrees | same framing for every asset so sheets compare |
| Light | 3 area lights sized to the model: key warm high front-left (power ×9), fill cool low right (×3), rim behind and above (×8); power ∝ radius² | same exposure for a sword and a tower |
| World / floor | flat light grey world (strength 0.8), a very large grey floor that catches the shadow; `--bg=transparent` gives an RGBA PNG with a shadow catcher | background matches concept frames; transparent for compositing |
| `--front` | 90 (default) | Tripo GLBs face +X in Blender; check a new kind of asset with `--views=front,side` first |
Time (this container, 4 cores): ~50 s total per 4-view sheet including Blender start-up.

Evidence: `docs/asset_pipeline_examples/cls_humanoid_sheet.jpg` (front, ¾, side, back of the rigged enemy soldier) and
`w_twin_fangs_prepped_sheet.jpg`. In the character sheet the steel reads as metal, silhouettes are clean, the back is complete. The
sword sheet shows the blade's red lacquer and silver guard; the first and last views are edge-on because a blade is a plate.

### 6.2 Getting from "good preview" to "premium render" (NOT RUN, recommendations from the above)
Higher samples (128–256), 2048-px output, `--bg=transparent` plus a designed backdrop in compositing, a slightly lower key angle for
armour, a second rim light for blades. Judge by the same sheet; change one setting at a time; keep the preview settings as the
baseline for comparison.

### 6.3 Renders the game itself uses (PROVEN): in-engine with Godot
`tools/shoot.sh <outdir> <t1,t2,..> [--model=<glb>]` for stills; `tools/film.sh <name> <frames> [args]` for 640×360 clips
(software Vulkan with `VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json`, serialised with `flock -o /tmp/hr_render.lock`); the dev stage
`tools/charbuilder/stage.sh shots <dir> <times> --char=<id> --views=face,full`. Use these when the question is "how does it look in the
game" (the game's lighting, shaders, camera); use Blender sheets for "is the asset itself sound".

## 7. Automation

### 7.1 One asset from one sentence (written instruction → parameters)
| If the instruction is about | Kind | Subject line starts | Model route | Prep |
|---|---|---|---|---|
| a humanoid or armoured figure | character | the build and role | `character` (135 credits) | inspect only |
| a sword, axe, blades, polearm | weapon | `A one-handed sword, blade pointing up, hilt at the bottom:` (adapt to the weapon) | `prop` 6000 faces | `--height=1.0 --tris=6000` |
| a shield | shield | `A knight's shield seen from the front:` | `prop` | `--height=0.9` |
| a building piece, statue, tree, prop in a world | environment | the piece in one sentence | `prop` | size to its real height |
| a four-legged creature | creature | colour, head, wings | `character` route with `RIG_TYPE=quadruped` (135 credits; the three dragons cost $1.35 each) | inspect only |
```
python3 tools/asset_kit/pipeline.py weapon ember_sabre "A one-handed sabre, blade pointing up, hilt at the bottom: a slightly curved blade of dark smoked steel with a glowing molten orange edge, serrated spine, black grip." --dry
python3 tools/asset_kit/pipeline.py weapon ember_sabre "<same>" --max-credits 40            # stops at the gate; look at work/ember_sabre/concept.png
python3 tools/asset_kit/pipeline.py weapon ember_sabre "<same>" --max-credits 40 --approve  # model, prep, sheet
```
(`--dry` TESTED: priced the concept at 0.75 credits and printed a 31.25-credit plan. The gated run is NOT RUN.)

### 7.2 Batches
Make the first asset of a set by hand through the gate; then loop the rest with the same style and frame, four concepts at a time,
a model per approved concept (the game's `tools/concepts.py` / `tools/armor_sets.py` are the batch drivers: they skip outputs that
exist, so an interrupted batch resumes without paying twice). Budget the batch before starting (section 9) and write it in the log.

### 7.3 Where scripts run
Everything here is command-line: Blender headless, Python, curl. The game's render queue (`tools/hr_jobs.py`, `tools/hr_worker.py`,
on branch `hr-render-queue`) ran Godot jobs on a separate PC; it is **suspended** and not needed for this pipeline. Run scripts on the
machine that has Blender.

## 8. Reusable prompt templates (copy, fill the brackets)
```
CHARACTER   Original character design for a sci-fantasy action game, [STYLE LINE]. [Silhouette and build]: [materials with colours],
            [helm or head], [one or two signature details], [glow colour]. Full body, standing in a neutral A-pose facing the camera,
            arms held away from the body, legs apart, empty hands, no weapon, no cloak or cape. Even soft studio lighting, plain light
            grey background, whole figure in frame from head to toe, realistic materials, high detail. No text, no logos.
WEAPON      Original weapon design for a sci-fantasy action game, [STYLE LINE]. A [one-handed sword | huge two-handed greatsword |
            one-handed battle axe | single short curved blade for dual wielding], [blade pointing up, hilt at the bottom]: [blade shape and
            metal], [guard], [grip], [pommel], [glow]. A single object only, shown upright and vertical, perfectly centred, straight-on
            front view, isolated on a plain light grey background, no hands, no character, no stand, no scabbard, even soft studio
            lighting, realistic materials, high detail. No text, no logos.
SCENERY     Environment set piece for a sci-fantasy action game: [REGION STYLE: place, stone, growth, light, one hint of old technology].
            [The piece in one sentence]. A single isolated object, complete and fully visible, three-quarter front view, standing on
            nothing, plain light grey background, soft even daylight, realistic weathered materials, high detail, game environment asset.
            No people, no text, no logos.
VARIANT     (with --image-references approved.png) ...wearing a different suit of armour: [description]. Keep exactly the same person, body
            proportions, height, build and pose as the reference image: full body, standing in a neutral A-pose facing the camera, arms
            held away from the body, legs apart, empty hands, no weapon, no shield, no cloak or cape. Change only the armour. Even soft
            studio lighting, plain light grey background, whole figure in frame from head to toe, realistic materials, sharp high detail.
            No text, no logos.
```
Marketing and cinematic stills are a different job: `docs/HIGGSFIELD_PROMPTS.md` holds a style block and shot lists, but it was written
when Higgsfield was unreachable and never run as written (NOT RUN). Generated video and art are never presented as gameplay.

## 9. Cost and token control

### 9.1 Real prices (`docs/SPENDING_LOG.md`; Tripo $0.01 per credit, Higgsfield ≈ $0.041 per credit, estimate)
| Item | Credits | USD |
|---|---|---|
| concept image 1k / 2k (GPT Image 2.6) | 0.75 / 1.25 | ≈ 0.03 / 0.05 |
| static prop (standard model, 6k faces) | 30 | 0.30 |
| rigged character (P2 model 110 + rig 25) | 135 | 1.35 |
| 9 retargeted animation clips | 90 | 0.90 |
| a set made this way | 18 rigged characters $24.30; 21 weapons $6.30; 13 + 12 + 42 scenery pieces $19.80; 3 dragons $4.05 | ≈ $55 |

### 9.2 Rules
1. **Price before paying**: `higgsfield generate cost` is free; every spend has a ceiling written first (`--max-credits`).
2. **Fail at the cheapest stage**: concept review gate → one prop before a batch → rig-check before the rig.
3. **Never regenerate to recover**: task ids first, `fetch` by id, resume scripts skip existing outputs.
4. **1k images for props and scenery, 2k only for faces and full figures.**
5. **Standard mode with a face cap for static props; P mode only for riggable characters.**
6. **Texture cap 1024 on import**: it cut video memory from ~1.1 GB to ~330 MB. 2048 only for hero models.
7. **Reuse before generating**: a recolour or alias of an approved asset (and licensed CC0 scans: Poly Haven, Quaternius) costs nothing.
8. **Log every purchase** with task ids (`art/models/<id>.json`, `docs/SPENDING_LOG.md`, `docs/ASSET_MANIFEST.json`).
9. **Token discipline** (`USAGE_POLICY.md`): scripts for everything routine (this pipeline is deterministic: do not ask a model to
   compose the steps again); a cheaper model for log reading and repetitive edits; one asset or one fault per agent; read files by
   `grep -n` and line range, never whole; output through `| tail` / `| grep`; look at **one** contact sheet per check and write the
   verdict down rather than re-opening an image.

## 10. Lessons learned: what failed and what to do instead (all from this project)
| Problem | Where it was seen | What to do |
|---|---|---|
| Text-to-model gave 1.46 M triangles and no rig | first Tripo test (SPENDING_LOG) | image-to-model from an approved concept, with `face_limit` |
| A weapon held in the concept fused into the character | Forgotten Monarch (`fix_rigged_glb.py`) | "empty hands, no weapon" in the frame; remove it in a script only if it slips through |
| A cape was skinned to the arms and swung with them | same | "no cloak or cape"; capes as separate meshes later |
| Soft, blotchy, detail-free textures; close shots look generated | `docs/GRAPHICS_AUDIT.md` | detail layer (5.4), AO bake, 1024 cap, hero list at 2048 |
| 28 normal maps not flagged as normal maps | GRAPHICS_AUDIT | flag `compress/normal_map` in the importer for every `*_NormalGL_*` |
| Roughness/metal at 4-bit compression looked wrong (28 dB) | GRAPHICS_AUDIT | high-quality format for ORM |
| Content filter refused 5 of 27 weapon concepts | SPENDING_LOG | reword once; else a recoloured alias recorded in the manifest |
| Higgsfield CLI hung inside a script | `tools/concepts.py` | `stdin=DEVNULL`; speech jobs one at a time |
| Download links expired after a long rig step | `tools/tripo.py` | fetch a fresh link from the task id; never regenerate |
| Auto-rig refuses a figure | rig-check | fix the concept's pose (legs apart, arms away, empty hands) |
| Faces and close-up bodies from Tripo are not good enough for conversation shots | `docs/CHARACTER_DEVELOPMENT_PLAN.md` | for a hero with a real face, build from a human base (Character Builder, MPFB) and keep Tripo for armour, foes and props |
| No directional sword set, parries or blocks in Tripo's animation presets | `docs/BUG_REGISTER.md` | combat animation from CC0 libraries and the game's own rig, not Tripo presets |
| Blender 4.2 glTF import adds a 2 m "Icosphere" to rigged files | found 2026-12-07 | delete mesh objects with no material before measuring or exporting |
| Bounds-based camera framed a figure at one fifth size | same | the same deletion; verify the first sheet of any new kind |
| Tripo GLBs face +X after Blender import, so "front" showed the side | same | `--front=90` default; look at front and side first for a new kind |
| A model is exactly 1.0 m whatever it depicts | same | set real size yourself (`--height`) or in the engine |
| Blender "scale to height" on a skinned mesh would break weights | design | prep skips rigged models |
| A metric-only fix looked worse than the fault (pass 7, animation) | LESSONS_LEARNED | look at one strip/sheet before accepting any automated change |
| Reflection probes go dark under software rendering | LESSONS_LEARNED | judge reflective materials only on a real GPU |
| Public repository leaked local paths via job results | LESSONS_LEARNED | publish counts, never names or paths; no keys, no account names |

## 11. Acceptance checks (what "good" means at each gate)
### 11.1 Concept image (before any 3D spend)
Whole subject in frame; background plain; pose as asked (A-pose with legs apart and arms away; upright and centred prop; four feet
down); nothing held or attached that should not be part of the model; silhouette reads at thumbnail size; materials and colours as
briefed; no text or logos; original design. Anything else: reword the subject and generate again (0.75–1.25 credits).
### 11.2 Model (after Tripo, before wiring it up)
Sheet from section 6 looks sound from all four views; no floating shards; back is plausible; triangle count within budget (props
≤ 6k, characters ≲ 32k); real size set; one material; textures present; rig-check `riggable`; for characters a bind-pose check in the
engine. Record `prep.json` beside the model.
### 11.3 Report back (what Jarvis returns per asset)
Asset id and kind; the instruction as given; the final prompt; credits spent per stage and running total against the ceiling; task
ids; files written (paths); `prep.json` numbers (triangles before/after, size, texture sizes); the sheet; defects seen and what was
done; anything that needs a human decision. State plainly what was and was not run.

## 12. What was NOT verified for this handoff
- `concept.py`, `tripo_model.py` and the gated `pipeline.py` were not executed (no spending while testing). They reuse the calls of
  `tools/concepts.py` and `tools/tripo.py` that produced the shipped assets; the only live call made was the free cost estimate.
- Blender on macOS, Windows, or with a GPU (Cycles GPU/Metal): not tested. CPU Cycles headless on Linux works.
- 128+ sample final renders and transparent-background output: written, not rendered.
- Tripo model ids and prices are as logged on 2026-11-25/26; they change. Re-read the current list and price one asset first.
- Texture and quality claims come from the repository's own audit (`docs/GRAPHICS_AUDIT.md`), measured on the game's assets.
- Nothing has run on an iPhone; nobody has listened to the game's audio.

## 13. File index
`tools/concepts.py` (112 concept prompts, batch) · `tools/concepts_r1.py` (exact-prompt round with cost-before-run) ·
`tools/armor_sets.py` (variants from a reference) · `tools/tripo.py` (model, rig-check, rig) · `tools/asset_kit/*` (this handoff) ·
`tools/fix_rigged_glb.py`, `tools/glb_io.py` · `tools/bake_ao.py` · `tools/make_detail.py` · `tools/import_character.py` ·
`tools/worldkit/export_rocks.py`, `rocks.json`, `build_rocks.sh` · `tools/charbuilder/` · `tools/gear_gen.py` · `tools/shoot.sh`,
`tools/film.sh` · `docs/SPENDING_LOG.md` · `docs/ASSET_MANIFEST.md` · `docs/GRAPHICS_AUDIT.md` · `docs/EQUIPMENT_DESIGN_BIBLE.md` ·
`USAGE_POLICY.md` · `LESSONS_LEARNED.md`.
