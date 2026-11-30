# Production library research: environments and human characters

As of **2026-11-30**. Research only: **nothing was bought, claimed, downloaded or signed up for.** Every price,
licence term and figure below comes from a page opened on 2026-11-30 (section 8), unless it is marked
**unverified** (the page would not load or showed no figure) or **from the earlier pass** (read the same day by
`ARCHITECTURE_ASSET_OPTIONS.md`, whose work this document builds on and does not repeat). Prices are in USD, before
sales tax or VAT. **A sale ending is not a reason to buy:** every recommendation below is costed at list price, and
sale prices are shown only for information.

## Bottom line

Buy **two things, both as components of a library, not as "the look"**, and get the rest free. For **characters**,
adopt **Reallusion Character Creator 5 with Headshot 3** as the one pipeline: **$498 list, one-time** (perpetual,
Windows), **$0 a year, $498 over three years**, after a free 30-day trial has passed one Godot test head. It is
the only option that gives us all of these from one base: realistic heads made from our concept sheets, slider
bodies, ageing morphs, armour fitting, built-in LOD generation, and a morph-based export that Godot plays as it is.
The same characters go to Unreal through Reallusion's free Auto Setup. iClone, AccuLips, ActorCore, SkinGen Premium
and the subscription are **not** needed: lip sync stays on Rhubarb, and capture on the free Live Link Face app.
**MetaHuman** is the free alternative with the most realistic faces. Its expressions are joint-driven, though, and
Godot needs them baked to blend shapes, so it is the better pick only if the Unreal prototype wins. For
**environments**, buy at most **RogiForge's *Ruined Fortress/Castle/Keep* at $99.99 list (Personal tier)**. It is
one component: the *rocky fortress* environment type, across the Courtyard in all three generations, the Blackwood
Holding, the Roost's outer works and the Citadel's outer ward. It does not set the game's look. The
**comprehensive library is free**: Megascans (free on Fab since 2026-11-05), Poly Haven and ambientCG cover rock,
cliff, ground, forest floor, cave and every stone and metal surface. We build our own trim-sheet kits from them for
the four types no kit sells in our identity: white citadels, ancient technological facilities, the Ring, and
underground vaults. **Total: $597.99 at list**, or $697.99 if the owner's revenue requires Fab's Professional tier.
Not recommended: Hivemind's *Ravenhold* and its *Medieval Mega Bundle* (Unreal-only `.uasset`, designed for Nanite
and Lumen, mostly town, village and dungeon content we would not use), Umanets *Fortress* (dark, heavy, a second
rocky-fortress kit), Daz (a $50 licence per product), Renderpeople (no facial rig) and KitBash3D (a subscription that
stops new use when it lapses). Every non-CC0 file needs a **private repository**, because this one is public.

Contents: 1 what our world needs · 2 environment comparison · 3 region coverage and the five environment types ·
4 character pipelines and total cost of ownership · 5 estimated usage · 6 production speed · 7 licence traps ·
8 sources.

---

## 1. What our world needs (from `STORY_BIBLE.md`, `ART_DIRECTION_PLAN.md` 1 and 3, `OWNER_DECISIONS_2026-11-30.md`)

The rule the art plan sets (1.2): **playable ground is physical, the distance is celestial**. Technology is *inlaid*
in stone: bronze ports, coin-sized lenses, conduits under bronze plates (1.6). Owner decision A8 asks for
"realistic authored architectural geometry, not flat walls with painted blocks", and for one place that changes
across three generations.

"SF" is how science-fantasy the place is, from 1 (it could be a medieval site) to 5 (technology dominates).

| # | Region or location (generation) | Architecture | Terrain | SF | Environment type |
|---|---|---|---|---|---|
| 1 | **The high road / highlands**, Gen I approach (G1; changed in place for G2 and G3) | Road slabs, milestone posts with lenses, distant fortress and citadel, **the Ring** (forty 100 m monoliths, bronze seam) | Headland, dry grass, heather, lichen rock, sea cliff | 3 (Ring, planet, orbital ring) | Rocky fortress (far), white citadel (far) |
| 2 | **The Ring-Gate: Gate Hall**, the Monarch's hall of petitions (G1); the art plan reuses its design for the throne (3.2) | Pale stone nave, clerestory, bronze ring in the apse, inlaid metal floor map | none (interior) | 3 | White citadel |
| 3 | **Seal chamber / Inheritance Engine chamber** (G1, G2, G3) | Twelve-bay stone vault, oculus, cradle, pods (bronze-framed glass), sword block | none | 5 | Ancient technological facility |
| 4 | **The Fallen Courtyard**: outer fortress stacked down the cliff, barbican, gate, winch, keep, inner ward, the Sentinel's post (G1 ruin, G2 overgrown, G3 snow and the Kept) | Weathered limestone ashlar, broken wall tops, round bastions, arched bridges, stairs | Sea cliff, scree, ravine, growth | 2 (colossus, dead lenses, counterweight mechanism) | **Rocky fortress** |
| 5 | **The waystation** under the keep ("transfer station") | Long vaulted hall, clerestory, tally wall of bronze plates, ledger machine, carriage track | none | 4 | Ancient technological facility |
| 6 | **The Lamphouse**, cut into the cliff under the keep; sea stair (G2, G3 hub) | Vaulted rock-cut room, niche lamp, furnace on a Crown heat line, anvils | Cliff interior, shore | 3 | Underground (warm) |
| 7 | **Cairnmouth**, the fishing town and the Calder forge (time-jump family shots) | Stone town, forge, harbour | Shore | 1 | (Cinematic; town) |
| 8 | **Harrowby, Ebbings, Wenmere, Callow, Stayne** (taken villages) | Named in records; Harrowby's survivors live in the Lamphouse | none built | 1 | Not built (records, dialogue) |
| 9 | **Blackwood and the Blackwood Holding** (G2): a forest gaol, a swallowed transit line, a re-lit relay tower, the furnace | Gaol walls and gate, registration hall, cages, rail cutting, relay tower | **Forest**: colossal dark trunks with crimson-backed leaves, overcast | 3 | **Forest** + rocky fortress (gaol) |
| 10 | **Cathedral of Ash** (G2): the burned research college; Lyra's workbench; the Lower Works | White stone, rose opening, half-fallen spire, labs underneath | Ash, bone-white creeper | 4 | **White citadel** + technological facility |
| 11 | **Sunken Crypt** (G2): flooded vault of stored minds, cradles | Reverent vaults, cradles, founding plate | Water | 4 | **Underground** + technological facility |
| 12 | **Wyrm's Roost** (G2, optional): canyon fortress, creature pens, the Glass Road (scar of S.40) | Fortress fronts carved into rock, colossal rusted beams across the canyon | Ochre canyon, glassed rock, mist | 3 | Rocky fortress + facility |
| 13 | **Frozen Citadel** (G2, G3): Isembard's intact white citadel under ice; the Winter Reserve; the Partition Key | Fine vertical tiers, terraces, honed white stone | Ice, frost-flowers, blue-green evergreens | 3 | **White citadel** |
| 14 | **Hollow Deep** (G2, optional): failed transfers, the Gallery of Names | Old conduits, discarded cradles | Fungal growth, no sky | 4 | **Underground** + facility |
| 15 | **The capital, the Hollow Throne, the signal mast** (G2 end) | Throne hall open to the sky, relays, fleet visible | Golden-hour sky | 4 | White citadel + facility |
| 16 | **Beneath the throne** (G3): the facility, the census, the high seat, the Crown's core | Machine halls of the Crown | none | 5 | **Ancient technological facility** |

**The five environment types** that the World Builder must produce, as the owner listed them: realistic rocky
fortresses (4, 9, 12, part of 1), beautiful white citadels (2, 10, 13, 15), ancient technological facilities (3, 5,
11, 14, 16), forests (9, and the edges of 1 and 13), and underground regions (6, 11, 14, and the Engine's approach).
**Only the first is "medieval".** That is why no castle pack can be the library.

**Phone budgets** (`GRAPHICS_AUDIT.md` 16 and 17): Balanced already draws **573k primitives** at the winch yard,
against the route's own 550k line, in 260–290 draw calls. A 2048 texture set costs **16 MB** with mipmaps, and the owner's
limit for added texture memory is about **60 MB** a scene. Godot 4.6 Mobile has no Nanite and no texture streaming.
Any kit that needs Nanite or Lumen to look acceptable is disqualified. Characters: heroes 30k–40k triangles, heads
6k–12k, about 20 blend shapes imported (a full 52-shape ARKit set kept in the source) (`CHARACTER_DEVELOPMENT_PLAN.md` 1.1).

---

## 2. Environment comparison

✅ recommended as a component · ◐ backup / partial · ✗ not recommended.

| | RogiForge *Medieval – Ruined Fortress/Castle/Keep (Modular)* | Anatolii Umanets *Fortress* | Hivemind *Ravenhold* | Hivemind *The Medieval Mega Bundle* | Free route: Poly Haven + ambientCG (CC0) | Megascans on Fab (free) |
|---|---|---|---|---|---|---|
| **Price, list** | Personal **$99.99**, Professional $199.99 | Personal $79.99, Professional **$499.99** | Personal $99.99, Pro $159.99 | Personal **$399.99**, Pro $799.99 | $0 | $0 (claim with an Epic account) |
| Price today (information only) | $69.99 / $139.99, sale ends 2026-12-02 04:59 UTC | $55.99 / $349.99, ends 2026-12-02 04:59 UTC | $49.99 / $79.99, ends 2026-12-14 04:59 UTC | $199.99 / $399.99, ends 2026-12-14 04:59 UTC | | Free since 2026-11-05 (Quixel news) |
| What it is | 417 modular pieces, **ruined and intact**, one trim sheet + master material, pre-made assemblies; **no rocks, foliage or props** | 408 meshes: walls, towers, gates, ruins, interiors and a dungeon hall, **rocks, cliffs, paths**, props; scaffolding | 647 meshes (from the earlier pass): castle, curtain walls, gatehouses, bridges, clean/damaged/ruined, **cliffs, mountains, trees, foliage**; bonus Nanite prop pack | **14 packs** (list below): castles, dungeons, a cathedral, **eight town/village packs**, props, one stylised pack | Poly Haven: **522 models, 873 textures, 1,000 HDRIs** (API counts), incl. *Modular Fort 01*, coastal cliffs, mountainside, rock faces, 37 rock models, 20 trees; ambientCG: **2,047 materials** | Whole Megascans library: scanned 3D assets, surfaces, plants, decals (castle walls, cliffs, rock formations at real scale) |
| Formats / Godot without Unreal | **FBX** + glTF/GLB/USDZ (converted) + UE project. **Yes** | UE, **Blender**, Unity URP/HDRP, UEFN source. **Yes** (Blender or Unity FBX) | **UE `.uasset` only** (UE 5.7–5.8). **No**: export through Unreal | **UE `.uasset` only**. **No** | glTF, FBX, .blend, USD; textures 1K–8K. **Yes** | **FBX, glTF**, ZBrush, texture sets. **Yes** |
| Triangles, LODs, textures | 1.53M tris, about 3.7k a piece, **no LODs**, 17 × 4096 textures (from the earlier pass) | UEFN set: **3,065,515 tris LOD0** over 408 meshes (about 7.5k each), **314 meshes with 4 LODs**, 136 textures ≤2048; Unity: 131 LOD groups, 143 textures 2K/4K | "Custom + Nanite" LODs; 422 textures 512–4096 (earlier pass) | Kingdom pack 580 meshes; Castle Forge meshes up to 1,058,017 vertices (earlier pass) | Fort 01: **28,218 polys** for the kit; cliffs 0.87M–2.9M polys with LODs; trees up to 17M polys | LOD chains from about 3.1k to 1M tris; 8K maps (earlier pass) |
| **Nanite / Lumen dependence** | "Supports Nanite and Lumen, along with compatibility for **UE 4.27**" (which has neither) → **not dependent** | "Nanite meshes for high detail"; but ships standard LOD sets → **not dependent** in the UEFN/Unity versions | Nanite-quality design; UE 5.7+ → **likely dependent** (Nanite-first; export needed to test) | Listing: "**This product uses Lumen and Nanite (Enable SM6)**" → **dependent: disqualified** | None | None (use LOD2–3) |
| Realistic mobile reduction effort | Low–medium: Godot generates LODs on import, 4K → 2K/1K, merge per section. About 3–5 days | Medium: take the UEFN 4-LOD meshes; consolidate 136 textures (draw calls); re-tone the dark materials. About 1 week | High: install UE 5.7, export each Nanite mesh, decimate, rebake, re-material. Weeks | Very high: the same across 14 packs | Low: pick 1–2K sets; decimate cliffs to 20–40k; trees need card versions | Medium: per asset, take LOD2–3 as LOD0 and textures at 1–2K; scripted |
| Scale, trims, modularity | **One trim sheet**, one master material, consistent modules (by listing) | PBR materials per asset; modular; **no trim sheet stated** | Master materials with vertex paint, tri-planar; modular | Per pack; 14 different packs, not one system | Fort 01 is one small kit; scale per asset is real-world | Real-world scale (scans); no modular system |
| Science-fantasy adaptability | Good: neutral warm limestone, broken tops, intact pieces can be re-materialled pale for citadel lower tiers. Technology is ours to inlay | Weak: "dark medieval… harsh rocky landscapes… fire lighting" | Weak: dark fantasy, Soulslike | Weak: generic medieval towns and gothic dark fantasy | Neutral: no style signature; we author the identity | Neutral: real scans, no style signature |
| Licence | Fab Standard: any engine, commercial, no credit; **no standalone redistribution** → private repo | Fab Standard | Fab Standard | Fab Standard | **CC0**: can live in the public repo | **Fab Standard** (not CC0) → private repo |
| Verdict | ✅ **one component** (rocky fortress) | ◐ only if RogiForge fails a look test | ✗ | ✗ | ✅ **the base of the library** | ✅ **the base of the library** |

**The Medieval Mega Bundle, exactly** (its listing, each pack's own listing opened, Personal tier list price → price
today): Castle Forge: Modular Medieval Castle ($89.99 → $44.99) · Modular Castle & Dungeon / *Castle of Eternal
Mists* ($139.99 → $69.99) · Medieval Kingdom ($139.99 → $69.99) · Townsmith: Modular Medieval Town ($79.99 →
$39.99) · Crownfall: Modular Cathedral Megapack ($79.99 → $39.99) · Modular Medieval Village (Bandit village;
$99.99 → $49.99) · Modular Medieval Town, Docks ($79.99 → $39.99) · Dungeon Builder: Modular Top Down RPG ($79.99 →
$39.99) · Medieval Props Megapack: Nanite Props ($29.99 → $14.99) · Modular Dungeon ($79.99 → $39.99) · Modular
Medieval Village/Fantasy Village ($79.99 → $39.99) · Modular Medieval Town / *Sherwood* ($89.99 → $44.99) · Modular
Medieval Town ($99.99 → $49.99) · Modular Medieval Town – Village – City, **stylised** ($49.99 → $24.99). Separately
these cost $1,219.86 at list ($609.86 today). The bundle is $399.99 at list ($199.99 today). **Ravenhold is not in
the bundle.** All 14 are UE-only. Of the 14, only Castle Forge, Castle of Eternal Mists, Crownfall and the two
dungeon packs touch our regions. Eight are towns and villages, and we build none: Cairnmouth appears only in
time-jump shots.

**Other options opened and set aside** (none clearly beats the recommendation for our case):

| Option | Why not |
|---|---|
| CGMontreal *Modular Cliffs* (Fab, $69.99 list, $20.99 today; 4.9★ from 247) | UE-only; the free Poly Haven and Megascans cliffs cover it (earlier pass) |
| KitBash3D (subscription $708 a year list, $425 today; "Gameplay Ready Kits for Unreal Engine 5") | The kits are tuned for Nanite and Unreal. The licence page says assets "cannot be used in new projects after your plan ends unless you renew or obtain a perpetual license": a recurring cost and lock-in |
| Chthonian Gods *ART – Ancient Ruin Temple* (Fab, $49.99; FBX + Blender) | "Nanite is enabled on all Static Meshes"; a classical ruin, not our identity |
| Romandy *Low Poly + Realistic Ancient Ruins – Greek & Roman* (Fab, $13.99; LOD0–3, 54–25,750 tris) | Mobile-friendly, but Doric/Ionic orders and Latin inscriptions read as Earth's history; Unity/UE formats |
| Hivemind *Modular Ancient Ruins: Temple & Dungeon* (Fab, $49.99 list) | UE-only, Nanite tessellation |
| *South Indian Temple & Fort Ruins* (Fab, $70.99) | Fab flags it AI-generated |

A large modular kit family from one artist, built on shared trim sheets at a consistent scale and covering
citadels and technology, was **not found**. What exists is either medieval (one type of our five) or Nanite-first
Unreal content.

---

## 3. Region coverage and the five environment types

### 3.1 By region

● strong · ◐ partial (shell, or surfaces only) · ○ none. "Ours" means what we must author whatever we buy.

| Region | RogiForge | Umanets | Ravenhold | Mega Bundle | Poly Haven + ambientCG | Megascans | Ours regardless |
|---|---|---|---|---|---|---|---|
| 1 High road | ○ | ◐ rocks | ◐ cliffs | ○ | ● terrain, cliffs, grass, HDRIs | ● rock, ground | The Ring monoliths, milestones with lenses |
| 2 Gate Hall | ◐ intact walls and arches, re-materialled pale | ◐ hall pieces (dark) | ◐ | ◐ Crownfall nave | ◐ marble and plaster surfaces | ◐ stone surfaces | Bronze apse ring, floor map, clerestory |
| 3 Engine chamber | ○ | ○ | ○ | ○ | ◐ metal surfaces | ◐ | Everything (exists in `chamber.gd`; re-material) |
| 4 Fallen Courtyard (G1–G3) | **●** outer works, keep, gate, ruined and intact | ● walls, ruins, rocks | ● | ◐ castles | ◐ Fort 01, cliffs | ● castle-wall scans, cliffs | Bronze fittings, colossus, Ring, snow and growth states |
| 5 Waystation | ◐ walls and vaults | ◐ | ◐ | ◐ dungeon halls | ◐ surfaces | ◐ | Tally wall, ledger machine, carriage track |
| 6 Lamphouse | ◐ vault pieces | ◐ interior | ◐ | ◐ | ● rock surfaces | ● rock | Furnace, lamp niche, workshop |
| 7 Cairnmouth (shots) | ○ | ○ | ○ | ◐ town and docks | ◐ | ◐ | Small set dressing for shots |
| 9 Blackwood Holding | ◐ gaol walls and gate | ◐ | ● walls + trees | ◐ | ◐ trees too heavy for phones | ● forest floor, rocks; plants | Crimson-leaved trees (mobile cards), relay tower, rail |
| 10 Cathedral of Ash | ○ (not gothic) | ○ | ○ | ◐ Crownfall (dark gothic) | ◐ white stone | ◐ | White tracery, rose window, labs |
| 11 Sunken Crypt | ○ | ◐ dungeon | ● dungeon | ● dungeons | ◐ | ◐ | Cradles, water, reverent vaults |
| 12 Wyrm's Roost | ◐ fortress fronts | ◐ | ◐ | ○ | ◐ canyon rock (Namaqualand cliffs) | ● | Colossal beams, pens, glassed rock |
| 13 Frozen Citadel | ◐ outer ward, re-materialled | ○ | ○ | ○ | ◐ | ◐ ice and snow surfaces | The white tiers (the most beautiful region) |
| 14 Hollow Deep | ○ | ○ | ◐ | ◐ | ◐ | ● cave rock | Conduits, growth, Gallery of Names |
| 15 Capital / Hollow Throne | ◐ shell | ○ | ○ | ○ | ◐ | ◐ | Open-sky hall, relays |
| 16 Beneath the throne | ○ | ○ | ○ | ○ | ◐ metal | ○ | Everything |

### 3.2 Against the five environment types (owner requirement 3)

| Type | RogiForge | Umanets | Ravenhold | Mega Bundle | Free route (Poly Haven, ambientCG) | Megascans | What actually builds it |
|---|---|---|---|---|---|---|---|
| **Realistic rocky fortress** | **● walls, keep, gate, ruined + intact** | ● (dark) | ● (UE-only) | ◐ | ◐ Fort 01 + cliffs | ● rocks, cliffs, wall scans | **RogiForge architecture on Megascans/Poly Haven rock** |
| **Beautiful white citadel** | ◐ intact lower tiers re-materialled | ○ | ○ | ◐ (dark gothic) | ◐ marble, plaster | ◐ stone surfaces | **Our own kit**: one pale-stone trim sheet from CC0 sources |
| **Ancient technological facility** | ○ | ○ | ○ | ○ | ◐ metal and glass surfaces | ◐ | **Our own kit** (bronze, dark alloy, lenses); nothing sold is in our identity |
| **Forest** | ○ | ○ | ◐ trees (Nanite) | ○ | ◐ trees far over phone budget | ● floor, rocks, plants (scans) | Megascans ground and rocks + **our own mobile tree cards** for the Vaeloran species |
| **Underground** | ◐ vaults | ◐ dungeon hall | ● dungeon | ● dungeons | ◐ rock | ● cave rock | Megascans rock + our vault trim sheet |

**Conclusion.** Only one of the five types is something a kit can supply in our style, and RogiForge is the best
kit for it. It is worth buying as **the rocky-fortress component**. Re-materialled to our limestone and hung with our
bronze fittings, it stops reading as "a medieval pack". Megascans, Poly Haven and ambientCG are the library. The
citadel, technology, Ring and vault kits are **ours**, built on trim sheets from those CC0 and free sources. That
keeps the game's identity in our hands.

---

## 4. Character pipelines and total cost of ownership

Needs: about **12 characters across three generations**, with age variants. Taren; Corran/Elin; Ansel/Neve (and
the Kept); Lyra; Rook; Orren at 18, 40 and 64; the Monarch; Edran in record shots; Isembard. Owner priorities, in
order: **realistic faces, customisable bodies, natural ageing, facial animation, lip sync, armour compatibility,
reusable skeletons.** Constraints:
- `SkinDriver` needs Mixamo-named bones (`CHARACTER_DEVELOPMENT_PLAN.md` 1.0);
- the head is a separate mesh under the helm;
- about 20 blend shapes are played in Godot, with a 52-shape ARKit set kept in the source.

### 4.1 Comparison

| | **Character Creator 5 + Headshot 3** (Reallusion) | **MetaHuman** (Epic) | **MPFB 2** (MakeHuman for Blender) + Faceit | **Daz Genesis 9** | **Renderpeople** rigged scans | Freelance commission (earlier plan) |
|---|---|---|---|---|---|---|
| Realism | High. CC5 "HD" base; Headshot 3 makes a rigged head "from a single photo" or "an imported 3D mesh" (works from our concept sheets) | **Highest** (scan database) | Medium; depends on our sculpting and skin textures | High | High (real scans), but a fixed person | Highest per head |
| Facial rig, ARKit 52 | Facial Profiles (Standard, Extended, Extended-Plus). Reallusion says the Standard profile "has ARKit data", but **names differ from Apple's** (`Eye_Blink_L` vs `eyeBlinkLeft`; feedback tracker, 2025). One rename map, written once. Export "Convert skinned expressions to morphs" for jaw/eyes | 669 blend shapes at LOD0 only; **expressions are joint/RigLogic-driven** (713 joints LOD0; 283 at LOD3). Godot needs each expression **baked to blend shapes** | Faceit 1.8 builds the ARKit 52 on any head; MPFB's *Faceunits 01* (ARKit-style) and *Visemes 02* (15 Meta/ARKit visemes) packs exist | Morphs; ARKit set not verified | **None listed** (body rig only) | As specified (about $50–200 for an ARKit set) |
| Ageing and variation | Morph sliders; Headshot 3 bonus 1,400+ morphs; ActorMIXER blends heads (PRO library extra) | Face texture index (wrinkles) and blending presets: **unverified** (docs render client-side) | Age is a core MakeHuman target; family resemblance by shared targets | Morph packs, each needing a game licence | None: one scanned person per age | Per head |
| Body types | Sliders on one base; 70K HD base, **20K CC3+ base, 10K "Game Base" with reduced bones** | Parametric and fixed bodies: **unverified** (client-side docs) | Full body sliders, CC0 | Sliders + morph packs | Fixed | Per body |
| Clothing / armour | Cloth auto-conform, auto-skinning, skin-weight editor, OBJ/FBX-to-accessory conversion: **fits our armour to the body** | Outfit tooling in Unreal; our armour fitted by hand | MakeClothes; our armour fitted in Blender | Conformers per product | Scanned modern clothes, baked in | Per spec |
| Mobile polycount, LODs | **InstaLOD built in** (LOD generation, polygon optimisation, remeshing); 10K Game Base | Epic's table: iOS best LOD **3**: head 2,500 vertices, body 1,507, max textures 2048; LOD1/LOD2 heads 12,000/6,000 vertices | Proxy topologies; Godot LODs | Not verified | "100k & 30k mesh" tiers | As specified |
| Godot path | FBX with morphs → Blender → GLB; bone map to our Mixamo names once. **No Godot Auto Setup** (Unreal, Unity, Blender, 3ds Max, Maya, Marmoset only) | Export from Unreal (≥5.6), bake 52 ARKit poses to morphs on a reduced LOD in Blender or Maya, remap the head to our Neck/Head. Per-head labour; no official path | Native Blender → GLB; GameEngine and Mixamo rigs available | Daz to Blender → GLB | FBX → GLB | As specified |
| Unreal path | **Free Auto Setup for Unreal** | **Native** | FBX/GLB import | Daz to Unreal | FBX | FBX |
| Reusable skeleton | One CC skeleton for every character | One MetaHuman skeleton | One MakeHuman skeleton | One Genesis 9 skeleton | Per scan | Specify Mixamo names |
| Lock-in | Authoring in CC5 (**Windows**); perpetual licence; exported FBX is ours | Authoring only in **Unreal ≥5.6** (FAQ); output usable in any engine | **None** (CC0 assets, GPL add-on) | Licence bookkeeping per product | None, but no variation | None (work for hire) |
| Verdict | ✅ **recommended pipeline** | ◐ **free alternative**; best if Unreal wins | ◐ free fallback | ✗ | ✗ | Only for a hero that fails |

### 4.2 Total cost of ownership (owner requirement 2)

List prices, one seat, for our ~12 characters. "Required" means our use cannot work without it. "Optional" means it
would add something we do not need, or that we already cover for free.

| Option | Required items | Optional items (and why we skip them) | One-time | Yearly | 3-year total |
|---|---|---|---|---|---|
| **CC5 + Headshot 3** | Character Creator 5 + Headshot 3 "starter package" **$498 list** ($329 shown today), Windows perpetual. Free: Auto Setup for Unreal/Unity/Blender, HD Face Control, Smart Gallery. Export rights: Reallusion's Standard Licence (2025-08-01 update) covers "export content to any external software or game engine". We already own a Windows PC (the RTX laptop) | **iClone** (animation, **AccuLips** lip sync; Rhubarb does our lip sync): skip. **Motion LIVE / LIVE FACE** (Live Link Face on the iPhone does capture): skip. **SkinGen Premium / 4-in-1**: skip at first (basic SkinGen is in CC5). **ActorMIXER PRO library**: skip. **ActorCore** scans: skip (modification limited). Content-store hair and outfits: only if needed, each under the Standard licence. **CC 365 subscription** (bundles CC Deluxe, Headshot, SkinGen Premium; billed annually): not needed. iClone, subscription and add-on prices: **unverified** (rendered client-side) | **$498** | $0 | **$498** (+ any CC6 upgrade, optional) |
| **MetaHuman** | Unreal Engine 5.6+ and MetaHuman: free under $1M revenue; Blender (free) for the bake | MetaHuman for Maya (free plug-in; **Maya** itself is paid, price unverified): skip, Blender does the bake. MetaHuman Animator, Live Link Face: free | $0 | $0 | **$0** (over $1M revenue, an Unreal seat licence is needed when rendering MetaHumans outside Unreal; price unverified) |
| **MPFB 2 + Faceit** | MPFB 2 (free, CC0 assets), Blender (free), **Faceit** for the ARKit 52 set: 1.8 "ARKit Expressions" **$78 list** ($50.70 shown, Superhive Cyber Sale through 2 Dec) | Faceit 2.3 ($99 list) for unlimited expressions; Lip Sync add-on (free) | $78 | $0 | **$78** |
| **Daz Genesis 9** | Genesis 9 Starter Essentials (free) + its **Interactive Licence $50**; **a further Interactive Licence for every product** (morph pack, skin, hair) used in the game, where the creator offers one (some do not) | Daz bridges | about $50 + $50 × products (e.g. 8 products ≈ **$450**) + the products' own prices (estimate) | $0 | about **$450–700** (estimate) |
| **Renderpeople** | 12 rigged scans at **$79 list** ($59 shown) = $948, plus Faceit ($78) for faces | Bundles | about $1,026 | $0 | about **$1,026**, with no ageing |
| Commission | $400–1,200 a head (earlier plan) | | $4,800–14,400 for 12 heads | | same |

**Why CC5 over the free MetaHuman, for our priorities:**
- Every priority after "realistic faces" is built in from one base: slider bodies, ageing morphs, armour
  conform/auto-skinning, LOD generation and one reusable skeleton.
- Its export is **morph-based**, which is what Godot plays.
- MetaHuman's faces are better, but they run on RigLogic and joints. Every head needs a bake before Godot can play
  it, and its body and ageing controls could not be verified here.
- CC5 characters still go to Unreal through the free Auto Setup. If the Unreal prototype wins, nothing is lost:
  MetaHuman can then be adopted for the heads at $0.

**Gate before paying.** Use the free 30-day trials of CC5 and Headshot 3 (both pages offer one) for one acceptance
head: Orren at 40, from his concept sheet. It passes when:
- the head is 8k–12k triangles on a LOD;
- the ARKit-renamed blend shapes import into Godot;
- 10 seconds of `orren_meet_01` plays with Rhubarb lip sync;
- `SkinDriver.attach` accepts the body;
- the head reads as Orren in the Lamphouse at phone resolution.

Fail → MetaHuman (free) runs the same test. This replaces Gate 3 of `CHARACTER_DEVELOPMENT_PLAN.md` with a paid
route that is tried before it is paid for.

---

## 5. Estimated usage: what we would actually use

**The cautionary tale** (`ANIMATION_AUDIT.md` 1 and 10.7): the Game Dev Hero packs hold **1,181 FBX files, or 688
distinct motions**. **71 of those motions** were reachable from game code at the last count, about **10% of the
motions and 6% of the files**. That is $59.97 for 71 used motions, **$0.84 each**. The packs were bought as "the
answer", before anyone had listed the clips the game needed.

The same test, applied here. Use counts are estimates, because no kit publishes its piece list. They come from the
region table above, counting unique meshes placed in a shipped scene.

| Purchase | Pieces owned | Pieces we would use (estimate) | Share | List price | Price per used piece |
|---|---|---|---|---|---|
| RogiForge Ruined Fortress | 417 | Courtyard 45, citadel lower tiers and Gate Hall 15, Blackwood Holding 15, waystation and Lamphouse 10, Roost and Frozen Citadel outer ward 10 = **about 95** | **about 23%** | $99.99 | **about $1.05** |
| Umanets Fortress (as a second fortress kit) | 408 | about 40 (rocks overlap with free scans; dark style) | about 10% | $79.99 (Pro $499.99) | about $2.00 |
| Ravenhold | 647 | about 60, after UE export | about 9% | $99.99 | about $1.65, plus weeks of export |
| Medieval Mega Bundle | 14 packs | 5 of 14 packs relevant; perhaps 100–150 meshes after UE export | about 5% (estimate) | $399.99 | about $3, plus the most export work |
| CC5 + Headshot 3 | one pipeline | all 12 characters, their age variants, guards and villagers | 100% of the cast | $498 | **about $40 a character**, falling with every later chapter |
| Megascans, Poly Haven, ambientCG | thousands | perhaps 100–200 assets and surfaces | small share, but free | $0 | $0 |

**Rules so this library does not repeat the animation library:**
1. **Write the list before buying.** Before checkout, list the modules each region needs (`FORTRESS_ASSESSMENT.md`
   style). Buy only if the kit covers at least a fifth of the list. RogiForge passes that bar only for the
   rocky-fortress regions, and is bought only for them.
2. **Count use, not ownership.** Add a `used_in` column to `ASSET_MANIFEST` for every purchased asset. Report
   "placed in a shipped scene" the way the animation audit reports "played".
3. **No bundles for breadth.** Of the Mega Bundle's 14 packs, eight are towns and villages we do not build.
4. **Free first, per region.** Each new region starts from Megascans, Poly Haven and ambientCG plus our own trim
   kits. A paid kit is considered only for a gap that a written list shows.

---

## 6. Production speed (owner requirement 5)

Estimates for one developer with agents, to a phone-ready, look-tested state, excluding gameplay and layout code.

| | Free route only (our kits from CC0 + Megascans) | With RogiForge | With Ravenhold or the Mega Bundle | With Umanets |
|---|---|---|---|---|
| First rocky-fortress region (Courtyard re-skin) | about 3 weeks (2 kit + 1 dressing) | **about 2 weeks** (1 ingest/LOD/re-material + 1 dressing) | 3–5 weeks (UE 5.7 install, export, decimate, re-material) | about 2.5 weeks (texture consolidation, re-tone) |
| Each later rocky-fortress region (Holding, Roost, Citadel ward) | about 1.5 weeks | **about 1 week** | about 2 weeks | about 1.5 weeks |
| White citadel / technological facility / underground | 2 weeks for the first kit, then about 1 week a region | same (the kit does not cover them) | same | same |
| Forest (Blackwood) | about 2 weeks (mobile tree cards are the long pole) | same | ◐ trees exist but are Nanite-first | same |

Over the game's four rocky-fortress regions, RogiForge saves an estimated **2.5–3 weeks**. No kit speeds up the
other four types: the trim-sheet kits we author are the speed-up there, and they are reused in every later chapter.

| Per character | CC5 + Headshot 3 | MetaHuman | MPFB 2 + Faceit |
|---|---|---|---|
| First character (pipeline set up: bone map, ARKit rename, Godot import, LOD settings) | 3–4 days | 4–6 days (bake script) | 4–6 days |
| Each later character, head + body + fit | **about 1 day** | about 1.5 days (Creator + bake) | 3–5 days (sculpt, skin texture) |
| Each age variant (Orren 18/64, Taren grey, the Kept) | **about half a day** (morphs) | about 1 day (unverified tooling) | about 1 day (age targets) |
| Armour refit to a new body | hours (conform) | 1–2 days by hand | 1 day in Blender |
| 12 characters + 6 age variants, total | **about 3 weeks** | about 4–5 weeks | about 8–10 weeks |

---

## 7. Licence traps

1. **The repository is public.** The following forbid redistributing source assets:
   - Fab Standard (RogiForge, Megascans, every Fab kit);
   - Reallusion content;
   - MetaHuman (Unreal EULA);
   - Daz;
   - Renderpeople (no "transfer… reselling, lending, or sublicensing", 4.2b).

   Fab allows sharing "via a private repository". **Before any purchase or claim**, decide: make this repository
   private, or keep the sources and imported runtime copies in a private repository fetched at build time (as
   `hollow-reign-anims` does). Only CC0 (Poly Haven, ambientCG, MakeHuman core assets) may be committed here.
2. **Fab Personal or Professional tier.** Personal is for buyers with no more than **$100,000 gross revenue from
   commercial activity in the last 12 months** (Fab docs). Both tiers grant the same rights, and crossing the line
   after purchase needs no upgrade. If the purchase goes through the owner's LLC, its revenue counts. RogiForge is
   $199.99 at Professional, and Umanets jumps to $499.99. Never pick "Reference only" (UEFN) tiers.
3. **Reallusion: in-app purchases.** The content licence page states: "Licensed content or derivatives thereof may
   **not be used for in-app purchases**." If Hollow Reign ever sells characters, armour or cosmetics through IAP,
   CC-derived content cannot be sold that way. **Get written confirmation from Reallusion** of how this applies to
   characters we build in CC5 before buying.
4. **Reallusion: the page contradicts itself.** The 2025-08-01 update says the Standard licence now covers
   unlimited characters in games. The FAQ further down still says a Standard licence "only grants outputs for one
   single character" in games, and that CC Components need an **Extended** licence. Ask Reallusion in writing which
   applies to CC5 base characters and Headshot output, and keep the answer in `docs/licenses/`.
5. **Reallusion is Windows-only** ("All prices are for Windows perpetual licenses"). The Mac cannot author.
6. **MetaHuman.**
   - Free in any engine below $1M annual revenue.
   - Royalty-free outside Unreal: classed as "Non-Engine Products".
   - Above $1M, rendering MetaHumans outside Unreal needs an Unreal seat licence.
   - Creation only in Unreal ≥5.6.
   - Unreal's own EULA page returned 403 here; the terms above are from the MetaHuman licence page and FAQ.
7. **Daz.** An Interactive Licence ($50 on Genesis 9 Starter Essentials) is needed for **every** product used in a
   game. Products whose creators offer none cannot be used at all.
8. **MPFB contributed packs.** MakeHuman's **core** assets are CC0. The *Faceunits 01* and *Visemes 02* packs are
   contributed by a named author, and their pages state no licence: check the files before use. The MakeHuman forum
   and asset repository were **taken offline on 2026-10-21**. The static site and GitHub stay up.
9. **Megascans** is Fab Standard, not CC0. It needs an Epic account to claim (the owner's). As of 2026-11-05 Quixel
   also permits AI training on it (irrelevant to us, but record the licence on the day of claiming).
10. **UE-only content** (Infinity Blade, Paragon) can never be used in Godot. Mega Bundle and Ravenhold files are
    `.uasset`: their licence allows other engines, but getting them there needs Unreal.
11. **Unverified prices:** CC5 on its own, iClone, AccuLips, SkinGen Premium, CC 365 and Maya. Reallusion's and
    Autodesk's pricing pages render client-side and showed no figures here. The one Reallusion price read on a
    page is the Headshot 3 page's "Combine with CC5" package ($498 list, $329 shown) and Headshot 3 alone ($199
    list, $149 member price). Confirm at checkout.
12. **Look-alike risk.** Re-material every kit to our limestone and trim sheets, and never use a kit's demo
    assemblies as placed. One medieval pack must not become the game's look (owner requirement 3).

---

## 8. Sources (all opened on 2026-11-30 unless marked)

Method:
- Fab listings were read from each listing's own public data (`fab.com/i/listings/<id>`, the JSON the listing page
  loads), which carries the prices, sale end dates, formats and description.
- Fab's "Technical details" panel was not readable in this session. Figures marked "from the earlier pass" come
  from `ARCHITECTURE_ASSET_OPTIONS.md` (read the same day).
- Blocked or unreadable:
  - the WebFetch tool could not resolve `www.fab.com` or `www.reallusion.com` (plain HTTPS reads worked);
  - `unrealengine.com/eula/*` and `unrealengine.com/license` returned **403**;
  - `github.com/makehumancommunity/mpfb2` returned **403**;
  - MetaHuman Creator body and skin docs render client-side and returned no text.

Environments:
- RogiForge: https://www.fab.com/listings/f5fc05ad-277e-4dde-b7b2-25d2a3c87993
- Umanets *Fortress*: https://www.fab.com/listings/56bcfc4d-aee8-4dc2-9dbf-70ca3fe5593a
- Hivemind *Ravenhold*: https://www.fab.com/listings/3bfee149-0741-4892-ba2c-b7a245e45de7
- Hivemind *Medieval Mega Bundle*: https://www.fab.com/listings/fec333db-0a84-4d47-a70d-5abf326961c7
  - its 14 packs: …/8b55ff8e-9d1c-43d8-9078-6aa03a4ffcd7 · …/580d5f13-5e27-4f99-8b6b-a2223874d7cc ·
    …/42d4a792-2b66-423d-9b20-84d6b2c578d8 · …/7cdd67b0-ff96-403b-afbf-54542f562357 ·
    …/ef310a60-0412-41fa-822a-ba4e719f6c90 · …/76716e34-0fe4-403c-8b77-cdd7935c668e ·
    …/9bec871e-2d9b-4261-aa26-868d4300f81a · …/10cbf8dd-ef59-48f8-bbea-606a2b66774d ·
    …/7672b21c-89aa-4884-9661-f96511d3ad6f · …/0ff28c1f-790d-4a1b-92be-04617439270b ·
    …/51440323-edc3-404d-97ed-dfe8f82664f4 · …/720ccb75-32a9-4130-acab-532239760d22 ·
    …/7564ffa6-ab7b-4f1a-a551-0b7983cedc41 · …/0032f89e-d48c-471b-9440-463addc815f7 (all under
    https://www.fab.com/listings/)
  - a different "Medieval Mega Bundle" by Red Blue Pixel Studio, https://www.fab.com/listings/18d659b5-fea3-4f71-8613-788aa216c3a9,
    is not the Hivemind one
- Megascans:
  - Quixel, "Update: Megascans are going free again" (2026-11-05): https://quixel.com/news/update-megascans-are-going-free-again
  - Castle Wall: https://www.fab.com/listings/63475696-5ffd-4fdf-aef2-abba4c0eae07 and
    https://www.fab.com/listings/8e631ec2-3d25-4e67-9c54-8fd4aec9518e
  - Rock Cliff: https://www.fab.com/listings/9eb0b240-b41d-4cff-b0ac-f278fcd4172c
  - Nordic Beach Rock Formation: https://www.fab.com/listings/6ceb57e8-ba46-4d5b-8010-0fb43084bc7b
- Poly Haven:
  - https://polyhaven.com/a/modular_fort_01 and API https://api.polyhaven.com/info/modular_fort_01
  - counts: https://api.polyhaven.com/assets?t=models, `?t=textures`, `?t=hdris`
  - licence: https://polyhaven.com/license
- ambientCG: licence https://docs.ambientcg.com/license/ (via https://ambientcg.com/license); count:
  https://ambientcg.com/api/v2/full_json?type=Material
- Fab licences:
  - https://www.fab.com/eula
  - https://dev.epicgames.com/documentation/en-us/fab/licenses-and-pricing-in-fab ($100,000 tier rule)
- Set aside:
  - CGMontreal *Modular Cliffs*: https://www.fab.com/listings/08717680-c33e-4db5-8b97-a9e4cdc9802a
  - KitBash3D: https://kitbash3d.com/pages/licenses · https://kitbash3d.com/pages/gameplay-ready-kits ·
    https://kitbash3d.com/pages/pricing
  - Chthonian Gods *ART*: https://www.fab.com/listings/97211b12-b1a7-4dc2-95b2-3091f484f2a9
  - Romandy *Greek & Roman*: https://www.fab.com/listings/99edbdd6-66d1-4d82-bec8-c9254aae9133
  - Hivemind *Ancient Ruins*: https://www.fab.com/listings/54093109-eab2-42ff-a0e6-7851f6e3234b
  - *South Indian Temple*: https://www.fab.com/listings/61330bc0-48db-4d21-89df-9efb27943003
  - *Ancient Temple Modular Asset Kit*: https://www.fab.com/listings/a39fca7f-fd25-47e9-93fc-6da22724e7b8

Characters:
- Reallusion:
  - Character Creator (CC5 vs CC4 table: base polycounts, InstaLOD, Facial Profiles, export formats, add-ons
    "with additional purchase", free Auto Setup plug-ins, 30-day trial): https://www.reallusion.com/character-creator/
  - Headshot 3 (package $498 list / $329 shown; Headshot 3 $199 / $149; "All prices are for Windows perpetual
    licenses"): https://www.reallusion.com/character-creator/headshot/
  - perpetual plans (no prices in the page source): https://www.reallusion.com/plan-and-pricing/individual/perpetual?product=cc
  - subscription (CC 365 Pro contents; no prices in the page source): https://www.reallusion.com/plan-and-pricing/individual/subscription?product=cc
  - content licence (2025-08-01 update, IAP restriction, FAQ): https://www.reallusion.com/license/content.html
  - AccuLips is an iClone feature: https://www.reallusion.com/iclone/lipsync-animation.html
  - ARKit naming: https://www.reallusion.com/FeedBackTracker/Issue/I-need-cc-model-with-arkit-standard-morph-target
- MetaHuman:
  - licence and FAQ: https://www.metahuman.com/en-US/license · https://www.metahuman.com/en-US/faq
  - LODs and platforms: https://dev.epicgames.com/documentation/en-us/metahuman/platform-support-and-lod-specifications-for-metahumans
  - mobile 75-bone limit: https://dev.epicgames.com/documentation/metahuman/requirements-and-configuration-settings-for-metahumans-in-unreal-engine?lang=en-US
- MakeHuman / MPFB:
  - licence: https://static.makehumancommunity.org/about/license.html
  - https://static.makehumancommunity.org/mpfb.html · /mpfb/faq/can_i_sell_models.html · /mpfb/docs/characters/rig.html ·
    /mpfb/docs/lipsync.html · /assets/assetpacks/faceunits01.html · /assets/assetpacks/visemes02.html ·
    /news/2026-10-10-mpfb-2-0-18-has-been-released.html · /news/2026-10-21-community-site-shut-down.html
- Faceit: https://superhivemarket.com/products/faceit
- Daz: https://www.daz3d.com/interactive-license-info · https://www.daz3d.com/genesis-9-starter-essentials
- Renderpeople: https://renderpeople.com/3d-people/?_product=rigged-people ·
  https://renderpeople.com/general-terms-and-conditions/

Our own figures:
- `docs/ANIMATION_AUDIT.md` 1 and 10.7, `docs/ANIMATION_LIBRARY.md`
- `docs/GRAPHICS_AUDIT.md` 7, 8, 16, 17
- `docs/CHARACTER_DEVELOPMENT_PLAN.md` 1 and 2
- `docs/ARCHITECTURE_ASSET_OPTIONS.md`
- `docs/STORY_BIBLE.md` 2, 4, 5, 6; `docs/ART_DIRECTION_PLAN.md` 1, 3
- `docs/SPENDING_LOG.md`: every purchase here is an owner decision outside the generation caps, like the animation
  and sound packs
- `docs/UNREAL_MIGRATION.md` 5 and 6
