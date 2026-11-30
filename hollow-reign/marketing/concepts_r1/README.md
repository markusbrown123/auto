# Concept round 1 (2026-11-30)

Review page: `index.html` (self-contained; images, silhouettes and voice clips are next to it). Not published; the
coordinator publishes it.

- `img/NN_<id>.jpg`: the 30 concepts, numbered as on the page (1920 px wide, under 400 KB each). The full-resolution
  PNG masters (2688 x 1520) are not in git; each can be fetched again at no cost from its job id in `jobs.json`
  (`higgsfield generate get <job> --json`, field `result_url`). `img/today_ringgate_gen1_2_3.jpg` is a copy of
  `marketing/road_pass/sheet_vistas.jpg` (the game's Ring-Gate in each generation, as captured then).
- `jobs.json`: job id, priced credits and result URL per image. 30 jobs, 55.50 credits, none failed, none repeated.
- `sil/`: silhouette strips (`sil_<row>.png`; red is the game now, black the concept figures, all scaled to one
  height) and the raw game silhouettes (`sil/game/`), rendered with `tools/silhouette_capture.gd` and assembled with
  `tools/silhouettes_r1.py`. The game's knights are the starter kit as the game builds them today; the generated models
  (Monarch, Orren, Sentinel) are drawn as stored, so their `_side` file is the front view.
- `audio/`: short MP3 copies of approved recordings, one row per character. Sources: `assets/audio/vo/`
  (gen1_throne_02, monarch_g3_intro_01, orren_intro_01/02, gen1_throne_01_m/03_m, awakening_06_m,
  gen2_arrive_m_01_m, sentinel_memory_01) and, for the undecided female voice, the candidate D audition takes
  `marketing/audition/designed_emotions/knight_f_1_normal.mp3` and `knight_f_5_serious.mp3`. Nobody writing this has
  listened to them.

Prompts and prices: `docs/CONCEPTS_ROUND1.md` (from `tools/concepts_r1.py`). Fortress review:
`docs/FORTRESS_ASSESSMENT.md`.
