extends GutTest
## Spec 11 §4.7 (AC-132): Lasso Lash, Bowling Buttons and Cat's Cradle each have their own strong
## signature colour, clearly different from their base weapon's, and a bigger shot (about twice the
## base shot where it was small). Danger colours and "quieter than the zombies" are swept for
## every colour in test_clarity_ladder.gd and test_12_evolution_readability.gd.

const LASSO: WeaponStats = preload("res://data/weapons/lasso_lash.tres")
const BOWLING: WeaponStats = preload("res://data/weapons/bowling_buttons.tres")
const CRADLE: WeaponStats = preload("res://data/weapons/cats_cradle.tres")
## Hue distance (degrees) that reads as "another colour".
const OTHER_HUE: float = 25.0
## Saturation that reads as a strong colour, not a pale tint.
const STRONG: float = 0.45


func _hue(color: Color) -> float:
	return color.h * 360.0


func _hue_gap(a: Color, b: Color) -> float:
	var gap: float = absf(_hue(a) - _hue(b))
	return minf(gap, 360.0 - gap)


func _assert_signature(color: Color, low: float, high: float, base: Color, what: String) -> void:
	assert_between(_hue(color), low, high, "%s: its signature hue" % what)
	assert_gt(color.s, STRONG, "%s: a strong colour" % what)
	var other: bool = _hue_gap(color, base) > OTHER_HUE or color.s - base.s > 0.25
	assert_true(other, "%s: clearly different from the base weapon" % what)
	assert_false(UiColors.is_danger(color), "%s: never a danger colour" % what)


func test_ac132_lasso_lash_is_rope_gold() -> void:
	var gold: Vector2 = Vector2(36.0, 50.0)
	_assert_signature(
		ProjectileLook.LASSO_COLOR, gold.x, gold.y, ProjectileLook.WHIP_COLOR, "lasso rope"
	)
	_assert_signature(
		LASSO.lasso_throw.rope_color, gold.x, gold.y, ProjectileLook.WHIP_COLOR, "roping rope"
	)


func test_ac132_bowling_buttons_are_cornflower_blue() -> void:
	var blue: Vector2 = Vector2(215.0, 235.0)
	var base: Color = ProjectileLook.BUTTON_COLOR
	_assert_signature(ProjectileLook.BOWLING_BUTTON_COLOR, blue.x, blue.y, base, "button")
	_assert_signature(BOWLING.zombie_bowling.streak_color, blue.x, blue.y, base, "speed streak")


func test_ac132_cats_cradle_is_violet() -> void:
	var violet: Vector2 = Vector2(265.0, 290.0)
	var base: Color = ProjectileLook.YARN_COLOR
	_assert_signature(ProjectileLook.CRADLE_YARN_COLOR, violet.x, violet.y, base, "ball")
	_assert_signature(CRADLE.yarn_cradle.thread_color, violet.x, violet.y, base, "thread")


func test_ac132_buttons_and_balls_are_about_twice_the_base_shot() -> void:
	assert_gte(BOWLING.shot_look.size, 1.9, "buttons about 2x (same part size as the base)")
	assert_gte(CRADLE.shot_look.size, 1.9, "balls about 2x (same part size as the base)")


func test_ac132_threads_are_about_twice_as_thick_and_the_lasso_rope_is_thicker() -> void:
	assert_gte(CRADLE.yarn_cradle.thread_width, 6.0, "threads twice the old 3 px")
	assert_gt(ProjectileLook.LASSO_THICKNESS, 0.2, "a thicker crescent than the whip's thread")
	assert_gte(LASSO.lasso_throw.rope_width, 5.0, "a thick rope while it swings")
