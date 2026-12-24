class_name ProjectileLook
extends RefCounted
## The felt shots (banana peel, sewing pin, needle, button, cloud, yarn ball, thimble and its
## shadow, yarn burst, whip lash, zipper beam), the zombies' stuffing ball and the bloater's
## cloud, drawn once into the FeltAtlas. Shapes are in "atlas units": three times the on-screen
## size, for a sharp bake.
## Players' shots are soft and quiet; enemy bullets are bright with a dark outline (vision §6.1).

const DRAW_SCALE: float = 1.0 / 3.0
const UNITS: float = 3.0
const PEEL: StringName = &"shot/peel"
const PIN: StringName = &"shot/pin"
const NEEDLE: StringName = &"shot/needle"
const BUTTON: StringName = &"shot/button"
const CLOUD: StringName = &"shot/cloud"
const YARN: StringName = &"shot/yarn"
const THIMBLE: StringName = &"shot/thimble"
const SHADOW: StringName = &"shot/shadow"
const RING: StringName = &"shot/ring"
const DISC: StringName = &"shot/disc"
const DUST: StringName = &"shot/dust"
const BURST: StringName = &"shot/burst"
const BOMB_BURST: StringName = &"shot/bomb_burst"
const WHIP: StringName = &"shot/whip"
const ZIPPER: StringName = &"shot/zipper"
const SPLIT_PEEL: StringName = &"shot/split_peel"
const FLOOR_PEEL: StringName = &"shot/floor_peel"
const VOLLEY_PIN: StringName = &"shot/volley_pin"
const STORM_NEEDLE: StringName = &"shot/storm_needle"
const FROST: StringName = &"shot/frost"
const CHALK_SQUARES: Array[StringName] = [&"shot/chalk_1", &"shot/chalk_2", &"shot/chalk_3"]
const PAW_PRINT: StringName = &"shot/paw_print"
const BOMB_BALL: StringName = &"shot/bomb_ball"
const GLITTER: StringName = &"shot/glitter"
const SPARKLE: StringName = &"shot/sparkle"
const SNOWBALL: StringName = &"shot/snowball"
const PAW: StringName = &"shot/paw"
const SNOW_DAY_BALL: StringName = &"shot/snow_day_ball"
const SNOWMAN: StringName = &"shot/snowman"
const BEAR_PAW: StringName = &"shot/bear_paw"
const CRADLE_YARN: StringName = &"shot/cradle_yarn"
const BOWLING_BUTTON: StringName = &"shot/bowling_button"
const COMFY_PUFF: StringName = &"shot/comfy_puff"
const COMFY_AURA: StringName = &"shot/comfy_aura"
const COMFY_TUFT: StringName = &"shot/comfy_tuft"
const HOPSCOTCH_THIMBLE: StringName = &"shot/hopscotch_thimble"
const LASSO: StringName = &"shot/lasso"
const UNZIPPER: StringName = &"shot/unzipper"
const BULLET: StringName = &"bullet/stuffing"
const HAZARD: StringName = &"bullet/cloud"
## On-screen radius of the stuffing ball part; bigger bullets scale it.
const BULLET_RADIUS: float = 8.0
## On-screen radius the bloater cloud is drawn at; bigger clouds scale it.
const HAZARD_RADIUS: float = 40.0
## The peel is a real little banana (#341), drawn a little bigger than its outline numbers: half
## its length, its thickness in the middle and how much it curves, in on-screen pixels.
const PEEL_SIZE: float = 1.3
const BANANA_HALF_LENGTH: float = 15.0
const BANANA_THICKNESS: float = 5.0
const BANANA_CURVE: float = 6.0
const PEEL_COLOR: Color = Color("#efe3a0")
## The banana's ridge (a slightly deeper yellow), its stem and its dark tip: soft olive browns,
## never the enemies' danger orange (vision §6).
const PEEL_RIDGE_COLOR: Color = Color("#d9cc84")
const PEEL_STEM_COLOR: Color = Color("#8a8058")
const PEEL_TIP_COLOR: Color = Color("#5f5844")
const PIN_LENGTH: float = 30.0
const PIN_SHAFT_COLOR: Color = Color("#d9d6e3")
const PIN_HEAD_COLOR: Color = Color("#7e9ad8")
const NEEDLE_LENGTH: float = 30.0
const NEEDLE_COLOR: Color = Color("#cfd3e0")
const BUTTON_RADIUS: float = 7.0
const BUTTON_COLOR: Color = Color("#8fc9b9")
const BUTTON_HOLE_COLOR: Color = Color("#4f7f73")
## On-screen radius the cloud and the shadow are drawn at; bigger areas scale them.
const CLOUD_RADIUS: float = 40.0
const CLOUD_COLOR: Color = Color("#e9e2f2")
const YARN_RADIUS: float = 9.0
const YARN_COLOR: Color = Color("#e98aa8")
const YARN_STRAND_COLOR: Color = Color("#a65a8e")
const THIMBLE_SIZE: float = 1.4
const THIMBLE_COLOR: Color = Color("#c9c3b4")
const THIMBLE_DOT_COLOR: Color = Color("#8d8676")
const SHADOW_RADIUS: float = 30.0
const SHADOW_COLOR: Color = Color("#1a1620")
const SHADOW_RIM_COLOR: Color = Color("#d8d0c0")
## The mortar's landing ring and its fill: drawn RING_RADIUS across, scaled to the hit area.
## Soft banana cream, never enemy red/orange (vision §6, hard rule 9).
const RING_RADIUS: float = 40.0
const RING_WIDTH: float = 3.0
const RING_COLOR: Color = Color("#f3e3a2")
const RING_STITCH_COLOR: Color = Color("#c9b878")
const DUST_RADIUS: float = 8.0
const DUST_COLOR: Color = Color("#e6dccb")
## On-screen sizes the burst, the whip's arc and the zipper are drawn at; weapons scale them.
const BURST_RADIUS: float = 40.0
const WHIP_RADIUS: float = 100.0
## Width of the whip's arc in degrees (the weapon's spread is drawn at this width).
const WHIP_ARC: float = 120.0
const WHIP_COLOR: Color = Color("#f0d78c")
const ZIPPER_LENGTH: float = 400.0
const ZIPPER_COLOR: Color = Color("#8fc4d9")
const ZIPPER_TEETH_COLOR: Color = Color("#dfeef4")
## Pincushion Volley's pins have a big plum head (spec 11 §4.7).
const VOLLEY_HEAD_RADIUS: float = 6.0
## Snow Day's frost patch, on-screen radius as baked (tinted by `Snowmen.patch_color`).
const FROST_RADIUS: float = 40.0
## Hopscotch Mortar's chalk square (side) and Bear Slam's paw print (radius), on-screen size as
## baked; both white, tinted by their rules (spec 11 §4.7).
const CHALK_SIDE: float = 60.0
const PAW_PRINT_RADIUS: float = 40.0
## Evolved weapons' shots (spec 02 §20): their own soft colours, never enemy red/orange.
## Banana Split (#341): a ripe lemon-yellow banana in the air (its trail stays mint), and an
## opened peel with three floppy flaps on the floor, pale inside.
const SPLIT_PEEL_COLOR: Color = Color("#f2e872")
const SPLIT_RIDGE_COLOR: Color = Color("#d8cc52")
const FLOOR_PEEL_INSIDE_COLOR: Color = Color("#f7f1cf")
const FLOOR_PEEL_FLAP_LENGTH: float = 13.0
const FLOOR_PEEL_FLAP_WIDTH: float = 7.0
const VOLLEY_SHAFT_COLOR: Color = Color("#dfe3ee")
const VOLLEY_HEAD_COLOR: Color = Color("#b45cc4")
const STORM_NEEDLE_COLOR: Color = Color("#a8dcff")
const STORM_EYE_COLOR: Color = Color("#f4fbff")
const BOMB_COLOR: Color = Color("#3fd0dc")
const BOMB_STRAND_COLOR: Color = Color("#1f8792")
## Glitter speck (trail) and sparkle pop (hit flash): white felt stars, tinted by the ShotLook.
const GLITTER_RADIUS: float = 5.0
const SPARKLE_RADIUS: float = 30.0
const BULLET_COLOR: Color = Color("#ff3d6e")
const BULLET_CORE_COLOR: Color = Color("#ffe1ea")
const BULLET_OUTLINE_COLOR: Color = Color("#14101a")
## Paw Swat (Böbö, spec 08 §3): a fat soft swipe with three claw marks, calm tan (Böbö's brown
## would read as danger).
const PAW_RADIUS: float = 70.0
const PAW_ARC: float = 120.0
const PAW_COLOR: Color = Color("#e6d4b4")
const PAW_CLAW_COLOR: Color = Color("#a99274")
## Snowball Toss (Pip, spec 08 §3): a lumpy snowball with a blue shade.
const SNOWBALL_RADIUS: float = 7.0
const SNOWBALL_COLOR: Color = Color("#f6f9fd")
const SNOWBALL_SHADE_COLOR: Color = Color("#c6d8ec")
## Snow Day (spec 10 §3): a bigger icy snowball, and the snowman it builds (three snowballs, a
## pale nose, soft eyes and a light blue scarf; nothing orange or red).
const SNOW_DAY_RADIUS: float = 9.5
const SNOW_DAY_SHADE_COLOR: Color = Color("#a8dff2")
const SNOWMAN_HEIGHT: float = 52.0
const SNOWMAN_NOSE_COLOR: Color = Color("#f0cfae")
const SNOWMAN_EYE_COLOR: Color = Color("#5d5a6e")
const SNOWMAN_SCARF_COLOR: Color = Color("#62bdf0")
## Bear Slam (spec 10 §3): a bigger honey-cream paw swipe.
const BEAR_PAW_COLOR: Color = Color("#e8bc52")
const BEAR_PAW_CLAW_COLOR: Color = Color("#9c8448")
## Cat's Cradle (spec 11 §4.1, §4.7): a big violet yarn ball.
const CRADLE_YARN_COLOR: Color = Color("#b873ee")
const CRADLE_STRAND_COLOR: Color = Color("#7a45a8")
## Bowling Buttons (spec 11 §4.2, §4.7): a cornflower-blue button with deep blue holes.
const BOWLING_BUTTON_COLOR: Color = Color("#7d93f2")
const BOWLING_HOLE_COLOR: Color = Color("#3e4f9e")
## Comfy Cloud (spec 11 §4.3): a pale sky-blue fluff puff for its trail.
const COMFY_PUFF_COLOR: Color = Color("#dfe9f6")
## Comfy Cloud v2 (spec 11 §4.3b): a soft cream aura with a lighter middle, and cream fluff tufts.
const COMFY_AURA_COLOR: Color = Color("#efe4cc")
const COMFY_AURA_MIDDLE_COLOR: Color = Color("#f6efdf")
const COMFY_TUFT_COLOR: Color = Color("#f3ead6")
## Hopscotch Mortar (spec 11 §4.4): a bigger mint thimble with deeper dimples.
const HOPSCOTCH_COLOR: Color = Color("#6fd6ad")
const HOPSCOTCH_DOT_COLOR: Color = Color("#3a8a6c")
## Lasso Lash (spec 11 §4.5, §4.7): a thick rope-gold crescent, twisted like a rope, with a big
## lasso loop at its tip.
const LASSO_COLOR: Color = Color("#e0b040")
const LASSO_TWIST_COLOR: Color = Color("#b48a2c")
const LASSO_LOOP_COLOR: Color = Color("#c79a35")
## How thick the rope crescent is in the middle (share of its radius), and its twist marks.
const LASSO_THICKNESS: float = 0.32
const LASSO_TWISTS: int = 12
## Unzipper (spec 11 §4.6): a sea-green zipper with pale teeth.
const UNZIPPER_COLOR: Color = Color("#2fb3a8")
const UNZIPPER_TEETH_COLOR: Color = Color("#dbf7f2")


static func make_parts() -> Dictionary[StringName, FeltPiece]:
	return {
		PEEL: _banana(),
		PIN: _pin(),
		NEEDLE: _needle(),
		BUTTON: _button(),
		CLOUD: _cloud(),
		YARN: _yarn(),
		THIMBLE: _thimble(),
		SHADOW: _shadow(),
		RING: _ring(),
		DISC: _disc(),
		DUST: _dust(),
		BURST: _burst(),
		BOMB_BURST: _burst(BOMB_COLOR, BOMB_STRAND_COLOR),
		WHIP: _whip(),
		ZIPPER: _zipper(),
		SPLIT_PEEL: _banana(SPLIT_PEEL_COLOR, SPLIT_RIDGE_COLOR),
		FLOOR_PEEL: _floor_peel(),
		VOLLEY_PIN: _pin(VOLLEY_SHAFT_COLOR, VOLLEY_HEAD_COLOR, VOLLEY_HEAD_RADIUS),
		FROST: _frost(),
		CHALK_SQUARES[0]: _chalk(1),
		CHALK_SQUARES[1]: _chalk(2),
		CHALK_SQUARES[2]: _chalk(3),
		PAW_PRINT: _paw_print(),
		STORM_NEEDLE: _needle(STORM_NEEDLE_COLOR, STORM_EYE_COLOR),
		BOMB_BALL: _yarn(BOMB_COLOR, BOMB_STRAND_COLOR),
		GLITTER: _star(GLITTER_RADIUS, 4),
		SPARKLE: _star(SPARKLE_RADIUS, 8),
		SNOWBALL: _snowball(),
		PAW: _paw(),
		SNOW_DAY_BALL: _snowball(SNOW_DAY_RADIUS, SNOW_DAY_SHADE_COLOR),
		SNOWMAN: _snowman(),
		BEAR_PAW: _paw(BEAR_PAW_COLOR, BEAR_PAW_CLAW_COLOR),
		CRADLE_YARN: _yarn(CRADLE_YARN_COLOR, CRADLE_STRAND_COLOR),
		BOWLING_BUTTON: _button(BOWLING_BUTTON_COLOR, BOWLING_HOLE_COLOR),
		COMFY_PUFF: _cloud(COMFY_PUFF_COLOR),
		COMFY_AURA: _aura(),
		COMFY_TUFT: _cloud(COMFY_TUFT_COLOR),
		HOPSCOTCH_THIMBLE: _thimble(HOPSCOTCH_COLOR, HOPSCOTCH_DOT_COLOR),
		LASSO: _lasso(),
		UNZIPPER: _zipper(UNZIPPER_COLOR, UNZIPPER_TEETH_COLOR, 1.7),
		BULLET: _bullet(),
		HAZARD: _hazard(),
	}


## Makes `sprite` show part `key` at its on-screen size (times `size_factor`).
static func apply(sprite: Sprite2D, key: StringName, size_factor: float = 1.0) -> void:
	FeltAtlas.show_part(sprite, key)
	sprite.scale *= DRAW_SCALE * size_factor


static func _scaled(points: PackedVector2Array, factor: float) -> PackedVector2Array:
	var result: PackedVector2Array = []
	for point: Vector2 in points:
		result.append(point * factor)
	return result


## A curved banana around the pivot (a smile shape: ends up), thick in the middle and tapering to
## both ends, with a deeper ridge along its back, a stem at the right end and a dark tip at the
## left.
static func _banana(color: Color = PEEL_COLOR, ridge_color: Color = PEEL_RIDGE_COLOR) -> FeltPiece:
	var banana: FeltPiece = FeltPiece.new()
	var unit: float = PEEL_SIZE * UNITS
	var top: PackedVector2Array = []
	var bottom: PackedVector2Array = []
	var ridge: PackedVector2Array = []
	var steps: int = 16
	for i: int in steps + 1:
		var x: float = lerpf(-1.0, 1.0, float(i) / steps)
		var middle: float = BANANA_CURVE * (0.5 - x * x)
		var half: float = BANANA_THICKNESS * pow(maxf(1.0 - x * x, 0.0), 0.6) + 0.6
		var along: float = x * BANANA_HALF_LENGTH
		top.append(Vector2(along, middle - half) * unit)
		bottom.append(Vector2(along, middle + half) * unit)
		if absf(x) < 0.8:
			ridge.append(Vector2(along, middle + half * 0.35) * unit)
	bottom.reverse()
	top.append_array(bottom)
	banana.polygon = top
	banana.color = color
	banana.add_line(ridge, ridge_color, 1.6 * unit)
	var right: Vector2 = Vector2(BANANA_HALF_LENGTH, BANANA_CURVE * -0.5)
	var stem: PackedVector2Array = FeltShapes.points(
		PackedFloat32Array([-1.5, -1.6, 3.5, -3.4, 4.2, -1.2, -0.5, 1.4])
	)
	banana.add_layer(_scaled(FeltShapes.shifted(stem, right), unit), PEEL_STEM_COLOR)
	var left: Vector2 = Vector2(-BANANA_HALF_LENGTH, BANANA_CURVE * -0.5)
	banana.add_layer(FeltShapes.circle(left * unit, 1.4 * unit, 10), PEEL_TIP_COLOR)
	return banana


## The classic cartoon banana peel lying on the floor: a short stub standing up with its stem on
## top and three wide flaps flopping down and out from it, each pale inside with a dark tip.
static func _floor_peel() -> FeltPiece:
	var peel: FeltPiece = FeltPiece.new()
	var unit: float = PEEL_SIZE * UNITS
	peel.polygon = _scaled(FeltShapes.ellipse(Vector2(0.0, -3.5), Vector2(3.6, 6.0), 18), unit)
	peel.color = SPLIT_PEEL_COLOR
	for angle: float in [160.0, 90.0, 20.0]:
		var flap: PackedVector2Array = _flap(FLOOR_PEEL_FLAP_WIDTH)
		var inside: PackedVector2Array = _flap(FLOOR_PEEL_FLAP_WIDTH * 0.45, 0.78)
		peel.add_layer(
			_scaled(FeltShapes.rotated(flap, Vector2.ZERO, angle), unit), SPLIT_PEEL_COLOR
		)
		var inner: PackedVector2Array = FeltShapes.rotated(inside, Vector2.ZERO, angle)
		peel.add_layer(_scaled(inner, unit), FLOOR_PEEL_INSIDE_COLOR)
		var tip: Vector2 = Vector2.from_angle(deg_to_rad(angle)) * FLOOR_PEEL_FLAP_LENGTH
		peel.add_layer(FeltShapes.circle(tip * unit, 1.3 * unit, 10), PEEL_TIP_COLOR)
	peel.add_layer(
		_scaled(FeltShapes.ellipse(Vector2(0.0, -2.5), Vector2(3.2, 4.6), 16), unit),
		SPLIT_PEEL_COLOR
	)
	var stem: PackedVector2Array = FeltShapes.points(
		PackedFloat32Array([-1.2, -8.5, 1.2, -8.5, 1.6, -11.5, -0.6, -11.8])
	)
	peel.add_layer(_scaled(stem, unit), PEEL_STEM_COLOR)
	return peel


## One peel flap along +x from the middle: widest near its root, tapering to a round tip that
## curls a little to the side. `reach` shortens it (the pale inside).
static func _flap(width: float, reach: float = 1.0) -> PackedVector2Array:
	var left: PackedVector2Array = []
	var right: PackedVector2Array = []
	var steps: int = 10
	for i: int in steps + 1:
		var t: float = float(i) / steps
		var x: float = t * FLOOR_PEEL_FLAP_LENGTH * reach
		var half: float = width * 0.5 * sin(PI * (0.15 + 0.85 * t)) + 0.4
		var curl: float = 2.0 * t * t
		left.append(Vector2(x, curl - half))
		right.append(Vector2(x, curl + half))
	right.reverse()
	left.append_array(right)
	return left


## Points along +x: the tip at the pivot, the round head at the back.
static func _pin(
	shaft_color: Color = PIN_SHAFT_COLOR,
	head_color: Color = PIN_HEAD_COLOR,
	head_radius: float = 4.0,
) -> FeltPiece:
	var pin: FeltPiece = FeltPiece.new()
	pin.soft = false
	var shaft: PackedVector2Array = FeltShapes.points(
		PackedFloat32Array([-PIN_LENGTH, -1.5, 0, -1.5, 7, 0, 0, 1.5, -PIN_LENGTH, 1.5])
	)
	pin.polygon = _scaled(shaft, UNITS)
	pin.color = shaft_color
	var head: Vector2 = Vector2(-PIN_LENGTH, 0.0) * UNITS
	pin.add_layer(FeltShapes.circle(head, head_radius * UNITS), head_color)
	return pin


## Points along +x like the pin: thin, with a little eye at the back.
static func _needle(color: Color = NEEDLE_COLOR, eye_color: Color = BUTTON_HOLE_COLOR) -> FeltPiece:
	var needle: FeltPiece = FeltPiece.new()
	needle.soft = false
	var half: float = NEEDLE_LENGTH / 2.0
	var shaft: PackedVector2Array = FeltShapes.points(
		PackedFloat32Array([-half, -2.4, half - 6, -2, half, 0, half - 6, 2, -half, 2.4])
	)
	needle.polygon = _scaled(shaft, UNITS)
	needle.color = color
	var eye_center: Vector2 = Vector2(-half + 4.0, 0.0) * UNITS
	var eye: PackedVector2Array = FeltShapes.ellipse(eye_center, Vector2(2.6, 1.1) * UNITS)
	needle.add_layer(eye, eye_color)
	return needle


static func _button(
	color: Color = BUTTON_COLOR, hole_color: Color = BUTTON_HOLE_COLOR
) -> FeltPiece:
	var button: FeltPiece = FeltPiece.new()
	var radius: float = BUTTON_RADIUS * UNITS
	button.polygon = FeltShapes.circle(Vector2.ZERO, radius, 20)
	button.color = color
	for hole: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		button.add_layer(FeltShapes.circle(hole * radius * 0.28, radius * 0.14), hole_color)
	return button


## A round puff of stuffing with smaller puffs around its edge; fills CLOUD_RADIUS.
static func _cloud(color: Color = CLOUD_COLOR) -> FeltPiece:
	var cloud: FeltPiece = FeltPiece.new()
	var radius: float = CLOUD_RADIUS * UNITS
	cloud.polygon = FeltShapes.circle(Vector2.ZERO, radius * 0.8, 28)
	cloud.color = color
	for i: int in 7:
		var at: Vector2 = Vector2.from_angle(TAU * i / 7.0) * radius * 0.62
		cloud.add_layer(FeltShapes.circle(at, radius * 0.36), color.lightened(0.15))
	return cloud


## The Comfy Cloud's aura: a soft round cushion with a lighter middle; fills CLOUD_RADIUS.
static func _aura() -> FeltPiece:
	var aura: FeltPiece = FeltPiece.new()
	var radius: float = CLOUD_RADIUS * UNITS
	aura.polygon = FeltShapes.circle(Vector2.ZERO, radius, 48)
	aura.color = COMFY_AURA_COLOR
	aura.add_layer(FeltShapes.circle(Vector2.ZERO, radius * 0.62, 40), COMFY_AURA_MIDDLE_COLOR)
	return aura


static func _yarn(color: Color = YARN_COLOR, strand_color: Color = YARN_STRAND_COLOR) -> FeltPiece:
	var ball: FeltPiece = FeltPiece.new()
	var radius: float = YARN_RADIUS * UNITS
	ball.polygon = FeltShapes.circle(Vector2.ZERO, radius, 22)
	ball.color = color
	for offset: float in [-0.45, 0.0, 0.45]:
		var strand: PackedVector2Array = FeltShapes.ellipse(
			Vector2(offset * radius, 0.0), Vector2(radius * 0.18, radius * 0.85), 12
		)
		ball.add_line(strand, strand_color, 2.0 * UNITS)
	return ball


## Upside down like a little bucket: wide rim at the bottom, dimples on the side.
static func _thimble(
	color: Color = THIMBLE_COLOR, dot_color: Color = THIMBLE_DOT_COLOR
) -> FeltPiece:
	var unit: float = THIMBLE_SIZE * UNITS
	var thimble: FeltPiece = FeltPiece.new()
	thimble.polygon = _scaled(
		FeltShapes.points(PackedFloat32Array([-7, 8, -5, -6, 0, -9, 5, -6, 7, 8])), unit
	)
	thimble.color = color
	for y: float in [-3.0, 2.0]:
		for x: float in [-2.5, 0.0, 2.5]:
			var dimple: PackedVector2Array = FeltShapes.circle(Vector2(x, y) * unit, 0.9 * unit, 8)
			thimble.add_layer(dimple, dot_color)
	var rim: PackedVector2Array = FeltShapes.ellipse(Vector2(0, 8) * unit, Vector2(8, 2) * unit)
	thimble.add_layer(rim, color.darkened(0.15))
	return thimble


## A lumpy snowball: a white ball, a blue shade on its lower side and a few lumps.
static func _snowball(
	size: float = SNOWBALL_RADIUS, shade_color: Color = SNOWBALL_SHADE_COLOR
) -> FeltPiece:
	var radius: float = size * UNITS
	var ball: FeltPiece = FeltPiece.new()
	ball.polygon = FeltShapes.circle(Vector2.ZERO, radius, 14)
	ball.color = SNOWBALL_COLOR
	var shade: PackedVector2Array = FeltShapes.ellipse(
		Vector2(radius * 0.15, radius * 0.4), Vector2(radius * 0.75, radius * 0.45)
	)
	ball.add_layer(shade, shade_color)
	for lump: Vector2 in [Vector2(-0.45, -0.35), Vector2(0.3, -0.5), Vector2(-0.1, 0.05)]:
		var dot: PackedVector2Array = FeltShapes.circle(lump * radius, radius * 0.18, 8)
		ball.add_layer(dot, shade_color.lightened(0.4))
	return ball


## Snow Day's snowman, standing on the pivot (its feet): three stacked snowballs, a scarf, two
## soft eyes and a pale nose; SNOWMAN_HEIGHT tall.
static func _snowman() -> FeltPiece:
	var unit: float = SNOWMAN_HEIGHT / 52.0 * UNITS
	var man: FeltPiece = FeltPiece.new()
	man.polygon = FeltShapes.circle(Vector2(0, -14) * unit, 14.0 * unit, 18)
	man.color = SNOWBALL_COLOR
	man.add_layer(FeltShapes.circle(Vector2(0, -33) * unit, 10.0 * unit, 16), SNOWBALL_COLOR)
	man.add_layer(FeltShapes.circle(Vector2(0, -46) * unit, 7.0 * unit, 14), SNOWBALL_COLOR)
	var shade: PackedVector2Array = FeltShapes.ellipse(Vector2(3, -8) * unit, Vector2(10, 5) * unit)
	man.add_layer(shade, SNOW_DAY_SHADE_COLOR)
	var scarf: PackedVector2Array = FeltShapes.points(
		PackedFloat32Array([-10, -43, 10, -43, 10, -37, 8, -37, 10, -25, 3, -25, 2, -37, -10, -37])
	)
	man.add_layer(_scaled(scarf, unit), SNOWMAN_SCARF_COLOR)
	for x: float in [-2.6, 2.6]:
		man.add_layer(FeltShapes.circle(Vector2(x, -48) * unit, 1.3 * unit, 8), SNOWMAN_EYE_COLOR)
	var nose: PackedVector2Array = FeltShapes.points(PackedFloat32Array([0, -46.5, 7, -45, 0, -44]))
	man.add_layer(_scaled(nose, unit), SNOWMAN_NOSE_COLOR)
	for y: float in [-30.0, -24.0, -17.0]:
		man.add_layer(FeltShapes.circle(Vector2(0, y) * unit, 1.2 * unit, 8), SNOWMAN_EYE_COLOR)
	return man


## A jagged white splash of frost (tinted where it is used); FROST_RADIUS across.
static func _frost() -> FeltPiece:
	var frost: FeltPiece = FeltPiece.new()
	frost.soft = false
	var outline: PackedVector2Array = []
	for i: int in 24:
		var reach: float = 1.0 if i % 2 == 0 else (0.62 if i % 4 == 1 else 0.76)
		outline.append(Vector2.from_angle(TAU * i / 24.0) * FROST_RADIUS * reach * UNITS)
	frost.polygon = outline
	frost.color = Color.WHITE
	return frost


## A chalked hopscotch square with its number (1 to 3), in white chalk strokes (tinted where it is
## used); CHALK_SIDE long.
static func _chalk(number: int) -> FeltPiece:
	var chalk: FeltPiece = FeltPiece.new()
	chalk.soft = false
	var half: float = CHALK_SIDE / 2.0 * UNITS
	var square: PackedVector2Array = [
		Vector2(-half, -half),
		Vector2(half, -half),
		Vector2(half, half),
		Vector2(-half, half),
	]
	square.append(square[0])
	chalk.add_line(square, Color.WHITE, 4.0 * UNITS)
	var strokes: Array[PackedFloat32Array] = [
		PackedFloat32Array([-6, -9, 1, -15, 1, 15]),
		PackedFloat32Array([-9, -9, -4, -15, 6, -15, 9, -8, -9, 15, 10, 15]),
		PackedFloat32Array([-9, -15, 9, -15, 0, -2, 9, 5, 4, 15, -9, 13]),
	]
	var digit: PackedVector2Array = FeltShapes.points(strokes[number - 1])
	chalk.add_line(_scaled(digit, UNITS), Color.WHITE, 4.5 * UNITS)
	return chalk


## A bear's paw print, toes up: a wide pad and four toes (white, tinted where it is used);
## PAW_PRINT_RADIUS across from the middle.
static func _paw_print() -> FeltPiece:
	var print_piece: FeltPiece = FeltPiece.new()
	print_piece.soft = false
	var unit: float = PAW_PRINT_RADIUS * UNITS
	var pad: Vector2 = Vector2(0.62, 0.5) * unit
	print_piece.polygon = FeltShapes.ellipse(Vector2(0.0, 0.3) * unit, pad, 24)
	print_piece.color = Color.WHITE
	var toes: PackedVector2Array = [
		Vector2(-0.72, -0.28),
		Vector2(-0.27, -0.68),
		Vector2(0.27, -0.68),
		Vector2(0.72, -0.28),
	]
	for toe: Vector2 in toes:
		print_piece.add_layer(FeltShapes.circle(toe * unit, 0.22 * unit, 14), Color.WHITE)
	return print_piece


## A flat dark ellipse with a pale rim (readable on the dark floor); fills SHADOW_RADIUS across.
static func _shadow() -> FeltPiece:
	var shadow: FeltPiece = FeltPiece.new()
	shadow.soft = false
	var radius: float = SHADOW_RADIUS * UNITS
	shadow.polygon = FeltShapes.ellipse(Vector2.ZERO, Vector2(radius, radius * 0.8))
	shadow.color = SHADOW_COLOR
	shadow.outline_width = 2.0 * UNITS
	shadow.outline_color = SHADOW_RIM_COLOR
	return shadow


## The mortar's landing ring: a felt band with a stitched seam inside; RING_RADIUS across.
static func _ring() -> FeltPiece:
	var ring: FeltPiece = FeltPiece.new()
	ring.soft = false
	var radius: float = RING_RADIUS * UNITS
	var band: PackedVector2Array = FeltShapes.circle(Vector2.ZERO, radius, 48)
	band.append(band[0])
	ring.add_line(band, RING_COLOR, RING_WIDTH * UNITS)
	var seam: PackedVector2Array = FeltShapes.circle(Vector2.ZERO, radius - 3.5 * UNITS, 48)
	seam.append(seam[0])
	ring.set_seam(seam, RING_STITCH_COLOR)
	return ring


## A flat disc that fills the landing ring as the thimble comes down; RING_RADIUS across.
static func _disc() -> FeltPiece:
	var disc: FeltPiece = FeltPiece.new()
	disc.soft = false
	disc.polygon = FeltShapes.circle(Vector2.ZERO, RING_RADIUS * UNITS, 48)
	disc.color = RING_COLOR
	return disc


## A small puff of felt dust kicked up by the landing.
static func _dust() -> FeltPiece:
	var dust: FeltPiece = FeltPiece.new()
	dust.polygon = FeltShapes.circle(Vector2.ZERO, DUST_RADIUS * UNITS, 16)
	dust.color = DUST_COLOR
	return dust


## A round puff of yarn with loose strands sticking out; fills BURST_RADIUS.
static func _burst(
	color: Color = YARN_COLOR, strand_color: Color = YARN_STRAND_COLOR
) -> FeltPiece:
	var burst: FeltPiece = FeltPiece.new()
	burst.soft = false
	var radius: float = BURST_RADIUS * UNITS
	burst.polygon = FeltShapes.circle(Vector2.ZERO, radius * 0.85, 28)
	burst.color = color
	for i: int in 9:
		var angle: float = TAU * i / 9.0
		var root: Vector2 = Vector2.from_angle(angle) * radius * 0.5
		var tip: Vector2 = Vector2.from_angle(angle + 0.2) * radius
		burst.add_line([root, tip], strand_color, 2.0 * UNITS)
	return burst


## A crescent of thread around the pivot, centred on +x, WHIP_ARC wide; thickest in the middle
## (`thickness`: share of the radius there).
static func _whip(color: Color = WHIP_COLOR, thickness: float = 0.2) -> FeltPiece:
	var whip: FeltPiece = FeltPiece.new()
	whip.soft = false
	var radius: float = WHIP_RADIUS * UNITS
	var half: float = deg_to_rad(WHIP_ARC) / 2.0
	var outer: PackedVector2Array = []
	var inner: PackedVector2Array = []
	for i: int in 25:
		var t: float = i / 24.0
		var angle: float = lerpf(-half, half, t)
		outer.append(Vector2.from_angle(angle) * radius)
		inner.append(Vector2.from_angle(angle) * radius * (1.0 - thickness * sin(PI * t)))
	inner.reverse()
	outer.append_array(inner)
	whip.polygon = outer
	whip.color = color
	return whip


## Lasso Lash: a thick gold rope crescent with twist marks across it and a big loop at its tip.
static func _lasso() -> FeltPiece:
	var lasso: FeltPiece = _whip(LASSO_COLOR, LASSO_THICKNESS)
	var radius: float = WHIP_RADIUS * UNITS
	var half: float = deg_to_rad(WHIP_ARC) / 2.0
	for i: int in range(1, LASSO_TWISTS):
		var t: float = float(i) / LASSO_TWISTS
		var angle: float = lerpf(-half, half, t)
		var inner: float = radius * (1.0 - LASSO_THICKNESS * sin(PI * t))
		var mark: PackedVector2Array = [
			Vector2.from_angle(angle - 0.03) * (inner + (radius - inner) * 0.15),
			Vector2.from_angle(angle + 0.03) * (radius - (radius - inner) * 0.15),
		]
		lasso.add_line(mark, LASSO_TWIST_COLOR, 2.0 * UNITS)
	var tip: Vector2 = Vector2.from_angle(half * 0.9) * radius * 0.97
	var loop: PackedVector2Array = FeltShapes.ellipse(tip, Vector2(10, 13) * UNITS)
	loop.append(loop[0])
	lasso.add_line(loop, LASSO_LOOP_COLOR, 3.5 * UNITS)
	return lasso


## A fat crescent around the pivot (like the whip's, thicker), with three claw marks across it.
static func _paw(color: Color = PAW_COLOR, claw_color: Color = PAW_CLAW_COLOR) -> FeltPiece:
	var paw: FeltPiece = FeltPiece.new()
	paw.soft = false
	var radius: float = PAW_RADIUS * UNITS
	var half: float = deg_to_rad(PAW_ARC) / 2.0
	var outer: PackedVector2Array = []
	var inner: PackedVector2Array = []
	for i: int in 25:
		var t: float = i / 24.0
		var angle: float = lerpf(-half, half, t)
		outer.append(Vector2.from_angle(angle) * radius)
		inner.append(Vector2.from_angle(angle) * radius * (1.0 - 0.4 * sin(PI * t)))
	inner.reverse()
	outer.append_array(inner)
	paw.polygon = outer
	paw.color = color
	for claw: float in [-0.3, 0.0, 0.3]:
		var tip: Vector2 = Vector2.from_angle(claw * half)
		var mark: PackedVector2Array = [
			tip * radius * 0.68 + tip.orthogonal() * UNITS * 2.0,
			tip * radius * 0.97,
			tip * radius * 0.68 - tip.orthogonal() * UNITS * 2.0,
		]
		paw.add_layer(mark, claw_color)
	return paw


## A zipper from the pivot along +x, ZIPPER_LENGTH long, with teeth and a pull tab at the end.
static func _zipper(
	color: Color = ZIPPER_COLOR, teeth_color: Color = ZIPPER_TEETH_COLOR, chunky: float = 1.0
) -> FeltPiece:
	var zipper: FeltPiece = FeltPiece.new()
	zipper.soft = false
	var length: float = ZIPPER_LENGTH * UNITS
	var half_width: float = 5.0 * UNITS
	zipper.polygon = FeltShapes.points(
		PackedFloat32Array([0, -half_width, length, -half_width, length, half_width, 0, half_width])
	)
	zipper.color = color
	var tooth: float = 4.0 * UNITS * chunky
	for i: int in int(length / (tooth * 2.0)):
		var x: float = i * tooth * 2.0 + (tooth if i % 2 == 1 else 0.0)
		var side: float = -1.0 if i % 2 == 0 else 1.0
		var height: float = half_width * 0.8 * chunky
		var box: Rect2 = Rect2(x, minf(0.0, side * height), tooth, height)
		zipper.add_layer(_rect_points(box), teeth_color)
	var tab_size: Vector2 = Vector2(4, 7) * UNITS * chunky * chunky
	var tab: PackedVector2Array = FeltShapes.ellipse(Vector2(length, 0.0), tab_size)
	zipper.add_layer(tab, teeth_color)
	return zipper


static func _rect_points(box: Rect2) -> PackedVector2Array:
	var top_right: Vector2 = Vector2(box.end.x, box.position.y)
	var bottom_left: Vector2 = Vector2(box.position.x, box.end.y)
	return [box.position, top_right, box.end, bottom_left]


static func _bullet() -> FeltPiece:
	var ball: FeltPiece = FeltPiece.new()
	ball.soft = false
	var radius: float = BULLET_RADIUS * UNITS
	ball.polygon = FeltShapes.circle(Vector2.ZERO, radius, 24)
	ball.color = BULLET_COLOR
	ball.outline_width = radius * 0.3
	ball.outline_color = BULLET_OUTLINE_COLOR
	var core: PackedVector2Array = FeltShapes.circle(Vector2(-0.2, -0.2) * radius, radius * 0.45)
	ball.add_layer(core, BULLET_CORE_COLOR)
	return ball


## The bloater's cloud: a see-through red haze with stuffing puffs, and a bright rim with a dark
## edge exactly at the hit radius (never as soft as the players' own Stuffing Cloud).
static func _hazard() -> FeltPiece:
	var cloud: FeltPiece = FeltPiece.new()
	cloud.soft = false
	var radius: float = HAZARD_RADIUS * UNITS
	cloud.polygon = FeltShapes.circle(Vector2.ZERO, radius, 40)
	cloud.color = Color(BULLET_COLOR, 0.28)
	var edge: PackedVector2Array = _closed_circle(Vector2.ZERO, radius * 0.97, 48)
	cloud.add_line(edge, BULLET_OUTLINE_COLOR, radius * 0.1)
	cloud.add_line(_closed_circle(Vector2.ZERO, radius * 0.95, 48), BULLET_COLOR, radius * 0.05)
	var puff_color: Color = Color(BULLET_CORE_COLOR, 0.6)
	for i: int in 5:
		var at: Vector2 = Vector2.from_angle(TAU * i / 5.0 + 0.4) * radius * 0.45
		cloud.add_line(_closed_circle(at, radius * 0.2, 16), puff_color, radius * 0.03)
	return cloud


static func _closed_circle(center: Vector2, radius: float, segments: int) -> PackedVector2Array:
	var ring: PackedVector2Array = FeltShapes.circle(center, radius, segments)
	ring.append(ring[0])
	return ring


## A white felt star with `points` points, `radius` across on screen (tinted where it is used).
static func _star(radius: float, points: int) -> FeltPiece:
	var star: FeltPiece = FeltPiece.new()
	star.soft = false
	var outline: PackedVector2Array = []
	for i: int in points * 2:
		var reach: float = radius if i % 2 == 0 else radius * 0.4
		outline.append(Vector2.from_angle(TAU * i / (points * 2) - PI / 2.0) * reach * UNITS)
	star.polygon = outline
	star.color = Color.WHITE
	return star
