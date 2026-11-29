extends GutTest
## Scenario (spec 04 §5, AC-55, AC-72): every screen fits on 1920x1080, 1920x1200, 1280x720 and
## 2560x1440 with worst-case content (6 weapons and full items, 2 players, a maxed town, a rescue,
## long upgrade lists): all buttons, panels and labels stay inside the window with a 24 px margin,
## inside their felt box, and no label is cut off. The game runs in a SubViewport the size of the
## window, stretched like the real window (canvas_items / expand).
## New screens: add a step to `_visit_all` (later M3.5 tickets do).

const MAIN_SCENE: PackedScene = preload("res://src/main/main.tscn")
const ScreenFit: GDScript = preload("res://tests/scenarios/screen_fit.gd")
const SIEGE_RULES: SiegeRules = preload("res://data/siege/siege_rules.tres")
const TEST_LOG: String = "user://test_run_log.jsonl"
const TEST_SAVE: String = "user://test_save.json"
const TEST_SETTINGS: String = "user://test_settings.json"
## Frames for containers to settle after a screen opens.
const SETTLE_FRAMES: int = 4

var view: SubViewport
var main: Main
## Screens checked in this test (so a test that checks nothing fails).
var checked: PackedStringArray = []
var _siege_was_on: bool = SiegeRules.current().enabled


func before_each() -> void:
	RunLog.path = TEST_LOG
	DirAccess.remove_absolute(TEST_LOG)
	SaveStore.path = TEST_SAVE
	SaveStore.delete_all()
	GameSettings.path = TEST_SETTINGS
	DirAccess.remove_absolute(TEST_SETTINGS)
	checked.clear()


func after_each() -> void:
	GameSettings.reduced_motion = false
	RecipeBook.seen.clear()
	SiegeRules.current().enabled = _siege_was_on


func test_ac55_every_screen_fits_at_1920x1080() -> void:
	await _visit_all(ScreenFit.WINDOWS[0])


func test_ac55_every_screen_fits_at_1920x1200() -> void:
	await _visit_all(ScreenFit.WINDOWS[1])


func test_ac55_every_screen_fits_at_1280x720() -> void:
	await _visit_all(ScreenFit.WINDOWS[2])


func test_ac55_every_screen_fits_at_2560x1440() -> void:
	await _visit_all(ScreenFit.WINDOWS[3])


func test_layout_sizes_follow_the_window_stretch() -> void:
	assert_eq(ScreenFit.layout_size(Vector2i(1920, 1080)), Vector2i(1920, 1080))
	assert_eq(ScreenFit.layout_size(Vector2i(1920, 1200)), Vector2i(1920, 1200))
	assert_eq(ScreenFit.layout_size(Vector2i(1280, 720)), Vector2i(1920, 1080))
	assert_eq(ScreenFit.layout_size(Vector2i(2560, 1440)), Vector2i(1920, 1080))


func test_the_check_catches_a_button_off_screen_and_cut_text() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	add_child_autofree(layer)
	var button: Button = Button.new()
	button.text = "Back to the fort"
	button.position = Vector2(1880, 500)
	layer.add_child(button)
	var label: Label = Label.new()
	label.text = "A very long weapon name that will never fit"
	label.clip_text = true
	label.size = Vector2(60, 30)
	label.position = Vector2(400, 400)
	layer.add_child(label)
	await wait_process_frames(2)
	var found: PackedStringArray = ScreenFit.problems(layer, Rect2(0, 0, 1920, 1080))
	assert_eq(found.size(), 2, "both found: %s" % [found])


## Boots the game in a window of `window` px and opens every screen with busy content.
func _visit_all(window: Vector2i) -> void:
	await _boot(window)
	# Screens rest at once: their final layout is what the player looks at. (After the boot: Main
	# loads the saved settings, which would switch it back.)
	GameSettings.reduced_motion = true
	var title: TitleScreen = main.current_screen as TitleScreen
	await _check("title (new game)")
	title.open_settings()
	for tab: int in SettingsPanel.TAB_NAMES.size():
		title.settings.show_tab(tab)
		await _check("settings (title, %s)" % SettingsPanel.TAB_NAMES[tab])
	title.settings.close()
	title.start_button.pressed.emit()
	await _frames()
	var town: Town = main.current_screen as Town
	await _card_at_bottom(town, "town card (bottom ruin)")
	await _max_the_town(town)
	await _check("town")
	await _card_at_bottom(town, "town card (bottom, maxed)")
	_town_moments(town)
	await _check("town (toast, banner, prompt)")
	# The longest town note (spec 10 §6, AC-114).
	TownHints.of(town).show_now("sewing")
	await _check("town (hint note)")
	town.open_menu()
	await _check("town menu")
	town.menu.show_settings()
	await _check("settings (town)")
	town.menu.settings.close()
	town.menu.loadout_button.pressed.emit()
	await _check("town loadout (1 player)")
	town.menu.loadout_page.back_pressed.emit()
	town.menu.close()
	town.open_scrapbook()
	await _check("scrapbook")
	town.book.close()
	town.open_weapon_picker()
	await _check("start weapon picker")
	town.picker.close()
	town.tricks.open(town.buildings[&"plush_hospital"])
	await _check("tricks panel")
	town.tricks.panel.close()
	await _visit_sewing_table(town)
	# Hero picker (spec 08 §5, AC-94): two heroes rescued, two still silhouettes.
	town.save.plushies["pip"] = "in_town"
	town.save.plushies["bobo"] = "waiting"
	town.wardrobe.open(0)
	await _check("hero picker")
	town.wardrobe.picker.close()
	town.open_menu()
	town.menu.title_button.pressed.emit()
	await _frames()
	title = main.current_screen as TitleScreen
	await _check("title (saved town)")
	title.press_start_over()
	await _check("title (start over?)")
	title._close_confirm()
	title.open_scrapbook()
	await _check("scrapbook (title)")
	title.book.close()
	main.player_count = 2
	title.start_button.pressed.emit()
	await _frames()
	town = main.current_screen as Town
	await _visit_town_loadout(town)
	# Four of a Kind: the level-up shows 4 cards (AC-72).
	main.town.tricks.append("four_of_a_kind")
	town.enter_bedroom()
	await _frames()
	await _visit_run(main.current_screen as Run)
	await _visit_siege()
	assert_eq(checked.size(), 39, "every screen checked: %s" % [checked])


func _visit_run(run: Run) -> void:
	run.rescue_plan = null
	run.spawner.active = false
	_fill_the_build(run)
	# The King far away (no arrival moment): only his bar and a banner are needed.
	var far: Vector2 = Players.all(run.get_tree())[0].position + Vector2(3000, 0)
	var boss: Zombie = run.enemies.spawn_boss(run.spawner.schedule.boss, far)
	run.hud.show_boss(boss)
	run.hud.show_banner(boss.display_name, "The biggest sock of them all", 5.0)
	await _check("run (HUD, boss bar, banner)")
	# The first-time move note (spec 10 §6, AC-114).
	await _wait_until(_hint_shown.bind(run, "move"))
	await _check("run (hint note)")
	run.pause()
	await _check("pause menu")
	run.pause_menu.show_settings()
	await _check("settings (pause)")
	run.pause_menu.settings.close()
	# Every recipe listed, all seen (spec 11 §5, AC-127: 12 rows with the longest names).
	var none_hidden: Array[StringName] = []
	run.pause_menu.set_recipes(run.upgrade_pool, none_hidden)
	for evolution: EvolutionDef in run.upgrade_pool.evolutions:
		RecipeBook.mark_seen(evolution.evolved.id)
	run.pause_menu.show_recipes()
	assert_eq(run.pause_menu.recipes_page.rows.size(), 12, "all 12 recipes")
	await _check("recipes")
	# Two heroes with every weapon and item slot full (spec 04b §4, AC-119).
	run.pause_menu.show_loadout()
	await _check("loadout (2 players, full)")
	run.pause_menu.close()
	var hero: Player = Players.all(run.get_tree())[0]
	hero.add_xp(hero.progress.xp_needed() - hero.progress.xp)
	await _wait_until(run.level_up_screen.is_open)
	await wait_seconds(LevelUpScreen.MOMENT_TIME + 0.1)
	await _check("level-up")
	await _wait_until(_hint_shown.bind(run, "level_up"))
	await _check("level-up (hint note)")
	run.level_up_screen.show_offers(_longest_offers(4, true))
	await _check("level-up (4 cards, shiny)")
	run.level_up_screen.picked.emit(run.level_up_screen.offers[0])
	await _frames()
	run.pickups.buttons.clear()
	run.drop_gift_box(hero.position)
	await _wait_until(_gift_shown.bind(run))
	await _check("gift box")
	run.gift_screen.close()
	await _frames()
	run.gift_screen.open(_six_level_ups(), run.gift_box_rules)
	await _wait_until(_gift_shown.bind(run))
	await _check("gift box (6 cards)")
	run.gift_screen.close()
	await _frames()
	run.gift_screen.open(_evolution_gift(run), run.gift_box_rules)
	await _wait_until(_reveal_done.bind(run))
	await _check("evolution reveal")
	run.gift_screen.close()
	await _frames()
	run.freeze(&"goal")
	run.goal_screen.open()
	await _check("goal screen")
	run.goal_screen.visible = false
	run.unfreeze(&"goal")
	_free_a_plushie(run)
	run.pause()
	run.pause_menu.quit_button.pressed.emit()
	await _frames()
	var end: EndScreen = main.current_screen as EndScreen
	end.brought_home.finish()
	_longest_titles(end)
	await _check("end screen")


## The night siege (AC-84): a damaged building's repair card and the calendar in town, the
## siege HUD (fort bar, wave counter, boss bar, banner) and the siege's end screen.
func _visit_siege() -> void:
	# The siege is switched off in the data (spec 07 §0); its screens are still checked.
	SiegeRules.current().enabled = true
	(main.current_screen as EndScreen).fort_requested.emit()
	await _frames()
	main.town.damage(PackedStringArray(["snack_bar"]))
	main.town.siege_nights = SIEGE_RULES.nights_between
	main.show_town()
	await _frames()
	var town: Town = main.current_screen as Town
	var rect: Rect2 = town.buildings[&"snack_bar"].spot.rect
	Players.all(town.get_tree())[0].global_position = Vector2(rect.get_center().x, rect.end.y + 40)
	await _check("town (repair card, calendar)")
	assert_true(town.card.visible, "the repair card shows")
	_check_world_labels([town.card, town.calendar])
	main.town.siege_nights = 0
	main.show_town()
	await _frames()
	(main.current_screen as Town).enter_bedroom()
	await _frames()
	var siege: Siege = main.current_screen as Siege
	for hero: Player in Players.all(siege.get_tree()):
		hero.invincible = true
	_fill_the_build(siege)
	var far: Vector2 = Players.all(siege.get_tree())[0].position + Vector2(3000, 0)
	var boss: Zombie = siege.enemies.spawn_boss(SIEGE_RULES.wave_list[2].boss, far)
	siege.hud.show_boss(boss)
	siege.hud.show_banner("Wave 3 of 3", SIEGE_RULES.last_wave_subtitle, 5.0)
	siege.waves.finished = true
	await _check("siege (HUD, fort bar, waves, boss bar)")
	siege.pause()
	siege.pause_menu.quit_button.pressed.emit()
	await _frames()
	var end: EndScreen = main.current_screen as EndScreen
	end.brought_home.finish()
	await _check("siege end screen")


## World-space pieces (they move with the camera) only need their texts to fit their boxes.
func _check_world_labels(roots: Array[Node]) -> void:
	for root: Node in roots:
		for label: Node in root.find_children("*", "Label", true, false):
			var shown: Label = label as Label
			if shown.is_visible_in_tree():
				assert_false(ScreenFit.is_cut_off(shown), "%s is cut off" % shown.text)


func _boot(window: Vector2i) -> void:
	view = SubViewport.new()
	view.size = window
	view.size_2d_override = ScreenFit.layout_size(window)
	view.size_2d_override_stretch = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child_autofree(view)
	main = MAIN_SCENE.instantiate()
	main.quit_enabled = false
	view.add_child(main)
	await _frames()


## Checks the whole game for things that don't fit; `screen` names it in the failure.
func _check(screen: String) -> void:
	await _frames()
	checked.append(screen)
	var found: PackedStringArray = ScreenFit.problems(main, view.get_visible_rect())
	assert_eq(found, PackedStringArray(), "%s at %s fits" % [screen, view.size])


func _frames() -> void:
	await wait_process_frames(SETTLE_FRAMES)


func _wait_until(done: Callable) -> void:
	var left: int = 300
	while not done.call() and left > 0:
		left -= 1
		await wait_process_frames(1)
	assert_true(done.call(), "waited for the screen")


func _hint_shown(run: Run, id: String) -> bool:
	return RunHints.of(run).is_showing(id)


func _gift_shown(run: Run) -> bool:
	return run.gift_screen.showing_contents


func _reveal_done(run: Run) -> bool:
	return run.gift_screen.revealing and run.gift_screen.reveal.is_done()


## An evolution gift (the sewing reveal, spec 10 §3).
func _evolution_gift(run: Run) -> GiftContents:
	var gift: GiftContents = GiftContents.new()
	gift.evolution = run.upgrade_pool.evolutions[0]
	var base: UpgradeDef = run.upgrade_pool.find(gift.evolution.weapon)
	gift.evolution_from = base.display_name
	gift.evolution_from_icon = base.icon
	gift.evolution_partner_icon = run.upgrade_pool.find(gift.evolution.partner).icon
	return gift


## The `count` upgrades with the longest names as level-up cards (the first one shiny).
func _longest_offers(count: int, shiny: bool) -> Array[UpgradeOffer]:
	var upgrades: Array[UpgradeDef] = Town.UPGRADE_POOL.upgrades.duplicate()
	upgrades.sort_custom(_longer_name)
	var offers: Array[UpgradeOffer] = []
	for upgrade: UpgradeDef in upgrades.slice(0, count):
		offers.append(UpgradeOffer.new(upgrade, 2))
	offers[0].shiny = shiny
	return offers


func _longer_name(a: UpgradeDef, b: UpgradeDef) -> bool:
	return a.display_name.length() > b.display_name.length()


## The most a gift box can hold: a big box with the Lucky Gift trick (3 + 2 + 1 level-ups).
func _six_level_ups() -> GiftContents:
	var gift: GiftContents = GiftContents.new()
	gift.level_ups = _longest_offers(6, false)
	return gift


## Every building at its top level and full jars: the longest cards and the Armory picker.
func _max_the_town(town: Town) -> void:
	for building: TownBuilding in town.buildings.values():
		while town.dev_build(building):
			pass
	for material: String in town.save.materials:
		town.save.materials[material] = 99999
	town.refresh()
	await wait_seconds(2.0)


## The town loadout page (spec 04b §4, AC-119) at its fullest: two players, every trick bought,
## all nine pieces worn at the top stitch level (one copy of each: player 1 the first three).
func _visit_town_loadout(town: Town) -> void:
	for trick: TrickDef in TrickBook.all_tricks(town.layout):
		if not town.save.has_trick(String(trick.id)):
			town.save.tricks.append(String(trick.id))
	var worn: Array[PackedStringArray] = [
		PackedStringArray(["propeller_cap", "picnic_apron", "wind_up_key"]),
		PackedStringArray(["pin_cushion_hat", "raincoat", "lucky_button"]),
	]
	for player: int in worn.size():
		for slot: int in 3:
			var id: String = worn[player][slot]
			town.save.gear.add_pattern(id)
			town.save.gear.stitches[id] = 3
			town.save.gear.put_on(player, GearDef.SLOT_NAMES[slot], id)
	town.open_menu()
	town.menu.loadout_button.pressed.emit()
	await _check("town loadout (2 players, full)")
	town.menu.close()


## The sewing table (spec 09 §6, AC-104) with every kind of tile: sewn and worn at the top
## level, sewn, found, locked (the longest "drops this" text), and the Workshop at Lv 2 so the
## upgrade button and its price show too.
func _visit_sewing_table(town: Town) -> void:
	var workshop: TownBuilding = town.buildings[&"sewing_workshop"]
	var built: int = workshop.level
	workshop.level = 2
	town.save.building_levels["sewing_workshop"] = 2
	for id: String in ["lookout_cap", "pin_cushion_hat", "patch_vest", "jingle_bell", "raincoat"]:
		town.save.gear.add_pattern(id)
	town.save.gear.stitches["lookout_cap"] = 2
	town.save.gear.stitches["patch_vest"] = 1
	town.save.gear.put_on(0, "head", "lookout_cap")
	town.sewing.open(workshop)
	await _check("sewing table")
	town.sewing.table.close()
	workshop.level = built
	town.save.building_levels["sewing_workshop"] = built


## #324: Banane stands above the Party Shop (the lowest building) with the camera at the town's
## bottom edge; the info card must still be whole on screen.
func _card_at_bottom(town: Town, screen: String) -> void:
	var rect: Rect2 = town.buildings[&"party_shop"].spot.rect
	var hero: Player = Players.all(town.get_tree())[0]
	hero.global_position = Vector2(rect.get_center().x, rect.position.y - 40)
	town.camera.snap_to_players()
	await _check(screen)
	assert_true(town.card.visible, "the card shows at the Party Shop")
	assert_true(ScreenFit.world_fits(town.card, view.get_visible_rect()), "%s on screen" % screen)
	_check_world_labels([town.card])


## The town's moments at once with long words: Banane at a building (card and prompt), the
## "New weapons" toast with four long names and a "New buildings!" banner for three.
func _town_moments(town: Town) -> void:
	var rect: Rect2 = town.buildings[&"toy_box_armory"].spot.rect
	Players.all(town.get_tree())[0].global_position = Vector2(rect.get_center().x, rect.end.y + 40)
	var weapons: Array[UpgradeDef] = []
	for id: StringName in [&"sewing_pin_sniper", &"orbiting_needles", &"bouncy_yarn_ball"]:
		weapons.append(Town.UPGRADE_POOL.find(id))
	weapons.append(Town.UPGRADE_POOL.find(&"thimble_mortar"))
	town.unlock_toast.show_weapons(weapons)
	var names: String = "Toy Box Armory and Plush Hospital and Party Shop"
	town.show_banner("New buildings!", "%s can be rebuilt now" % names)
	town.tricks.toast.show_for("Plush Hospital")


## 6 weapons (long names), every item slot, all at their top level; player 2 gets the same build
## (two full weapon columns on the end screen).
func _fill_the_build(run: Run) -> void:
	run.dev_menu.max_everything()
	var players: Array[Player] = Players.all(run.get_tree())
	var first: Player = players[0]
	for other: Player in players.slice(1):
		for weapon: Weapon in other.weapons():
			weapon.get_parent().remove_child(weapon)
			weapon.free()
		for weapon: Weapon in first.weapons():
			var copy: Weapon = other.add_weapon(weapon.stats)
			while copy.level < weapon.level:
				copy.level_up()
		other.items = first.items.duplicate()
		other.item_levels = first.item_levels.duplicate()


## The two longest titles that can come together, both new (with their "New!" stickers).
func _longest_titles(end: EndScreen) -> void:
	var titles: Array[RunTitle] = []
	for words: String in ["Endless Explorer", "Evolution Expert"]:
		var title: RunTitle = RunTitle.new(words, words, 4)
		title.is_new = true
		titles.append(title)
	end.title_label.text = "Banane got stuffed"
	end.show_titles(titles)


func _free_a_plushie(run: Run) -> void:
	var plushie: TangledPlushie = run.start_rescue()
	plushie.freed.emit(Players.all(run.get_tree())[0])
