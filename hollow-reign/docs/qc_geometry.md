# Geometry QC (automated)

Made by `tools/qc_geometry.sh` (`src/dev/qc_check.gd`, headless) on the tree at `746390c` plus whatever was uncommitted. Runs: road:stage1, road:stage3, road:stage5, duel:hollow_soldier. Every number is measured from the built meshes and the posed skeleton; nothing here was judged by eye, so each finding is a candidate to look at, with the place to look.

Thresholds: a chain end over 0.12 m from any solid geometry is attached to nothing; a standing prop with over 0.05 m of air under its lowest point floats; a grip over 0.04 m from the hand is off it. Coordinates are world metres (x, y, z).

## Counts

| check | measured | high | medium | low | info | ok |
|---|---|---|---|---|---|---|
| chain ends | 44 | 4 | 4 | 0 | 4 | 32 |
| standing props (float / buried) | 884 | 9 | 7 | 31 | 1 | 836 |
| small hung pieces touching nothing | 84 | 4 | 14 | 0 | 0 | 66 |
| props through a wall face | 17 | 11 | 4 | 0 | 2 | 0 |
| held items (weapon, shield) | 24 | 11 | 4 | 0 | 1 | 8 |

`wall` lists only pieces that crossed a wall face (the others are not rows).

## 1. Chains: every end

Distance from each end of every `CourtDress._chain` to the nearest solid triangle that is not the chain itself (cloth, ivy, decals, flame do not count). `info` = the lower end of a chain that hangs straight down, free by design.

| # | severity | gap m | at (x, y, z) | placed by | finding |
|---|---|---|---|---|---|
| 1 | high | 3.000 | (-34.77, 25.71, -77.02) | `_chain:752 < _bay:1005 < _dress_wall:1027` | end a of chain (-34.77, 25.71, -77.02) -> (-34.77, 21.80, -77.14) (3.9 m, sag 0.00); nothing within 3 m |
| 2 | high | 3.000 | (-31.55, 23.54, -77.02) | `_chain:752 < _bay:1005 < _dress_wall:1027` | end a of chain (-31.55, 23.54, -77.02) -> (-31.55, 21.40, -77.09) (2.1 m, sag 0.00); nothing within 3 m |
| 3 | high | 0.600 | (3.90, 9.60, -125.40) | `_chain:752 < _barbican:1279 < build:514` | end b of chain (2.00, 9.90, -125.40) -> (3.90, 9.60, -125.40) (1.9 m, sag 1.20); nearest Section2/Fu_pale@(0.0, 0.0, 0.0) at 0.60 m |
| 4 | high | 0.455 | (-13.56, 12.08, -222.40) | `_chain:752 < _ward:1413 < build:516` | end b of chain (-13.68, 8.30, -218.80) -> (-13.56, 12.08, -222.40) (5.2 m, sag 0.90); nearest Section4/Fu_fu_colossus@(-13.5, 8.0, -224.0) at 0.45 m |
| 5 | medium | 0.400 | (-2.00, 9.90, -125.40) | `_chain:752 < _barbican:1279 < build:514` | end a of chain (-2.00, 9.90, -125.40) -> (-3.90, 9.60, -125.40) (1.9 m, sag 1.20); nearest Section2/Fu_alloy@(0.0, 0.0, 0.0) at 0.40 m |
| 6 | medium | 0.400 | (2.00, 9.90, -125.40) | `_chain:752 < _barbican:1279 < build:514` | end a of chain (2.00, 9.90, -125.40) -> (3.90, 9.60, -125.40) (1.9 m, sag 1.20); nearest Section2/Fu_alloy@(0.0, 0.0, 0.0) at 0.40 m |
| 7 | medium | 0.222 | (-3.90, 9.60, -125.40) | `_chain:752 < _barbican:1279 < build:514` | end b of chain (-2.00, 9.90, -125.40) -> (-3.90, 9.60, -125.40) (1.9 m, sag 1.20); nearest Section2/Fu_banner@(-4.2, 5.9, -125.6) at 0.22 m |
| 8 | medium | 0.122 | (-14.39, 12.27, -225.33) | `_chain:752 < _ward:1413 < build:516` | end b of chain (-16.41, 8.30, -228.31) -> (-14.39, 12.27, -225.33) (5.4 m, sag 0.90); nearest Section4/Fu_fu_colossus@(-13.5, 8.0, -224.0) at 0.12 m |
| 9 | info | 3.000 | (-34.77, 21.80, -77.14) | `_chain:752 < _bay:1005 < _dress_wall:1027` | end b of chain (-34.77, 25.71, -77.02) -> (-34.77, 21.80, -77.14) (3.9 m, sag 0.00) hanging end, free by design; nothing within 3 m |
| 10 | info | 3.000 | (-31.55, 21.40, -77.09) | `_chain:752 < _bay:1005 < _dress_wall:1027` | end b of chain (-31.55, 23.54, -77.02) -> (-31.55, 21.40, -77.09) (2.1 m, sag 0.00) hanging end, free by design; nothing within 3 m |
| 11 | info | 3.000 | (-2.00, 15.50, -198.20) | `_chain:752 < _ward:1401 < build:516` | end b of chain (-2.20, 19.55, -198.20) -> (-2.00, 15.50, -198.20) (4.1 m, sag 0.00) hanging end, free by design; nothing within 3 m |
| 12 | info | 3.000 | (2.00, 15.50, -198.20) | `_chain:752 < _ward:1401 < build:516` | end b of chain (2.20, 19.55, -198.20) -> (2.00, 15.50, -198.20) (4.1 m, sag 0.00) hanging end, free by design; nothing within 3 m |
| 13 | ok | 0.120 | (20.90, 13.28, -210.70) | `_chain:752 < _bay:1005 < _dress_wall:1027` | end b of chain (20.99, 16.15, -210.70) -> (20.90, 13.28, -210.70) (2.9 m, sag 0.00) hanging end, free by design; nearest Section4/Fu_pale@(0.0, 0.0, 0.0) at 0.12 m |
| 14 | ok | 0.116 | (-16.70, 7.49, -77.12) | `_chain:752 < _bay:1005 < _dress_wall:1027` | end b of chain (-16.70, 10.93, -77.02) -> (-16.70, 7.49, -77.12) (3.4 m, sag 0.00) hanging end, free by design; nearest Section1/Fu_pale@(0.0, 0.0, 0.0) at 0.12 m |
| 15 | ok | 0.115 | (-12.13, 12.34, -190.58) | `_chain:752 < _bay:1005 < _dress_wall:1027` | end a of chain (-12.13, 12.34, -190.58) -> (-12.10, 10.26, -190.58) (2.1 m, sag 0.00); nearest Section4/Fu_pale@(0.0, 0.0, 0.0) at 0.12 m |
| 16 | ok | 0.109 | (-12.51, 13.18, -225.26) | `_chain:752 < _ward:1413 < build:516` | end b of chain (-10.30, 8.30, -228.10) -> (-12.51, 13.18, -225.26) (6.1 m, sag 0.90); nearest Section4/Fu_fu_colossus@(-13.5, 8.0, -224.0) at 0.11 m |
| 17 | ok | 0.104 | (-16.34, 7.07, -91.47) | `_chain:752 < _bay:1005 < _dress_wall:1027` | end b of chain (-16.38, 8.69, -91.47) -> (-16.34, 7.07, -91.47) (1.6 m, sag 0.00) hanging end, free by design; nearest Section1/Fu_alloy@(0.0, 0.0, 0.0) at 0.10 m |
| 18 | ok | 0.100 | (-8.61, 8.30, -222.22) | `_chain:752 < _ward:1413 < build:516` | end a of chain (-8.61, 8.30, -222.22) -> (-12.00, 13.15, -223.45) (6.0 m, sag 0.90); nearest _ward[build:516] at 0.10 m |
| 19 | ok | 0.100 | (-18.50, 8.30, -222.57) | `_chain:752 < _ward:1413 < build:516` | end a of chain (-18.50, 8.30, -222.57) -> (-15.04, 11.51, -223.56) (4.8 m, sag 0.90); nearest _ward[build:516] at 0.10 m |
| 20 | ok | 0.100 | (-16.41, 8.30, -228.31) | `_chain:752 < _ward:1413 < build:516` | end a of chain (-16.41, 8.30, -228.31) -> (-14.39, 12.27, -225.33) (5.4 m, sag 0.90); nearest _ward[build:516] at 0.10 m |
| 21 | ok | 0.100 | (-10.30, 8.30, -228.10) | `_chain:752 < _ward:1413 < build:516` | end a of chain (-10.30, 8.30, -228.10) -> (-12.51, 13.18, -225.26) (6.1 m, sag 0.90); nearest _ward[build:516] at 0.10 m |
| 22 | ok | 0.060 | (20.99, 16.15, -210.70) | `_chain:752 < _bay:1005 < _dress_wall:1027` | end a of chain (20.99, 16.15, -210.70) -> (20.90, 13.28, -210.70) (2.9 m, sag 0.00); nearest Section4/Fu_alloy@(0.0, 0.0, 0.0) at 0.06 m |
| 23 | ok | 0.050 | (-5.00, 19.55, -197.00) | `_chain:752 < _ward:1400 < build:516` | end a of chain (-5.00, 19.55, -197.00) -> (-6.40, 19.55, -197.00) (1.4 m, sag 5.00); nearest Section4/Fu_alloy@(0.0, 0.0, 0.0) at 0.05 m |
| 24 | ok | 0.050 | (-6.40, 19.55, -197.00) | `_chain:752 < _ward:1400 < build:516` | end b of chain (-5.00, 19.55, -197.00) -> (-6.40, 19.55, -197.00) (1.4 m, sag 5.00); nearest Section4/Fu_alloy@(0.0, 0.0, 0.0) at 0.05 m |
| 25 | ok | 0.050 | (-2.20, 19.55, -198.20) | `_chain:752 < _ward:1401 < build:516` | end a of chain (-2.20, 19.55, -198.20) -> (-2.00, 15.50, -198.20) (4.1 m, sag 0.00); nearest Section4/Fu_alloy@(0.0, 0.0, 0.0) at 0.05 m |
| 26 | ok | 0.050 | (5.00, 19.55, -197.00) | `_chain:752 < _ward:1400 < build:516` | end a of chain (5.00, 19.55, -197.00) -> (6.40, 19.55, -197.00) (1.4 m, sag 5.00); nearest Section4/Fu_alloy@(0.0, 0.0, 0.0) at 0.05 m |
| 27 | ok | 0.050 | (6.40, 19.55, -197.00) | `_chain:752 < _ward:1400 < build:516` | end b of chain (5.00, 19.55, -197.00) -> (6.40, 19.55, -197.00) (1.4 m, sag 5.00); nearest Section4/Fu_alloy@(0.0, 0.0, 0.0) at 0.05 m |
| 28 | ok | 0.050 | (2.20, 19.55, -198.20) | `_chain:752 < _ward:1401 < build:516` | end a of chain (2.20, 19.55, -198.20) -> (2.00, 15.50, -198.20) (4.1 m, sag 0.00); nearest Section4/Fu_alloy@(0.0, 0.0, 0.0) at 0.05 m |
| 29 | ok | 0.029 | (15.47, 5.60, -87.57) | `_chain:752 < _bay:1005 < _dress_box_wall:1048` | end b of chain (15.47, 8.08, -87.57) -> (15.47, 5.60, -87.57) (2.5 m, sag 0.00) hanging end, free by design; nearest Section1/Fu_alloy@(0.0, 0.0, 0.0) at 0.03 m |
| 30 | ok | 0.028 | (-16.70, 10.93, -77.02) | `_chain:752 < _bay:1005 < _dress_wall:1027` | end a of chain (-16.70, 10.93, -77.02) -> (-16.70, 7.49, -77.12) (3.4 m, sag 0.00); nearest Section1/Fu_alloy@(0.0, 0.0, 0.0) at 0.03 m |
| 31 | ok | 0.022 | (-16.38, 8.69, -91.47) | `_chain:752 < _bay:1005 < _dress_wall:1027` | end a of chain (-16.38, 8.69, -91.47) -> (-16.34, 7.07, -91.47) (1.6 m, sag 0.00); nearest Section1/Fu_alloy@(0.0, 0.0, 0.0) at 0.02 m |
| 32 | ok | 0.020 | (15.47, 8.08, -87.57) | `_chain:752 < _bay:1005 < _dress_box_wall:1048` | end a of chain (15.47, 8.08, -87.57) -> (15.47, 5.60, -87.57) (2.5 m, sag 0.00); nearest Section1/Fu_alloy@(0.0, 0.0, 0.0) at 0.02 m |
| 33 | ok | 0.019 | (-13.68, 8.30, -218.80) | `_chain:752 < _ward:1413 < build:516` | end a of chain (-13.68, 8.30, -218.80) -> (-13.56, 12.08, -222.40) (5.2 m, sag 0.90); nearest _ward[build:516] at 0.02 m |
| 34 | ok | 0.016 | (-15.04, 11.51, -223.56) | `_chain:752 < _ward:1413 < build:516` | end b of chain (-18.50, 8.30, -222.57) -> (-15.04, 11.51, -223.56) (4.8 m, sag 0.90); nearest Section4/Fu_fu_colossus@(-13.5, 8.0, -224.0) at 0.02 m |
| 35 | ok | 0.015 | (-12.10, 10.26, -190.58) | `_chain:752 < _bay:1005 < _dress_wall:1027` | end b of chain (-12.13, 12.34, -190.58) -> (-12.10, 10.26, -190.58) (2.1 m, sag 0.00) hanging end, free by design; nearest Section4/Fu_alloy@(0.0, 0.0, 0.0) at 0.02 m |
| 36 | ok | 0.009 | (-12.00, 13.15, -223.45) | `_chain:752 < _ward:1413 < build:516` | end b of chain (-8.61, 8.30, -222.22) -> (-12.00, 13.15, -223.45) (6.0 m, sag 0.90); nearest Section4/Fu_fu_colossus@(-13.5, 8.0, -224.0) at 0.01 m |
| 37 | ok | 0.000 | (-10.00, 7.65, -145.00) | `_chain:752 < _winch:1334 < build:515` | end a of chain (-10.00, 7.65, -145.00) -> (-2.90, 9.00, -157.00) (14.0 m, sag 0.25); nearest Section3/Drum@(0.0, 0.0, 0.0) at 0.00 m |
| 38 | ok | 0.000 | (-2.90, 9.00, -157.00) | `_chain:752 < _winch:1334 < build:515` | end b of chain (-10.00, 7.65, -145.00) -> (-2.90, 9.00, -157.00) (14.0 m, sag 0.25); nearest _winch[build:515] at 0.00 m |
| 39 | ok | 0.000 | (-1.11, 12.00, -164.50) | `_chain:752 < _winch:1373 < build:515` | end a of chain (-1.11, 12.00, -164.50) -> (-1.53, 12.00, -165.70) (1.3 m, sag 1.40); nearest Section3/Fu_alloy@(0.0, 0.0, 0.0) at 0.00 m |
| 40 | ok | 0.000 | (-1.53, 12.00, -165.70) | `_chain:752 < _winch:1373 < build:515` | end b of chain (-1.11, 12.00, -164.50) -> (-1.53, 12.00, -165.70) (1.3 m, sag 1.40); nearest Section3/Fu_alloy@(0.0, 0.0, 0.0) at 0.00 m |
| 41 | ok | 0.000 | (-0.49, 12.00, -168.50) | `_chain:752 < _winch:1373 < build:515` | end a of chain (-0.49, 12.00, -168.50) -> (0.44, 12.00, -169.70) (1.5 m, sag 1.40); nearest Section3/Fu_alloy@(0.0, 0.0, 0.0) at 0.00 m |
| 42 | ok | 0.000 | (0.44, 12.00, -169.70) | `_chain:752 < _winch:1373 < build:515` | end b of chain (-0.49, 12.00, -168.50) -> (0.44, 12.00, -169.70) (1.5 m, sag 1.40); nearest Section3/Fu_alloy@(0.0, 0.0, 0.0) at 0.00 m |
| 43 | ok | 0.000 | (0.68, 12.00, -172.50) | `_chain:752 < _winch:1373 < build:515` | end a of chain (0.68, 12.00, -172.50) -> (0.42, 12.00, -173.70) (1.2 m, sag 1.40); nearest Section3/Fu_alloy@(0.0, 0.0, 0.0) at 0.00 m |
| 44 | ok | 0.000 | (0.42, 12.00, -173.70) | `_chain:752 < _winch:1373 < build:515` | end b of chain (0.68, 12.00, -172.50) -> (0.42, 12.00, -173.70) (1.2 m, sag 1.40); nearest Section3/Fu_alloy@(0.0, 0.0, 0.0) at 0.00 m |

## 2. Standing props: floating, buried

The lowest vertices of each piece against the built floor under them (the masonry or ground surface nearest `CourtRoute.ground_y`), or another piece it stands on. Blocks, chips, slabs, graves, spears and arrows are meant to be partly in the ground and are reported only when wholly under it. Headless runs cannot read the scattered rocks (multimesh).

| # | severity | gap m (+air, -sunk) | at (x, y, z) | placed by | finding |
|---|---|---|---|---|---|
| 1 | high | -1.569 | (15.52, 1.78, -82.19) | `_block:578 < _heap:587 < _bay:989  [Section1]` | _block is wholly under the surface (Section1/Pave@(0.0, 0.0, 0.0)): its top is 1.28 m below it; size (0.31, 0.29, 0.41) |
| 2 | high | 0.440 | (-17.17, 7.35, -78.05) | `_block:578 < _heap:587 < _bay:989  [Section1]` | _block floats: 0.44 m of air under its lowest point (over Section1/Fu_alloy@(0.0, 0.0, 0.0)), touches nothing within 0.11 m; -0.14 m above the floor table; size (0.59, 0.48, 0.65) |
| 3 | high | 0.426 | (3.75, 2.38, -20.22) | `_drywall:873 < _hill:1092 < build:512  [Section0]` | _drywall floats: 0.43 m of air under its lowest point (over Section0/Ground@(0.0, 0.0, 0.0)), touches nothing within 0.07 m; 0.43 m above the floor table; size (0.56, 0.30, 0.66) |
| 4 | high | 0.371 | (-2.69, 0.81, 25.52) | `_drywall:873 < _hill:1092 < build:512  [Section0]` | _drywall floats: 0.37 m of air under its lowest point (over Section0/Ground@(0.0, 0.0, 0.0)), touches nothing within 0.18 m; 0.40 m above the floor table; size (0.79, 0.36, 0.86) |
| 5 | high | 0.353 | (-7.49, 1.18, 12.49) | `_cairn:884 < _hill:1110 < build:512  [Section0]` | _cairn floats: 0.35 m of air under its lowest point (over Section0/Ground@(0.0, 0.0, 0.0)), touches nothing within 0.07 m; 0.40 m above the floor table; size (0.30, 1.26, 0.14) |
| 6 | high | -0.335 | (-16.01, 2.94, -98.90) | `_block:578 < _heap:587 < _bay:985  [Section1]` | _block is wholly under the surface (Section1/Pave@(0.0, 0.0, 0.0)): its top is 0.11 m below it; size (0.24, 0.22, 0.31) |
| 7 | high | -0.268 | (-16.05, 3.04, -81.47) | `_block:578 < _heap:587 < _bay:989  [Section1]` | _block is wholly under the surface (Section1/Pave@(0.0, 0.0, 0.0)): its top is 0.05 m below it; size (0.18, 0.22, 0.27) |
| 8 | high | -0.265 | (-16.23, 2.94, -97.05) | `_block:578 < _heap:587 < _bay:985  [Section1]` | _block is wholly under the surface (Section1/Fu_alloy@(0.0, 0.0, 0.0)): its top is 0.07 m below it; size (0.32, 0.19, 0.26) |
| 9 | high | 0.214 | (-13.70, 5.71, -151.76) | `_block:578 < _heap:587 < _bay:985  [Section3]` | _block floats: 0.21 m of air under its lowest point (over Section3/Pave@(0.0, 0.0, 0.0)), touches nothing within 0.09 m; 0.21 m above the floor table; size (0.36, 0.24, 0.27) |
| 10 | medium | -0.415 | (-16.02, 2.78, -97.34) | `_block:578 < _heap:587 < _bay:985  [Section1]` | _block is sunk 0.42 m of its 0.44 m height into Section1/Fu_pale@(0.0, 0.0, 0.0); size (0.33, 0.44, 0.55) |
| 11 | medium | 0.189 | (5.53, 1.98, -9.33) | `_drywall:873 < _hill:1092 < build:512  [Section0]` | _drywall floats: 0.19 m of air under its lowest point (over _drywall[_hill:1092]), touches nothing within 0.05 m; 0.43 m above the floor table; size (0.46, 0.31, 0.61) |
| 12 | medium | 0.176 | (5.63, 1.87, -13.05) | `_drywall:873 < _hill:1092 < build:512  [Section0]` | _drywall floats: 0.18 m of air under its lowest point (over Section0/Ground@(0.0, 0.0, 0.0)), touches nothing within 0.05 m; 0.16 m above the floor table; size (0.63, 0.35, 0.77) |
| 13 | medium | 0.170 | (5.23, 1.67, -4.47) | `_drywall:873 < _hill:1092 < build:512  [Section0]` | _drywall floats: 0.17 m of air under its lowest point (over Section0/Ground@(0.0, 0.0, 0.0)), touches nothing within 0.08 m; 0.16 m above the floor table; size (0.66, 0.38, 0.80) |
| 14 | medium | 0.163 | (5.00, 1.97, -16.61) | `_drywall:873 < _hill:1092 < build:512  [Section0]` | _drywall floats: 0.16 m of air under its lowest point (over Section0/Ground@(0.0, 0.0, 0.0)), touches nothing within 0.14 m; 0.14 m above the floor table; size (0.61, 0.37, 0.75) |
| 15 | medium | 0.141 | (-14.13, 3.34, -98.49) | `_block:578 < _heap:587 < _bay:985  [Section1]` | _block floats: 0.14 m of air under its lowest point (over Section1/Pave@(0.0, 0.0, 0.0)), touches nothing within 0.06 m; 0.14 m above the floor table; size (0.33, 0.24, 0.31) |
| 16 | medium | 0.058 | (-13.74, 3.26, -97.95) | `_block:578 < _heap:587 < _bay:985  [Section1]` | _block floats: 0.06 m of air under its lowest point (over Section1/Pave@(0.0, 0.0, 0.0)), touches nothing within 0.06 m; 0.06 m above the floor table; size (0.25, 0.20, 0.32) |

Low (off the floor but resting on a neighbour: stacked stones, heaps), not listed: _drywall 19, _block 7, node 4, _cairn 1.

## 3. Pieces that touch nothing

Small dressing pieces that are not meant to stand on the ground (bars, brackets, hung things): the nearest solid triangle of anything else to any of their vertices. 0.400 means nothing within 0.4 m.

| # | severity | gap m | at (x, y, z) | placed by | finding |
|---|---|---|---|---|---|
| 1 | high | 0.400 | (-20.08, 16.60, -210.00) | `_ward:1471 < build:516 < dress:475  [Section4]` | _ward (iron) touches nothing: nearest solid thing over 0.4 m away; size (0.10, 0.10, 1.80) |
| 2 | high | 0.400 | (-20.08, 16.60, -229.00) | `_ward:1471 < build:516 < dress:475  [Section4]` | _ward (iron) touches nothing: nearest solid thing over 0.4 m away; size (0.10, 0.10, 1.80) |
| 3 | high | 0.400 | (20.08, 16.60, -213.00) | `_ward:1471 < build:516 < dress:475  [Section4]` | _ward (iron) touches nothing: nearest solid thing over 0.4 m away; size (0.10, 0.10, 1.80) |
| 4 | high | 0.400 | (20.08, 16.60, -231.00) | `_ward:1471 < build:516 < dress:475  [Section4]` | _ward (iron) touches nothing: nearest solid thing over 0.4 m away; size (0.10, 0.10, 1.80) |
| 5 | medium | 0.347 | (6.20, 14.25, -127.65) | `_barbican:1281 < build:514 < dress:475  [Section2]` | _barbican (iron) touches nothing: nearest solid thing 0.35 m away (Section2/Fu_props@(0.0, 0.0, 0.0)); size (1.80, 0.10, 0.10) |
| 6 | medium | 0.172 | (-21.05, 11.44, -77.28) | `_bay:1008 < _dress_wall:1027 < build:502  [Section1]` | _bay (iron) touches nothing: nearest solid thing 0.17 m away (Section1/Fu_alloy@(0.0, 0.0, 0.0)); size (0.16, 0.35, 0.39) |
| 7 | medium | 0.161 | (-11.50, 8.19, -223.28) | `_ward:1427 < build:516 < dress:475  [Section4]` | _ward (iron) touches nothing: nearest solid thing 0.16 m away (Section4/Pave@(0.0, 0.0, 0.0)); size (0.75, 0.06, 0.67) |
| 8 | medium | 0.142 | (-2.80, 0.54, 50.03) | `_hill:1078 < build:512 < dress:475  [Section0]` | _hill (rubble) touches nothing: nearest solid thing 0.14 m away (Section0/Ground@(0.0, 0.0, 0.0)); size (0.51, 1.33, 0.48) |
| 9 | medium | 0.132 | (3.73, 0.71, 40.59) | `_hill:1078 < build:512 < dress:475  [Section0]` | _hill (rubble) touches nothing: nearest solid thing 0.13 m away (Section0/Ground@(0.0, 0.0, 0.0)); size (0.58, 1.33, 0.42) |
| 10 | medium | 0.132 | (-1.17, 0.92, 29.79) | `_hill:1078 < build:512 < dress:475  [Section0]` | _hill (rubble) touches nothing: nearest solid thing 0.13 m away (Section0/Ground@(0.0, 0.0, 0.0)); size (0.52, 1.34, 0.44) |
| 11 | medium | 0.127 | (7.31, 2.00, -8.34) | `_hill:1078 < build:512 < dress:475  [Section0]` | _hill (rubble) touches nothing: nearest solid thing 0.13 m away (Section0/Ground@(0.0, 0.0, 0.0)); size (0.55, 1.34, 0.37) |
| 12 | medium | 0.125 | (11.84, 1.98, -18.29) | `_hill:1078 < build:512 < dress:475  [Section0]` | _hill (rubble) touches nothing: nearest solid thing 0.12 m away (Section0/Ground@(0.0, 0.0, 0.0)); size (0.57, 1.35, 0.49) |
| 13 | medium | 0.117 | (7.15, 1.01, 21.65) | `_hill:1078 < build:512 < dress:475  [Section0]` | _hill (rubble) touches nothing: nearest solid thing 0.12 m away (Section0/Ground@(0.0, 0.0, 0.0)); size (0.53, 1.33, 0.51) |
| 14 | medium | 0.117 | (4.01, 1.39, 10.53) | `_hill:1078 < build:512 < dress:475  [Section0]` | _hill (rubble) touches nothing: nearest solid thing 0.12 m away (_corpse[_hill:1099]); size (0.59, 1.33, 0.47) |
| 15 | medium | 0.117 | (12.22, 1.31, 2.10) | `_hill:1078 < build:512 < dress:475  [Section0]` | _hill (rubble) touches nothing: nearest solid thing 0.12 m away (Section0/Ground@(0.0, 0.0, 0.0)); size (0.46, 1.33, 0.44) |
| 16 | medium | 0.114 | (3.39, 2.71, -26.05) | `_hill:1078 < build:512 < dress:475  [Section0]` | _hill (rubble) touches nothing: nearest solid thing 0.11 m away (Section0/Ground@(0.0, 0.0, 0.0)); size (0.57, 1.35, 0.59) |
| 17 | medium | 0.086 | (7.57, -7.33, -36.55) | `_hill:1078 < build:512 < dress:475  [Section0]` | _hill (rubble) touches nothing: nearest solid thing 0.09 m away (Section0/Ground@(0.0, 0.0, 0.0)); size (0.48, 1.33, 0.48) |
| 18 | medium | 0.065 | (0.00, 1.83, 58.35) | `_portal:1174 < _hill:1065 < build:512  [Section0]` | _portal (dark) touches nothing: nearest solid thing 0.07 m away (Section0/Ground@(0.0, 0.0, 0.0)); size (3.24, 3.65, 3.40) |

## 4. Props through a wall

Share of a piece's sampled vertices that lie across a standing masonry face (a metre tall or more) from the piece's own middle. A body sat against a wall or a model set into a niche scores here too: look before fixing. `info` = a portcullis in its groove.

| # | severity | share | at (x, y, z) | placed by | finding |
|---|---|---|---|---|---|
| 1 | high | 0.947 | (11.04, 7.20, -178.30) | `_corpse:669 < _bay:997 < _dress_box_wall:1048  [Section4]` | _corpse: 36 of 38 sampled points are on the far side of a wall face (Section4/Fu_pale@(0.0, 0.0, 0.0)) from its middle |
| 2 | high | 0.909 | (4.68, 4.93, -77.03) | `Section1/Node3D(tripo_node_a3588b53-8daa-4caa-9634-aae7a409d8ed)@(4.2, 3.0, -78.0)` | node: 30 of 33 sampled points are on the far side of a wall face (Section1/Fu_pale@(0.0, 0.0, 0.0)) from its middle |
| 3 | high | 0.812 | (-15.87, 22.55, -245.70) | `Section4/Fu_fu_tower@(-18.0, 8.0, -246.0)` | node: 26 of 32 sampled points are on the far side of a wall face (Far/Fu_pale_far@(0.0, 0.0, 0.0)) from its middle |
| 4 | high | 0.750 | (-14.99, 3.91, -82.67) | `_crate:604 < _outer:1234 < build:513  [Section1]` | _crate: 42 of 56 sampled points are on the far side of a wall face (Section1/Fu_pale@(0.0, 0.0, 0.0)) from its middle |
| 5 | high | 0.732 | (-19.69, 8.60, -204.46) | `_crate:604 < _bay:995 < _dress_wall:1027  [Section4]` | _crate: 41 of 56 sampled points are on the far side of a wall face (Section4/Fu_pale@(0.0, 0.0, 0.0)) from its middle |
| 6 | high | 0.711 | (11.17, 6.49, -150.45) | `_corpse:669 < _winch:1356 < build:515  [Section3]` | _corpse: 27 of 38 sampled points are on the far side of a wall face (Section3/Fu_pale@(0.0, 0.0, 0.0)) from its middle |
| 7 | high | 0.658 | (20.08, 8.98, -219.10) | `_corpse:669 < _ward:1441 < build:516  [Section4]` | _corpse: 25 of 38 sampled points are on the far side of a wall face (Section4/Fu_pale@(0.0, 0.0, 0.0)) from its middle |
| 8 | high | 0.636 | (-10.80, 7.04, -189.33) | `_barrel:594 < _bay:993 < _dress_wall:1027  [Section4]` | _barrel: 21 of 33 sampled points are on the far side of a wall face (Section4/Fu_pale@(0.0, 0.0, 0.0)) from its middle |
| 9 | high | 0.576 | (-11.10, 7.85, -179.70) | `Section4/Fu_statue@(-11.8, 7.0, -179.4)` | node: 19 of 33 sampled points are on the far side of a wall face (Section4/Fu_pale@(0.0, 0.0, 0.0)) from its middle |
| 10 | high | 0.545 | (-11.40, 6.78, -190.00) | `_barrel:594 < _bay:991 < _dress_wall:1027  [Section4]` | _barrel: 18 of 33 sampled points are on the far side of a wall face (Section4/Fu_pale@(0.0, 0.0, 0.0)) from its middle |
| 11 | high | 0.545 | (-4.56, 5.28, -79.66) | `Section1/Fu_rubble@(-3.9, 3.0, -78.6)` | node: 18 of 33 sampled points are on the far side of a wall face (Section1/Fu_pale@(0.0, 0.0, 0.0)) from its middle |
| 12 | medium | 0.471 | (-16.02, 3.93, -93.34) | `_corpse:669 < _outer:1240 < build:513  [Section1]` | _corpse: 16 of 34 sampled points are on the far side of a wall face (Section1/Fu_pale@(0.0, 0.0, 0.0)) from its middle |
| 13 | medium | 0.469 | (11.35, 6.73, -140.46) | `_cart:617 < _winch:1352 < build:515  [Section3]` | _cart: 15 of 32 sampled points are on the far side of a wall face (Section3/Fu_pale@(0.0, 0.0, 0.0)) from its middle |
| 14 | medium | 0.333 | (-4.12, 9.93, -126.26) | `Section2/Fu_banner@(-4.2, 5.9, -125.6)` | node: 11 of 33 sampled points are on the far side of a wall face (Section2/Fu_pale@(0.0, 0.0, 0.0)) from its middle |
| 15 | medium | 0.286 | (-11.27, 6.40, -188.39) | `_candles:896 < _ward:1386 < build:516  [Section4]` | _candles: 4 of 14 sampled points are on the far side of a wall face (Section4/Fu_pale@(0.0, 0.0, 0.0)) from its middle |
| 16 | info | 0.353 | (2.90, 10.77, -157.25) | `Section3/Gate_inner@(0.0, 5.5, -157.2)` | node: 12 of 34 sampled points are on the far side of a wall face (Section3/Fu_alloy@(0.0, 0.0, 0.0)) from its middle |
| 17 | info | 0.324 | (-2.90, 15.42, -157.15) | `Section3/Gate_inner@(0.0, 10.7, -157.2)` | node: 11 of 34 sampled points are on the far side of a wall face (Section3/Fu_alloy@(0.0, 0.0, 0.0)) from its middle |

## 5. Held items

Sampled every 0.1 s after the rig has fitted the hands: the weapon's grip origin to the closed hand's grip point, the shield's grip origin to the left hand's grip point and to the forearm's line (elbow to wrist). One row per fighter per run.

| # | severity | max m | at (x, y, z) | placed by | finding |
|---|---|---|---|---|---|
| 1 | high | 0.359 | (0.23, 8.60, -211.63) | `foe(Foe6) off hand on handle` | mean 0.327, 22 of 22 samples over 0.04 m, worst at t=0.1 in GUARD |
| 2 | high | 0.359 | (0.23, 8.60, -211.63) | `foe(Foe6) off hand on handle` | mean 0.311, 16 of 16 samples over 0.04 m, worst at t=0.1 in GUARD |
| 3 | high | 0.260 | (-0.25, 0.91, 1.03) | `knight(wayfarer) shield grip to hand (on arm)` | mean 0.074, 251 of 251 samples over 0.04 m, worst at t=2.6 in FOLLOW; the hand is on average at (0.000, 0.031, 0.066) in the shield's own axes (x elbow to hand, y up the board, -z its face) |
| 4 | high | 0.238 | (-0.25, 0.91, 1.03) | `knight(wayfarer) shield grip to forearm line (on arm)` | mean 0.097, 251 of 251 samples over 0.04 m, worst at t=2.6 in FOLLOW |
| 5 | high | 0.168 | (-0.45, 7.15, -183.74) | `knight(wayfarer) shield grip to hand (on arm)` | mean 0.087, 61 of 61 samples over 0.04 m, worst at t=0.1 in GUARD/walk; the hand is on average at (0.000, 0.031, 0.081) in the shield's own axes (x elbow to hand, y up the board, -z its face) |
| 6 | high | 0.166 | (13.86, 3.64, -91.45) | `foe(Foe1) off hand on handle` | mean 0.146, 8 of 8 samples over 0.04 m, worst at t=0.1 in GUARD/walk |
| 7 | high | 0.155 | (-0.45, 7.15, -183.74) | `knight(wayfarer) shield grip to forearm line (on arm)` | mean 0.101, 61 of 61 samples over 0.04 m, worst at t=0.1 in GUARD/walk |
| 8 | high | 0.132 | (-0.13, 6.49, -167.13) | `foe(Foe4) off hand on handle` | mean 0.119, 25 of 25 samples over 0.04 m, worst at t=0.1 in GUARD/walk |
| 9 | high | 0.108 | (-0.33, 3.95, -92.10) | `knight(wayfarer) shield grip to forearm line (on arm)` | mean 0.101, 61 of 61 samples over 0.04 m, worst at t=0.3 in GUARD/walk |
| 10 | high | 0.106 | (-0.32, 6.30, -141.12) | `knight(wayfarer) shield grip to forearm line (on arm)` | mean 0.098, 61 of 61 samples over 0.04 m, worst at t=0.4 in GUARD/walk |
| 11 | high | 0.103 | (-0.33, 3.95, -92.10) | `knight(wayfarer) shield grip to hand (on arm)` | mean 0.089, 61 of 61 samples over 0.04 m, worst at t=0.3 in GUARD/walk; the hand is on average at (0.000, 0.031, 0.083) in the shield's own axes (x elbow to hand, y up the board, -z its face) |
| 12 | medium | 0.098 | (-0.32, 6.30, -141.12) | `knight(wayfarer) shield grip to hand (on arm)` | mean 0.083, 61 of 61 samples over 0.04 m, worst at t=0.4 in GUARD/walk; the hand is on average at (0.000, 0.031, 0.076) in the shield's own axes (x elbow to hand, y up the board, -z its face) |
| 13 | medium | 0.062 | (-0.31, 8.65, -211.71) | `foe(Foe6) weapon_r in hand` | mean 0.062, 22 of 22 samples over 0.04 m, worst at t=0.3 in GUARD |
| 14 | medium | 0.062 | (-0.33, 8.66, -211.72) | `foe(Foe6) weapon_r in hand` | mean 0.062, 16 of 16 samples over 0.04 m, worst at t=1.3 in GUARD |
| 15 | medium | 0.060 | (-0.34, 6.59, -167.21) | `foe(Foe4) weapon_r in hand` | mean 0.060, 25 of 25 samples over 0.04 m, worst at t=0.4 in GUARD/walk |
| 16 | info | 0.000 | (-1.30, 1.08, -2.55) | `foe(@Node3D@115) weapon_r sheathed/dead` | mean 0.000, 0 of 97 samples over 0.04 m, worst at t=15.9 in DEAD |
| 17 | ok | 0.034 | (13.91, 3.66, -91.61) | `foe(Foe1) weapon_r in hand` | mean 0.034, 0 of 8 samples over 0.04 m, worst at t=2.9 in GUARD |
| 18 | ok | 0.000 | (-4.82, 5.41, -123.59) | `foe(Foe2) weapon_r in hand` | mean 0.000, 0 of 24 samples over 0.04 m, worst at t=1.5 in GUARD |
| 19 | ok | 0.000 | (0.26, 4.28, -92.12) | `knight(wayfarer) weapon_r in hand` | mean 0.000, 0 of 61 samples over 0.04 m, worst at t=1.6 in GUARD |
| 20 | ok | 0.000 | (-0.03, 7.08, -166.88) | `foe(Foe4) weapon_r in hand` | mean 0.000, 0 of 22 samples over 0.04 m, worst at t=0.3 in GUARD/walk |
| 21 | ok | 0.000 | (-0.22, 6.58, -140.82) | `knight(wayfarer) weapon_r in hand` | mean 0.000, 0 of 61 samples over 0.04 m, worst at t=5.0 in GUARD |
| 22 | ok | 0.000 | (-0.23, 7.28, -183.83) | `knight(wayfarer) weapon_r in hand` | mean 0.000, 0 of 61 samples over 0.04 m, worst at t=4.8 in GUARD |
| 23 | ok | 0.000 | (0.01, 1.82, -0.73) | `knight(wayfarer) weapon_r in hand` | mean 0.000, 0 of 251 samples over 0.04 m, worst at t=15.8 in STRIKE/cut |
| 24 | ok | 0.000 | (0.24, 1.32, -0.04) | `foe(@Node3D@115) weapon_r in hand` | mean 0.000, 0 of 154 samples over 0.04 m, worst at t=4.0 in WINDUP/cut |

