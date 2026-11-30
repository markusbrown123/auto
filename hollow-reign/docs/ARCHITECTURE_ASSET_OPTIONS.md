# Architecture asset options for the one fortress

As of **2026-11-30**. This is research only. **Nothing was bought, downloaded into the repository, claimed or
signed up for.** Prices, sales and licence terms were read from each asset's own page on 2026-11-30. Two Fab sales
listed below end on **2026-12-02 at 04:59 UTC**.

## The answer

**Recommended: build the fortress from free assets, at $0.** Use Poly Haven's CC0 *Modular Fort 01*, Poly Haven's CC0
cliffs and rock faces, and CC0 stone from ambientCG and Poly Haven. Megascans castle-wall and ruin scans are an
optional extra: they became free on Fab on 2026-11-05. From these, author our own outer-works kit to one shared
trim sheet. That covers every surface in the fortress. **The only purchase worth recommending** is RogiForge's
*Medieval – Ruined Fortress/Castle/Keep (Modular)* on Fab. It costs **$69.99** (Personal tier, on sale until
2026-12-02 04:59 UTC; $99.99 after that). It has 417 FBX pieces in warm limestone, intact and ruined, built on a
trim sheet. It is the closest stylistic match to concept B's outer works, and it would save about one to two weeks of
kit modelling.

That is more than the cap has left. After keeping the $5 Tripo reserve, **about $8.65 is left**. Buying RogiForge needs
the owner to authorise it separately. Before buying it or using any Megascans scan, the source files need a private
home, because the repository is **public** (section 7). The three routes are:

- **A, free:** $0.
- **B, free plus RogiForge:** $69.99 (on sale) or $99.99.
- **C, B plus the CGMontreal Modular Cliffs:** $90.98 (on sale). Not recommended, because the free cliffs are
  good enough.

Contents: 1 budget · 2 what the fortress needs · 3 comparison table · 4 shortlisted options in detail ·
5 recommended route · 6 getting it into Godot for the phone · 7 risks and licence traps · 8 sources.

---

## 1. Budget

From `docs/SPENDING_LOG.md` (reconciliation of 2026-11-29 and the entries since):

| Item | Amount |
|---|---|
| Combined cap (`CLAUDE.md`) | $100.00 |
| Charged against it: Tripo $56.15 + Higgsfield about $30.20 | −$86.35 |
| Left under the cap | $13.65 |
| Tripo correction reserve to keep (`CLAUDE.md`, log) | −$5.00 |
| **Available for architecture assets** | **about $8.65** |

Not counted above, as the log treats them: the Tripo graphics allocation ($35.55 of $100 spent, wallet $58.30, Tripo
credits only), the 1,000-credit Higgsfield top-up (917.88 credits used, Higgsfield only), and the owner's own
purchases (animation bundle $59.97, sound packs). None of those pools can pay a Fab, Unity or Sketchfab checkout. If the
cap is read strictly, with every pool counted, it was passed long ago. **On either reading, any marketplace purchase
here is an owner decision.** `OWNER_DECISIONS_2026-11-30.md` asks for significant spending to come back as one
consolidated recommendation, and section 5 is that recommendation.

Only two verified items cost less than $8.65, and neither is recommended: the MuzeyyenUcma trim-sheet *village* kit
($7.99 on sale; the wrong building type) and, at $9.99, slightly over the limit, Jariwala Huzefa's untextured 2.1M-triangle
*Fortress Modular Assets*.

## 2. What the fortress needs (from `FORTRESS_ASSESSMENT.md`, `ART_DIRECTION_PLAN.md`, the concepts)

Direction (owner A8): concept B's walls and climb, A's orbital ring, C's citadel; the forty standing stones kept;
"realistic authored architectural geometry, not flat walls with painted blocks"; the same place across three
generations, changing with age, destruction, growth and weather. Visual references: `docs/art_reference/
visual_direction_board.webp` (four panels), `target_ruins.webp`, concepts #19–#27 in `marketing/concepts_r1/img/`.

| Layer | Needs | Kit-able? |
|---|---|---|
| Rock: the headland, sea cliff, ravine, scree | Grey-brown lichen rock, strata, overhangs; walls that grow out of it (panel 4) | **Yes**: photogrammetry cliffs and rock faces |
| Outer works (Courtyard, barbican, gate, keep, waystation) | Weathered grey-gold limestone `#C9B79A`–`#A8957A`, battered bases, round bastions, **broken wall tops, no ruled crenellations**, stairs, gate passage, B's arched bridges | **Yes**: this is what castle kits are for |
| The Ring (forty monoliths, bronze seam) | Dressed pale stone masses, inlaid bronze, three states (whole / eastern arc fallen / seam lit) | **No**: simple masses, our shader. No kit has it |
| Citadel core (C) | Honed white stone `#E4E2D6` with a jade cast, fine vertical tiers, terraces | **Partly**: intact kit pieces re-materialled pale, but the tiers are ours |
| Old technology | Bronze ports, lenses, gate mechanism, counterweight housing, colossal beams (panel 3) | **No**: ours |

Concept B already has ruined outer works in Generation I ("ruin since S.0"). The generations differ mainly in the
Ring, growth, snow and dressing. A kit with **both intact and ruined variants** therefore serves two purposes: the
intact pieces go to the citadel's lower tiers and the waystation, and the ruined ones to the outer works.

## 3. Comparison table

Every row's own page was opened (see section 8). "Mobile" means a typical Courtyard view stays inside
`GRAPHICS_AUDIT.md`'s budget: about 550k primitives a frame (Balanced already measures 573k at the winch yard with two
shadow cascades), about 260–290 draw calls, and about +60 MB of texture memory (the owner's limit), with ASTC 4×4 on
colour and ORM and RG normals. The verdict on each row is ✅ shortlisted, ◐ partial/backup, or ✗ not recommended.

| # | Asset · creator · store | Price (USD) on 2026-11-30 | Licence for a commercial iOS game in Godot | Formats | Pieces and modularity | Polys and LODs | Textures | Style match | Mobile | |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | **Medieval – Ruined Fortress/Castle/Keep (Modular)** · RogiForge · Fab | Personal **$69.99** (sale, reg. $99.99); Professional $139.99 (reg. $199.99); sale ends 2026-12-02 04:59 UTC | Fab Standard: commercial, **any engine**, no credit; no standalone redistribution. Personal tier only if under $100k revenue (section 7) | **FBX**, glTF/GLB/USDZ (converted), UE 4.27–5.7 | **417 meshes, ruined and intact**; walls, towers, keep, gatehouse, citadel pieces; trim sheet; pre-made assemblies; custom collision; **no rocks or foliage** | 1.53M tris total, **about 3.7k per piece**; **no LODs** (Nanite optional, not needed) | 17 textures in the FBX set, **4096²**, one trim sheet + master material | **Best**: warm limestone ashlar, broken tops, round towers, arches on a hill (preview images) | Good after LOD generation and 4K→2K | ✅ |
| 2 | **Modular Fort 01** · Rico Cilliers · Poly Haven | **Free** | **CC0** (public domain): anything, can be committed, no credit | glTF, FBX, .blend, USD; 1k/2k/4k/8k sets | One modular fort: wall runs, merlon walls, a round tower, an arched gate, rampart blocks (pieces spread over about 71 × 43 m in the file) | **28,218 polys for the whole kit**; no LODs needed | Three sets (wall, trim, plaster), ARM-packed, **up to 8K; pick 2K** | Good: weathered stone blocks, mossy; colonial fort, so crenellations need breaking | Excellent | ✅ |
| 3 | **Megascans: Castle Wall ×3, Castle Structure, Medieval Church Ruins surfaces, Rock Cliff surfaces, Nordic Beach Rock Formation** · Quixel · Fab | **Free** (whole Megascans library free from 2026-11-05) | Fab Standard (as #1); any engine; **needs an Epic account login to claim**; no standalone redistribution | FBX, glTF, ZBrush; texture sets | À la carte scanned pieces: wall slabs (0.6 × 1.6 m to 0.7 × 4 × 3.4 m corner), a broken wall stub, scanned stone surfaces (2 × 2 m at 4096 px/m) | LOD chains **from about 3.1k to 1M tris**; use LOD2–3 | **8K**, 9 maps (albedo, normal, roughness, AO, cavity, displacement…) | Very good for surfaces and ruined chunks; not a kit (no towers or gates) | Only after heavy reduction: 8K→1–2K, low LOD as LOD0 | ✅ (optional) |
| 4 | **Coastal Cliff 01/02/04, Mountainside, Rock Face 01/02** + wall textures (castle_wall_slates, defense_wall, medieval_blocks_02/05/06, stacked_stone_wall, cliff_side) · Poly Haven | **Free** | **CC0** | glTF, FBX, .blend, USD | Cliffs (Coastal Cliff 01 is 92 m long), rock faces 5–7 m, boulders | Cliff 01: 866k polys **with LODs**; Mountainside 288k with LODs; Rock Face 01: 20k | Up to 8K/16K; pick 1–2K | Good: grey-brown lichen rock and strata, as panel 4 | Good after decimation; far cliffs as baked impostors | ✅ |
| 5 | **ambientCG stone and rock** (e.g. Bricks099, Bricks089, Rock051, Rock030) · Lennart Demes · ambientCG | **Free** | **CC0**, which also covers the preview renders (thumbnails below) | Texture sets 1K–8K (JPG/PNG) | Materials only | n/a | Colour, normal (GL), roughness, AO, displacement | Good for the trim sheet source and tiling stone | Excellent | ✅ |
| 6 | **Modular Cliffs** · CGMontreal · Fab | **$20.99** both tiers (sale, reg. $69.99; ends 2026-12-02) | Fab Standard; any engine, but **.uasset only**: export via Unreal (allowed) | Unreal Engine 4.12–5.8 only | 29 meshes: cliff modules, big rocks, ground and vegetation | Cliffs 2.7k–4k verts, **LODs at 50/25/12%** | 4K for big cliffs, 2K ground | Good: pale Mediterranean limestone cliffs; 4.9★ from 247 ratings | Good once exported | ◐ (only if the free cliffs fail) |
| 7 | **Modular Castle & Dungeon (Castle of Eternal Mist)** · Hivemind · Fab | Personal $69.99 (sale, reg. $139.99), Pro $79.99 | Fab Standard; **.uasset only** | UE 5.3–5.8; needs PCG, virtual textures | 945 meshes: castles, bridges, dungeons, ruins | 80–11k verts per mesh; LODs "automatic/Nanite" | 270 textures, 2K/4K | Gothic fantasy, heavy overgrowth; partly | Heavy: Nanite-first, needs export and reduction | ✗ |
| 8 | **Ravenhold: Modular Medieval Castle, Fortress & Dungeon Megapack** · Hivemind · Fab | Personal $49.99 (sale, reg. $99.99), Pro $79.99; ends 2026-12-14 | Fab Standard; **.uasset only** | **UE 5.7–5.8 only** | 647 meshes; clean, damaged and ruined variants; walls, gatehouses, bridges, cliffs | "Custom + Nanite" LODs | 422 textures, 512–4096 | Dark fantasy, moody; partly | Heavy: Nanite quality, export work | ✗ |
| 9 | **Fortress** · Anatolii Umanets · Fab | Personal $55.99 (sale, reg. $79.99), Pro $349.99 | Fab Standard | UE, **Blender + FBX**, Unity URP/HDRP, UEFN | 408 meshes: walls, towers, gates, ruins, rocks, cliffs, props | 1.79M tris total, **2–266k per mesh**; Nanite; the Unity package has **3 LODs**, the UEFN one 4 LODs with ≤2K textures | 135 textures, mostly 4K/2K | Dark, gloomy medieval; partly | Workable from the Unity/UEFN LOD sets | ◐ |
| 10 | **Medieval Modular Wall Pack – Kitbash Collection** · Vampawn (SFDEMIR) · Fab | Personal $34.99 (sale, reg. $49.99), Pro $244.99 | Fab Standard | **GLB**, FBX, OBJ, .blend, UE | 48 wall panels (windows, doors, arches); **no towers, battlements or ruins** | **20.8k tris total** | One 4K set | Clean grey church and town wall; weak for a ruined fort | Excellent | ✗ |
| 11 | **Fortress Modular Assets** · Jariwala Huzefa · Fab | **$9.99** both tiers | Fab Standard | FBX, OBJ, **GLB**, .blend | 74 meshes: walls, towers, gate, battlements, stairs | **2.14M tris total (about 29k each)**, "Nanite ready", no LODs | **None**: untextured, "drag your tileable materials on" | Toy-castle crenellations (preview images); 0 reviews | Heavy decimation needed | ✗ |
| 12 | **Castle Ruins – PBR Destroyed Castle Parts** · Lugia 3D · Unity Asset Store | $25.00 (part of the $60 *Castle Ruins Environment*) | Unity Asset Store EULA, non-restricted: commercial, **no engine restriction in the text**; no redistribution; asset must not be a "substantial portion" of the product | .unitypackage (Unity needed to unpack; FBX inside expected, not confirmed) | 27 meshes: towers, entrances, walls, a huge wall, pillars; ruined | 1.4k–23.5k tris; **LOD0–LOD4**; convex colliders | 2K; brick and plaster blend masks | Realistic ruin, but **brick and plaster**, not limestone ashlar | Good | ◐ |
| 13 | **DETAILED – Medieval Castle** · Astrofish Games · Unity Asset Store | $139.99 | Unity EULA as #12 | .unitypackage (URP / Built-in) | 300+ models, 100+ prefabs: walls, ramparts, towers, cliffs, stairs; trim sheets | Walls about 1k tris, LODs | Up to 4K, 30–40 sets | **Semi-stylised fantasy** (ornate, painterly); 5★ from 26 ratings | Good | ✗ (style, price) |
| 14 | **Modular Medieval Wall Set** · Andrei.D · Sketchfab | **Free** (the full set is paid on ArtStation) | **CC-BY 4.0**: commercial use allowed, **credit required** | FBX | Curtain walls, towers and corners (inspired by Dover and Eilean Donan) | 136k tris for the set; the author says it is **"a bit too high poly to be used in games"** | 4K main material, two variations | Realistic; intact, not ruined | Needs decimation and baking | ◐ |
| 15 | **Castle Kit** (Kenney) and **Medieval Village MegaKit** (Quaternius) | **Free** | **CC0** | FBX/OBJ/glTF/.blend | 75 / 304 grid-snapped pieces | Very low | Flat or stylised | **Stylised, low-poly**: the wrong look | Excellent | ✗ (greybox only) |

Also opened and set aside, without a row of their own:

- **Thuriès Tower**, a drone photogrammetry scan of a real 13th-century ruin (Sketchfab, CC-BY, 1.6M tris). It is a whole-object scan with baked light, so it is reference or far backdrop only.
- **Realistic Ruins** (symphonie-studio, itch.io, pay what you want; $17 for the full set). Classical temple ruins, and **no licence text on the page**.
- **Lanzarote Rocks Vol. 3** (Techarte, Fab, free, UE only). Volcanic and "alien-like".
- **Medieval Castle (URP)** (DEXSOFT, Unity, $39.99). The page says **"mobile version is not supported"**.
- **Deadly Ruins** (BYOB, Unity, $14.99). It says it is "inspired by Darksouls".
- **Castle Forge** (Hivemind, Fab). Nanite meshes up to **1,058,017 vertices**.
- **The Medieval Castle** (ART EQUILIBRIUM, Fab). Fab flags it **AI-generated**.

CGTrader and TurboSquid listings came up in search, including "Modular Fortress Castle Environment Kit High Quality PBR",
"Modular Castle PBR" and "Game Ready Scanned Castle Ruins V1". Both stores refused automated page loads from this
environment (an empty 202 bot-check from CGTrader, 403 from TurboSquid). They are **not assessed**, because search
snippets do not count. They can be checked by hand if routes A and B both fail.

CC0 thumbnails (ambientCG's licence explicitly covers its preview renders; all other stores: link only):

| Bricks099 (warm limestone rubble, the sunlit-stone tone) | Bricks089 (grey coursed blocks) | Rock051 (lichen cliff rock) |
|---|---|---|
| ![Bricks099](asset_options/ambientcg_Bricks099.jpg) | ![Bricks089](asset_options/ambientcg_Bricks089.jpg) | ![Rock051](asset_options/ambientcg_Rock051.jpg) |

## 4. Shortlisted options in detail

### 4.1 Poly Haven *Modular Fort 01* + Poly Haven cliffs + ambientCG/Poly Haven stone (free, CC0)

- **Builds:** the outer works' first pass (wall runs, the round bastion, the gate arch, rampart blocks) and the
  material language. The fort's three texture sets (wall, trim, plaster) are a ready-made small trim set, and its 28k
  triangles for the whole kit are the lightest option here. Coastal Cliff 01/02/04 and Mountainside give the headland
  and sea cliff. Rock Face 01/02 give the ravine walls. `rock_face_03` is already the game's stone detail texture
  (`UNREAL_MIGRATION.md` 1.6), so the rock and the masonry share a grain.
- **We still author:** broken wall tops and stepped silhouettes (the fort has merlons: cut them, keep a few broken);
  battered bases that run into the rock; the barbican's twin towers and the keep at their real size; B's arched bridges
  and the stacked levels down the cliff; stairs; the Ring's monoliths; the citadel tiers; every bronze fitting. In
  Blender, one outer-works trim sheet (ashlar band, broken edge, string course, voussoirs, coping, plinth) is built from
  ambientCG Bricks099/Bricks089 and Poly Haven `castle_wall_slates`/`defense_wall`/`medieval_blocks_*`.
- **Three generations:** the kit has no ruined variants. Damage is modelled from the same pieces: cut tops, missing
  courses, rubble meshes. Growth and snow stay in shaders and dressing, as now.
- **Unreal:** identical GLB/FBX in both engines; CC0 can be committed anywhere.

### 4.2 RogiForge *Medieval – Ruined Fortress/Castle/Keep* (Fab, $69.99 on sale)

- **Builds:** almost all of concept B's outer works. Its 417 pieces (both ruined and intact, per the listing) cover walls
  and their ruined ends, towers, keep, gatehouse and arches. The preview images show exactly the board's panel-4
  grammar and the "no ruled crenellations" rule: warm grey limestone ashlar, broken wall tops, round towers, a ruin on
  a hill. The intact pieces, re-materialled in pale honed stone, can start the citadel's lower terraces and the
  waystation. One trim sheet plus a master material means few materials, which is good for draw calls.
- **We still author:** rocks and cliffs (not included: "This pack DOES NOT include foliage, rocks, and props"); the
  Ring; the citadel's upper tiers; B's bridges if the kit's arches do not span the ravine; the bronze technology;
  snow and growth; collision tuning; LODs (the kit has none).
- **Three generations:** ruined and intact variants of the same pieces cover "kept tidy at the road" against "more
  broken" without new modelling.
- **Unreal:** the same listing ships a UE project (4.27–5.7), so the comparison prototype can use the identical kit.
- **Unknowns until bought:** the exact piece list, whether ruin edges carry their own texture or the trim, and how
  the UE master material's blending (moss, variation) is baked into the FBX textures. It is a new listing (May 2026,
  no reviews yet).

### 4.3 Megascans scans (Fab, free since 2026-11-05)

- **Builds:** close-up hero chunks on top of routes A or B: the broken Castle Structure stub, wall slabs for the gate
  passage, and scanned limestone and church-ruin surfaces as trim-sheet sources. Nordic Beach Rock Formation pieces
  serve as foreground rocks.
- **Cost of use:** 8K maps and LOD0 up to 1M triangles. Take LOD2–LOD3 (about 3–10k) as our LOD0 and textures at 1–2K.
  The licence is Fab Standard, not CC0, so the files **cannot go in this public repository** (section 7).

### 4.4 Backups

- **CGMontreal *Modular Cliffs*, $20.99 on sale.** The best paid cliffs (29 meshes, proper LODs, 247 ratings at 4.9★).
  It is .uasset only, so it needs a one-time FBX export from Unreal. Take it only if the Poly Haven cliffs cannot be
  joined into a headland.
- **Lugia 3D *Castle Ruins*, $25.** LOD0–4 and colliders included, mobile-sized, but brick and plaster: useful for the
  waystation or a later region, not for the limestone outer works.
- **Umanets *Fortress*, $55.99.** Has real LOD sets in its Unity and UEFN versions, but its style is dark and gloomy,
  and it costs nearly as much as RogiForge.

## 5. Recommended route (one consolidated recommendation)

1. **Now, at $0 (inside the remaining $8.65):** route A. Download Poly Haven *Modular Fort 01*, the cliffs and rock
   faces, and the ambientCG/Poly Haven stone sets at 2K into `art/` (CC0; licence file in `docs/licenses/`). Build one
   outer-works trim sheet and about 30–50 modules in Blender to the layout grid that `court_dress.gd` already uses.
   Re-render the Courtyard before and after from identical cameras.
2. **Optional, owner authorisation needed:** RogiForge *Ruined Fortress* at **$69.99** (Personal, if eligible) before
   2026-12-02 04:59 UTC, otherwise $99.99. It is worth buying only if the owner wants the outer works to look authored
   at the kit's quality sooner: it saves an estimated **one to two weeks** of modelling and gives both engines the same
   kit for the Unreal comparison. **Before buying it**, settle where non-CC0 sources live: a private repository, or this
   repository made private (section 7).
3. **Megascans:** claiming them is free, but it needs an Epic account (the owner's) and the same private-storage
   answer. Use them for a few hero pieces only.
4. **Not recommended:** CGMontreal cliffs (only if 1 fails), the Hivemind/Ravenhold UE-only Nanite megapacks,
   stylised kits, untextured kits, anything AI-flagged.

| Route | What | Total |
|---|---|---|
| A (recommended) | Poly Haven fort, cliffs and rock + ambientCG/Poly Haven stone (+ Megascans pieces, optional) + our own trim sheet and modules | **$0** |
| B | A + RogiForge Ruined Fortress | **$69.99** (sale) / $99.99, which is **$61.34 over** the remaining $8.65 |
| C | B + CGMontreal Modular Cliffs | **$90.98** (sale), $82.33 over; not recommended |

## 6. Getting it into Godot for the phone

Godot 4.6 Mobile has no Nanite and no texture streaming, so every set a scene uses is resident in memory.

1. **Ingest (Blender, scripted, headless):** metres, Y-up, pivots on the module grid, our names, hidden faces removed,
   one material per module (the trim sheet), custom normals kept (RogiForge's own warning), exported as `.glb`. Store
   non-CC0 sources outside the public repository.
2. **Polygon budget:** keep each module's LOD0 to about **1–5k triangles**. Megascans: their LOD2–3 becomes our LOD0.
   Poly Haven cliffs: decimate LOD0 to about 20–40k for hero cliffs and bake far cliffs into impostor cards or a
   merged skyline mesh. Rough estimate for a Courtyard view: about 30 modules near at about 3.7k, 30 mid at about 1.5k
   and 20 far at about 0.5k, roughly **170k triangles of masonry**, plus the shadow passes. Today's walls are flat
   planes, so that is new load on a frame already at 573k on Balanced. Turn shadow casting off on far modules, or give
   them a cheap shadow proxy, and measure with the existing counters. It is not known to fit until measured.
3. **LODs:** let Godot generate them on import (`meshes/generate_lods`, already driven by the presets' "model detail"
   threshold). Use `visibility_range_end` on small rubble and dressing.
4. **Draw calls:** one trim-sheet material for all masonry; `MultiMeshInstance3D` for repeated modules; merge static
   modules per streamed Courtyard section. Keep the Balanced total under about 300.
5. **Textures:** downsize every source to **2048 maximum** (1024 for rock and far pieces). Pack ORM as the project
   already does (R occlusion, G roughness, B metal). Colour and ORM ASTC 4×4 for what is near; normals flagged, RG.
   A 2K set costs about 16 MB with mips on the phone (`GRAPHICS_AUDIT.md` 16.2), so the masonry trim, ruin/rock and
   ground sets come to about **48 MB, inside the ~60 MB limit**. No 4K or 8K set ships. Keep the existing stone
   detail layer at 5–10 cm repeat for close-up grain.
6. **Collision:** simple boxes or convex hulls per module (import-generated or `-colonly` meshes); walkable surfaces
   stay with the layout code. Never trimesh collision on scanned meshes.
7. **Placement and generations:** modules are placed by the existing layout code (`court_route.gd`,
   `court_dress.gd`, which another agent owns) with a generation key. Ruined and intact variants are layout data;
   snow, ivy and moss stay as shader parameters. All of it carries over to Unreal as `layout.json`
   (`UNREAL_MIGRATION.md` 2.5).
8. **Records:** add a licence file per source to `docs/licenses/`, add CC-BY credits to `docs/CREDITS.md`, and add
   rows to `ASSET_MANIFEST`.

## 7. Risks and licence traps

1. **This repository is public.** The Fab Standard licence (paid kits and the free Megascans alike) and the Unity EULA
   forbid redistribution of the asset itself. Committing source files to a public GitHub repository is redistribution.
   So, arguably, is committing the imported `.glb`/texture copies Godot needs to build. Fab explicitly allows sharing
   "via a private repository". Before any non-CC0 asset enters the project, the owner must choose one of two options:
   make the repository private, or keep the sources and imported runtime copies in a private repository (as
   `hollow-reign-anims` does) fetched at build time. CC0 (Poly Haven, ambientCG, Kenney, Quaternius) has no such issue.
   CC-BY only needs the credit.
2. **Fab Personal or Professional tier.** Both grant the same rights. Personal is allowed only if the buyer, together
   with any controlling and commonly controlled entities, earned no more than $100,000 from digital content in the last
   12 months, advances and funds raised included. If the purchase goes through the owner's LLC, the owner must confirm
   eligibility. Otherwise RogiForge is $139.99 (Professional, on sale). Do not pick a "Reference only" tier.
3. **UE-format-only listings (Hivemind, Ravenhold, CGMontreal).** The Standard licence allows other engines ("usage is
   not limited to Unreal Engine"), but the files are `.uasset`. Getting them into Godot means opening them in Unreal and
   exporting FBX, which needs Unreal Engine on a desktop. Ravenhold needs UE 5.7 or later.
4. **Epic's "UE-Only" content can never be used in Godot.** The **Infinity Blade** collections (free, mobile-optimised,
   and tempting given the direction's "Infinity Blade's technological level") are licensed for Unreal Engine only. They
   are also literally Infinity Blade's art, which breaks the owner's rule of original content only. **Do not use.**
   Paragon assets carry the same Unreal-only terms (Epic forum, 2024).
5. **Unity Asset Store.** The current EULA puts no engine restriction on non-restricted assets, so Godot use is
   allowed. Traps: assets marked "Restricted" carry their own terms; the asset may not be "a substantial portion" of the
   product; no pooled purchases; and the files come as `.unitypackage`, which needs the Unity editor to unpack.
6. **Sketchfab.** CC-BY needs a credit line. **CC-BY-NC** scans (e.g. Krzyztopor, Rocca Calascio) and the Editorial
   licence forbid commercial use. Several "castle" scans are real, named landmarks: fine as reference, never as a
   recognisable copy.
7. **No licence stated** (itch.io *Realistic Ruins*): do not use without a written licence from the seller.
8. **Looking like a famous game.** Panel 4 of the board is a well-known castle from *The Witcher 3*. Take its
   principles (walls following rock, plain daylight), not its silhouette or layout. Avoid: Infinity Blade packs (4),
   kits that advertise a game's look (Deadly Ruins: "inspired by Darksouls"), Synty-style or Kenney/Quaternius
   stylisation (recognisably "asset-store"), and the most-used megapacks' signature hero pieces. Mix modules, and
   re-material everything to our limestone and trim sheet, so no kit's demo silhouette appears in the game.
9. **Quality unknowns of a new listing.** RogiForge has no reviews yet; its piece list and FBX texture contents are
   only as described. Buy only after the owner looks at its full gallery on the page.
10. **Phone performance is not measured.** Every number in section 6 is an estimate from the audit's desktop counters.
    Nothing here has run on an iPhone.
11. **Megascans' free status** began on 2026-11-05. Claimed assets stay licensed, but record the licence on the day of
    download.
12. **Time.** Route A is about **two weeks** of one developer's kit work (estimate). Route B is about **one week** to
    ingest, LOD and re-material. Both come on top of the placement work in the layout code.

## 8. Sources (all opened on 2026-11-30)

Stores and licences:
- Fab Standard License summary: https://www.fab.com/eula
- Quixel, "Megascans are going free again" (2026-11-05): https://quixel.com/news/update-megascans-are-going-free-again
- Unity Asset Store Terms of Service and EULA: https://unity.com/legal/as-terms
- Poly Haven licence: https://polyhaven.com/license
- ambientCG licence: https://ambientcg.com/license
- Epic forum, "FAB UE-only content licensing" (Paragon terms): https://forums.unrealengine.com/t/fab-ue-only-content-licensing/2082870
- Epic forum, Infinity Blade collection announcement (2015): https://forums.unrealengine.com/t/free-infinity-blade-collection-now-available-in-the-unreal-engine-marketplace/41373
- Fab Personal-tier eligibility ($100k), Epic forum threads quoting the EULA: https://forums.unrealengine.com/t/how-to-determine-personal-vs-professional-license/2082366
  (the full Content License page at unrealengine.com could not be opened from this environment: 403)

Assets (rows 1–15, then the set-aside ones):
1. https://www.fab.com/listings/f5fc05ad-277e-4dde-b7b2-25d2a3c87993
2. https://polyhaven.com/a/modular_fort_01
3. https://www.fab.com/listings/63475696-5ffd-4fdf-aef2-abba4c0eae07 ·
   https://www.fab.com/listings/8e631ec2-3d25-4e67-9c54-8fd4aec9518e ·
   https://www.fab.com/listings/40317468-3f7c-4bf7-9835-9271dc159d81 ·
   https://www.fab.com/listings/ee8a23da-b31e-463c-ae82-0711be47c408 ·
   https://www.fab.com/listings/06ad6ea9-841c-41ef-beae-0324a495f288 ·
   https://www.fab.com/listings/9eb0b240-b41d-4cff-b0ac-f278fcd4172c ·
   https://www.fab.com/listings/6ceb57e8-ba46-4d5b-8010-0fb43084bc7b
4. https://polyhaven.com/a/coastal_cliff_01 · https://polyhaven.com/a/coastal_cliff_02 ·
   https://polyhaven.com/a/coastal_cliff_04 · https://polyhaven.com/a/mountainside ·
   https://polyhaven.com/a/rock_face_01 · https://polyhaven.com/a/rock_face_02 ·
   https://polyhaven.com/a/castle_wall_slates · https://polyhaven.com/a/defense_wall ·
   https://polyhaven.com/a/medieval_blocks_02 · https://polyhaven.com/a/stacked_stone_wall
5. https://ambientcg.com/a/Bricks099 · https://ambientcg.com/a/Bricks089 · https://ambientcg.com/a/Rock051 ·
   https://ambientcg.com/a/Rock030
6. https://www.fab.com/listings/08717680-c33e-4db5-8b97-a9e4cdc9802a
7. https://www.fab.com/listings/580d5f13-5e27-4f99-8b6b-a2223874d7cc
8. https://www.fab.com/listings/3bfee149-0741-4892-ba2c-b7a245e45de7
9. https://www.fab.com/listings/56bcfc4d-aee8-4dc2-9dbf-70ca3fe5593a
10. https://www.fab.com/listings/b1ad8ff7-2bf2-49fc-a685-fa2af0a1d73f
11. https://www.fab.com/listings/8f60ef12-a1aa-4b51-a4ca-a64711ef80b1
12. https://assetstore.unity.com/packages/3d/environments/historic/castle-ruins-pbr-destroyed-castle-parts-123289 ·
    https://assetstore.unity.com/packages/3d/environments/historic/castle-ruins-environment-pbr-medieval-props-and-vegetation-122663
13. https://assetstore.unity.com/packages/3d/environments/fantasy/detailed-medieval-castle-178027
14. https://sketchfab.com/3d-models/modular-medieval-wall-set-97fbe997261748ce984e8a7bafae7bed
15. https://kenney.nl/assets/castle-kit · https://quaternius.com/packs/medievalvillagemegakit.html

Set aside: https://sketchfab.com/3d-models/thuries-tower-fb14955304c244028e9abba233bdfe74 ·
https://symphonie-studio.itch.io/realistic-ruins · https://www.fab.com/listings/6f1f7677-f4dd-47f8-9587-c0aa8a704985 ·
https://assetstore.unity.com/packages/3d/environments/historic/medieval-castle-urp-308772 ·
https://assetstore.unity.com/packages/3d/environments/deadly-ruins-modular-environment-pack-156194 ·
https://www.fab.com/listings/8b55ff8e-9d1c-43d8-9078-6aa03a4ffcd7 ·
https://www.fab.com/listings/f0a5d39a-8b53-488d-943d-51687048d81d ·
https://www.fab.com/listings/31828daa-c4ac-4823-a2af-9d20f66bf68e ·
https://assetstore.unity.com/packages/3d/props/exterior/castle-ruins-modular-pack-80460

Method note: Fab pages were read from the listing page's own data, including its "Technical details" panel. Unity
pages were read from the product data embedded in the page. Poly Haven and ambientCG were read through their public
asset pages and APIs. Prices are shown before any sales tax or VAT added at checkout.
