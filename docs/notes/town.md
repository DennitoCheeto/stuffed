# Town: save, buildings, rebuilding, tricks

- Save (spec 03 §9): `TownSave` (data) + `SaveStore` (static, JSON in `user://save.json`, temp file + `.backup.json`,
  `last_source`). Main owns `main.town`, loads it in `load_town()` (settles a closed run at `keep_share_lost`),
  `save_now()` on checkpoints/quit/window close, `_bank_run(result)` after every run. A run's haul is `run.haul`
  (`RunHaul`); `Run.checkpoint_due` fires every `CHECKPOINT_SECONDS`. Scenario tests use `user://test_save.json`
  (`run_scenario.gd`); unit tests set `SaveStore.path` themselves. New autosave points: call `main.save_now()`.
- Town (spec 03 §5): `Town` scene (`src/town/`), layout in `data/town/pillow_fort.tres` (`TownLayout`; one `TownSpot`
  per building: rect, `needs_rebuilds`, `needs_rescue`; buildings are `TownBuilding` in `town.buildings`). Flow in Main: title
  (New game / Continue) → `show_town()` → E at the door (`p1_interact`, `town.enter_bedroom()`) → `start_run` →
  `show_end` (also on give up, `run.gave_up`) with `EndScreen.brought_home` (`BroughtHomePanel`) → "Back to the
  fort" (`fort_requested`) → town. Town players are `armed = false`. Scenario helpers: `go_to_town()`, and
  `start_run()` now goes title → town → door. The headless test window is square (1920×1920): check camera follow
  sideways only.
- Materials (spec 03 §3): `MaterialRules` (`data/town/material_rules.tres`) holds one `MaterialReward` per zombie
  type / boss, matched by the **base** name `zombie.stats.display_name` (not the elite's), plus `elite_extra`,
  `gift_box`, `big_gift_box`, `victory_bonus`. `run.collect(amounts, at, burst)` adds to `run.haul` and the HUD
  (`hud.jars`: `RunJars`, bursts are `MaterialBurst`, `hud.jars.bursts`). Rolls use `run.material_rng`. The victory
  bonus goes into the haul when the King dies. Rebuild costs (M3-05): a 5-min dying run brings ~250-300 coins.
- Way Home portal (spec 03 §4): `WayHomePortal` (`src/town/`, numbers in `data/town/way_home_rules.tres`) opens via
  `run.open_way_home(near)` when a non-final boss dies (once per run, never after the goal); `run.way_home`,
  `portal.fill` (0..1, pauses when nobody stands in it), `entered` → `finished(make_result("way_home"))`.
  `_reach_goal` calls `close_way_home()`. `PickupArrows` points to pickups and the portal (`colors`).
  `hud.show_banner` takes an optional title colour.
- Rebuilding (spec 03 §5-6): each `TownSpot` has a `BuildingDef` (`data/town/buildings/<id>.tres`: summary, 3
  `BuildingLevel`s with coins/stuffing/thread + effect text, colours). `town.try_build(building)` pays via
  `TownSave.spend(cost)` (`missing()`, `can_afford()`), sets `building_levels`, plays the moment
  (`TownBuilding.play_build`: shake, `TownPuff`, pop; `shown_level` catches up) and emits `changed` (Main saves).
  `settle()` ~1 s later grows the fort (`TownFort.pieces_for(total_levels, fort_piece_every)`) and reveals newly
  unlocked ruins ("New building!", ids saved in `TownSave.revealed`, also on arrival after a rescue). Info card:
  `town.card` (`BuildingCard`, `action_text` / `missing_text`). Tests wait with `town.is_settling()`. Looks per
  level: `BuildingArt`.
- Town perks (M3-06): `TownPerks.from_save(save, layout)` gathers what buildings change in a run; Main sets
  `run.perks` before the run starts (a run without Main has every weapon). Armory data: `BuildingLevel.unlocks_weapons`
  (weapons listed on a level stay off the cards until it's built; `run._excluded` adds them to banished) and
  `start_weapon_choice`; the choice is `TownSave.start_weapon`, applied via `Player.starting_weapon` in
  `run.spawn_player`. Town: `town.interact(building)` (picker at a maxed Armory: `town.picker`,
  `StartWeaponPicker`), `town.unlock_toast` ("New weapons for your cards!"). Scenario tests about a weapon the
  Armory unlocks call `unlock_all_weapons()` before `start_run()`.
- Town bonuses (M3-07): `BuildingLevel.extra_card_uses` / `pickup_range_bonus` (share of the hero's own) /
  `max_health_bonus` are **totals at that level** (not per level); `BuildingDef.reached(level)` gives the level
  the building stands at. `TownPerks.from_save` sums them; the run passes them to `CardControls.new(pool, extra)`
  and `Player.bonus_max_health` / `bonus_pickup_share` (set before the hero is added, applied in `_ready`).
- Party Shop (M3-08): `BuildingLevel.pickup_gap_cut` (total share, 0.45 = waits 45% shorter) and
  `first_pickup_at` (0 = normal) → `TownPerks` → `FloorPickupDrops.new(rules, rng, cut, first_at)`
  (`drops.gap_cut`). The cut shortens both `min_gap` and `gap_spread`; Lv 3's first drop is due at exactly 15 s.
- Rescue (M3-09): `RescueRules` (`data/town/rescue_rules.tres`, plushies are `PlushieDef` in `data/town/plushies/`).
  Main sets `run.run_number` (= `town.runs_started`) and `run.rescued_before`; `rescue_rules.plan(...)` (uses
  `run.rescue_rng`) gives `run.rescue_plan` (null = none). `run.start_rescue(who)` puts a `TangledPlushie` on
  `floor_items` (ring around `middle()`, `fill`, `used`, `freed`); freeing sets `run.haul.rescued` and saves at once.
  Log field `rescue` (null or plushie/time/freed/freed_at). Placeholder look: `PlushieLook.draw`. Scenario tests
  that start run 2+ should set `run.rescue_plan = null` if a surprise rescue would get in the way.
- Plushies at home (M3-10): looks are `PlushieLook` shapes (`PlushieDef.shape` + colours in
  `data/town/plushies/*.tres`). Beds: `BuildingLevel.plushie_beds` (totals per level); town rules (walk, sit, wave,
  stitch-up, +5% coins) in `data/town/plushie_town_rules.tres`. `town.move_in_waiting()` runs in `settle()` (after a
  build and on arrival), `town.plushies` (`TownPlushie`), `town.tent` (`PlushieTent`). Coin bonus: `main.coin_bonus()`
  → `RunHaul.kept(share, bonus)`. Save v2 renames the old placeholder ids (`TownSave.OLD_PLUSHIE_IDS`). Scenario
  tests put a plushie down with `town.spawn_plushie(def, at, true)` away from the door (random spots can wave).
- Scrapbook (M3-11): pages are built from the game's own data by `ScrapbookRules` (`data/scrapbook.tres`: pool,
  enemy types, elite, bosses, floor pickups, plushies), so a new weapon/enemy/pickup/plushie shows up by itself; it
  needs a text (weapons: level-1 card text, items: card text, others: `scrapbook_text` in their `.tres`). Page ids
  are `ScrapbookRules.WEAPONS` ...; enemy ids = `ScrapbookRules.enemy_id(stats)` (snake-case name), elites "elite".
  The run notes finds in `run.haul.seen` (`haul.see(page, id)`: loadout, `enemies.zombie_added`, floor pickup
  touch); `TownSave.bank` puts all of them in the book (any keep share). Save v3. `RecipeBook.load_from(save)` in
  `Main.load_town`. UI: `ScrapbookBook` (`town.book`, `title.book`; `tile_for(id)`, `tabs`, `detail_*`,
  Q/E turn pages), `ScrapbookPicture.is_silhouette()`.
- Co-op in town (M3-12): `main.player_count` (set in `show_end` from the run's players, dead ones too) → `town.player_count`
  / `run.player_count` spawn that many heroes. No keys for player 2 yet (joining comes with co-op later): scenario
  tests call `add_controls(1)` (temporary `p2_*` actions, removed in `after_each`) and press `p2_interact` etc.
  Town dev menu: `TownDevMenu` (`town.dev_menu`, F1, `press(TownDevMenu.GIVE_MATERIALS)`, `build_label(building)`,
  "Reset town" needs two presses → `town.reset_requested` → `Main._reset_town`). `town.dev_build(building)` = free
  next level, even on a locked ruin. Town sounds: `coin` (burst piece lands, `RunJars.JAR_PITCH`), `page`, `hello`
  (`PlushieTownRules.wave_sound`). F1 in tests: send `KEY_F1` with `sender.key_down`, not `tap_action("dev_menu")`.
  The run/boss music has random hiss, so only title/town are checked for an exact loop.
- Tricks (M3.7-01, spec 06): `TrickDef` (`data/town/tricks/<id>.tres`: id, name, text, `needs_level`, price),
  listed in order on `BuildingDef.tricks`. Rules in `TrickBook` (`state_of` → `State`, `buy`, `buyable`,
  `all_tricks(layout)`); bought ids in `TownSave.tricks` (save v4, `has_trick(id)`). Town: `town.tricks.try_buy(building,
  index)` pays + saves. Dev menu `GIVE_TRICKS` / `CLEAR_TRICKS`. Tests: `test_tricks.gd`, `test_06_trick_buying.gd`.
- Tricks panel (M3.7-02, AC-67): `town.tricks` (`TownTricks`) owns `panel` (`TricksPanel`, `src/town/tricks/`) and
  `toast` (`TricksToast`, "New: X tricks!" at Lv 1, waits for the weapons toast via `unlock_toast.time_left()`).
  **T** (`p1_tricks`, per player) at a built building opens it (`town.tricks.open(building, by)`; E still builds).
  Patches are `TrickPatch` (`SewnButton`: `state`, `badge`, `check` = `CheckStitch`, `cost_counters`,
  `state_label`); 1/2/3 (`pick_card_*`) or click buys, T/Esc closes. First-time hint while `save.tricks` is
  empty (`shows_first_hint()`). Card line `card.tricks_label`; building tag `new_trick_tag` / `shows_new_trick()`
  ("Can build!" wins). Fit check step "tricks panel". Tests: `test_06_tricks_panel.gd`.
- Trick runtime (M3.7-03, AC-70/71): `run.perks.tricks` (`TrickDef`s in branch order; `has_trick`, `trick`,
  `trick_ids`), every hero gets `player.tricks` / `player.has_trick(id)`. Trick code calls
  `run.tricks.note(id, player)` (`RunTricks`, `src/run/run_tricks.gd`) each time it fires: the first time per run it shows `hud.trick_banner`
  (`TrickBanner`, hero ring colour lightened, `trick_banner_seconds` in `run_rules.tres`) and adds to
  `run.tricks.moments` (log fields `tricks`, `trick_moments`). Run dev menu: `dev_menu.tricks_label`.
  Scenario tests buy tricks with `main.town.tricks.append(id)` before `start_run()`. Run one test file with
  `tools/test.sh -gselect=<name>` (`-gtest` is ignored with the config and runs everything).
- Armory tricks (M3.7-04): `TrickDef.amount` = the trick's one number (Head Start level 2, Second Toy count 1).
  `RunTricks.prepare_hero` sets `player.starting_weapon_level` / `player.extra_weapons` (random from
  `run.tricks.rng`), `hero_added` notes them. Show-and-Tell: `run._card_excluded(player)` →
  `tricks.card_excluded` (all but new weapons on the first level-up; `player.first_level_up_done` set on pick or
  skip; normal cards if fewer than `cards_per_level_up` new weapons fit). gdlint `max-file-lines` is 1000:
  `run.gd` is ~940, so new trick logic goes into `RunTricks`, not `run.gd`.
- Lucky Jar tricks (M3.7-05): numbers in `TrickDef.amount` (Shiny Card = chance 0.1, Lucky Gift = +1, Four of a
  Kind = 4 cards). Level-up cards are dealt by `run._deal(player, excluded, avoid)` →
  `tricks.card_count(player)` + `tricks.dealt(offers, player)`; `tricks.start_level_up(player)` rolls
  `shiny_level_up` once per level-up (the shine moves to a new card after a reroll/banish). `UpgradeOffer.shiny`,
  `levels()`, `can_shine()`; `Player.apply_upgrade` applies every level of the card. Card look: `card.shiny_tag`,
  `card.sparkle` (`ShinySparkle`). Key 4 = `pick_card_4`. Gift cards narrow when more than 5 share the row
  (`GiftBoxScreen.card_width(count)`; big box + Lucky Gift = up to 6). Tests force a shiny level-up by seeding
  `run.tricks.rng` (`_lucky_seed` in `test_06_lucky_jar_tricks.gd`).
- Watchtower tricks (M3.7-06): `RunTricks.run_started()` (end of `Run._ready`) and `leveled_up(player)`
  (`_on_leveled_up`). Spyglass: `pickup_arrows.threats = run.enemies` → extra arrows (`THREAT_COLOR` soft pink,
  bosses `BOSS_SCALE`; `pickup_arrows.sizes`), `threat_pointed` signal. Magnet Whistle:
  `pickups.attract_in(spawner.visible_rect(), player)` + the floor magnet sound at a higher pitch. Treasure Map:
  `tricks.treasure` (big `GiftBox` with `treasure = true`, gets an edge arrow in `GiftBoxLook.GLOW_COLOR`);
  `TrickDef.amount` = px outside the start screen (`tricks.start_rect(at)`), wall margin / furniture radius in
  `gift_box_rules.tres`. Tests: `test_06_watchtower_tricks.gd`.
- Snack Bar tricks (M3.7-07): `Player.shield` / `max_shield` (Second Helping, `TrickDef.amount` = biggest shield):
  `heal()` puts what goes past full into `add_shield`, `take_hit` takes the shield first; `shield_changed`.
  `Player.spare_stuffing` = share of max health to pop back up with (0 = none/used), `has_spare_stuffing()`,
  `popped_back_up` instead of `died`. `RunTricks.pop_back_up(player)` pushes zombies (`zombie.knockback`) and adds a
  `SpareShockwave` (numbers `spare_shockwave_*` in `run_rules.tres`; calm zombies don't move, tests check
  `knockback`). Picnic: `tricks.mini_boss_beaten()` from `Run._note_boss_defeat`. HUD: `hud.shield_outline`
  (`ShieldOutline`, closes as the shield fills; label "+N"), `hud.spare_heart` (`SpareHeartPatch`); every hero's
  small bar (`player_overlay.gd`) shows both too (co-op). Tests: `test_06_snack_bar_tricks.gd`. Shell heredocs
  piped through perl emptied a file once: edit with the Edit tool.
- Party Shop tricks (M3.7-08): `TrickDef.seconds` (Confetti Rush = 4 s, `amount` 0.25 speed) →
  `Player.boost_speed(share, seconds)` / `speed_boost_left()`. Double Fun: `tricks.rolls_double()` in
  `run.drop_floor_pickup(id, at, double)`; `FloorPickup.double` / `twin` (second toy + outer ring); double numbers
  `double_*` in `floor_pickup_rules.tres` (magnet = `LastingMagnet` keeps pulling, globe freezes longer, popper hits
  elites/bosses harder). Effects now go through `run.use_floor_pickup(kind, player, double)` (log field `double`).
  Pocket: `p1_use_pocket` (Q), `Player.pocket` / `pocket_double` / `put_in_pocket` / `use_pocket` (`pocket_used`
  → run), `tricks.pocket(...)`; HUD `hud.pocket` (`PocketPatch`, `is_full()`) in `hud.trick_row` with the heart
  patch; the small per-hero bar shows the toy. Key names for hints: `player.key_text("use_pocket")`.
  `run_scenario.CONTROLS` lists the per-player actions `add_controls` makes. Tests: `test_06_party_shop_tricks.gd`.
- Plush Hospital tricks (M3.7-09): Quick Untangle = `TrickDef.amount` share of `RescueRules.fill_seconds`
  (`TangledPlushie.fill_seconds`, `helped` signal on the first fill). Thank-you Gift: `tricks.plushie_freed`
  drops a gift box at the plushie's spot. Plushie Buddy: `TownSave.last_rescued` (set in `bank`; older saves take
  any plushie) → `TownPerks.buddy` → `run.tricks.buddy` (`PlushieBuddy` in `run.actors`, follows player 1, no
  body); `pickups.attract_near(point, radius, player)` sends untargeted buttons within `TrickDef.amount` px to
  the hero. Look numbers `buddy_*` in `rescue_rules.tres`. Tests: `test_06_plush_hospital_tricks.gd`.
- Trick readability (M3.7-10, AC-73): `test_06_trick_readability.gd` buys all 18 tricks, shows every trick visual
  and reads every colour the nodes carry (tints, Color vars, theme overrides, style boxes, `PlushieDef`, script
  constants): a new trick visual goes into its list. Plushies in a run use `PlushieDef.calmed()`
  (`UiColors.calmed`: danger colours down to `CALM_SATURATION`; Böbö's brown and Pip's scarf count as danger).
  The buddy is baked once into a `SubViewport` (`buddy.picture`, UPDATE_ONCE) shown by one `buddy.sprite`
  (premultiplied blend): drawn per frame it cost ~49 draw calls. Banner: names that fire together share a line
  (`TrickBanner.NAMES_PER_LINE`, `MAX_LINES`), so it never covers the hero. Prices: `test_tricks.gd` checks each
  trick is cheaper than the next building level and the total stays 10k-12k coins.
