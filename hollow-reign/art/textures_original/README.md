# Original packed ORM textures (occlusion, roughness, metal), exactly as generated

Every file here is the untouched original of the texture of the same name in `assets/models/` (or
`assets/models/gear/hilts/`), copied before `tools/bake_ao.py` wrote baked ambient occlusion into the red channel of
the game's copy (materials pass, `docs/GRAPHICS_AUDIT.md` section 17). Roughness (green) and metal (blue) in the game's
copy are the original's, re-encoded once, except for the models listed in `FIX` in `tools/bake_ao.py`
(the Ashen Sentinel: its roughness and metal were corrected).

- For Unreal: take the baked copy from `assets/models/` if the occlusion is wanted in the packed map (it is the same
  ORM layout Unreal uses), or these originals to bake again with other settings.
- `tools/bake_ao.py` always bakes from these files, never from its own output.
- `--oldmat` (dev) loads the originals of the corrected models from here.
- The folder is under `art/`, which Godot does not import (`.gdignore`).
