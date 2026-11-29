# Geometry QC (automated)

Made by `tools/qc_geometry.sh` (`src/dev/qc_check.gd`, headless) on the tree at `9246bdc` plus whatever was uncommitted. Runs: road:stage1, road:stage3, road:stage5, duel:hollow_soldier. Every number is measured from the built meshes and the posed skeleton; nothing here was judged by eye, so each finding is a candidate to look at, with the place to look.

Thresholds: a chain end over 0.12 m from any solid geometry is attached to nothing; a standing prop with over 0.05 m of air under its lowest point floats; a grip over 0.04 m from the hand is off it. Coordinates are world metres (x, y, z).

## Counts

| check | measured | high | medium | low | info | ok |
|---|---|---|---|---|---|---|
| chain ends | 44 | 0 | 0 | 0 | 6 | 38 |
| standing props (float / buried) | 856 | 0 | 0 | 40 | 0 | 816 |
| small hung pieces touching nothing | 109 | 0 | 0 | 0 | 0 | 109 |
| props through a wall face | 6 | 3 | 1 | 0 | 2 | 0 |
| held items (weapon, shield) | 22 | 8 | 1 | 0 | 1 | 12 |

`wall` lists only pieces that crossed a wall face (the others are not rows).

## 1. Chains: every end

Distance from each end of every `CourtDress._chain` to the nearest solid triangle that is not the chain itself (cloth, ivy, decals, flame do not count). `info` = the lower end of a chain that hangs straight down, free by design.

| # | severity | gap m | at (x, y, z) | placed by | finding |
|---|---|---|---|---|---|
| 1 | info | 3.000 | (-2.00, 15.50, -198.20) | `_chain:934 < _ward:1693 < build:652` | end b of chain (-2.20, 19.55, -198.20) -> (-2.00, 15.50, -198.20) (4.1 m, sag 0.00) hanging end, free by design; nothing within 3 m |
| 2 | info | 3.000 | (2.00, 15.50, -198.20) | `_chain:934 < _ward:1693 < build:652` | end b of chain (2.20, 19.55, -198.20) -> (2.00, 15.50, -198.20) (4.1 m, sag 0.00) hanging end, free by design; nothing within 3 m |
| 3 | info | 0.280 | (20.68, 11.60, -210.37) | `_chain:934 < _bay:1276 < _dress_wall:1305` | end b of chain (20.83, 16.15, -210.37) -> (20.68, 11.60, -210.37) (4.6 m, sag 0.00) hanging end, free by design; nearest Section4/Fu_pale at 0.28 m |
| 4 | info | 0.280 | (20.71, 12.36, -220.96) | `_chain:934 < _bay:1276 < _dress_wall:1305` | end b of chain (20.83, 16.34, -220.96) -> (20.71, 12.36, -220.96) (4.0 m, sag 0.00) hanging end, free by design; nearest Section4/Fu_pale at 0.28 m |
| 5 | info | 0.261 | (-20.77, 14.47, -213.89) | `_chain:934 < _bay:1276 < _dress_wall:1305` | end b of chain (-20.83, 16.43, -213.89) -> (-20.77, 14.47, -213.89) (2.0 m, sag 0.00) hanging end, free by design; nearest Section4/Fu_props at 0.26 m |
| 6 | info | 0.234 | (-16.17, 7.20, -85.09) | `_chain:934 < _bay:1276 < _dress_wall:1305` | end b of chain (-16.23, 9.25, -85.09) -> (-16.17, 7.20, -85.09) (2.1 m, sag 0.00) hanging end, free by design; nearest Section1/Fu_alloy at 0.23 m |
| 7 | ok | 0.100 | (-7.68, 10.25, -177.50) | `_chain:934 < _bay:1276 < _dress_box_wall:1326` | end b of chain (-7.68, 12.60, -177.50) -> (-7.68, 10.25, -177.50) (2.3 m, sag 0.00) hanging end, free by design; nearest Section4/Fu_pale at 0.10 m |
| 8 | ok | 0.100 | (-8.61, 8.30, -222.22) | `_chain:934 < _ward:1713 < build:652` | end a of chain (-8.61, 8.30, -222.22) -> (-12.80, 12.13, -223.75) (5.9 m, sag 0.90); nearest _ward[build:652] at 0.10 m |
| 9 | ok | 0.100 | (-13.68, 8.30, -218.80) | `_chain:934 < _ward:1713 < build:652` | end a of chain (-13.68, 8.30, -218.80) -> (-13.61, 12.47, -220.96) (4.7 m, sag 0.90); nearest _ward[build:652] at 0.10 m |
| 10 | ok | 0.100 | (-18.50, 8.30, -222.57) | `_chain:934 < _ward:1713 < build:652` | end a of chain (-18.50, 8.30, -222.57) -> (-15.03, 11.30, -223.56) (4.7 m, sag 0.90); nearest _ward[build:652] at 0.10 m |
| 11 | ok | 0.100 | (-16.41, 8.30, -228.31) | `_chain:934 < _ward:1713 < build:652` | end a of chain (-16.41, 8.30, -228.31) -> (-14.14, 12.91, -224.95) (6.1 m, sag 0.90); nearest _ward[build:652] at 0.10 m |
| 12 | ok | 0.100 | (-10.30, 8.30, -228.10) | `_chain:934 < _ward:1713 < build:652` | end a of chain (-10.30, 8.30, -228.10) -> (-11.85, 12.83, -226.11) (5.2 m, sag 0.90); nearest _ward[build:652] at 0.10 m |
| 13 | ok | 0.084 | (-16.57, 8.54, -77.26) | `_chain:934 < _bay:1276 < _dress_wall:1305` | end b of chain (-16.57, 11.06, -77.18) -> (-16.57, 8.54, -77.26) (2.5 m, sag 0.00) hanging end, free by design; nearest Section1/Fu_pale at 0.08 m |
| 14 | ok | 0.050 | (-5.00, 19.55, -197.00) | `_chain:934 < _ward:1692 < build:652` | end a of chain (-5.00, 19.55, -197.00) -> (-6.40, 19.55, -197.00) (1.4 m, sag 5.00); nearest Section4/Fu_alloy at 0.05 m |
| 15 | ok | 0.050 | (-6.40, 19.55, -197.00) | `_chain:934 < _ward:1692 < build:652` | end b of chain (-5.00, 19.55, -197.00) -> (-6.40, 19.55, -197.00) (1.4 m, sag 5.00); nearest Section4/Fu_alloy at 0.05 m |
| 16 | ok | 0.050 | (-2.20, 19.55, -198.20) | `_chain:934 < _ward:1693 < build:652` | end a of chain (-2.20, 19.55, -198.20) -> (-2.00, 15.50, -198.20) (4.1 m, sag 0.00); nearest Section4/Fu_alloy at 0.05 m |
| 17 | ok | 0.050 | (5.00, 19.55, -197.00) | `_chain:934 < _ward:1692 < build:652` | end a of chain (5.00, 19.55, -197.00) -> (6.40, 19.55, -197.00) (1.4 m, sag 5.00); nearest Section4/Fu_alloy at 0.05 m |
| 18 | ok | 0.050 | (6.40, 19.55, -197.00) | `_chain:934 < _ward:1692 < build:652` | end b of chain (5.00, 19.55, -197.00) -> (6.40, 19.55, -197.00) (1.4 m, sag 5.00); nearest Section4/Fu_alloy at 0.05 m |
| 19 | ok | 0.050 | (2.20, 19.55, -198.20) | `_chain:934 < _ward:1693 < build:652` | end a of chain (2.20, 19.55, -198.20) -> (2.00, 15.50, -198.20) (4.1 m, sag 0.00); nearest Section4/Fu_alloy at 0.05 m |
| 20 | ok | 0.040 | (-2.00, 12.05, -156.90) | `_chain:934 < _winch:1624 < build:651` | end b of chain (-10.00, 7.65, -145.00) -> (-2.00, 12.05, -156.90) (15.0 m, sag 0.12); nearest Section3/Fu_alloy at 0.04 m |
| 21 | ok | 0.025 | (-15.03, 11.30, -223.56) | `_chain:934 < _ward:1713 < build:652` | end b of chain (-18.50, 8.30, -222.57) -> (-15.03, 11.30, -223.56) (4.7 m, sag 0.90); nearest Section4/Fu_fu_colossus@(-13.5, 8.0, -224.0) at 0.03 m |
| 22 | ok | 0.024 | (-12.80, 12.13, -223.75) | `_chain:934 < _ward:1713 < build:652` | end b of chain (-8.61, 8.30, -222.22) -> (-12.80, 12.13, -223.75) (5.9 m, sag 0.90); nearest Section4/Fu_fu_colossus@(-13.5, 8.0, -224.0) at 0.02 m |
| 23 | ok | 0.020 | (-16.57, 11.06, -77.18) | `_chain:934 < _bay:1276 < _dress_wall:1305` | end a of chain (-16.57, 11.06, -77.18) -> (-16.57, 8.54, -77.26) (2.5 m, sag 0.00); nearest _staple[_bay:1275] at 0.02 m |
| 24 | ok | 0.020 | (-16.23, 9.25, -85.09) | `_chain:934 < _bay:1276 < _dress_wall:1305` | end a of chain (-16.23, 9.25, -85.09) -> (-16.17, 7.20, -85.09) (2.1 m, sag 0.00); nearest _staple[_bay:1275] at 0.02 m |
| 25 | ok | 0.020 | (-1.20, 11.70, -125.90) | `_chain:934 < _barbican:1566 < build:650` | end a of chain (-1.20, 11.70, -125.90) -> (-3.90, 11.70, -125.90) (2.7 m, sag 0.90); nearest _staple[_barbican:1564] at 0.02 m |
| 26 | ok | 0.020 | (-3.90, 11.70, -125.90) | `_chain:934 < _barbican:1566 < build:650` | end b of chain (-1.20, 11.70, -125.90) -> (-3.90, 11.70, -125.90) (2.7 m, sag 0.90); nearest _staple[_barbican:1564] at 0.02 m |
| 27 | ok | 0.020 | (1.20, 11.70, -125.90) | `_chain:934 < _barbican:1566 < build:650` | end a of chain (1.20, 11.70, -125.90) -> (3.90, 11.70, -125.90) (2.7 m, sag 0.90); nearest _staple[_barbican:1564] at 0.02 m |
| 28 | ok | 0.020 | (3.90, 11.70, -125.90) | `_chain:934 < _barbican:1566 < build:650` | end b of chain (1.20, 11.70, -125.90) -> (3.90, 11.70, -125.90) (2.7 m, sag 0.90); nearest _staple[_barbican:1564] at 0.02 m |
| 29 | ok | 0.020 | (-20.83, 16.43, -213.89) | `_chain:934 < _bay:1276 < _dress_wall:1305` | end a of chain (-20.83, 16.43, -213.89) -> (-20.77, 14.47, -213.89) (2.0 m, sag 0.00); nearest _staple[_bay:1275] at 0.02 m |
| 30 | ok | 0.020 | (20.83, 16.15, -210.37) | `_chain:934 < _bay:1276 < _dress_wall:1305` | end a of chain (20.83, 16.15, -210.37) -> (20.68, 11.60, -210.37) (4.6 m, sag 0.00); nearest _staple[_bay:1275] at 0.02 m |
| 31 | ok | 0.020 | (20.83, 16.34, -220.96) | `_chain:934 < _bay:1276 < _dress_wall:1305` | end a of chain (20.83, 16.34, -220.96) -> (20.71, 12.36, -220.96) (4.0 m, sag 0.00); nearest _staple[_bay:1275] at 0.02 m |
| 32 | ok | 0.020 | (-7.68, 12.60, -177.50) | `_chain:934 < _bay:1276 < _dress_box_wall:1326` | end a of chain (-7.68, 12.60, -177.50) -> (-7.68, 10.25, -177.50) (2.3 m, sag 0.00); nearest _staple[_bay:1275] at 0.02 m |
| 33 | ok | 0.019 | (-11.85, 12.83, -226.11) | `_chain:934 < _ward:1713 < build:652` | end b of chain (-10.30, 8.30, -228.10) -> (-11.85, 12.83, -226.11) (5.2 m, sag 0.90); nearest Section4/Fu_fu_colossus@(-13.5, 8.0, -224.0) at 0.02 m |
| 34 | ok | 0.017 | (-14.14, 12.91, -224.95) | `_chain:934 < _ward:1713 < build:652` | end b of chain (-16.41, 8.30, -228.31) -> (-14.14, 12.91, -224.95) (6.1 m, sag 0.90); nearest Section4/Fu_fu_colossus@(-13.5, 8.0, -224.0) at 0.02 m |
| 35 | ok | 0.015 | (-11.97, 12.63, -177.41) | `_chain:934 < _bay:1276 < _dress_wall:1305` | end a of chain (-11.97, 12.63, -177.41) -> (-11.91, 8.78, -177.41) (3.8 m, sag 0.00); nearest Section4/Fu_pale at 0.01 m |
| 36 | ok | 0.015 | (-11.91, 8.78, -177.41) | `_chain:934 < _bay:1276 < _dress_wall:1305` | end b of chain (-11.97, 12.63, -177.41) -> (-11.91, 8.78, -177.41) (3.8 m, sag 0.00) hanging end, free by design; nearest Section4/Fu_pale at 0.01 m |
| 37 | ok | 0.010 | (-13.61, 12.47, -220.96) | `_chain:934 < _ward:1713 < build:652` | end b of chain (-13.68, 8.30, -218.80) -> (-13.61, 12.47, -220.96) (4.7 m, sag 0.90); nearest Section4/Fu_fu_colossus@(-13.5, 8.0, -224.0) at 0.01 m |
| 38 | ok | 0.000 | (-10.00, 7.65, -145.00) | `_chain:934 < _winch:1624 < build:651` | end a of chain (-10.00, 7.65, -145.00) -> (-2.00, 12.05, -156.90) (15.0 m, sag 0.12); nearest Section3/Drum at 0.00 m |
| 39 | ok | 0.000 | (-1.45, 12.00, -164.50) | `_chain:934 < _winch:1664 < build:651` | end a of chain (-1.45, 12.00, -164.50) -> (0.30, 12.00, -165.70) (2.1 m, sag 1.40); nearest Section3/Fu_alloy at 0.00 m |
| 40 | ok | 0.000 | (0.30, 12.00, -165.70) | `_chain:934 < _winch:1664 < build:651` | end b of chain (-1.45, 12.00, -164.50) -> (0.30, 12.00, -165.70) (2.1 m, sag 1.40); nearest Section3/Fu_alloy at 0.00 m |
| 41 | ok | 0.000 | (0.43, 12.00, -168.50) | `_chain:934 < _winch:1664 < build:651` | end a of chain (0.43, 12.00, -168.50) -> (0.24, 12.00, -169.70) (1.2 m, sag 1.40); nearest Section3/Fu_alloy at 0.00 m |
| 42 | ok | 0.000 | (0.24, 12.00, -169.70) | `_chain:934 < _winch:1664 < build:651` | end b of chain (0.43, 12.00, -168.50) -> (0.24, 12.00, -169.70) (1.2 m, sag 1.40); nearest Section3/Fu_alloy at 0.00 m |
| 43 | ok | 0.000 | (-0.55, 12.00, -172.50) | `_chain:934 < _winch:1664 < build:651` | end a of chain (-0.55, 12.00, -172.50) -> (-0.66, 12.00, -173.70) (1.2 m, sag 1.40); nearest Section3/Fu_alloy at 0.00 m |
| 44 | ok | 0.000 | (-0.66, 12.00, -173.70) | `_chain:934 < _winch:1664 < build:651` | end b of chain (-0.55, 12.00, -172.50) -> (-0.66, 12.00, -173.70) (1.2 m, sag 1.40); nearest Section3/Fu_alloy at 0.00 m |

Low (off the floor but resting on a neighbour: stacked stones, heaps), not listed: _drywall 34, node 4, _cairn 1, _block 1.

## 4. Props through a wall

Share of a piece's sampled vertices that lie across a standing masonry face (a metre tall or more) from the piece's own middle. A body sat against a wall or a model set into a niche scores here too: look before fixing. `info` = a portcullis in its groove.

| # | severity | share | at (x, y, z) | placed by | finding |
|---|---|---|---|---|---|
| 1 | high | 0.909 | (4.68, 4.93, -77.03) | `Section1/Node3D(tripo_node_a3588b53-8daa-4caa-9634-aae7a409d8ed)@(4.2, 3.0, -78.0)` | node: 30 of 33 sampled points are on the far side of a wall face (Section1/Fu_pale) from its middle |
| 2 | high | 0.812 | (-15.87, 22.55, -245.70) | `Section4/Fu_fu_tower@(-18.0, 8.0, -246.0)` | node: 26 of 32 sampled points are on the far side of a wall face (Far/Fu_pale_far) from its middle |
| 3 | high | 0.545 | (-4.56, 5.28, -79.66) | `Section1/Fu_rubble@(-3.9, 3.0, -78.6)` | node: 18 of 33 sampled points are on the far side of a wall face (Section1/Fu_pale) from its middle |
| 4 | medium | 0.333 | (-4.12, 9.93, -126.26) | `Section2/Fu_banner@(-4.2, 5.9, -125.6)` | node: 11 of 33 sampled points are on the far side of a wall face (Section2/Fu_pale) from its middle |
| 5 | info | 0.353 | (2.90, 10.77, -157.25) | `Section3/Gate_inner@(0.0, 5.5, -157.2)` | node: 12 of 34 sampled points are on the far side of a wall face (Section3/Fu_alloy) from its middle |
| 6 | info | 0.324 | (-2.90, 15.42, -157.15) | `Section3/Gate_inner@(0.0, 10.7, -157.2)` | node: 11 of 34 sampled points are on the far side of a wall face (Section3/Fu_alloy) from its middle |

## 5. Held items

Sampled every 0.1 s after the rig has fitted the hands: the weapon's grip origin to the closed hand's grip point, the shield's grip origin to the left hand's grip point and to the forearm's line (elbow to wrist). One row per fighter per run.

| # | severity | max m | at (x, y, z) | placed by | finding |
|---|---|---|---|---|---|
| 1 | high | 0.619 | (0.21, 8.58, -211.61) | `foe(Foe6) off hand on handle` | mean 0.594, 22 of 22 samples over 0.04 m, worst at t=0.3 in GUARD |
| 2 | high | 0.618 | (0.21, 8.58, -211.61) | `foe(Foe6) off hand on handle` | mean 0.585, 16 of 16 samples over 0.04 m, worst at t=0.3 in GUARD |
| 3 | high | 0.569 | (-0.20, 9.49, -211.68) | `foe(Foe6) weapon_r in hand` | mean 0.537, 16 of 16 samples over 0.04 m, worst at t=0.1 in GUARD |
| 4 | high | 0.568 | (-0.21, 9.49, -211.68) | `foe(Foe6) weapon_r in hand` | mean 0.540, 22 of 22 samples over 0.04 m, worst at t=0.1 in GUARD |
| 5 | high | 0.143 | (-0.24, 0.92, 1.02) | `knight(wayfarer) shield grip to forearm line (on arm)` | mean 0.104, 251 of 251 samples over 0.04 m, worst at t=2.6 in FOLLOW |
| 6 | high | 0.113 | (-0.45, 7.16, -183.75) | `knight(wayfarer) shield grip to forearm line (on arm)` | mean 0.103, 61 of 61 samples over 0.04 m, worst at t=0.1 in GUARD/walk |
| 7 | high | 0.103 | (-0.33, 3.98, -92.10) | `knight(wayfarer) shield grip to forearm line (on arm)` | mean 0.103, 61 of 61 samples over 0.04 m, worst at t=0.3 in GUARD/walk |
| 8 | high | 0.103 | (-0.29, 6.26, -141.09) | `knight(wayfarer) shield grip to forearm line (on arm)` | mean 0.103, 61 of 61 samples over 0.04 m, worst at t=0.3 in GUARD/walk |
| 9 | medium | 0.049 | (-0.24, 0.92, 1.02) | `knight(wayfarer) shield grip to hand (on arm)` | mean 0.004, 1 of 251 samples over 0.04 m, worst at t=2.6 in FOLLOW; the hand is on average at (0.000, 0.000, -0.002) in the shield's own axes (x elbow to hand, y up the board, -z its face) |
| 10 | info | 0.000 | (-0.71, 0.16, -4.25) | `foe(@Node3D@115) weapon_r sheathed/dead` | mean 0.000, 0 of 96 samples over 0.04 m, worst at t=18.3 in DEAD |
| 11 | ok | 0.013 | (-0.45, 7.16, -183.75) | `knight(wayfarer) shield grip to hand (on arm)` | mean 0.005, 0 of 61 samples over 0.04 m, worst at t=0.1 in GUARD/walk; the hand is on average at (0.001, 0.000, -0.004) in the shield's own axes (x elbow to hand, y up the board, -z its face) |
| 12 | ok | 0.006 | (-0.33, 3.98, -92.09) | `knight(wayfarer) shield grip to hand (on arm)` | mean 0.005, 0 of 61 samples over 0.04 m, worst at t=0.3 in GUARD/walk; the hand is on average at (0.001, -0.000, -0.004) in the shield's own axes (x elbow to hand, y up the board, -z its face) |
| 13 | ok | 0.006 | (-0.25, 6.52, -141.26) | `knight(wayfarer) shield grip to hand (on arm)` | mean 0.005, 0 of 61 samples over 0.04 m, worst at t=1.7 in GUARD; the hand is on average at (0.001, -0.000, -0.004) in the shield's own axes (x elbow to hand, y up the board, -z its face) |
| 14 | ok | 0.000 | (14.11, 3.64, -91.64) | `foe(Foe1) weapon_r in hand` | mean 0.000, 0 of 9 samples over 0.04 m, worst at t=3.1 in GUARD |
| 15 | ok | 0.000 | (-4.82, 5.41, -123.59) | `foe(Foe2) weapon_r in hand` | mean 0.000, 0 of 24 samples over 0.04 m, worst at t=1.2 in GUARD |
| 16 | ok | 0.000 | (0.01, 7.23, -166.82) | `foe(Foe4) weapon_r in hand` | mean 0.000, 0 of 25 samples over 0.04 m, worst at t=0.1 in GUARD/walk |
| 17 | ok | 0.000 | (0.03, 4.30, -91.71) | `knight(wayfarer) weapon_r in hand` | mean 0.000, 0 of 61 samples over 0.04 m, worst at t=3.5 in GUARD |
| 18 | ok | 0.000 | (0.01, 7.23, -166.82) | `foe(Foe4) weapon_r in hand` | mean 0.000, 0 of 22 samples over 0.04 m, worst at t=0.1 in GUARD/walk |
| 19 | ok | 0.000 | (-0.22, 6.60, -140.82) | `knight(wayfarer) weapon_r in hand` | mean 0.000, 0 of 61 samples over 0.04 m, worst at t=3.5 in GUARD |
| 20 | ok | 0.000 | (-0.23, 7.30, -183.83) | `knight(wayfarer) weapon_r in hand` | mean 0.000, 0 of 61 samples over 0.04 m, worst at t=3.0 in GUARD |
| 21 | ok | 0.000 | (0.69, 1.38, 0.09) | `knight(wayfarer) weapon_r in hand` | mean 0.000, 0 of 251 samples over 0.04 m, worst at t=10.3 in STRIKE/cut |
| 22 | ok | 0.000 | (-0.25, 1.29, -0.35) | `foe(@Node3D@115) weapon_r in hand` | mean 0.000, 0 of 155 samples over 0.04 m, worst at t=7.0 in RECOVER/cut |

