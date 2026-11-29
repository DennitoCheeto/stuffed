# Heroes, Wardrobe and sewn-on gear

- Plushie walks (#147): each `PlushieDef` has a `gait` (`PlushieGait` sub-resource in its `.tres`: `STEP` = feet in
  turn + arm swing + body bob, a big `tilt` = Böbö's waddle; `HOP` = Robbar's hop with squash/stretch).
  `gait.pose(seconds, amount)` → `PlushiePose` (feet/arms/body_lift in drawing units, hop/tilt/squash for the caller's
  transform). `PlushieLook.draw(..., wave, pose)`; `TownPlushie.walk_pose()` / `is_moving()`, ease in/out speed
  `stride_blend_speed` in `plushie_town_rules.tres`. Look check: scratch gallery drawing each def at rest + a few
  poses with `--write-movie`. Tests: `test_plushie_gait.gd`, `test_03_plushie_walk.gd`.
- Heroes (M5-01, spec 08): `HeroStats.id` / `plushie` (null = Banane); roster `data/heroes/hero_roster.tres`
  (`HeroRoster`, Banane first) via **`HeroRoster.current()`** in game code: a `preload` of the roster in
  `TownPerks` loads in a circle (hero → weapon `.tres` → weapon script → TownPerks). Unlocked = any
  `TownSave.plushies` entry (freed + banked). `TownSave` v6 `heroes` (id per player slot, `hero_id(slot)` /
  `set_hero`). `TownPerks.heroes` / `hero(index)` → `Run.spawn_player` sets `player.stats` before anything else;
  town players use `HeroRoster.current().hero_for(save, index)`. Town dev menu `UNLOCK_HEROES`, `NEXT_HERO`
  (swaps player 1 in place). Pip / Böbö start with Thimble Mortar / Thread Whip until their own weapons
  (M5-04/05). Tests: `test_heroes.gd`, `test_08_hero_data.gd`.
- Hero puppets (M5-02, spec 08 §6, AC-90): a plushie hero's `Player._enter_tree` swaps the scene's `BananePuppet`
  for a `PlushiePuppet` (still named `Puppet`). It bakes the calmed `PlushieLook` once into one `SubViewport`
  sheet (`picture`: rest frame, `WALK_PHASES` walk frames at each `WALK_AMOUNTS` stride, 2 waving frames) shown by
  one `sprite` (region = `frame`) with `hero_sprite.gdshader` (ink outline around the silhouette, grain, flash;
  premultiplied). Hop / waddle tilt / squash, dash, hit, cheer and fall move `body` live; the floor `shadow`
  stays down. Numbers `puppet_height` / `walk_speedup` / `stride_blend_speed` in `data/heroes/<id>.tres`.
  `PlushieLook.draw(..., shadow = false)` leaves the shadow out. Tests: `test_hero_clarity.gd` (every hero, dusk
  floors too), `test_08_hero_puppets.gd`. In scenarios the first frames of a run have a 0.15 s delta: wait
  ~0.5 s before checking short effects like the hit flash.
- Wardrobe (M5-03, spec 08 §2, §4, §5, AC-85/86): `town.wardrobe` (`TownWardrobe`, `src/town/wardrobe/`; spot
  `TownLayout.wardrobe_rect`, texts/sounds/size in `data/town/wardrobe_rules.tres`, look `WardrobeLook`). Shown once
  a plushie hero is unlocked and announced; "X wants to play!" banners are remembered in `TownSave.revealed`
  (`"wardrobe"`, `"hero:<id>"`, no save bump) and wait for other banners in `settle()`. `wardrobe.open(slot)` →
  `HeroPicker` (`tiles`, `photos` = `HeroPhoto`, `notes`, `can_pick`, 1-4 = `pick_card_*`, 5 = key). Locked/taken
  tiles stay *enabled* (a disabled `SewnButton` fades its face and silhouettes show their pieces) and say "nope".
  `wardrobe.swap(slot, hero)` saves, respawns in place, puffs and calls `refresh_members`: played plushies leave
  `town.plushies` and the tent, the others hop out beside the Wardrobe (`door()`); Banane not played =
  `wardrobe.banane`, a `TownPlushie` with `PlushieDef.Shape.BANANE` (`data/heroes/banane_town.tres`, via
  `HeroStats.town_member`) whose `puppet` is a `BananePuppet` walked by it (`walker`). Picker texts per hero:
  `HeroStats.passive_name` / `passive_text` / `strength` / `weakness` / `try_on_text`. Dev menu "Next hero" uses
  `swap`. Fit check: 26 screens ("hero picker"). Tests: `test_08_wardrobe.gd`.
- Pip (M5-04, spec 08 §3, AC-87/88/89): Snowball Toss = `SnowballToss` (extends `ThimbleMortar`: `_pick_target` =
  biggest group among the 8 closest, `_shot_kind`) + `SnowballProjectile` (extends `ThimbleProjectile`: `_ball_part`,
  `_landed_on` → `zombie.slow(WeaponStats.slow, slow_seconds)`); data `data/weapons/snowball_toss.tres`, part
  `ProjectileLook.SNOWBALL`, icon `snowball`, sound `snowball`. `HeroStats.unlocks_weapon` keeps a hero's new weapon
  in `TownPerks.locked_weapons` until that hero is unlocked (counts in old Armory/Scrapbook tests include it).
  Chilly Hug = `ChillyHug` node (`src/passives/`, added in `Player._ready` when `stats.chilly_hug`; numbers
  `chilly_*` in `pip.tres`): slows zombies within `chilly_radius` each physics frame (`LINGER_SECONDS`), bosses by
  `chilly_boss_slow`; frost ring only while armed. Tests: `test_snowball_toss.gd`, `test_08_pip.gd`.
- Böbö (M5-05, spec 08 §3): Paw Swat = `PawSwat` (extends `ThreadWhip`, `_aim` = `facing()`) + `PawProjectile`
  (extends `WhipProjectile`: `_part` / `_part_radius`); data `data/weapons/paw_swat.tres`, part `ProjectileLook.PAW`
  (calm tan: Böbö's brown is a danger colour), icon `paw`, sound `paw`. Bear Hug = `BearHug` node (`src/passives/`):
  while dashing, zombies within `bear_hug_reach` are shoved (`bear_hug_shove`) and hurt once per dash via
  `enemies.damage_from(WeaponTally.BEAR_HUG, zombie, amount, push)` (push param is new). `HeroStats.damage_taken`
  (Böbö 0.8) sets `Player.damage_taken_multiplier` at the start. Tests: `test_paw_swat.gd`, `test_08_bobo.gd`
  (scenario tests that take a hit: kill nearby zombies first or they keep the hero invulnerable / dead).
- BamBam (M5-06, spec 08 §3): Big Heart = `BigHeart` node (`src/passives/`, numbers `big_heart_*` in `bambam.tres`):
  on `player.progress.leveled_up` heals every living hero within `big_heart_heal_reach` by `big_heart_heal` of their
  max health and adds knockback to zombies within `big_heart_push_reach` (no damage); pink heart ring drawn on
  `WorldLayers.OWN_SHOTS`. `pulses` / `pushed` for tests. Test: `test_08_bambam.gd` (co-op partner healed too).
- Robbar (M5-07, spec 08 §3): Belly Slide = `BellySlide` node (`src/passives/`, `belly_slide_*` in `robbar.tres`;
  the long slide itself is `dash_distance` 180 / `dash_duration` 0.3): while dashing, zombies within
  `belly_slide_reach` take `belly_slide_damage` once per slide (`WeaponTally.BELLY_SLIDE`), wet streak drawn
  top-level on `WorldLayers.FLOOR_MARKS` (`trail_size()`). Passives are created in `Player._add_passives()` (node
  named after its class, `setup(player)` after `add_child`). Test: `test_08_robbar.gd`.
- Co-op heroes etc. (M5-08, spec 08 §7-9, §11, AC-91): `HeroRoster.heroes_for(save, count)` = one of each (a taken
  or locked saved hero → first free unlocked one); used by `TownPerks.heroes` (`MAX_PLAYERS` slots),
  `Town.spawn_player`, the Wardrobe and the picker. Siege helpers: `siege.helpers()` = in-town plushies nobody
  plays + Banane's `town_member` when someone else plays (a `BananePuppet` child of the `SiegePlushie`; a
  `BananePuppet` with no player/walker shows itself standing in `_ready`). Armory picker: first tile
  `StartWeaponPicker.OWN` "Hero's own weapon" (default, sets `TownSave.start_weapon` = ""). Scrapbook plushie note
  `ScrapbookBook.note_of(entry)` (+ `HeroRoster.plays_with`). `RunResult.heroes` / `hero_names` (id per player index) → log field `hero` (runs + sieges),
  end screen `WeaponColumn.heading_text` ("Player 2 · Pip") / `star_caption` ("Pip's Snowball Toss").
  Test: `test_08_coop_heroes.gd`.
- Hero readability + cost (M5-09, spec 08 §13, AC-93/94): `test_08_hero_readability.gd` sweeps every hero effect
  colour (`chilly_ring_color`, `big_heart_color`, `belly_slide_trail_color`, `EFFECT_SHOTS` in `ProjectileLook`) and
  each plushie puppet for danger colours and checks the zombie ink keeps the strongest contrast on every floor
  (dusk too); a new hero effect colour goes into that list. Draw-cost proxy: a plushie hero's puppet has no more
  drawn canvas items than Banane's. Real GPU: `tools/benchmark.gd -- --hero=<id>`. 2026-11-18 (500 zombies, ~590
  shots, 400 bullets): Banane 160 draw calls, Pip 119, Böbö 103, BamBam 99, Robbar 102. Hero picker is in the fit
  check (M5-03).
- Gear (M4.5-01, spec 09): pieces are `GearDef` (`data/gear/<id>.tres`: slot, text, `source_kind` BUILDING /
  BOSS / ELITE + `source` = building id or boss file name, `drop_chance`, 3 `GearLevel`s with price, `amount`,
  `effect`; piece-wide numbers `seconds` / `every` / `radius` / `factor`). `GearRules.current()`
  (`data/gear/gear_rules.tres`: `pieces`, `workshop` id `sewing_workshop`, `slot_levels`, `stitch_caps`).
  Save state lives in `TownSave.gear` (`TownGear`: `patterns`, `stitches`, `worn` / `hidden` per player slot;
  JSON fields `patterns`, `gear`, `worn`, `hidden`, save v7) because `TownSave` is near gdlint's 30 public
  methods. Rules in `GearBook` (static: `step_of` → `Step`, `sew` (also stitches, puts a new piece on an empty
  slot), `wear_state` / `wear` (one copy per piece), `take_off`, `slot_open`, `stitch_cap` (0 while the Workshop
  is damaged), `worn_pieces`, `total_cost`). Town dev menu `GIVE_PATTERNS` / `SEW_ALL` / `MAX_STITCHES` /
  `CLEAR_GEAR`. Tests: `test_gear.gd`, `test_09_gear_dev_menu.gd`.
- Patterns (M4.5-02, spec 09 §4): building patterns come in `Town._give_patterns` (end of `settle`, waits for other
  banners; old saves catch up on arrival) via `GearBook.building_patterns_due` / `give_building_patterns`. Run:
  `run.patterns` (`RunPatterns`, `src/gear/`): `zombie_killed` (boss id = boss `.tres` file name, elites roll
  `rng` against `GearDef.drop_chance`), `drop(piece, at)`, `next_drop()`, `envelopes`, `found` (log
  `patterns_found`). `PatternEnvelope` frees itself on touch (tests count envelopes on `run.floor_items`). Found ids go
  into `RunHaul.patterns`, banked whole by `TownSave.bank`; owned ones are `TownPerks.patterns`. Off in the siege
  (`patterns.enabled`). Texts/numbers in `gear_rules.tres` ("Patterns"). Run dev menu `DevMenu.DROP_PATTERN`.
  `run.gd` is at 1000 lines (the limit, after M6-06): new run logic goes into helpers. Local "saved" flakes came from the
  M6 worktree testing at the same time (see "Parallel worktrees").
- Sewing Workshop (M4.5-03, spec 09 §5, AC-97): 7th `TownSpot` (`sewing_workshop`, top middle above the fort),
  `data/town/buildings/sewing_workshop.tres` (prices, `siege_health`, no turret/ring), look `WorkshopLook`.
  `TownSpot.needs_pattern`: unlocked once `gear.patterns` is non-empty; `is_hidden_in(save)` = nothing drawn and
  nothing blocks until its "New building!" played (`TownBuilding.waiting_for_reveal`, `hide_until_revealed`,
  `appear()` adds the building's own wall body; `_raise` and dev "Build all" call it too). Town walls and the
  siege use `layout.blocking_rects(save)` (skips hidden spots); `blocking_rects()` without a save lists all 7
  (layout tests). After a pattern banner `_give_patterns` schedules another settle so the Workshop's reveal
  follows it. Its thread path is drawn in the baked ground from the start. Tests: `test_09_sewing_workshop.gd`.
- Sewing table (M4.5-04, spec 09 §6, AC-98): `town.sewing` (`TownSewing`, `src/town/sewing/`) owns `table`
  (`SewingTable`: `tiles[id]` = `GearTile`, `slot_labels` / `slot_text(slot)`, `photo_frame`, `upgrade_button`,
  `focused_tile()`). **E at a built, undamaged Workshop opens the table** (`TownSewing.opens_table`, via
  `town.interact(building, by)`), so the Workshop's own upgrade is a button on the table (it closes the table so
  the build moment plays). Tile action rules are pure in `GearBook.action_for` / `can_act` / `act` (SEW, STITCH
  only on a worn piece, WEAR, TAKE_OFF, NONE); `GearBook.can_sew_any` drives the Workshop's tag (the
  `new_trick_tag` says "Can sew!" there, `TownBuilding.is_workshop()`). Texts and the sewing moment numbers are in
  `gear_rules.tres` ("Sewing table"); pieces have `GearDef.color` (calm) and `found_text` (boss/elite source).
  `GearTile` only draws: `SewingTable._show_tile` works out its action, label, note (`note_for`) and price.
  `GearPicture` is a placeholder felt shape per slot until M4.5-05 draws the real pieces. R = the opener's
  `reroll` action. Fit check: 30 screens. Tests: `test_sewing_table_rules.gd`, `test_09_sewing_table.gd`.
- Gear off the heroes (#331, spec 09 §7 changed 2026-11-23, PO option C): gear is **not drawn on any hero
  or hero photo** (two redraw rounds on the real puppets looked "glued on" / "amateurish"; look board
  https://claude.ai/artifact/KGHfZ9X67nPRGL8TfTX7uP). `HeroGear`, `gear_view`, the gear anchors, the hide
  toggles (`GearEyeToggle`) and the `hide_gear` key are gone. What a player wears is a `WornGear`
  (`WornGear.of(save, slot)`: `pieces`, `levels`, `has(id)`, `level_of`); `Player.gear` (set before adding the hero,
  or `player.wear_gear(worn)`). **Gear effects read `player.gear`, never the save.** `TownGear.hidden` is
  still loaded/saved (old saves) but unused. Each piece has its own picture: `GearLook.draw` (tile layout
  `GearFit.tile`; shapes per piece id, Lv 2 adds a darker detail, Lv 3 a lighter one), shown by `GearPicture` on
  the table tiles, beside each slot (`table.slot_pictures[slot]`) and under each unlocked photo on the Wardrobe
  picker (`picker.gear_rows[hero_id]`). Patch Vest / Wind-up Key state = icons under each hero's own bar
  (`player_overlay.gd`: `patch_icon()`, `key_icon()`; `PatchVest.ready_share()`, `WindUpKey.spin`). Tests:
  `test_worn_gear.gd`, `test_09_gear_in_menus.gd`. Drawing gear *into* the plushie sheet was prototyped
  (`PlushieLook.draw` clothes hook): looked like paint at hero size; don't retry without real art.
- Gear effects (M4.5-06, spec 09 §3, AC-99): `GearEffects` (`src/gear/effects/`) has the piece ids and
  `apply(player)` (called in `Player._ready` for armed heroes, before weapons): sets plain numbers
  (`player.extra_pierce`) and adds one node per lasting effect, named after its class (`LookoutCap`,
  `PropellerCap`; M4.5-07/08 add theirs here). Numbers via `player.gear.amount_of(id)` (per stitch level) and
  `gear.find_piece(id)` (piece-wide numbers; new `GearDef.damage` / `sound`). Pins: `WeaponStats.pins`
  (sniper, volley, shotgun) + `Weapon._with_bonuses`; a pierce below 0 stays unlimited. Pickup range is read
  through `GearEffects.pickup_reach(player)` (Lookout Cap's `pickup_factor`), dash length through
  `GearEffects.dash_distance(player)`; `Player.dash_landed(at)` fires when a dash ends. Tally row
  `WeaponTally.PROPELLER_CAP`. `Player` is at gdlint's 30 public methods: new hero helpers go into
  `GearEffects` or their own node. Test: `test_09_head_pieces.gd` (other heroes per level via
  `_hero_wearing`).
- Body pieces (M4.5-07, spec 09 §3, AC-99): `Raincoat` (dash start → landing makes a `RaincoatPuddle`: capsule
  `GearDef.radius` wide, slows zombies with `zombie.slow`, pops enemy bullets via
  `ProjectileManager.pop_enemy_bullets_where(callable)`), `PatchVest` (`Player.patch_up` is checked first in
  `take_hit`, before the shield; `patch_blocked` signal), `PicnicApron` (`ApronSnack` on the floor, eaten only by a
  hurt hero, max `MAX_SNACKS`). New `GearDef.effect_color` (puddle, patch, napkin). The patch is part of the vest
  look on its picture; in a run the patch icon under the bar shows it (#331). `FeltDraw.dashes` can loop forever on some
  dash/gap lengths (float `fmod`; a test run grew to 19 GB): use `GearLook.stitches` on an open path instead.
  Test: `test_09_body_pieces.gd`.
- Charm pieces (M4.5-08, spec 09 §3, AC-99): `JingleBell` counts `EnemyManager.killed_by(weapon, zombie)` (only
  hero weapons, emitted in `damage`) for its own hero, rings via `damage_from(WeaponTally.JINGLE_BELL, ...)`.
  Lucky Button: `GearEffects.golden_odds(tree)` (luckiest living wearer) rolled in `PickupManager.drop` with
  `pickups.golden_rng` (seeded by `RunPatterns.seed_dice`, since `run.gd` is at exactly 1000 lines);
  `XpButton.make_golden(factor)` / `golden`, part `XpButtonLook.GOLDEN_KEY`. `WindUpKey` adds to
  `player.attack_speed` while wound up and spins its icon under the bar (`spin`). Test: `test_09_charm_pieces.gd`.
  **Never use `gh pr merge --auto`**: before `main` was protected (2026-11-29) it merged at once, even with tests
  still pending (#313 went in that way, 2026-11-20). Wait for all checks green, then `gh pr merge --squash`.
- Co-op gear, Gear tab, tags, log (M4.5-09, spec 09 §8, §10, AC-101/103): co-op rules were already in `GearBook`
  (`Wear.TAKEN`, table `note_for` = "Player N wears it"); each player opens the table with their own
  `interact` (`table.opener`). Scrapbook page `ScrapbookRules.GEAR` (built by `ScrapbookBook.gear_page()`, `all_pages()` = rules pages + Gear: GearRules inside `ScrapbookRules` leaked "resources still in use" via TownSave; `ScrapbookEntry.gear` is typed `Resource` for the same reason): seen = pattern found
  (`ScrapbookPage.is_seen`, not `TownSave.seen`; dev "Fill scrapbook" skips it), `ScrapbookEntry.Picture.GEAR`
  drawn by `GearLook`, note = `GearRules.source_text(piece, building name)` (shown on unseen tiles too).
  `RunResult.gear` ({player, slot, id, name, level}; filled by `RunPatterns.fill_result` since `run.gd` is at 1000
  lines) → end screen `WeaponColumn.gear_tags` ("Lookout Cap Lv 2", sticker teal) and log `gear` =
  `RunResult.gear_log()` (one dict per player, slot → "id:level", runs and sieges). `run_scenario.CONTROLS` has
  `reroll` (the table reads `p2_reroll`). Test: `test_09_coop_gear.gd`.
- Gear readability + cost (M4.5-10, spec 09 §12, AC-104): `test_09_gear_readability.gd` checks every piece colour
  (`GearLook.colors` per stitch level), effect colours (`GearDef.color` for rings/key, `effect_color` for puddle,
  patch, napkin, `ApronSnack.COOKIE`/`CRUMBS`, `XpButtonLook.GOLDEN_COLOR` above `UiColors.DANGER_HUE_LOW`) and a
  live sweep of the gear nodes only (`src/gear/` children + the bar icons; Banane's own puppet has danger oranges and
  is swept in test_08). `color_sweep.gd` now reads into `GearDef`s. A new gear effect colour goes into
  `_effect_colors()`. Price rule (each step < the Workshop level after the one that opens it) in `test_gear.gd`.
  Benchmark `tools/benchmark.gd -- --gear` (Lv 3 Lookout Cap, Picnic Apron, Jingle Bell): 2026-11-20 160 → 165
  draw calls (3 piece sprites + Lookout ring + snacks), fps within noise (~9-10 both). Since #331 the pieces
  cost no draws (only the two icons in the overlay's own draw).
