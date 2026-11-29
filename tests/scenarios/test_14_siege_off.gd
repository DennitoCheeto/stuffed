extends "res://tests/scenarios/run_scenario.gd"
## Scenario (spec 07 §0, AC-130 / AC-131): the night siege is switched off. These run with the
## real data. No expedition warns of or counts down to a siege, the town never turns to dusk, no
## siege element or text shows, the door starts an expedition (also with a due siege in the
## save), and damaged buildings are repaired for free on load.

const LOADOUT: LoadoutTexts = preload("res://data/ui/loadout_view.tres")
const WARDROBE: WardrobeRules = preload("res://data/town/wardrobe_rules.tres")
const DOOR: String = "E   Go to the Bedroom"


func _settle(town: Town) -> void:
	await wait_physics_frames(2)
	for i: int in roundi(15.0 * FPS):
		if not town.is_settling() and not town.is_banner_showing():
			return
		assert_false(_mentions_siege(town.banner_title.text), "banner: " + town.banner_title.text)
		await wait_physics_frames(1)


func _mentions_siege(text: String) -> bool:
	for word: String in ["horde", "siege", "night", "defend"]:
		if text.to_lower().contains(word):
			return true
	return false


func _assert_no_siege_in_town(town: Town) -> void:
	assert_false(town.calendar.visible, "no moon calendar")
	assert_null(town.dusk, "no dusk")


## Stands at the Bedroom door and returns what it offers.
func _door_prompt(town: Town) -> String:
	first_player().global_position = town.layout.spawn_position
	await wait_physics_frames(3)
	return town.prompt_label.text


func _give_up() -> EndScreen:
	var run: Run = main.current_screen as Run
	run.pause()
	run.pause_menu.quit_button.pressed.emit()
	await wait_physics_frames(2)
	return main.current_screen as EndScreen


func test_the_shipped_game_has_the_siege_switched_off() -> void:
	assert_false(SiegeRules.current().enabled)


func test_ac130_two_buildings_and_an_expedition_bring_no_warning() -> void:
	main.town.building_levels = {"toy_box_armory": 1, "lucky_jar": 1}
	var town: Town = await go_to_town()
	await _settle(town)
	_assert_no_siege_in_town(town)
	await start_run()
	var end: EndScreen = await _give_up()
	assert_false(end.brought_home.horde_label.visible, "no countdown line")
	assert_eq(main.town.siege_nights, -1, "no countdown started")


func test_ac130_a_running_countdown_stands_still_and_stays_hidden() -> void:
	main.town.building_levels = {"toy_box_armory": 1, "lucky_jar": 1}
	main.town.siege_nights = 2
	await start_run()
	var end: EndScreen = await _give_up()
	assert_false(end.brought_home.horde_label.visible)
	var town: Town = await go_to_town()
	await _settle(town)
	_assert_no_siege_in_town(town)
	# A run the game closed during is no night either.
	await start_run()
	main.save_now()
	main.load_town()
	assert_eq(main.town.siege_nights, 2, "kept for when the siege comes back")


func test_ac130_with_a_due_siege_the_door_starts_an_expedition() -> void:
	main.town.building_levels = {"toy_box_armory": 1, "lucky_jar": 1}
	main.town.siege_nights = 0
	var town: Town = await go_to_town()
	await _settle(town)
	_assert_no_siege_in_town(town)
	assert_eq(await _door_prompt(town), DOOR)
	await tap_action("p1_interact")
	await wait_physics_frames(2)
	var run: Run = main.current_screen as Run
	assert_not_null(run, "an expedition starts")
	assert_false(run is Siege, "not the siege")
	await _give_up()
	assert_eq(main.town.siege_nights, 0, "still due, for later")
	assert_eq(SaveStore.read().sieges_played, 0)


func test_ac130_no_siege_buttons_marks_or_promises_in_menus() -> void:
	main.town.building_levels = {"lucky_jar": 2}
	main.town.tricks.append("treasure_map")
	var town: Town = await go_to_town()
	await _settle(town)
	for button: String in [TownDevMenu.SIEGE_NOW, TownDevMenu.DAMAGE_ONE, TownDevMenu.REPAIR_ALL]:
		assert_false(town.dev_menu.buttons.has(button), "no dev button " + button)
	town.menu.open()
	town.menu.loadout_button.pressed.emit()
	await wait_physics_frames(2)
	var tag: FabricTag = town.menu.loadout_page.bonuses.trick_tags[&"treasure_map"]
	assert_false(tag.label.text.contains(LOADOUT.bedroom_only), "no Bedroom only mark")
	town.menu.close()
	town.wardrobe.open(0)
	await wait_physics_frames(2)
	var texts: PackedStringArray = []
	for label: Node in town.wardrobe.picker.find_children("*", "Label", true, false):
		texts.append((label as Label).text)
	assert_has(texts, WARDROBE.picker_hint_siege_off)
	assert_does_not_have(texts, WARDROBE.picker_hint, "no promise of a siege")


func test_ac131_loading_repairs_damaged_buildings_for_free() -> void:
	main.town.building_levels = {"snack_bar": 2, "lucky_jar": 1}
	main.town.materials = {"coins": 50, "stuffing": 3}
	main.town.damaged = PackedStringArray(["snack_bar", "lucky_jar"])
	main.town.siege_nights = 0
	main.town.sieges_played = 3
	main.town.sieges_won = 2
	SaveStore.write(main.town)
	# Read back once, so both sides list things in the save file's order.
	var before: TownSave = SaveStore.read()
	before.damaged.clear()
	main.load_town()
	assert_eq(main.town.damaged.size(), 0, "repaired")
	var saved: TownSave = SaveStore.read()
	assert_eq(saved.to_dict(), main.town.to_dict(), "saved at once")
	assert_eq(saved.damaged.size(), 0)
	assert_eq(saved.materials, {"coins": 50, "stuffing": 3} as Dictionary[String, int], "free")
	assert_eq(saved.building_levels["snack_bar"], 2)
	assert_eq(saved.siege_nights, 0)
	assert_eq(saved.sieges_played, 3)
	assert_eq(saved.sieges_won, 2)
	assert_eq(str(saved.to_dict()), str(before.to_dict()), "nothing else changed")
	var town: Town = await go_to_town()
	assert_false(town.buildings[&"snack_bar"].damaged, "it stands whole in town")
