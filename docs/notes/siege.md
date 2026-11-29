# Night siege

- **Switched off** (#396, spec 07 §0): `enabled = false` in `data/siege/siege_rules.tres`. `SiegeRules`
  gates the countdown (`warn_if_ready`, `night_passed`, `is_warned`, `is_due`, `end_line`) and
  `repair_while_off` (called by `Main.load_town`); `Town` hides calendar and warning, `TownDevMenu` its three
  siege buttons, `TownBonuses` the "Bedroom only" mark, `HeroPicker` uses `picker_hint_siege_off`. **New siege
  traces need the same gate.** Read the switch as `SiegeRules.current().enabled`: `SIEGE_RULES.enabled` on a
  `const` preload is fixed when the script compiles, so tests could not flip it. Tests: siege files extend
  `siege_scenario.gd`, single tests call `switch_siege_on()` (`run_scenario.gd` puts it back), off:
  `test_14_siege_off.gd`. `tools/benchmark.gd -- --siege` switches it on itself.
- Siege data (M4-01, spec 07): `SiegeRules` (`data/siege/siege_rules.tres`: trigger, nights, waves, growth, reward,
  consolation, repair share, texts). Countdown = `TownSave.siege_nights` (-1 = no warning, 0 = due; save v5 also
  `sieges_played` / `sieges_won` / `damaged`, `is_damaged(id)`). `night_passed(save)` in `Main.show_end` and when
  an unfinished run is settled; `warn_if_ready` in `town.settle()` (`_warn_of_the_horde()`, waits for another
  banner) and on arrival; `siege_ended(save, won)` restarts it. Town: `town.calendar` (`MoonCalendar`,
  `MoonCalendarLook`, `layout.calendar_position`, `shown_text()`), end screen `brought_home.horde_label`. Dev
  menu `SIEGE_NOW`, `damage_one()`, `REPAIR_ALL`. Tests: `test_siege_rules.gd`, `test_07_siege_calendar.gd`.
  `Town` is at gdlint's limit of 30 public methods: new town helpers must be private (`_name`) or live in
  their own class.
- Siege flow (M4-02, spec 07 §2, §5): `Siege` (`src/siege/siege.gd`, `siege.tscn` = inherited `run.tscn`) **extends
  `Run`**: same heroes, cards, pause, dev menu; it overrides `_on_player_died` (stand up after
  `stand_up_seconds` via `Player.stand_up`), `collect` (no haul yet, M4-07), `open_way_home` (none), `make_result`,
  `_show_clock`. Its `Arena` node is a `SiegeArena` (town floor, fort, buildings, `TownDusk`; built in `setup`
  *before* `super()` in `Siege._ready`). Waves: `SiegeWaves` (pure clock: `tick`, `take_elites`, `take_boss`,
  `next_wave`) over `SiegeRules.wave_list` (`SiegeWave`: rate, enemies + weights, elites, boss, `boss_at`);
  zombies spawn at `arena.edge_point` (outside the pillow walls, `enemies.play_rect` = `spawn_area`). Fort:
  `SiegeFort` (health from `fort_health_for(total_levels)`, `fell`); zombies walk to it via `enemies.siege`
  (see "Siege targets"). HUD fort bar `FortHealthBar` (top middle,
  under the boss bar's place). Faster XP = `data/siege/siege_xp_rules.tres` on the siege's Pickups. Main:
  `start_siege` / `_end_siege` (→ `siege_ended`, town `welcome_banner`), `start_run` goes to the town while
  due, `save_now` never writes a siege as `unfinished_run`. Town: `town.dusk` (`TownDusk`: `CanvasModulate`
  `palette.dusk_tint` + baked fairy lights, `lit`), door prompt `SIEGE_RULES.door_prompt`, `siege_requested`;
  the "horde is coming" banner waits for other banners (`_tell_the_horde_is_coming` in `settle`). Dev menu `DevMenu.NEXT_WAVE` / `WIN_SIEGE` / `HURT_FORT`. Tests:
  `test_siege_waves.gd`, `test_07_siege_flow.gd`.
- Siege targets (M4-03, spec 07 §4-5, AC-77): `SiegeTarget` (rect, health, `touch`, `walk`, `fell`, `is_hurt`) is the
  base of `SiegeFort` and `SiegeBuilding` (health `BuildingLevel.siege_health`, bait radius
  `BuildingLevel.siege_bait`, Lucky Jar only; others draw zombies within `SiegeRules.building_reach`).
  `SiegeTargets` (`siege.targets`, `enemies.siege`) picks a zombie's goal: bait → hero within `hero_reach` →
  what it touches → nearest building in reach → fort (`goal_for`, null = chase the hero); `touch` hurts every
  standing target it touches. Only built, undamaged buildings are in `targets.buildings` (`building(id)`,
  `knocked_down()`). Fallen: `TownBuilding.knock_down(tilt, sink, tint)` (numbers `knocked_*` in
  `siege_rules.tres`), bars `siege.building_bars` (`BuildingHealthBar`, shows only while hurt). Plushies join as
  targets in M4-06 (another `SiegeTarget`). Zombies slide around a building slowly (~4 s past the armory).
  Tests: `test_siege_targets.gd`, `test_07_siege_targeting.gd`.
- Siege turrets (M4-04, spec 07 §4, AC-78): a turret is a real `Weapon` with no hero: `weapon.mount(stats, level,
  range, tally_source)` (`is_turret()`, fires only while a zombie is within `mount_range`). Weapons and shots never
  read `player.global_position` / `aim_point()` / `facing` directly any more: use `weapon.origin()`,
  `weapon.aim_point()` (turret = nearest zombie), `weapon.facing()`, `weapon.damage_scale()`. Data:
  `BuildingLevel.siege_weapon_level` (0 = no turret) / `siege_range`, `BuildingDef.siege_weapon` (empty = player 1's
  starting weapon; Watchtower = `data/siege/watchtower_pin.tres`, behaviour `TowerPin`: toughest zombie in range).
  `SiegeTurret` (`siege.turrets[id]`, `is_firing()`, `stop()` on fall and at the end). Tally rows
  `WeaponTally.ARMORY` / `WATCHTOWER` (player -1). Older siege tests call `silence_turrets(siege)` so zombies reach
  their goal. Tests: `test_siege_turrets.gd`, `test_07_siege_turrets.gd`.
- Siege rings (M4-05, spec 07 §4, AC-78/82): `SiegeRing` (base: stitched circle on the floor, `covers(point)`,
  `glow`, `stop()` on fall / siege end; `arena.add_to_floor(node)` puts it above the town floor, under buildings)
  → `SiegeHealRing` (Snack Bar, heals every hero inside `BuildingLevel.siege_heal` per s, `healing`, `healed`) and
  `SiegeConfettiTrap` (Party Shop, `siege_trap_seconds` / `siege_trap_damage`, waits loaded until a zombie is in
  reach, `pops`, `popped`, `time_left()`, tally row `WeaponTally.PARTY_SHOP`). Reach = `siege_range` from the
  footprint middle. Look/sound in `siege_rules.tres` ("Building helpers"). `siege.rings[id]`;
  `silence_turrets` also stops traps. A siege with no waves and no zombies is won at once: tests keep one still
  zombie far away. Tests: `test_siege_helpers.gd`, `test_07_siege_helpers.gd`.
- Siege plushies (M4-06, spec 07 §4, AC-79): every plushie with `TownSave.plushies[id] == "in_town"` becomes a
  `SiegePlushie` (`siege.plushies[id]`) at `TownLayout.siege_plushie_spots` (by the fort). It owns a plain
  `SiegeTarget` (`target`, in `siege.targets.plushies`; `SiegeTarget.pull` / `pulls()` / `revive()` / `revived` now
  live in the base) and a mounted `PlushieThrow` weapon (`data/siege/plushie_ball.tres`, `StuffingBall` = the
  cloud part drawn small, tally row `WeaponTally.PLUSHIES`). Knocked out: `is_out()`, tilt + dizzy stars
  (`star_position(i)`), no throws; `BuildingLevel.siege_revive_seconds` (Hospital 12 / 8 / 5) stands it back up
  while the Hospital stands (`hospital`, `can_revive()`). Numbers in `siege_rules.tres` ("Plushies").
  `PlushiePicture` = a plushie baked once into a sprite (buddy + siege plushies); build it in `setup`, not
  `_ready`, if it may be used before entering the tree. `silence_turrets` stops plushie throws too.
  Tests: `test_siege_plushies.gd`, `test_07_siege_plushies.gd`.
- After the siege (M4-07, spec 07 §6, AC-80): `Main._end_siege` banks `SiegeRules.haul_for(number, won)` via
  `TownSave.add_materials`, on a loss `TownSave.damage(result.knocked_down)` (built ones only), then shows the
  run's `EndScreen` (siege title from `RunResult.title()`, `is_siege()`, `waves_held` / `wave_count`, no Try
  again / seed; `brought_home.show_siege(note, damage_line)`, `damage_label`) → "Back to the fort". Giving up =
  lost (knocked-down ids read at that moment). A won siege stands knocked buildings up (`TownBuilding.stand_up`).
  Damaged: `TownBuilding.damaged` / `show_damaged` (lean, `damaged_tint`, `DamageLook` felt patches; palette
  `damage_patches` / `loose_thread`), price tag = `repair_cost()`; card says `damaged_card`, E = `Town._repair`
  (via `interact`; `try_build` refuses until repaired). `TownPerks` treats damaged buildings as level 0 and skips
  their tricks. Scripts that siege_rules' own resources depend on (RunResult, TownBuilding, BuildingCard) use
  `SiegeRules.current()`: a `preload` there is a parse-time cycle. Tests: `test_07_after_the_siege.gd`.
- Siege HUD, tricks, log (M4-08, spec 07 §4, §7, §10, AC-82/84): `siege.wave_counter` (`WaveCounter`, right of
  the fort bar; texts `wave_counter` / `breather_counter` / `last_ones_counter` in `siege_rules.tres`). Fort edge
  arrow: `pickup_arrows.watch_fort(fort, fort_arrow_seconds)` (`fort_alarm`, `FORT_COLOR` = fort bar teal), only
  while no part of the fort is on screen. Tricks: `TrickDef.in_siege` (false = Bedroom-only: Treasure Map, Picnic,
  the three Plush Hospital tricks); `Siege._ready` calls `perks.keep_siege_tricks()`. Confetti Rush, Double Fun and
  Pocket Pickup stay on but have nothing to act on (no floor pickups in the siege). Log: `RunLog.siege_entry`
  (`kind: "siege"`, written by `Main._end_siege`; `RunResult.fort_health_left` / `damaged`); expedition lines now
  carry `kind: "run"`. Fit check (25 screens) visits the repair card + calendar (world-space labels only checked for
  cut-off text), the siege HUD and the siege end screen. Tests: `test_siege_hud.gd`, `test_07_siege_hud.gd`.
- Siege readability + draw cost (M4-09, AC-83, spec 07 §11): colour sweeps live in `tests/scenarios/color_sweep.gd`
  (`colors_of(root)`, also reads `BuildingSketch.colors()`), used by `test_06_trick_readability.gd` and
  `test_07_siege_readability.gd` (all siege visuals; dusk-floor contrast: zombie ink beats every siege floor colour).
  Benchmark: `tools/benchmark.gd -- --siege` (all buildings Lv 3, 4 plushies, 300 zombies at the fort; prints
  process/physics ms too). 2026-11-18: Bedroom 161 / siege 159 draw calls. Draw-call traps found: one `draw_arc`
  per stitch (~96 calls per ring → `SiegeRing.stitch_lines` + one `draw_multiline`), `DamageNumbers` alternating
  outline/fill (2 calls per number → all outlines first, then fills: Bedroom 319 → 161), anti-aliased StyleBoxFlat
  bars (→ plain `draw_rect` on a shared `z_index`). The siege hides `hud.jars` (kills bring nothing home).
