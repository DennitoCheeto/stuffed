# History

The work log and playtest notes up to 2026-11-29, as they were in `docs/status.md`.
Not needed for daily work.

_Last updated: 2026-11-27 (**spec 11 done**: Evo-4 #382 merged (PR #388: evolution_how hint, MVP test, sweeps, benchmark +3 draw calls after baking the HUD evolved-slot frame); all 4 Evo tickets merged, playtest P-43/P-44 waits for the PO; earlier: spec 11 approved (PO merged PR #378); Evo-1 #379 Cat's Cradle + Bowling Buttons merged (PR #383); Evo-2 #380 Comfy Cloud + Hopscotch Mortar merged (PR #384); Evo-3 #381 Lasso Lash + Unzipper merged (PR #386); 2026-11-26: #333 spec 11 "Every weapon evolves" drafted: research `docs/research/05-evolution-research.md`, spec PR waits for the PO (AC-120 … AC-129, P-43/P-44); #332 loadout view done: #373 town page (corkboard by the door + "My loadout" in the Esc menu): merged (PR #376); 2026-11-25: spec 04b approved (PO merged PR #368, yes to both open questions); #372 run page: merged (PR #374); flaky Patch Vest icon fixed (#370, PR #371); earlier 2026-11-23: #331 gear off the heroes: PO picked option C after two look rounds on the real puppets; spec 09 change PR #366 merged by the PO, ticket 11 = PR for #331; milestone **Playtest fixes (Nov 2026)**: #340 toy / elite callouts (PR #361), #341 real banana peels (PR #362), #342 smoother gift box (PR #363); earlier 2026-11-22: #338 Banane photo sharp (PR #358), #339 hit area ring (PR #359), #336 Space no longer dashes after the gift box (PR #355), #337 longer banners (PR #356), CI split into 4 parallel jobs (PR #354, longest ~11 min); earlier: #323 (PR #353), #324 (PR #335), #325 (#343), #326 music (#345), #327 boss slips (#346), #328 Raincoat puddle (#349), #329 Stuffing Cloud (#348), #330 dash display (#350); next: PO approves spec 11, then issues + tickets 1-4; P-22 … P-37 answers still open. **M6 done**: all 13 tickets merged (M6-13 = PR #351), worktree `Game-m6` removed 2026-11-22; M6 playtest P-38 … P-41 waits for the PO)_

## Where we are

| Milestone | State |
|-----------|-------|
| Research | ✅ `docs/research/01-bullet-heaven-market-research.md`, `02-game-ui-research.md` (UI, 2026-10-24), `03-town-and-bedroom-look-research.md` (2026-10-25) |
| Vision | ✅ approved 2026-10-21 (`docs/specs/00-product-vision.md`) |
| Art direction | ✅ felt style "B — Soft", puppet animation (`docs/art/`) |
| M0 Factory setup | ✅ done (PR #1) |
| M1 Core run | ✅ accepted 2026-10-21 (PRs #17–#29; playtest P-1 … P-6 passed, 144 fps on the PO's PC) |
| M2 Build variety | ✅ accepted 2026-10-24 (played with M3): all 19 tickets merged (PRs #47–#49, #51–#55, #57, #58, #60, #61, #63, #67, #69, #77, #78, #80, #81); + spec 02b floor pickups approved (#83): M2-20 (PR #88), M2-21 (PR #89) and M2-22 (PR #90) merged |
| M3.5 UI and juice | ✅ accepted 2026-10-25: spec 04 (PR #123), M3.5-01 … 08 (PRs #133, #137, #138, #140, #141, #143, #149, #150) + PO fixes #136, #146, #152, #154, #156 (late-game hitches), #158 |
| M3.6 Sunny patchwork | 🚧 spec 05 approved 2026-10-25 (PR #160; AC-58 … AC-65, P-22 … P-25); milestone M3.6, issues #162–#170 (M3.6-01 … 09); M3.6-01 world palette (#162): merged (PR #171); hero clarity #172 (part 1): merged (PR #173, floors calmer #174); M3.6-02 art kit + Lucky Jar + Armory (#163): merged (PR #175); M3.6-03 other four buildings + fort + Scrapbook stand (#164): merged (PR #179); M3.6-04 town ground + compact layout (#165): merged (PR #181); M3.6-05 town text (#166): merged (PR #188); spec update #186 merged by the PO; M3.6-10 Party Shop + Hospital redraw (#187): merged (PR #190); M3.6-06 town life (#167): merged (PR #192); M3.6-07 Bedroom floor and room (#168): merged (PR #193); M3.6-08 Bedroom zones (#169): merged (PR #195); M3.6-09 perf check (#170): merged (PR #197), all 10 M3.6 tickets merged |
| M3.7 Building tricks | 🚧 spec 06 approved 2026-10-27 (PR #199; AC-66 … AC-73, P-26 … P-28); issues #200–#209 (M3.7-01 … 10); M3.7-01 trick data + save v4 (#200): merged (PR #210); M3.7-02 Tricks panel (#201): merged (PR #212); M3.7-03 trick runtime (#202): merged (PR #214); M3.7-04 Armory tricks (#203): merged (PR #216); M3.7-05 Lucky Jar tricks (#204): merged (PR #218); M3.7-06 Watchtower tricks (#205): merged (PR #219); M3.7-07 Snack Bar tricks (#206): merged (PR #221); M3.7-08 Party Shop tricks (#207): merged (PR #222); M3.7-09 Plush Hospital tricks (#208): merged; M3.7-10 readability + prices (#209): merged, all 10 M3.7 tickets merged |
| M4 Night siege | 🚧 spec 07 approved 2026-11-16 (PR #226; AC-74 … AC-84, P-29 … P-31); milestone M4, issues #228–#236 (M4-01 … 09); M4-01 siege data + save v5 + moon calendar (#228): merged (PR #237); M4-02 siege flow (#229): merged (PR #238); M4-03 zombie targeting + building health + Lucky Jar bait (#230): merged (PR #239); M4-04 turrets: Armory + Watchtower (#231): merged (PR #240); M4-05 Snack Bar heal ring + Party Shop confetti trap (#232): merged (PR #241); M4-06 plushies help + Plush Hospital revive (#233): merged (PR #242); M4-07 after the siege: reward, damage, repair, end screen (#234): merged (PR #244); M4-08 siege HUD, tricks, co-op, run log (#235): merged (PR #245); M4-09 readability + perf (#236): merged (PR #246), all 9 M4 tickets merged; **acceptance playtest (P-22 … P-31) waiting for the PO** |
| M5 Plushie heroes | ✅ built (playtest pending). PO decision 2026-11-18: M5 next (before M4.5 equipment). Research `docs/research/04-hero-variety-research.md`; spec 08 approved (PO merged PR #249; `docs/specs/08-playable-plushies.md`, AC-85 … AC-94, P-32 … P-34); milestone M5, issues #250–#258 (M5-01 … 09); M5-01 hero data + save v6 + unlock + dev menu (#250): merged (PR #259); M5-02 hero puppets (#251): merged (PR #260); M5-03 Wardrobe + hero picker (#252): merged (PR #261); M5-04 Pip: Snowball Toss + Chilly Hug (#253): merged (PR #263); M5-05 Böbö: Paw Swat + Bear Hug (#254): merged (PR #264); M5-06 BamBam (#255): merged (PR #265); M5-07 Robbar (#256): merged (PR #266); M5-08 co-op heroes (#257): merged (PR #267); M5-09 readability (#258): merged (PR #268). **All 9 M5 tickets merged; acceptance playtest (P-32 … P-34) goes into the big batch** |
| M4.5 Equipment | 🚧 spec 09 approved 2026-11-19 (PO merged PR #270; incl. PO request: hide gear per slot) (`docs/specs/09-sewn-on-gear.md`, AC-95 … AC-104, P-35 … P-37): 9 pieces (3 Head / 3 Body / 3 Charm), patterns from building Lv 2 + Big Ted / King / elites, new 7th building Sewing Workshop, gear owned by the town and worn per player. Milestone M4.5, issues #271–#280 (M4.5-01 … 10). M4.5-01 gear data + save v7 + rules + dev menu (#271): merged (PR #297). M4.5-02 patterns (#272): merged (PR #301). M4.5-03 Sewing Workshop (#273): merged (PR #305). M4.5-04 sewing table (#274): merged (PR #306). M4.5-05 gear on the hero + hide toggles (#275): merged (PR #308). M4.5-06 head pieces (#276): merged (PR #310). M4.5-07 body pieces (#277): merged (PR #313). M4.5-08 charm pieces (#278): merged (PR #314). M4.5-09 co-op wearing, Scrapbook Gear tab, end screen tags, run log (#279): merged (PR #318). M4.5-10 readability + perf + prices (#280): merged (PR #319). **All 10 M4.5 tickets merged; playtest P-35 … P-37 is in the big batch (PO 2026-11-20: playtest next). M6-10/11 (hints, save bump) can start now** |
| M3 Town | ✅ accepted 2026-10-24: spec 03 approved (PR #91); issues #92–#103; M3-01 save system (PR #105), M3-02 town + flow (PR #106), M3-03 materials (PR #107), M3-04 Way Home portal (PR #109), M3-05 rebuilding (PR #110), M3-06 Toy Box Armory (PR #114), M3-07 Lucky Jar + Watchtower + Snack Bar (PR #115), M3-08 Party Shop (PR #116), M3-09 rescue in the run (PR #117), M3-10 Plush Hospital + plushies in town (PR #118), M3-11 Scrapbook (PR #119), M3-12 co-op in town + dev menu + sounds (PR #120) |
| M6 Look & feel | ✅ built (playtest pending; was a parallel chat in worktree `../Game-m6`, removed 2026-11-22). PO answers 2026-11-19: evolution wow pass, sound + music, options + key rebinding, first-time hints in; small art polish only; night look + interiors stay parked. Spec 10 approved (PO merged PR #282; `docs/specs/10-look-and-feel.md`, AC-105 … AC-116, P-38 … P-41). Milestone M6, issues #283–#295 (M6-01 … 13). M6-01 … 09 don't touch the save: build them alongside M4.5; M6-10/11 (hints, save bump) wait until M4.5 is merged. M6-01 Settings tabs + Screen options (#283): merged (PR #298). M6-02 Readability options (#284): merged (PR #299). M6-03 Key rebinding + key hints (#285): merged (PR #302). M6-04 Music sequencer (#286): merged (PR #303). M6-05 Sound pass (#287): merged (PR #304). M6-06 Evolution moment (#288): merged (PR #311). M6-07 Banana Split peel trail + Sewing Storm stitch-up (#289): merged (PR #315). M6-08 Pincushion Volley chain pins + Yarn Bomb tangle (#290): merged. M6-09 Snow Day + Bear Slam (#291): merged (PR #320). M6-12 low-health warning (#294): merged (PR #322; the playtest nitpicks are handled as issues #323-#333). M6-10 run hints + save v8 (#292): merged (PR #344). M6-11 town hints (#293): merged (PR #347). M6-13 MVP check (#295): merged (PR #351). **All 13 M6 tickets merged; playtest P-38 … P-41 by the PO** |

## Next step

- **2026-11-19: spec 09 Sewn-on gear approved** (PR #270), milestone M4.5, issues #271–#280: build M4.5-01 … 10 in order
  (1-2 tickets per chat). Playtest batch (P-22 … P-34) still waits for the PO.
- **2026-11-18: M5 done** (heroes Pip, Böbö, BamBam, Robbar playable; Wardrobe; co-op-ready picking; clarity
  ladder #172 part 2). Playtest batch now covers M3.6, M3.7, M4 and M5 (P-22 … P-34). Next per vision: M4.5
  equipment (parked by the PO for M5) or another milestone: ask the PO. Co-op joining stays at M7 (PO 2026-11-18).
- **M2 + M3 accepted** (PO, 2026-10-24: "very good progress"). End-screen buttons fell off the screen: fixed (#121).
- PO-approved order: (1) **spec 04 UI and juice** (one themed menu style, juicy buttons, new end screen with
  per-weapon damage/kills/DPS + "Star of the run" + run titles; screens always fit 1920×1080 and 16:10). Input:
  `docs/research/02-game-ui-research.md` and the mockup canvas with looks A Sewing box / B Scrapbook / C Toy-box
  arcade (https://claude.ai/artifact/JGFf3Co4vVR6emnQvs4Q4q). PO picked **a mix of A + B** ("Stitched
  Scrapbook": A's felt patches/sewn buttons as structure, B's tilt/tape/hand-written/photos/stickers as life; mockup
  "Mix" on the canvas). **Spec 04 approved** (PR #123; `docs/specs/04-ui-and-juice.md`, AC-49 … AC-57,
  P-18 … P-21). Milestone **M3.5 — UI and juice**, issues **#124–#131** (M3.5-01 … 08). M3.5-01 style
  foundation (#124): merged (PR #133). PO feedback #135 (Settings from fort + title): merged (PR #136). M3.5-03 weapon
  stats (#126): merged (PR #137). M3.5-02 fit check (#125): merged (PR #138). M3.5-04 end screen (#127): merged (PR #140). M3.5-05 run titles (#128): merged (PR #141). M3.5-06 title, pause, settings (#129): merged (PR #143).
  M3.5-07 level-up, gift box, goal screen (#130): merged (PR #149). M3.5-08 town cards, Scrapbook, HUD (#131): PR #150.
  The repo is **public** since 2026-10-24 (free Actions minutes ran out while private; public = unlimited).
  **M3.5 accepted 2026-10-25** (PO: "Ill trust you. M3.5 accepted"; didn't replay the final card lift / lag fix).
  If the PO still notices late-game stutter, profile their exact weapons next (see Gotchas: Crowd deaths).
  **Next: (2) spec 05** below — research + draft a spec PR (the PO approves specs).
  Spec 05 (2026-10-25): research `docs/research/03-town-and-bedroom-look-research.md` (branch
  `docs/spec-05-town-bedroom-look`), look canvas https://claude.ai/artifact/WzwePbqRnbNVD5EcRx3vic (today's screenshots +
  A Sunny Saturday / B Night-light glow / C Sewn diorama, town + Bedroom each). PO: **mix A + C**, wants "moooore
  details and cooler"; B "too dark" but maybe a night variant for a later level (parked). Round 2 on the canvas
  ("Sunny patchwork": detailed town + Bedroom, building growth ruin → Lv 3, Bedroom map with zones).
  PO OK'd the Mix but buildings "a bit too round", wants more texture/detail → round 3 board "Building style"
  (S1 Felt cut-out / S2 Built toy / **S3 Stitched toy box**, proposed). **Spec 05 drafted**
  (`docs/specs/05-town-and-bedroom-look.md`, AC-58 … AC-65, P-22 … P-25, milestone M3.6 Sunny patchwork) in the
  spec PR #160. PO picked **S3 with cleaner borders** (one even ~2 px outline, seams inside the edges; board
  "Picked: S3, clean borders"), "besides that i love it". **Spec 05 approved** (PO merged #160, 2026-10-25). Milestone M3.6 + issues #162–#170 created. M3.6-01 world palette + felt grain (#162): merged (PR #171). PO: floor "looks nice" but the hero blended in → #172: Banane got the zombies' outline + a coloured ring under each hero (part 1, PR open). #172 part 2 (whole-screen clarity ladder: enemies > hero > own shots > pickups) still open; the benchmark frame shows own pins can bury the hero.
  M3.6-02 building art kit + Lucky Jar and Armory (#163): merged (PR #175).
  M3.6-03 the other four buildings + fort + Scrapbook stand (#164): merged (PR #179).
  M3.6-04 town ground: quilt, tape measure, thread paths, compact layout, props (#165): merged (PR #181).
  M3.6-05 town text (#166): merged (PR #188).
  M3.6-10 redraw: Party Shop = gift-box shop, Plush Hospital = dollhouse (#187): merged (PR #190).
  M3.6-06 town life: plushie spots, flutter, sparkles, paper plane (#167): merged (PR #192).
  M3.6-07 Bedroom floor and room: floorboards, patchwork rug, top wall + 2 windows, sunbeams, vignette (#168): merged (PR #193).
  M3.6-08 Bedroom zones: bed's shadow, block city, crayon corner, sewing corner, train loop (#169): merged (PR #195).
  M3.6-09 perf check (#170): merged (PR #197). Benchmark: before M3.6 ~8.4 fps / 833 draw calls, after ~12.9 fps /
  319 (AC-65 ✅). Floorboards are now tiles.
  **Next: M3.6 acceptance playtest (P-22 … P-25) by the PO (2026-10-27: "didn't test yet, let's continue").**
  **Spec 06 Building tricks (skill tree) approved** (PO merged PR #199, 2026-10-27;
  `docs/specs/06-building-tricks.md`, AC-66 … AC-73, P-26 … P-28). Each building = a branch of 3 tricks, mostly new
  mechanics, 18 in total. Milestone **M3.7 — Building tricks**, issues **#200–#209** (M3.7-01 … 10).
  M3.7-01 trick data + save v4 + buying rules + dev menu (#200): merged (PR #210). M3.7-02 Tricks panel (#201): merged (PR #212). The panel opens with **T** (not E as the spec says: E
  still builds/upgrades); PO to confirm. M3.7-03 trick runtime (#202): merged (PR #214). M3.7-04 Armory tricks (#203): merged (PR #216). M3.7-05 Lucky Jar tricks (#204): merged (PR #218). M3.7-06 Watchtower tricks (#205): merged (PR #219). M3.7-07 Snack Bar tricks (#206): merged (PR #221). M3.7-08 Party Shop tricks (#207): merged (PR #222). M3.7-09 Plush Hospital tricks (#208): merged. M3.7-10 readability + prices (#209): merged (prices kept at the first guess, ~11.1k coins; tune after the playtest). M3.6 + M3.7 playtests **postponed by the PO** (2026-11-16: "didnt play anything, lets just do more implementation ... i will do it then when we have more"): batch them with M4. **Spec 07 Night siege approved** (PO merged PR #226, 2026-11-16; `docs/specs/07-night-siege.md`, AC-74 … AC-84, P-29 … P-31). Milestone **M4 — Night siege**, issues **#228–#236** (M4-01 … 09). M4-01 siege data + save v5 + moon calendar + dev menu (#228): merged (PR #237). M4-02 siege flow (#229): merged (PR #238). M4-03 zombie targeting + building health + Lucky Jar bait (#230): merged (PR #239). M4-04 turrets: Toy Box Armory + Watchtower (#231): merged (PR #240). M4-05 Snack Bar healing ring + Party Shop confetti trap (#232): merged (PR #241). M4-06 plushies help + Plush Hospital revive (#233): merged (PR #242). M4-07 after the siege (#234): merged (PR #244). M4-08 siege HUD, tricks in the siege, co-op, run log (#235): merged (PR #245). M4-09 readability + performance check (#236): merged (PR #246). **All M4 tickets merged. Next: the PO plays the batched acceptance playtest (M3.6 P-22 … P-25, M3.7 P-26 … P-28, M4 P-29 … P-31) with the "latest" build (2026-11-18 steps in the chat); record the results here and fix what comes up.** **PO (2026-11-18): "continue more before i playtest", wants a big batch to test.** #147 (plushie looks + walk): merged (PR #248). **PO (2026-11-18): next feature = M5 playable plushies; all acceptance playtests (M3.6, M3.7, M4 and onwards) postponed to one big batch later, keep building.** Spec 08 PO answers: the four hero kits (Pip slows, Böbö tanks, BamBam heals, Robbar slides), pick at a **Wardrobe** next to the fort (swapped-out heroes, Banane too, become town members), hero's own weapon by default (Armory picker can override), one of each hero in co-op, new weapons join everyone's cards once their hero is unlocked, **unlock when freed in the Bedroom**. Build M5-01 … 09 in order. Still approved and open: #172 part 2 (clarity ladder): between M5 tickets.
  **PO direction (2026-10-27): features first, polish later.** Fewer look rounds / option boards; ship
  "good enough" art and batch nitpicks for a later iteration pass. After M3.6: skill / progress tree spec, M4 siege.
  Speedy Stitcher = "King beaten before 9:00": PO OK (2026-10-25).
  (2) Spec 05 town + Bedroom visual pass ("still not too appealing", "a tiny bit
  dark"). (3) Evolution
  "wow" pass (new behaviour + bigger moment per evolution). (4) Skill / progress tree spec, then M4 night siege.
- **PO decision (2026-10-24): rescued plushies become playable heroes in M5** (Pip, Böbö, BamBam, Robbar; rescue
  = unlock). Goes into the M5 spec. Böbö still has no photo (drawn as the classic IKEA bear).
- PO feedback (2026-10-24): rough felt edges fixed (#145, PR #146). Plushies: Robbar needs work, Böbö should look
  like the IKEA bear, all need a walking animation like Banane → issue #147 (PO: **own ticket after M3.5**. Böbö "a bit more
  chonky", Robbar's "face looks a bit weird"). Photos are in #147's comments (Robbar = chubby round seal plush,
  Böbö = IKEA Djungelskog bear); look notes in the issue. GitHub serves one as AVIF: convert with PowerShell WPF
  `BitmapDecoder` → PNG to view it.
- PO idea (2026-10-26): **use the buildings differently, as a skill tree for upgrades** ("might be more fun, we can add
  cooler stuff that also makes the player more powerful"). Fold into the planned skill / progress tree spec (step 4
  in the order above): ask then how buildings and the tree fit together.
- PO feedback after M3.6-04 (2026-10-26): town "better". Banane's outline looked pixelated + Armory weapon rack
  messy → #183. Party Shop should be "a real shop", Plush Hospital not a tissue box → #184 (options P1-P3 /
  H1-H3 on the look canvas, round 4). PO picked **Party Shop = P3 gift-box stack + P1 shopfront** ("I like that it
  looks like a shop") and **Hospital = H2 dollhouse**; canvas board "Picked: Party Shop P3 + P1, Plush Hospital H2";
  spec PR #186 (PO merges), redraw ticket #187.
- PO idea (2026-10-24, "idk"): **walk into the buildings** (interiors). Park it; ask again when the town visual
  pass or the siege is specced.
- Economy (M3-05/PR #113): cheapest rebuild 200 coins, all 6 at level 3 ≈ 17k coins.

## Playtest notes (big batch, 2026-11-21, first round)

- Free-form feedback + screenshots, no P-22 … P-37 yes/no yet (ask again after the fixes).
- Liked: Banana Split evolution "really cool", sewing table "really nice!!!".
- Bugs, milestone "Playtest fixes (Nov 2026)": #323 XP buttons look like rug buttons, #324 town card off the
  bottom of the screen, #325 sewing table changes size on "Hide all" + panels need a close X, #326 two music
  tracks at once (King fight?), #327 Banana Split near-perma-slips bosses + odd slip-in-attack animation,
  #328 Raincoat puddle looks odd, #329 Stuffing Cloud too short (Piggy's death cloud always hits you),
  #330 dash readiness invisible (one dash, 1.5 s cooldown; only a thin ring today).
- PO decisions: #331 gear "glued on top" → look board → **option C: no gear on the heroes** (2026-11-23,
  spec 09 §7 changed, PR #366). "Not visible in a run" was most likely "Hide all" (now gone). #332 loadout view in the **pause menu and in town** (short spec addendum).
  #333 **every weapon gets an evolution** (6 more: Bouncy Yarn Ball, Button Shotgun, Stuffing Cloud, Thimble
  Mortar, Thread Whip, Zipper Ray): own spec later.
- Second player (PO's GF, 2026-11-21), same milestone: #336 Space on the gift screen also dashes, #337 "New
  pattern" banner too short, #338 Banane's sewing-table photo grey/blurry, #339 Banane's head can't be hit,
  #340 floor toy drop + elite arrival need a short text ("A toy appeared!"), #341 Banana Split peel = real
  banana, #342 gift box opening stiff. Extra hint `evolution_how` on #292: **PO OK** (add to spec 10 §6 via a
  small spec PR). #339 hitbox: **PO picked A** (keep the
  small area, make it clearly visible; maybe together with the dash display #330).
- Fixes 2026-11-21 (tell the PO what to re-check): #326 no double start was found in code; the King's
  death stacked boss → run → endless crossfades plus a loud goal stinger. Now the boss track fades to
  silence (`MusicPlayer.SILENCE`), the fanfare plays alone, stingers duck the music (`stinger_duck`).
  If the PO still hears two tracks, ask exactly when. #327 bosses: `BossDef.stun_guard_seconds` (4 s) +
  no stun mid-pattern (all stuns). #329 cloud area 120-160 (was 55-85), damage 4 at Lv 1-2: a clear
  buff, tune `area` down if too strong (not under ~115). #330 HUD `DashPatch` + pip under each hero's bar.
- Fixes 2026-11-23 (PO to re-check): #340 "A toy appeared!" / "A big one is here!" + short elite
  arrow, #341 bananas + classic floor peel, #342 box squash/pop, cards fly out of the box.

## Playtest notes (M3.5, 2026-10-24, first look)

- "Looks really nice", "It feels amazing!!!! i like all that alot. menus feel good" (P-18 / P-19 positive).
- Level-up cards: the PO likes the lift; the problem was card 1 staying raised by keyboard focus while the mouse
  was elsewhere ("different height" = sits higher). Now: the mouse moves the choice, the chosen card lifts + gold
  ring, never grows (#151, #153, #157).
- 2026-10-25: end screen good (P-20 ✅), zombies readable (P-21 ✅). "Endless +4 min feels reaaally laggy when many
  die at once, fps 144": hitches from mass deaths + unlimited hit-stops → fixed (#155, PR #156).
  After #155: ask the PO to replay endless; if still laggy, profile their exact build (weapons) next.

## Playtest notes (M2 + M3, 2026-10-24)

- Town still doesn't look very appealing → spec 05. Evolved weapons could be more exciting → evolution pass.
- "We REALLY need to work on the UI": basic, not fun. End screen "really bad": wants weapons with stats
  (damage done), buttons slipped out of the viewport → spec 04 (+ fix #121).

## Playtest notes (M2, first round)

- "Looking really good", "I enjoy this a lot".
- Gift box: the moment closes by itself, hard to see what you got, no confirmation → spec 02 §20.
- Thimble Mortar: not clear what it does or where it lands → spec 02 §20.
- P-2 evolution felt good but visuals could be stronger; P-3, P-4, P-5 (smooth with Max everything), sounds: good.
- P-6: never noticed reroll/skip/banish → clearer buttons (spec 02 §20). P-1: "idk, let's continue" (no clear yes).
- Wish: single-use floor pickups (big magnet, freeze, "something fun") → own short spec after M2 acceptance.

## Playtest notes (M1)

- "Feels insanely good for a first demo." Boomerang, sniper, upgrades and dash feel good. Clean readability, satisfying
  hits and sounds. Wants to see "how crazy my attacks get" → drives M2.
- Felt "a tiny bit laggy sometimes" at first, but FPS showed a constant 144. Keep an eye on it in M2 (spec 02 §14).
