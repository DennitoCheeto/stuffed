# The run: weapons, enemies, pickups, evolutions

- Shots and enemy bullets live in the run's `ProjectileManager` (pooled, one physics loop, sprites from
  `ProjectileLook`). New weapons: subclass `Projectile`, `projectiles().spawn(MyShot)`, then `launch`. Never `new()`
  shots under the weapon. Enemy bullets: `EnemyBullet` (drawn on the top layer). Real-GPU fps check:
  `Godot_v4.7.2-stable_win64.exe --path . -s tools/benchmark.gd` (M2-01: 500 zombies + 1000 shots → ~190 fps).
- Items: `UpgradeDef.Kind.ITEM` + `Effect`. Weapons must read numbers via `Weapon.current()` (item bonuses applied:
  damage, reach, duration, area) and `Weapon.hit_radius()`, never `stats.at_level()` directly. Lasting shots use
  `WeaponLevel.duration` and `WeaponStats.hit_interval`; `Projectile.size_to(weapon.area_scale())` for Big Spool.
  New weapon = `.tres` in `data/weapons/` + entry in `upgrade_pool.tres` + icon in `UpgradeIcon` + shot look in
  `ProjectileLook`. Look up pool cards with `pool.find(id)`, not by index.
- Level-up screen: Reroll (R) / Skip (S) / Banish (B, then 1/2/3). Counts per run + skip heal in `upgrade_pool.tres`,
  per player in `Player.card_controls` (`CardControls`). `UpgradePool.roll(levels, rng, excluded, avoid, count)`:
  banished ids go in `excluded`. S is also "move down": watch for accidental skips in the playtest.
- `Player.apply_upgrade` adds one level per card: tests that need level N apply N-1 cards in a loop.
- Performance: felt parts are baked once into `FeltAtlas` and drawn as sprites. Never draw hundreds of shapes per
  frame with `draw_*` (500 zombies went from 6 fps / 30k draw calls to 60 fps / ~600).
- Enemies: types are `EnemyStats` .tres + a look (`ZombieLook.for_look`, parts merged in `all_parts`). Ranged:
  `EnemyStats.attack` (`SpitAttack`, wind-up/puff in `EnemyManager._attack`). Burst on death:
  `EnemyStats.death_cloud` (`EnemyCloud`, hostile, pooled). Schedule = `SpawnSchedule.entries` (`SpawnEntry`);
  tests find a type with `schedule.entry_named("Runner")`. Dev menu builds in `setup` (needs `run.rules`).
  Dev menu: `give(id, level)`, `max_everything()`, `choose_upgrade(id)` + "Give Lv N"; it scrolls. `test_m2_data.gd` fails
  if any `src/` script calls `.new(` on a balance resource class (keep numbers in `.tres`).
- Elites: `EliteRules` (`data/elite_rules.tres`) on top of any type: `enemies.spawn(stats, at, elite)` /
  `spawner.spawn_elite(stats)`. Read `zombie.attack`, `zombie.display_name`, `zombie.radius()`,
  `zombie.xp_button()`, never `zombie.stats.*` for those. Elite times: `SpawnSchedule.elites` / `elite_time(i)`.
- Gift box: `run.drop_gift_box(at)`; contents from `GiftBoxRules.contents` (evolution first, else 1-3
  level-ups, else heal), given at touch; the moment is `run.gift_screen` (freeze reason `gift_box`): ~1 s opening
  (`opening_seconds`), then `GiftCardView` cards from `GiftContents.cards()` that stay until `confirm()` (Enter /
  Space / E / Continue, after `confirm_delay`). Tests force-close with `gift_screen.close()` or wait for
  `showing_contents`. Level-ups and gift moments wait for each other. Scenario tests: clear `run.pickups.buttons` before walking onto a box
  (the elite's XP button would open a level-up first).
- Evolutions: `UpgradePool.evolutions` (`EvolutionDef`) + evolved weapon `.tres` with `evolved_from` and one
  level; `Player.evolve`. `upgrade_levels()` reports the old weapon at `Player.EVOLVED_LEVEL` so it is never
  offered again. `RecipeBook.seen` is static (per session; tests clear it). Maxed boomerang + Quick Feet is
  now a Banana Split: gift box tests that need "all maxed" must avoid recipe pairs.
- Bosses: `BossDef` / `BossBrain` subclasses (`BigTedDef`/`BigTedBrain`, `SockKingDef`/`SockKingBrain`; the def
  builds its brain via `make_brain`). Spawn with `enemies.spawn_boss` / `spawner.spawn_boss`; find them with
  `enemies.bosses()`; `run.is_final_boss(z)`. Telegraphs are `BossTelegraph` (child of the boss, z -1).
  gdlint max-returns is 6: put a pattern `match` in its own `_pattern_step`.
- The goal is beating the King (not 8:00). Scenario tests use `beat_the_boss(run)` + `wait_for_goal_screen(run)`
  from `run_scenario.gd`. Endless time counts from `run.goal_time`.
- Furniture: `data/arena/bedroom_furniture.tres` (`FurnitureLayout` of `FurniturePiece`, kind + rect + blocks).
  Players are blocked by physics bodies (wall layer), zombies/enemy bullets/spawns by `Obstacles`
  (`run.enemies.obstacles`, `push_out`, `steer` with a per-zombie `detour`). Player shots ignore it. Keep the
  first screen around the arena centre free (scenario tests play there) and wide gaps between pieces.
- Thimble Mortar: the `ThimbleProjectile` node *is* the landing ring (`ProjectileLook.RING`, z -1 under zombies),
  scaled to `blast_radius()` (Big Spool included); fill disc child, thimble/shadow/dust are `top_level` sprites.
  Tests read `ring_radius()`, `fill_share()`, `height()`. Perl/regex edits that insert functions: check blank
  lines (exactly two between functions) or gdformat fails in CI.
- Level-up buttons: `CardControlButton` (icon, key badge, dots, hint; `uses_text()` for tests). `LevelUpScreen`
  pulses them on its first `open` (`is_pulsing()`); banish mode marks cards (`UpgradeCard.set_marked`), Esc cancels.
- Evolved shot looks: `WeaponStats.shot_look` (`ShotLook` .tres sub-resource: part, size, trail, flash). Projectiles
  call `dress(from)` at the end of `launch` and hurt zombies via `hurt()` (sparkle pop = `SparkleProjectile`).
  Pooled shots drop the look in `reset`. A new evolved weapon needs its own part in `ProjectileLook` + a `ShotLook`.
- Floor pickups (spec 02b): kinds are `FloorPickupDef` sub-resources in `data/floor_pickup_rules.tres` (id, banner,
  weight, sound); drop timing in `FloorPickupDrops` (`run.floor_pickup_drops.next_drop_at`). Drop one with
  `run.drop_floor_pickup(id, at)`; the effect is a `match kind.id` in `Run._on_floor_pickup_touched` (add new kinds
  there + a part in `FloorPickupLook` + a sound). Pickups free themselves on touch: tests check
  `run.floor_pickup_log` / `run.floor_pickups()`, never a held reference. Edge arrows: `run.pickup_arrows.points`.
- Snow Globe: `run.freeze_the_horde()` → `enemies.freeze(seconds, boss_speed, crack_seconds)` (numbers in
  `floor_pickup_rules.tres`), `spawner.pause(seconds)`, `projectiles.pop_enemy_bullets()` (+ `FluffPoofs`). Frozen
  zombies: `zombie.frozen` / `zombie.thaw_shake`, tint `ZombiePuppet.ICE_TINT`; bosses run their whole turn at
  `delta * freeze_boss_speed`. `enemies.ice_cracking` plays `ice_crack`. Spawn tests at 120 s hit a breather
  (almost no spawns): use 150 s (a surge).
- Party Popper: `run.party_pop(player)` hits every zombie inside `spawner.visible_rect()` (normal ones get their
  full health, elites/bosses `popper_elite_share`/`popper_boss_share` of max health, in `floor_pickup_rules.tres`)
  and adds a `ConfettiBlast` (one node draws all bits; `piece_offset(i)` / `piece_color(i)` for tests).
- Weapon stats (M3.5-03): `run.enemies.tally` (`WeaponTally`). New damage paths must pass the weapon:
  `enemies.damage(zombie, amount, push, weapon)`, or `enemies.damage_from(WeaponTally.X, zombie, amount)` for
  non-weapon sources; code that removes zombies must add the kill to the tally, or the totals stop adding up.
  `RunResult.weapons` / `total_damage`, log field `weapons`.
- Crowd deaths (#155): killed zombies are hidden at once and freed `EnemyManager.FREE_PER_FRAME` per frame
  (`dying_count()`), so a zombie node can stay valid (dead, hidden) for a few frames: check `.dead`, not only
  `is_instance_valid`. Bursts: `MAX_BURSTS` total, `MAX_NEW_BURSTS_PER_FRAME`. `RunJars.show_haul` applies at the
  next frame (`shown()` is right at once). Hit-stop numbers + cooldown in `run_rules.tres` (`run.hit_stop()`).
  The lookup grid may hold zombies freed since the last physics tick: check `is_instance_valid(item)` before casting.
  Shots `fired_by(weapon)` include evolved sparkle pops: filter by class. Stutter check: frame times, not fps
  (scratch bench: kill 300 at once, print the worst frame; before #155 ~24 ms, after ~7 ms).
- Peel trail + stitch-up (M6-07, spec 10 §3, AC-105): numbers are sub-resources on the evolved weapon
  (`WeaponStats.peel_trail` = `PeelTrail`, `WeaponStats.stitch_up` = `StitchUp`). Banana Split: on the way back
  each `SplitPeelProjectile` (`dropped_peel`) calls `BananaSplit.drop_peel(at)` on its first hit; floor peels are
  pooled `FloorPeelProjectile` shots (part `SPLIT_PEEL`, `age`, `used`, `slipped`, `is_armed()`), so
  `fired_by(split)` now also returns them: filter by class. `split.floor_peels()`. Sewing Storm: `storm.needles()`;
  a flung `StormNeedleProjectile` records `stitched` zombies and a thread (`is_sewing()`, `thread_points()`,
  `snaps`); `storm.threads` (`StitchThreads`, one `draw_multiline` for all needles, `segments`).
  Tests: `test_10_split_and_storm.gd`.
- Chain pins + tangle (M6-08, spec 10 §3, AC-105): `WeaponStats.chain_pins` (`ChainPins`) and `yarn_tangle`
  (`YarnTangle`). Pincushion Volley now has its own behaviour `PincushionVolley` (extends `SewingPinSniper`,
  `_pin_kind()`) firing `ChainPinProjectile`s (`generation`, `chains_left`, `launch_chain`); `PinProjectile` keeps
  its own `reach` / `damage` per shot. Yarn Bomb: `StickyYarnProjectile.stage` (WEB → KNOT → POP), `tangle_in()`,
  `popped`; the web ends at the pop. Tests: `test_10_chain_pins_and_tangle.gd`. Kill counts in tests: connect
  `enemies.zombie_killed` (killed zombies are freed a few frames later; a typed arg holding a freed one errors).
  Right after an evolution the slow motion stretches game time: wait for a condition, not a fixed frame count.
- Snow Day + Bear Slam (M6-09, spec 10 §3, AC-105/107): evolutions 5 and 6 (`snow_day.tres`, `bear_slam.tres`,
  icons `snow_day` / `slam`, sounds `snow_day` / `bear_slam` / `snowman_burst` / `slam` + stings). Numbers in
  `WeaponStats.snowmen` (`Snowmen`) and `ground_slam` (`GroundSlam`). `SnowDay.build_snowman(at)` / `snowmen()`;
  `SnowmanProjectile` (pooled, `lure`, `burst`, `froze`). Lures: `EnemyManager.lures` (`ZombieLure`: zombies
  within `reach` walk to it instead of a hero; bosses and siege goals ignore/win over it). Per-zombie freeze:
  `zombie.freeze_for(seconds)` / `ice_left` (counts as stunned, ice tint, no touch damage). `BearSlam.swats` /
  `slams`, ring = `SlamRingProjectile` (hits at launch). Every evolution needs a `ShotLook` (`test_evolved_looks`):
  Bear Slam's paw calls `dress`; Snow Day's ball only takes the look's part size in `_place` (the ring stays). Recipes of heroes not unlocked yet stay
  off the Recipes page: `TownPerks.locked_hero_weapons` → `pause_menu.set_recipes(pool, hidden)`.
  Snow Day and its snowball must not reference each other (`SnowDay` ↔ `SnowDayProjectile` leaked
  368 resources in the typecheck once the pool loaded it): the shared logic lives in static
  `SnowmanProjectile.standing` / `build_for`. Check a new evolution with a scratch script that preloads
  `upgrade_pool.tres` (`--check-only`), not just the new script.
  Tests: `test_10_snow_day_and_bear_slam.gd`. Perl one-liners with non-ASCII text ("Böbö") wrote Latin-1: use
  ASCII in perl replacements or the Edit tool.
- Keys after a screen (#336): `PlayerInput.tick()` (first thing in `Player._physics_process`) ignores
  `is_just_pressed` for `QUIET_FRAMES` (2) physics frames after the hero wasn't ticked for more than
  `PAUSE_FRAMES` (15; hit-stop is ~4), so the key that closed a gift box / level-up / pause never dashes.
  Scenario tests that close a screen and then press a play key must wait a few frames first.
- Arrival callouts (#340): `hud.callout` (`ArrivalCallout`, one small line under the boss bar's
  place, `shown_text()`); `RunArrivals` (node "Arrivals" in `run.tscn`, only listens, so `run.gd`
  stays at 1000 lines) shows it on `spawner.elite_spawned` and on a `FloorPickup` entering
  `floor_items`. New elites off screen get `pickup_arrows.watch_arrival(elite, seconds)` (skipped
  with the Spyglass). Texts/times in `run_rules.tres` ("Arrival callouts").
- Banana looks (#341): `ProjectileLook._banana` (PEEL pale, SPLIT_PEEL ripe yellow) and
  `FLOOR_PEEL` (opened peel, `FloorPeelProjectile`). Every colour constant in `ProjectileLook` is
  swept by `test_clarity_ladder`. Test: `test_banana_look.gd`.
- Cat's Cradle + Bowling Buttons (Evo-1 #379, spec 11 §4.1-4.2, AC-120 … 122): numbers in
  `WeaponStats.yarn_cradle` (`YarnCradle`) and `zombie_bowling` (`ZombieBowling`). `CatsCradle.threads`
  (`CradleThreads`: `add(from, to)`, `count()`, `segments()`, `hits`; one `draw_multiline_colors`),
  balls are `CradleProjectile` (`YarnProjectile._bounced(at)` hook at every zombie/wall bounce,
  `snagged` via `pickups.attract_near`). `BowlingButtons.lane` (`BowlingLane`: `tumble(zombie, dir)`,
  `tumbling()`, `is_tumbling`, `bumps`, `strikes`), buttons are `BowlingButtonProjectile` (tumble in
  `hurt`). `Zombie.tumble_left` > 0 = never hurts siege buildings (Lasso Lash's throw can reuse it).
  Base weapons pick their shot via `BouncyYarnBall._ball_kind()` / `ButtonShotgun._button_kind()`.
  Shots find their weapon's helper node by name (`CradleThreads.NAME`, `BowlingLane.NAME`), never the
  weapon class (Snow Day cycle trap). New evolution sounds live in `EvolvedSfx` (lengths still in
  `SfxBank.LENGTHS`; `sfx_bank.gd` is ~920 lines). Scrapbook weapon counts are hardcoded in
  `test_scrapbook.gd` / `test_03_scrapbook.gd` (now 22; +2 per Evo ticket). Test: `test_12_cradle_and_bowling.gd`.
- Comfy Cloud + Hopscotch Mortar (Evo-2 #380, spec 11 §4.3-4.4, AC-120/123/124): numbers in
  `WeaponStats.comfy_fluff` (`ComfyFluff`) and `hopscotch` (`HopscotchHops`). `ComfyCloud.trail`
  (`FluffTrail`: `drop(at)`, `count()`, `spots()`, `hurt_all()` on the cloud's beat, `hits`, `mended`;
  puffs = pooled sprites of `ProjectileLook.COMFY_PUFF`, mend sparkles one `draw_multiline_colors`).
  Mend listens to `EnemyManager.killed_by` (connected lazily on the first physics frame) and heals
  only the weapon's own hero, budget `mend_per_second`. `HopscotchProjectile` (extends
  `ThimbleProjectile`): `hop` (0 = the throw), `hop_from(weapon, start, dir, index)`, `hops_left()`,
  `direction()`; each hop is a new pooled shot spawned in `_land` (its ring sits on the next spot).
  Scenario tests disable `run.pickups` so the cloud's kills don't open level-ups. Scrapbook grid is now
  6 columns (`ScrapbookBook.COLUMNS`): 22 weapon tiles in 5 rows ran off the screen; 6 × 4 fits 24.
  Test: `test_12_comfy_and_hopscotch.gd`.
- Comfy Cloud v2 aura (#398, spec 11 §4.3b, AC-130): numbers in `WeaponStats.comfy_aura` (`ComfyAura`).
  `ComfyCloud.aura` (`CloudAura`, top-level helper node, name `CloudAura.NAME`): `breath()`, `radius()`,
  `breathe_out()` (starts a wave now), `is_waving()`, `wave_radius()`, `wave_reach()`, counts `waves`,
  `wave_hits`. The wave hits each zombie once per wave (`_hit` ids) and never pushes `is_boss()`. Seam =
  one `draw_multiline`, wave band one `draw_arc`, tufts pooled sprites of `ProjectileLook.COMFY_TUFT`.
  The body is `ComfyAuraProjectile` (part `COMFY_AURA`; `StuffingCloud._cloud_kind()`,
  `CloudProjectile._part()` / `_breath()` hooks). Sound `comfy_wave` (`EvolvedSfx`). Bosses have
  `knockback_taken = 0` anyway: the boss test raises it to prove the wave's own rule.
  Test: `test_12_comfy_aura.gd`.
- Lasso Lash + Unzipper (Evo-3 #381, spec 11 §4.5-4.6, AC-120/125/126): numbers in
  `WeaponStats.lasso_throw` (`LassoThrow`) and `zipper_sweep` (`ZipperSweep`). `LassoLash.rope`
  (`LassoRope`: `rope_in(direction)`, `phase` IDLE / SWING / THROW, `roped`, `release()`,
  `swing_point`, `landing_from`; counts `ropes`, `swing_hits`, `snips`, `boss_doubles`);
  `LassoLash.lashes` counts attacks (every 3rd ropes, waits while the rope is busy). A roped zombie
  has **`Zombie.held`**: `EnemyManager` skips its whole turn (no walk, touch, attack, siege damage);
  whoever sets it moves it and must clear it. Unzipper fires two `UnzipperProjectile` halves
  (`side` -1/1, `spread_angle()`), extending `BeamProjectile` via the new `_touched(zombie)` hook;
  they report to `Unzipper.seam` (`ZipperSeam`, found by node name: `sweep`, `swept()`,
  `zip_shut`, `shuts`, `shut_hits`); the right half zips it shut. `current().damage` already
  includes the hero's damage multiplier: only multiply data-only numbers (swing, zip-shut) by
  `damage_scale()`. After this ticket no weapon is left without an evolution: tests that used
  Thread Whip / Zipper Ray as "no evolution yet" now check their partner. Scrapbook counts 24.
  Test: `test_12_lasso_and_unzipper.gd`.
- Evolution wrap-up (Evo-4 #382, spec 11 §5, §10, AC-127 … 129): hint `evolution_how` (in `hints.tres`, *not*
  a basic, so returning saves see it once) via `UpgradePool.missing_partner(levels)` in
  `RunHints._watch_evolution`. Benchmark `tools/benchmark.gd -- --new-evolutions` vs `-- --new-bases`
  (`--only=<id>` for one). 2026-11-27: 229 → 232 draw calls. The first measurement was +31: hiding parts
  of the HUD showed the evolved HUD slot's gold frame (arc + felt star + outline) cost ~8 draw calls per
  slot. It is now baked once (`LoadoutSlot.frame_picture`, pixel-drawn `Image`, shared). Lesson: in this
  renderer every `draw_circle` / `draw_arc` / polygon is roughly its own draw call; for draw-call hunts
  bisect by hiding nodes (HUD first) in a scratch copy of the benchmark. The fit check shows all 12
  recipes seen. Tests: `test_12_evolution_readability.gd`, `test_loadout_slot_frame.gd`.
- Evolved looks v2, part 1 (#411, spec 11 §4.7, AC-132): look numbers on the behaviour sub-resources
  (`LassoThrow`, `ZombieBowling`, `YarnCradle`) + the `ShotLook`. Star pops: `SparkleProjectile.pop(...)`
  (own colour/size/time, optional `drift`) and static `SparkleProjectile.burst(...)` (a ring flying out;
  skipped with Flashes off); `Projectile.sparkle_at(at)` is the look's normal hit pop (`hurt` uses it;
  not named `pop`, that clashes with the sparkle's own). `WhipProjectile.hit_spots` (Lasso pops
  `lash_pops` of them). `LassoRope`: `loop_radius()`, `swirl()`; rope + loop + swirl in one
  `draw_multiline_colors`; snip burst in `_snip_pop`. Bowling: a button done flying spawns a pooled
  `FloorButtonProjectile` (bounce, roll, fade; `floor_seconds`); a strike bursts in `BowlingLane`.
  Cradle: `CradleThreads.twangs` (sparkles along a thread that cut someone). The strict hue check in
  `test_evolved_looks` (≤ 50° with saturation ≥ 0.3 = danger) applies to trail/flash colours: gold
  trails need hue > 50° (butter gold), the rope itself may be 42° (UiColors' line is 35°).
  Tests: `test_12_evolved_looks_v2.gd`, `tests/unit/test_evolved_looks_v2.gd`.
- Evolved looks v2, part 2 (#412, AC-133): `ChainThreads` (child of `PincushionVolley`, silver zig-zags,
  one draw call), `StuckPinProjectile`, `FrostPatchProjectile` (both pooled, looks only).
  `StitchThreads` now draws stitch threads **and** needle tails (`segments` / `tails`) in one call.
  Thimble-based shots never `dress`, so `SnowDayProjectile` runs its own trail (`Projectile._new_trail`,
  `_tune_trail`, `top_level`, moved with the ball).
- Evolved looks v2, part 3 (#413, AC-134): `ChalkSquareProjectile`, `PawPrintProjectile` (pooled
  floor marks); `ZipperSeam` draws the open wedge (the halves report with `show_half`, so it never
  refers to the projectile class) and the sparkle line; the ball trail and hit pop of lobbed shots live
  in `ThimbleProjectile` (`_start_ball_trail`, `_pop_on`). Yarn Bomb has its own burst part
  (`BOMB_BURST`); `BURST` stays the Yarn Cannon's pink. Zombies hide floor marks in a dense crowd
  (own effects are under them, rule 9): screenshot with few zombies to check a mark.
- **Draw-call trap (Compatibility renderer):** sprites with *differing* tints are not batched, one draw
  call each (60 fading stars = 60 calls). Fading pops and floor marks therefore live in hidden layers of
  `ProjectileManager` (`Projectile.layer()`), drawn by `BatchedShots` with
  `draw_texture_rect_region` (1 call). A new short-lived, fading effect belongs in `Layer.MARKS` or
  `Layer.POPS`; check with `tools/benchmark.gd -- --evolutions`.
