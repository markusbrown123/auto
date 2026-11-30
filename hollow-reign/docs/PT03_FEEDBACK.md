# Phone Test 03: owner's review feedback (2026-11-29) and the checklist made from it

Source: the review page (https://claude.ai/artifact/QNhB3wHSBDaa7XjGJ2VRJg, db collection `review`), 17 of 18
sections answered (14 "Story revelations" left blank). Verdicts: 0 approved, 9 minor (2, 5, 6, 11, 12, 15, 16, 17,
18), 8 major (1, 3, 4, 7, 8, 9, 10, 13). The owner's words are quoted per section at the end.

Status key: [ ] open · [~] in progress · [x] done and verified · [$] needs the owner's spending approval ·
[?] needs the owner's creative decision.

## W1. Walking and locomotion (sections 3, 5, 8, 9, 18: "walking slow, not purposeful", "clipping", "not smooth")
- [ ] Walk speed on the road and in scenes: faster, purposeful (a brisk march; the road walk is the most-seen
      animation in the game). Hold to jog/run on the road; scenes keep their own pace but no dawdling.
- [ ] Feet: no sliding, no sinking into the ground (Generation I hall, the chamber), smooth starts and stops.
- [ ] Passing through doorways without clipping (leaving the chamber, the gate passage).
- [ ] All walking in cinematics re-checked (Generation I, the awakening, the heir's return).

## W2. Opening, title and menus (sections 1, 2)
- [x] The knight on the title faces the player, not away. (TitleScreen.FACE; still: scratchpad pres/title)
- [ ] A memorable sound on the launch card / logo (an original short signature sting), and less wind under the menu.
- [x] A cleaner, more visual start with less text: begin the journey first (the prologue), and ask for body and name
      later, when the heir is introduced. Done (owner confirmed): New Legacy goes straight to the story; who wakes and
      the name are asked over the cradle, the blade at the holder (Awakening hosts CharacterSelect; `heir_pending`).
      Generation I's knight is fixed (a man), whoever the heir is. Left: src/dev/slice_bot.gd still looks for the old
      character select on the menu.
- [~] Character and sword selection: a bigger, clearer sword; the camera moves in on the knight and the blade when
      the sword changes; a premium, store-screenshot look. In the chamber: the blade itself stands lit in the holder
      with the knight beside it, the camera goes in on a change; the column of words is short. For the owner's eye.

## W3. Story clarity (section 4; section 13 "why is he talking to someone dead on the floor")
- [~] Generation I's end: why the first knight sits down at the Monarch's feet, and why the story then jumps 24
      years: make both read on screen (staging, and a narration line or two that ties the jump to the heir growing
      up into the armour). Restaged: the answer is given standing, the sword is driven into the block, the knight
      kneels to it and the light passes to the cradle; the years are told over the fortress changing. Four narrator
      lines are text only until recorded [$]: gen1_kneel_01/02, gen1_years_01/02.
- [ ] The Ashen Sentinel speaking to a dead body at his meeting: restage so who he talks to (and why) is clear.

## W4. Voices (sections 3, 4, 7) — new recordings need approval [$]
- [ ] Narrator: "too much echo": remaster from the clean masters with a dry, close room (no cost).
- [$] The Witness: a lighter, original synthetic voice (male or female) with a subtle machine processing, instead of
      the current accented voice. (Not an imitation of any existing game character.) Audition first.
- [$] The female knight: a stronger, commanding delivery ("not intimidating, not like a boss"). Audition first.
- [ ] The Monarch's grunts in the fight: replace with better efforts (the owner's packs, docs/sfx_picks_3.tsv, or
      re-cut takes; no cost).

## W5. Sound (sections 1, 3, 8, 10, 17)
- [ ] Clipping in the Generation I narration/fight mix: find and fix (limiter and levels).
- [ ] Door unlocking in the chamber: a visual effect (the seals releasing) and a proper mechanism sound.
- [ ] Enemies announce themselves before a fight: a grunt, taunt or roar at each entrance.
- [ ] Death and retry: a better defeat sound (the new defeat sting is in) and some life in the background.
- [ ] Waiting on the Mac: the owner's command for the pack cuts (stagger, finisher, death, bell, roar, breaths,
      efforts, pain).

## W6. Combat look (sections 10, 13)
- [ ] The Gate Colossus's sword: wrong size for him and held badly: fix scale and grip.
- [ ] The quick-tap flurry: should look like real sword work (hands on the hilt, blade lines), and parries should read
      as parries.
- [ ] (already in progress) shield grip, two-handed foes' off hand, dodged blows through air, the Witness behind foes.

## W7. Interactions (sections 6, 11)
- [ ] The sword pickup: a cleaner reach, grip and lift (in progress: the carry afterwards).
- [ ] Winch, chest and shrine: better animation of the hands and body on the mechanism; an option to speed through
      interactions already seen (hold to hurry).

## W8. Shop and Orren (sections 15, 16)
- [x] First visit: see Orren in his workshop first (a short walk-in), then the shop screen. (ShopScreen._walk_in: the
      room wide, then over the knight's shoulder to Orren on his first line, then the counter; a tap goes on.)
- [~] A clearer item view: larger previews, the camera moving in on the piece being looked at. (The row's pieces are
      drawn larger; the camera goes to the slot of the piece in the middle once the row is moved.)
- [~] The shop's background behind the knight: as good as the knight (lighting, set dressing). (The room's flags run
      under the knight, a cold window with a shaft against the warm forge, a lantern over the anvil.) For the owner's eye.

## W9. Environment (section 9)
- [~] Floating chains and props: the automated check is at 0 high / 0 medium for chains, standing props and hung pieces (9ad6a50, 4528003); 3 high + 1 medium "through a wall" left, all models set into masonry by design. Re-check by eye in the QC stills.

## Owner's notes, verbatim
1 (major): why is he facing away from us at the start, should be a sound for the loading screen memorable like clash of clans, reduce wind, make it a lot more visual appealing start and maybe less text to start, maybe a start journey before inputting all this text, more clean
2 (minor): the sword can be bigger and more clear and maybe when we're changing the sword we zoom in on character for sword, more aaa game style or like original screenshots from infinity blade store
3 (major): sound is clipping, voice sounds bad, too much echo, feet are clipping through the ground, not walking smooth, maybe hold for speed up or something without changing audio pitch speed
4 (major): the voice of this girl is very bad not intimidating or good sounding like a boss, grunts from monarch is weird and doesn't sound good, doesn't make sense why she just sits down there, no story, doesn't make sense, why is it 20 years in future, for no reason make it make sense
5 (minor): walking is clipping through sometimes not clean
6 (minor): sword picking up can look better and not animated bad
7 (major): i think his voice should be more like the robot effect from destiny with, like a light male or light female voice not the irish
8 (major): better effect for unlocking the doors with maybe a sound, better sound effects, leaving is not smooth we just clip through not good looking, we walk really slow also, annoying
9 (major): chains are floating not clean, walking is not purposeful and way to slow
10 (major): enemy doesn't do a grunt or anything we just start fighting, big guys sword is too big or weird looking for him and animations holding don't look right
11 (minor): better animations and maybe speed up option
12 (minor): not bad
13 (major): the tap fast feature needs to look better animation like holding swords and actually parrying, also why is he talking to someone dead on floor
15 (minor): should be a visual first to see him walkthrough first and then we see the visual to change and edit, more clear visual screen of items and zoom in for area
16 (minor): character looks good and clean, background doesn't
17 (minor): more animation or life in background, maybe better sound for it
18 (minor): fix walking animations all of it from all past responses
