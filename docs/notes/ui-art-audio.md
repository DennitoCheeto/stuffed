# UI, art, audio, settings and hints

- Sounds: all made in code in `SfxBank` (`LENGTHS` + a voice function). Weapon attack sounds live in data:
  `WeaponStats.sound` / `sound_pitch`, played by the `Weapon` base on each attack (never in weapon scripts).
  `test_audio.gd` checks every weapon has its own sound, quieter than enemy-danger sounds. Scenario tests read
  `Sfx.history` (clear it first) to see what played.
- UI style (spec 04, M3.5-01): pieces in `src/ui/style/` (`FeltPanel`, `SewnButton`, `FabricTag`, `Sticker`,
  `TapeStrip`, `PhotoFrame`, `HandTitle`), colours `UiColors`, fonts `UiFonts` (`assets/fonts/`, OFL), juice numbers
  `data/ui/ui_style.tres` (`UiFeel.STYLE`, `UiFeel.reduced()`). Containers reset their children's rotation/scale:
  moving pieces extend `Wobbly` (fixed layout frame + moving `body`; `tilt`, `lift`, `grow`, `spin`, `fade`).
  Panel content goes into `panel.content`. `SewnButton` keeps `text` (the face copies it in `_draw`); tests read
  `lift_amount()`, `grow_amount()`, `is_raised()`, `box.press`. Screens: `ScreenMotion.open(parts)` /
  `close(parts, done)`; any key or click finishes the motion. Project theme `data/ui/stuffed_theme.tres` (default
  font Nunito; `FeltLabel` variation = ink on felt). Felt shapes skip empty rects (triangulation errors fail GUT).
  Settings are saved: `GameSettings.save()` / `load_saved()` (Main `_ready`), scenario tests use
  `user://test_settings.json`. Look check: scratch `extends SceneTree` gallery + `--write-movie` (see above).
- Settings (#135): one `SettingsPanel` (`src/settings/`), opened via `pause_menu.settings`, `town.menu.settings`,
  `title.settings` (`show_settings()` / `open_settings()`); Back/Esc returns to the menu. Tests open it first
  (the switches sync from `GameSettings` in `open()`).
- Fit check (M3.5-02, AC-55): `tests/scenarios/test_04_fit_check.gd` boots the game in a stretched SubViewport at
  4 window sizes and checks every screen with `screen_fit.gd` (buttons/panels 24 px margin, labels inside the
  window and their box, nothing cut off). New screens: add a step to `_visit_all` and bump the count.
- End screen (M3.5-04): built in code (`end_screen.tscn` is only the root). Pieces in `src/ui/end_screen/`:
  `WeaponReport` (rules: `rows_of`, `star_of`, `extras`, `short_number` "12.3k", `grouped` "4,321"),
  `WeaponColumn` (one per player: `star`, `star_photo`, `star_sticker`, `rows`, `item_tags`, `listed()`),
  `WeaponRow` (`texts()`). `RunResult.items` / `player_count` feed the tags and columns. Run titles go into
  `end.sticker_row`. `brought_home.show_rescue(name, def)` adds the plushie photo. Fit check: Main loads the
  settings on boot, so set `GameSettings.reduced_motion` *after* booting or screens are measured mid-motion.
- Run titles (M3.5-05): list in `data/ui/run_titles.tres` (`RunTitleRules` of `RunTitleDef`: id, text with
  `{weapon}` / `{kills}`, `check` enum + `amount`, rarity, bad). Weapon titles are `WeaponStats.run_title`. Main
  picks them in `show_end` (`_earn_titles`, before banking) and marks first-timers via `TownSave.note_title`
  (`titles_seen`). Run facts for titles: `run.unhurt` (`UnhurtClock`), `run.gift_boxes_opened`,
  `run.lowest_health_at_goal`, `TownSave.new_entries(haul)`; floor pickup log entries now carry `id`. End screen:
  `end.show_titles(titles, gap)`, `title_stickers`, `new_stickers`, `slap_order`; log field `titles`.
- Menu look (M3.5-06): title, pause (+ Recipes), town Esc menu and Settings are built in code (their .tscn is only
  the root). Background = `MenuCloth` (felt cloth; `opacity` < 1 over a run/town, `plain` = only a dim layer).
  Settings: `ThreadSlider` (thread + sewing-button knob, `knob_center()`, `knob_grow`) and `FeltSwitch` (toggle
  Button, `slide`, `show_pressed(on)` = no slide), knobs drawn by `SewingButtonArt`. A `SewnButton` resets its own
  `custom_minimum_size` (`_fit`): set a menu's button width on the column instead. AC-49 check:
  `unthemed(root)` in `test_04_menu_look.gd` (plain Button/slider/ColorRect, flat panels, other fonts): later
  tickets add their screens there. Clicks in tests: wait `open_seconds` first (panels drop in), and wait a frame
  after `tap_action("ui_accept")` (buttons fire on release).
- Level-up, gift box, goal (M3.5-07): built in code. `UpgradeCard` and `CardControlButton` are `SewnButton`s (content
  in `face`, `caption` hidden, size via `face.custom_minimum_size`); key / level on `FabricTag`s (`key_tag`,
  `level_tag`). Cards drop in with `motion.open([cards_holder], false)` (`turn` false = no tilt) and their arrow-key
  neighbours are set by hand (`_link_focus`; Godot's guess jumped to the buttons). `GiftCardView` is a `Wobbly`
  (`box`, `level_tag`). Disabled Reroll/Skip/Banish say "nope" on R/S/B. CPUParticles2D has no `alpha_curve`.
- Smooth edges (#145): filled UI shapes go through `FeltDraw.fill(canvas, points, color)` / `fill_smooth(rid, ...)`
  (fill + a 1.2 px fade ring outside the edge). Plain `draw_colored_polygon` has jagged edges: don't use it in UI.
- Town / Scrapbook / HUD look (M3.5-08): `BuildingCard` is a taped felt PanelContainer (world space, `rotation`
  tilt, pops in on a new building; `level_label` is `level_tag.label`). `StartWeaponPicker` and `ScrapbookBook`
  have `cloth`, a `FeltPanel` and `motion`; picker tiles and Scrapbook tabs/tiles are `SewnButton`s
  (`ScrapbookTile.lean()`, photo = `box.fill == UiColors.PHOTO`). Own stitch colour on a sewn button:
  `set_stitch(color)` (setting `box.stitch` gets undone on hover). Town `banner` is a `FeltPanel`. HUD (AC-51):
  backings `StyleBoxFelt.hud()`, bar fills stay `StyleBoxFlat` (a felt shape a few px wide can't be drawn),
  `UiColors.is_danger(color)` = enemy red/orange; only `hud.boss_bar` may use it (`test_04_hud_look.gd`).
  The fit check measures without rotation: keep tilts of wide pieces small (≤ 1°) or their edge items "stick out".
- World palette (M3.6-01): every town/Bedroom colour lives in `data/art/world_palette.tres` (`WorldPalette`,
  `WorldPalette.current()`, `pick(colors, i)`). New world art reads colours from it and its script goes into
  `WORLD_ART_SCRIPTS` in `test_world_palette.gd` (that test fails on any `Color("#..")` / `Color(0.1, ..)` /
  `Color.RED` in those files). Floor groups (`floor_groups()`) must stay inside the brightness band and
  `floor_max_step`. World nodes get the felt grain via `material = palette.grain_material()` (costs no draw
  calls). Trap: warm wood / brown shadows easily count as danger in `UiColors.is_danger` (hue < 35°,
  saturation ≥ 0.45, value ≥ 0.35): keep wood saturation under ~0.43 and shadows darker than value 0.35.
  Signs on the light floor: dark ink text with a light outline (`sign_text` / `sign_outline`).
- Hero clarity (#172): Banane's felt pieces carry the zombies' ink outline (`BananePuppet.OUTLINE`,
  `outlined_pieces()`); each hero has a `HeroMarker` ring on the floor (`Marker` node in `player.tscn`, z -1,
  colour `UiColors.PLAYER_MARKERS[player_index]`). `test_hero_clarity.gd` checks outline and ring contrast against
  every `WorldPalette.floor_groups()` colour: new floors or new heroes must keep it green. A calm look check:
  scratch script that starts a run, turns `run.spawner.active` off, places the hero and a few zombies, saves a PNG.
- PO feedback 2026-10-25 on the bright floors: ring "not bad, keep it for now"; floor "a bit too bright" and
  pattern "a tad too strong" → floors ~10% darker (boards ~0.69, rug ~0.77-0.83, quilt ~0.80-0.82 brightness),
  neighbouring colours closer, `WorldPalette.pattern_alpha` (town plaid strength), grain 0.045. Teal/green hero
  rings one shade deeper to keep the contrast rule. If still too bright: lower these in `world_palette.tres`.
- Building art kit (M3.6-02, spec 05 §2.2): a look is a `BuildingSketch` (`src/town/art/`) built in design units
  around the building's bottom middle (y up negative), times `BuildingDef.art_scale` (data). `piece`/`block`/
  `disc`/`rod` get the ink outline (all ink is drawn before all fills, so only the silhouette shows), `shade`/
  `dot`/`line`/`stripes` don't; `sewn = true` adds a seam `seam_inset` px inside. Numbers (outline, seams,
  ruin grey) are in `world_palette.tres` ("Building art"). Each look is baked into one `ArrayMesh` (one draw
  call per building; town went from ~510 to ~440 draw calls). Looks per building: `BuildingLooks.sketch(def,
  level)` (cached; all six buildings since M3.6-03, `BuildingArt` is gone). New look = a
  `XxxLook.build(level, unit)` + a `match` line in `BuildingLooks._build` + its script in `WORLD_ART_SCRIPTS`.
  `test_building_looks.gd` checks every level adds a part name, fits the spot, no danger colour and
  `broken_shapes()` is empty (self-crossing polygons can't be filled). Look check: scratch gallery that calls
  `BuildingLooks.sketch(def, level).draw(self)` + `--write-movie`. Kit ruins show no loose yarn (locked ones
  keep the tangle) and no sign post.
- Kit looks (M3.6-03): shared pieces in `LookParts` (reel, flange, pin flag, fairy lights, bunting, teddy head,
  oval, `box_shadow` / `footprint_shadow` = footprint nudged right/down by `SHADOW_NUDGE`). Seams are drawn after
  all fills, so they show through anything in front: keep sewn pieces out from behind other pieces (the fort's
  wall ends inside the towers, its seams are clipped around the door). Fort: `FortLook.build(layout, pieces)`,
  `town.fort.look()` (cached per piece count, parts = `TownFort.PIECES` names); stand: `ScrapbookLook` /
  `ScrapbookStand.look()`. Building size = `art_scale` in the building's `.tres` (watchtower 1.25, jar 1.3,
  party shop 1.0). `BuildingDef.wall_color`/`roof_color` were removed. Tests: `test_building_looks.gd`
  (`RUIN_PARTS`, `TOP_PARTS`), `test_fort_look.gd`. Gallery scratch: draw `fort.look()` / sketches + `--write-movie`.
- Town ground (M3.6-04, spec 05 §3.1): room 2500×1500, buildings within `TownLayout.max_building_distance`
  (585 px door middle → spot middle, AC-62). `TownGroundLook.layers(layout)` = 4 baked `BuildingSketch` meshes
  (quilt, paths, props, walls; cached per layout, ~150 ms once): separate layers because the kit draws all ink
  before all fills. Road = `layout.road` (smoothed, `road_line()`), thread paths = `TownSpot.thread_path`
  (`thread_line(spot)`), props are `PackedVector2Array`s in `pillow_fort.tres`. Tests check paths never cross a
  blocking rect and props stay free of buildings: moving a building means moving its path/props too. Tape numbers
  are `draw_string` in `TownFloor` (reset `draw_set_transform` before drawing more meshes!). Lamps are gone.
  Camera scenario: `test_05_town_ground.gd` (Town in a SubViewport at 1920×1080 / 1920×1200). Town draw calls
  339 → 223.
- `BuildingSketch.line` with a closed path (last point = first) bakes as a *filled* shape: draw outlines
  side by side or as an open arc (#183). Puppet pieces (`FeltPiece`) fill with `FeltDraw.fill_smooth` and a
  feather of ~1.2 screen px (`_feather()` divides by the global scale): Banane is drawn at 0.34, plain polygons
  looked jagged.
- Town text (M3.6-05, AC-61): `TownBuilding` has no name/effect labels any more. `price_tag` (open ruins only,
  `cost_counters`, `is_short_of`), `can_build_tag` (`shows_can_build()`, `affordable` set in `refresh`, hidden while
  `is_busy()` or `card_shown`), `shown_texts()` for tests. Remove old counters with `remove_child` before
  `queue_free`, or the tag is sized with them. Scenario: `test_05_town_text.gd`.
- Party Shop + Hospital redraw (M3.6-10, #187): `PartyShopLook` (gift-box stack, shopfront) and `HospitalLook`
  (dollhouse; Lv 2 adds a storey). Colours `gift_boxes` / `gift_box_sides` / `gift_box_tops`, `awning*`,
  `hospital_*`, `bush` in `world_palette.tres`. Sign text is sewn into the mesh with `LookParts.letters` (stroke
  glyphs in `LookParts.GLYPHS`, add letters there). Details inside a window lose the kit outline (the glass is
  filled after all ink): use `LookParts.outlined`. `sketch.mark(part)` names a part drawn with shades/lines.
- Town life (M3.6-06, spec 05 §3.4): plushie hangout spots are `PlushieSpot`s in `pillow_fort.tres`
  (`layout.plushie_spots`: pose READ/SIT/NAP/WAVE, `at`, `approach` = climb foot, `building` + `needs_level`).
  `town.hangouts` (`PlushieHangouts`: `free_spots()`, `claim`, `release`, one plushie per spot). Plushie:
  `visit(spot)`, `is_hanging_out()`, `pose()`; states CLIMBING / HANGING_OUT; numbers `spot_*`, `climb_speed` in
  `plushie_town_rules.tres`. Flutter: `BuildingSketch.sway(anchor, toward)` / `still()` stores a 0..1 weight in
  the mesh UV.x; `felt.gdshader` moves it only when `flutter_pixels` > 0 (`palette.building_material()`, used
  by buildings + fort; floors/puppets keep `grain_material()`). `town.life` (`TownLife`, numbers in
  `data/town/town_life_rules.tres`): `beam(i)`, `sparkle_positions()`, `plane_flying`, `next_plane_at`,
  `planes_flown`. Sunbeams are very soft on the bright quilt: raise `sunbeam_strength` if the PO wants them stronger.
- Bedroom room (M3.6-07, spec 05 §4.1): `BedroomLook.layers(size, wall, room, rugs)` = 4 baked `BuildingSketch`
  meshes (boards, rug, walls, details = rug buttons + windows; cached) drawn by `Arena._draw` (furniture between
  rug and walls), plus `BedroomLook.sunbeams()` (own gradient mesh; meshes need UVs or the felt shader draws
  nothing). Numbers in `data/arena/bedroom_room.tres` (`BedroomRoom`, `arena.room`). The top wall is taller
  than the side walls: `arena.outer_rect()` reaches up `top_wall_height` (camera limit), `play_rect()` is
  unchanged. `run.vignette` (`RoomVignette`, a CanvasLayer on the HUD's layer, moved just before the HUD).
  Window positions: `BedroomLook.window_rect(room, i)`, beams `beam(room, i)`. Furniture: see "Bedroom zones". Tests: `test_bedroom_look.gd`, `test_05_bedroom_room.gd`.
- Bedroom zones (M3.6-08, spec 05 §4.2): `FurniturePiece.zone` (`Zone` enum) + new kinds (crayon, sharpener,
  scribbles, sewing box, pincushion, scissors, spool = spool + thread trail across its rect, train track); new kinds
  go at the end of `Kind` (the .tres stores numbers). `layout.in_zone(zone)`. Looks: `FurnitureLook.sketches(layout,
  room, layer)` (FLOOR = walk-over parts, PIECES = blocking parts), one baked sketch per piece, each drawn on its own
  `BakedMeshNode` child of the Arena (off-screen ones are skipped; one big mesh cost ~25% fps). Sunbeams are a
  `BakedMeshNode` too. Look numbers in `bedroom_room.tres` ("Zones"), `palette.crayons`. `Obstacles` has a lookup
  grid (`CELL_SIZE`, `CELL_MARGIN`; circles bigger than the margin check all rects). Stroke letters: a stroke must
  never touch itself (closed loops bake as blobs), stems are their own stroke. Tests: `test_furniture.gd`,
  `test_furniture_look.gd`, `test_05_bedroom_zones.gd`. Scenario tests pick the *first* piece of a kind: keep free
  space around the first tower/toy box in the list.
- Bedroom draw (M3.6-09, #170): `Arena` has no `_draw`; every room mesh is a `BakedMeshNode` child, back to front:
  board tiles (`BedroomLook.board_tiles`, `arena.board_tiles()`, size `room.board_tile`), then `look_layers()`
  (`Layer` = RUG, WALLS, DETAILS), furniture, sunbeams. Big meshes: cut them so off-screen parts get skipped.
- Clarity ladder (#172 part 2, PR #262): draw order in `WorldLayers` (`src/core/world_layers.gd`): floor marks -1 <
  pickups 0 < own shots 1 < zombies / bursts / damage numbers 2 < heroes 3 < enemy bullets 50 (`run.tscn`,
  `ProjectileManager`, `Player`). Rings on the floor under a hero use `z_as_relative = false` +
  `WorldLayers.FLOOR_MARKS` (hero ring, Chilly Hug). `test_clarity_ladder.gd` checks every `ProjectileLook`
  own-shot colour is non-danger and quieter than the zombie ink on every floor; `WorldLayers.absolute_z(node)` for
  tests. #172 stays open until the PO's playtest.
- Key rebinding (M6-03, spec 10 §5, AC-112): `KeyBindings` (`src/settings/key_bindings.gd`, static): `ACTIONS` (ids
  like `dash`, `card_1`, `reroll`), `action_name(id, player)` (player 1's card keys are the shared `pick_card_*` /
  `reroll_cards` ... actions), `bind` (returns the swapped id), `reset`, `key_text`, `fill(text)` replaces
  `{interact}`, `{tricks}` ... with the bound key. Keys are unique **per group** (play keys vs level-up card keys:
  S skips and walks down by default). Esc / F1 / F11 are fixed. Saved as `bindings: {"p1": {...}}` in
  settings.json (`GameSettings.to_dict` / `apply_dict`; `GameSettings.reset()` restores the shipped keys, read from
  `ProjectSettings` `input/<action>`). UI: `ControlsPage` (`settings.controls`: `keys[id]`, `listen`, `press_key`,
  `note`, `reset_button`). **Never write a key letter into a hint**: use `KeyBindings.fill("{interact}   ...")`
  (also in `.tres` texts) or `player.key_text(...)`; nodes that show a key outside a per-frame prompt join
  `KeyBindings.HINTS` and get `show_keys()`. GUT's `sender.key_down` sets only `keycode`: actions are bound by
  `physical_keycode`, so scenario tests send their own `InputEventKey` with both (`test_10_key_rebinding.gd`).
- Music (M6-04, spec 10 §4.1, AC-108): tracks and stingers are `MusicTrack` .tres in `data/audio/music/` (bpm, one
  chord root per bar, `MusicLayer`s: instrument, 16-step pattern string, octave, volume, `level` 0/1/2), listed in
  `music_rules.tres` (`MusicRules`: crossfade, layer fade, run drums at 120 s / 150 zombies on screen, full at 300 s,
  `siege_level(wave)`). `MusicRender` renders note by note (notes wrap round, so loops are seamless); `MusicJob`
  renders on the `WorkerThreadPool`; `MusicPlayer` (a Node now) keeps the clips in a **static** cache (rendered once
  per game, every Main shares it), plays a `MusicDeck` per track (one player per layer, all started together) and
  crossfades (`deck`, `fading_out`, `deck.layer_volume(i)`). `intensity` / `play_stinger(id)` / `stingers_played`.
  Runs talk to it through `MusicPlayer.GROUP` via `RunMusic` (`run.music`: time + crowd, hero died, evolution, goal,
  endless track; the siege calls `music.follow_wave(index)`). Main plays `siege` and the siege won/lost stingers.
  Scenario tests wait for `MusicPlayer.is_ready(id)` (render takes a few seconds after the first boot).
  Unit test `test_music.gd` checks no track clips at full intensity (sum of layers × loudness < 1).
- Catchy run theme (#397): a `scale` layer reads digits/letters `0-9a-e` as steps of the track's key (`key_root`,
  `key_minor`), so tunes are not limited to chord tones; `-` holds a note (only the `PULSE` lead uses it: bell and
  lead fade anyway, and long holds made renders slow). `swing` delays every odd step. New instruments go at the
  **end** of `MusicLayer.Instrument` (`PULSE` chip lead, `CLAP`; .tres store the number). Render cost is per
  sample: an off-beat `CHORDS` stab layer took 3 s, so the run uses cheap `LEAD` plinks; run/endless now render
  in ~4 s each on a worker. `endless.tres` is the run's layers at level 0: change both together.
- Sound pass (M6-05, spec 10 §4.2, AC-109): play rules in `data/audio/sfx_rules.tres` (`SfxRules`: `voices` per
  sound, `default_voices`, `starts_per_frame` = 2 new starts of one sound per frame, `varied` sounds get wider pitch
  + up to `varied_volume_db` quieter, `pitch_overrides` keeps the XP chain clean). `Sfx` counts a voice busy from
  `play()` on (`_busy_until`, not only `player.playing`); `Sfx.last_pitch` for tests. `SfxBank.FELT_THUMP` (sound →
  gain) layers `felt_thump(t)` under the frequent sounds. Master bus has an `AudioEffectHardLimiter` (-0.5 dB,
  `default_bus_layout.tres`). Hero voice = `HeroStats.level_up_sound` (quack / squeak / grumble / trill / bark),
  played on `player.celebrated`. Tests: `test_audio.gd`, `test_10_sound_pass.gd`.
- Evolution moment (M6-06, spec 10 §3, §10, AC-106): numbers in `data/ui/evolution_moment.tres`
  (`EvolutionMomentRules`). Gift screen: after the lid pops an evolution plays `gift_screen.reveal`
  (`EvolutionReveal`: `stage()`, `is_done()`, `shows_stamp()`, `finish()`) while `gift_screen.revealing`, holds
  `REVEAL_HOLD` s, then the cards (an evolution now takes ~2.9 s to its cards: tests wait ≥ 4 s); any key jumps
  to the reveal's end, a second key to the cards. `GiftContents.evolution_partner_icon`. Run: `run.evolution_moment`
  (`EvolutionMoment`, waits until the run is unfrozen and the gift screen closed; `moments`, `slowed`,
  `has_played(id)`): `Engine.time_scale` slow motion (skipped with Reduced motion), `EvolutionPulse` ring on the
  hero (`WorldLayers.OWN_SHOTS`), `WeaponStats.sting` (`sting_*` in `SfxBank`), `weapon.boost_next_attack(1.5)` →
  `Projectile.dress` draws the shot big and tweens it back (`big_attack_seconds`, so Sewing Storm's lasting orbit
  isn't stuck big). Run dev menu `DevMenu.EVOLVE_NOW`. Fit check: 31 screens ("evolution reveal").
  Tests: `test_10_evolution_moment.gd`.
- Low-health warning (M6-12, spec 10 §7, AC-115): every armed hero gets a `LowHealthWarning` node
  (`LowHealthWarning.of(player)`; numbers in `data/ui/low_health.tres`: threshold 0.25, beat, pulse). Below the
  line (and not fallen) it plays `heartbeat` (`SfxBank`) every `beat_seconds`, first beat at once; `pulse()`,
  `heart_scale()`, `heart_color(base)` (lighter rose, never red). The HUD's `SpareHeartPatch` now also shows while
  low (`shows_low_health()`, `pulse_scale()`), each hero's small bar draws the heart too (`Overlay`
  `shows_low_heart()`). No red screen edge. Tests: `test_low_health.gd`, `test_10_low_health.gd`.
- First-time hints (M6-10, spec 10 §6, §9, AC-113/114): texts in `data/ui/hints.tres` (`HintRules`: `HintDef` id,
  text with `{key_id}` tokens (neighbouring tokens share one key tag: "WASD"), `place` TOP/BOTTOM, `margin`;
  `show_seconds`, `basics`). Rules in `HintBook` (static: `is_due`, `mark_done`, `timed_out` = once more next
  screen, then seen; `forget`). Save v8 `TownSave.hints_seen` / `hints_once` (older saves with runs or buildings
  get `basics` marked seen). `HintBoard` (CanvasLayer 25, one `HintNote` at a time, flips edge if a hero is
  under it, `note_rect()` / `hero_rects()`, never re-shows an id on the same screen) → `RunHints` (attached by
  `Main.start_run` via `RunHints.attach(run, town)`, found with `RunHints.of(run)`; polls the run, never called by
  it; new notes wait while the run is frozen, the level-up note pushes an older note aside). Log field `hints`
  (`RunResult.hints`, set in `Main.show_end`). "Show hints again" → `Main.forget_hints` (HINT_KEEPERS group).
  Town dev menu `RESET_HINTS`. Fit check 35 screens. Wide tilted pieces fail the fit check's "sticks out of its
  box": notes tilt less the wider they are (`tilt_width`). Runs without Main (unit-ish scenario setups) have no
  hints. Tests: `test_hints.gd`, `test_10_hints.gd`.
- Town hints (M6-11, spec 10 §6, AC-113): `TownHints` (extends `HintBoard`, attached by `Main.show_town` via
  `TownHints.attach(town, save)`, `TownHints.of(town)`): town, can_build, tricks, siege_warning, wardrobe, sewing.
  Notes wait while a banner shows or the town settles, and hide (clock stopped) while a menu / tricks panel /
  sewing table / hero picker is open. The `siege` hint lives in `RunHints._watch_siege` (Main attaches RunHints to
  the siege too; done at wave 2; siege log has `hints`). The tricks panel keeps its own in-panel first-time line.
  `HintBoard.show_now(id)` shows a note at once (fit check "town (hint note)", 36 screens). Test:
  `test_10_town_hints.gd`.
- MVP check (M6-13, spec 10 §11-12, AC-116): `tests/unit/test_mvp_content.gd` (≥ 3 heroes, ≥ 10 weapons, ≥ 3
  evolutions with both halves on the cards, Bedroom + King, ≥ 6 buildings with 3 levels, ≥ 8 gear pieces, siege
  waves + a boss). `test_10_m6_readability.gd` sweeps every evolved weapon's behaviour sub-resources + the
  evolution moment (no danger colour, quieter than the zombie ink on every floor incl. dusk), the low-health rose
  at every pulse, and a live run with all 6 evolutions, a hint note and low health. Benchmark
  `tools/benchmark.gd -- --evolutions` (all evolved weapons; hints off; also prints `worst_frame_ms`).
  2026-11-21 on the PO's PC (other Godot running, fps noisy): pre-M6 main with its 4 evolutions 275 draw calls,
  now with 6: 286-287 (+12, AC ✅); plain run 160 both. Worst frame ~230 ms in Claude's sessions (~6 fps on this
  machine for every build): the 16 ms rule is judged by the PO's own play / 10-minute run (P-38 … P-41).
- XP buttons vs floor (#323): rug buttons are flat (no ink), cross-stitched, in their own calm
  `palette.rug_buttons`; XP buttons have a white rim shine (`XpButtonLook.SHINE_*`). `test_bedroom_look`
  fails if any board/rug colour comes within `XP_LOOKALIKE_GAP` (RGB) of an XP colour; the crayon corner
  is left out on purpose (long crayon shapes).
- Banner times (#337): two-line banners ≥ 4 s (pattern 4.5 in `gear_rules.tres`, rescue / Way Home 4.0,
  town `Town.BANNER_SECONDS` 4.0), floor pickups 2.5.
- Puppet photos (#338): `FeltPiece` soft edges are drawn for the on-screen scale (`drawn_scale`); a
  puppet shown inside a panel that pops in from tiny must call `keep_edges_sharp()` (Banane's puppet
  does it every frame) or it stays blurry. Scenario helper `blurry_felt_pieces(root)`.
- Hit spot (#339, PO option A): `player_overlay.gd` draws the real hit radius as a ring
  (`hit_ring_radius()` = `HeroStats.hitbox_radius`); dash ring just outside (`DASH_RING_GAP`).
  If the PO still finds it odd, grow `hitbox_radius` in the hero `.tres` (data only).
- Gift box opening (#342): numbers in `gift_box_rules.tres` ("Opening feel"); `GiftBoxArt.squash`,
  lid uses `GiftBoxScreen.ease_out_back`, box shrinks in the last `box_out_share`. Cards come in
  with `ScreenMotion.flow_out(parts, offsets, ...)` using `Wobbly.drift` (offsets from
  `GiftBoxScreen.card_start_offsets`). Time to the cards is still `opening_seconds`.
  Test: `test_10_gift_box_opening.gd`.
- Loadout page (#372, spec 04b §2, AC-117): `pause_menu.loadout_page` (`LoadoutPage`, `src/ui/loadout/`), one
  `LoadoutColumn` per `Players.all` hero (`weapon_rows`, `item_rows`, `gear_lines`, `empty_slots`, `heading.label`),
  `LevelDots`, texts `data/ui/loadout_view.tres` (`LoadoutTexts`, `LoadoutPage.TEXTS`). Hint rule is static
  `LoadoutColumn.evolution_hint` ("Ready" = weapon maxed + partner owned at any level; "?" until seen). Fit check
  37 screens. Test: `test_11_loadout_view.gd`.
- Town loadout page (#373, spec 04b §3, AC-118): `town.menu.loadout_page` (`TownLoadoutPage`: `columns` =
  `TownLoadoutColumn` (`hero_id`, `passive_text`, `start_weapon` / `start_level` / `start_source`, `gear_rows`),
  `bonuses` = `TownBonuses` (`shown_tricks`, `trick_tags`, `bonus_lines`; static `lines_for(perks, texts)`)).
  Opened by the Esc menu's `loadout_button` (`loadout_requested` → `Town._open_loadout(false)`) or the corkboard
  `town.loadout_board` (`LoadoutBoard`, `layout.loadout_board_rect`, look `LoadoutBoardLook`, palette `cork`) →
  `menu.show_loadout(save, layout, players, true)`: Back / Esc / any player's interact closes it all. Town reads
  keys *before* the hero's #336 guard ticks, so the E that closes a page at a prop reopens it: the menu swallows
  that press once (`menu.swallows_press()`). Same trap for any new town prop whose page closes on E. Texts in
  `loadout_view.tres` ("Town page"). Fit check 39 screens. Tests: `test_11_town_loadout.gd`,
  `test_town_bonus_lines.gd`. Before writing a new test file, check the name is free (Write overwrote
  `test_town_bonuses.gd` once).
