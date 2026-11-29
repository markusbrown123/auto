# Phone Test 03: audio pass

App opening, title, the opening film, the Awakening, the Fallen Courtyard, the Ashen Sentinel, the sanctuary.

**Nobody has listened to anything in this pass.** The agent that did it cannot hear. Everything below is measured
(files, Godot's own playback captured with its movie writer, and the game's dev audio log against its animation),
and nothing here says that a sound, a loop or a cue sounds good. Subjective approval is the owner's.

Measurements, logs and captures: `marketing/pt03/audio/`. Tools (all new or extended in this pass):
- `tools/sfx_sync.py` puts the strike of every impact pack take on its first frame (trims quiet lead-in);
  `tools/sfx_install.py` now runs it after installing the owner's picks, so a reinstall keeps it.
- `tools/sfx_loops.py` measures an ambience loop's seam and re-cuts ambience loops from the pack loops.
- `tools/sfx_music.py` places the PT03 soundtrack: loop points, crossfades, levels, encode.
- `tools/sfx_loopcap.py` measures a seam in a capture of what Godot played.
- `tools/sfx_sync_report.py` sound against motion, from `--audiolog --audiolog_motion`.
- `tools/sfx_mix_report.py` dialogue against the bed, from `--audiolog --audiolog_levels`.
- `src/core/sfx.gd` dev flags (off unless asked for): `--audiolog_motion` writes one `mot` line per rig per frame after
  everything has posed (ankle heights over the ground, blade-tip speed, chest height, tip-to-nearest-chest distance);
  `--audiolog_levels` puts a capture effect on each bus and writes the RMS each bus put out every 100 ms (`lvl` lines,
  with whether a voice line was playing).

RESULTS_PLACEHOLDER
