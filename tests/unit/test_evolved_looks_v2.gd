extends GutTest
## Spec 11 §4.7 (AC-132): Lasso Lash, Bowling Buttons and Cat's Cradle each have their own strong
## signature colour, clearly different from their base weapon's, and a bigger shot (about twice the
## base shot where it was small). Danger colours and "quieter than the zombies" are swept for
## every colour in test_clarity_ladder.gd and test_12_evolution_readability.gd.

## Hue distance (degrees) that reads as "another colour".
const OTHER_HUE: float = 25.0
## Saturation that reads as a strong colour, not a pale tint.
const STRONG: float = 0.45

# Loaded when the tests run, not preloaded: all of them preloaded together leaks resources on
# exit, which the CI type check counts as an error.
var _lasso: WeaponStats
var _bowling: WeaponStats
var _cradle: WeaponStats
var _volley: WeaponStats
var _storm: WeaponStats
var _snow: WeaponStats
var _hopscotch: WeaponStats
var _unzipper: WeaponStats
var _bomb: WeaponStats
var _bear: WeaponStats


func before_all() -> void:
	_lasso = load("res://data/weapons/lasso_lash.tres") as WeaponStats
	_bowling = load("res://data/weapons/bowling_buttons.tres") as WeaponStats
	_cradle = load("res://data/weapons/cats_cradle.tres") as WeaponStats
	_volley = load("res://data/weapons/pincushion_volley.tres") as WeaponStats
	_storm = load("res://data/weapons/sewing_storm.tres") as WeaponStats
	_snow = load("res://data/weapons/snow_day.tres") as WeaponStats
	_hopscotch = load("res://data/weapons/hopscotch_mortar.tres") as WeaponStats
	_unzipper = load("res://data/weapons/unzipper.tres") as WeaponStats
	_bomb = load("res://data/weapons/yarn_bomb.tres") as WeaponStats
	_bear = load("res://data/weapons/bear_slam.tres") as WeaponStats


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
		_lasso.lasso_throw.rope_color, gold.x, gold.y, ProjectileLook.WHIP_COLOR, "roping rope"
	)


func test_ac132_bowling_buttons_are_cornflower_blue() -> void:
	var blue: Vector2 = Vector2(215.0, 235.0)
	var base: Color = ProjectileLook.BUTTON_COLOR
	_assert_signature(ProjectileLook.BOWLING_BUTTON_COLOR, blue.x, blue.y, base, "button")
	_assert_signature(_bowling.zombie_bowling.streak_color, blue.x, blue.y, base, "speed streak")


func test_ac132_cats_cradle_is_violet() -> void:
	var violet: Vector2 = Vector2(265.0, 290.0)
	var base: Color = ProjectileLook.YARN_COLOR
	_assert_signature(ProjectileLook.CRADLE_YARN_COLOR, violet.x, violet.y, base, "ball")
	_assert_signature(_cradle.yarn_cradle.thread_color, violet.x, violet.y, base, "thread")


func test_ac132_buttons_and_balls_are_about_twice_the_base_shot() -> void:
	assert_gte(_bowling.shot_look.size, 1.9, "buttons about 2x (same part size as the base)")
	assert_gte(_cradle.shot_look.size, 1.9, "balls about 2x (same part size as the base)")


func test_ac132_threads_are_about_twice_as_thick_and_the_lasso_rope_is_thicker() -> void:
	assert_gte(_cradle.yarn_cradle.thread_width, 6.0, "threads twice the old 3 px")
	assert_gt(ProjectileLook.LASSO_THICKNESS, 0.2, "a thicker crescent than the whip's thread")
	assert_gte(_lasso.lasso_throw.rope_width, 5.0, "a thick rope while it swings")


func test_ac133_pincushion_volley_has_big_plum_headed_pins() -> void:
	var base: Color = ProjectileLook.PIN_HEAD_COLOR
	_assert_signature(ProjectileLook.VOLLEY_HEAD_COLOR, 280.0, 305.0, base, "pin head")
	assert_gte(_volley.shot_look.size, 1.9, "pins about 2x")
	assert_gt(ProjectileLook.VOLLEY_HEAD_RADIUS, 5.0, "a big head")


func test_ac133_sewing_storm_is_ice_blue_with_a_thicker_thread() -> void:
	var color: Color = _storm.stitch_up.thread_color
	assert_between(_hue(color), 195.0, 215.0, "ice blue")
	assert_gt(color.s, 0.4)
	assert_gte(_storm.stitch_up.thread_width, 4.0, "the thread reads clearly")
	assert_gte(_storm.shot_look.size, 1.9, "bigger needles")


func test_ac133_snow_day_is_frost_white_and_sky_with_a_bigger_ball() -> void:
	assert_between(_hue(_snow.shot_look.trail_color), 200.0, 220.0, "a sky-blue trail")
	assert_between(_hue(ProjectileLook.SNOWMAN_SCARF_COLOR), 195.0, 215.0, "sky-blue scarf")
	var ball: float = ProjectileLook.SNOW_DAY_RADIUS * _snow.shot_look.size
	assert_gte(ball, ProjectileLook.SNOWBALL_RADIUS * 2.0, "about 2x the base snowball")


func test_ac134_each_has_its_own_signature_colour() -> void:
	var thimble: Color = ProjectileLook.THIMBLE_COLOR
	_assert_signature(ProjectileLook.HOPSCOTCH_COLOR, 145.0, 170.0, thimble, "chalk mint")
	var zipper: Color = ProjectileLook.ZIPPER_COLOR
	_assert_signature(ProjectileLook.UNZIPPER_COLOR, 165.0, 182.0, zipper, "teal")
	var yarn: Color = ProjectileLook.YARN_COLOR
	_assert_signature(ProjectileLook.BOMB_COLOR, 180.0, 192.0, yarn, "turquoise")
	_assert_signature(ProjectileLook.BEAR_PAW_COLOR, 38.0, 48.0, ProjectileLook.PAW_COLOR, "honey")


func test_ac134_bigger_shots() -> void:
	assert_gte(_hopscotch.shot_look.size, 1.8, "a bigger thimble")
	assert_gte(_bomb.shot_look.size, 1.9, "a bigger bomb ball")
	assert_gt(_unzipper.shot_look.size, 1.5, "a chunkier zipper")
