extends "res://tests/scenarios/run_scenario.gd"
## Playtest round 2 (#394): every overlay menu has the sewn X in its top right corner (the town
## panels already did, #325). The X does what Back / Resume does: a page goes back to its menu,
## a menu closes, and the corkboard page closes everything.

## Room the X may keep from the panel's top right corner (the felt padding plus a little).
const CORNER: float = 60.0


func before_each() -> void:
	super()
	# Panels rest at once, so the X is where the player sees it. (After the boot: Main loads the
	# saved settings.)
	GameSettings.reduced_motion = true


func after_each() -> void:
	GameSettings.reduced_motion = false
	super()


## The X is visible in the top right corner of `panel` and covers none of its text; clicking it
## (its `pressed`; real mouse clicks on an X are covered by test_09) runs.
func _use_x(screen: String, panel: FeltPanel, x_button: CloseStitch) -> void:
	await wait_process_frames(3)
	assert_true(x_button.is_visible_in_tree(), "%s shows an X" % screen)
	var box: Rect2 = panel.content.get_global_rect()
	var x: Rect2 = x_button.get_global_rect()
	assert_true(box.encloses(x), "%s: the X is on the panel" % screen)
	assert_lt(box.end.x - x.end.x, CORNER, "%s: the X is at the right edge" % screen)
	assert_lt(x.position.y - box.position.y, CORNER, "%s: the X is at the top" % screen)
	for label: Node in panel.content.find_children("*", "Label", true, false):
		var words: Label = label as Label
		if not words.is_visible_in_tree() or words.text.is_empty():
			continue
		assert_false(
			x.intersects(_text_rect(words)), '%s: the X covers "%s"' % [screen, words.text]
		)
	x_button.pressed.emit()
	await wait_process_frames(3)


## The rect the words of `label` take (a centred label is often much wider than its words).
func _text_rect(label: Label) -> Rect2:
	var rect: Rect2 = label.get_global_rect()
	var words: float = minf(label.get_minimum_size().x, rect.size.x)
	match label.horizontal_alignment:
		HORIZONTAL_ALIGNMENT_CENTER:
			rect.position.x += (rect.size.x - words) / 2.0
		HORIZONTAL_ALIGNMENT_RIGHT:
			rect.position.x += rect.size.x - words
	rect.size.x = words
	return rect


func test_the_pause_menu_and_its_pages_close_with_their_x() -> void:
	var run: Run = await start_run()
	run.spawner.active = false
	run.pause()
	var menu: PauseMenu = run.pause_menu
	menu.show_loadout()
	await _use_x("loadout page", menu.loadout_page.panel, menu.loadout_page.close_button)
	assert_false(menu.loadout_page.visible, "the X leaves the loadout page")
	assert_true(menu.panel.visible, "back in the pause menu")
	menu.show_recipes()
	await _use_x("recipes page", menu.recipes_page.panel, menu.recipes_page.close_button)
	assert_false(menu.recipes_page.visible, "the X leaves the recipes page")
	assert_true(menu.panel.visible, "back in the pause menu")
	menu.show_settings()
	for tab: int in SettingsPanel.TAB_NAMES.size():
		menu.settings.show_tab(tab)
		await wait_process_frames(3)
		assert_true(menu.settings.close_button.is_visible_in_tree(), "an X on tab %d" % tab)
	await _use_x("settings", menu.settings.panel, menu.settings.close_button)
	assert_false(menu.settings.is_open(), "the X closes Settings")
	assert_true(menu.panel.visible, "back in the pause menu")
	assert_true(run.is_frozen(), "the run still waits")
	await _use_x("pause menu", menu.panel, menu.close_button)
	assert_false(menu.is_open(), "the X closes the pause menu")
	assert_false(run.is_frozen(), "the run goes on")


func test_the_town_menu_and_loadout_close_with_their_x() -> void:
	var town: Town = await go_to_town()
	var menu: TownMenu = town.menu
	await tap_action("pause")
	assert_true(menu.is_open(), "the town menu is open")
	menu.loadout_button.pressed.emit()
	var page: TownLoadoutPage = menu.loadout_page
	await _use_x("town loadout", page.panel, page.close_button)
	assert_false(page.visible, "the X leaves the loadout page")
	assert_true(menu.panel.visible, "back in the town menu")
	await _use_x("town menu", menu.panel, menu.close_button)
	assert_false(menu.is_open(), "the X closes the town menu")
	assert_eq(town.process_mode, Node.PROCESS_MODE_INHERIT, "the town goes on")


func test_the_x_on_the_corkboard_page_closes_everything() -> void:
	var town: Town = await go_to_town()
	town._open_loadout(true)
	var page: TownLoadoutPage = town.menu.loadout_page
	await _use_x("corkboard page", page.panel, page.close_button)
	assert_false(town.menu.is_open(), "nothing of the menu stays")
	assert_eq(town.process_mode, Node.PROCESS_MODE_INHERIT, "the town goes on")


## The harness: a slow frame (as on a busy CI machine) packs several physics frames into one
## rendered frame; a tap must still reach the menus.
func test_a_tap_of_esc_still_arrives_after_a_slow_frame() -> void:
	var town: Town = await go_to_town()
	await wait_process_frames(1)
	OS.delay_msec(300)
	await wait_physics_frames(1)
	await tap_action("pause")
	assert_true(town.menu.is_open(), "the town menu is open")
