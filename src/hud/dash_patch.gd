class_name DashPatch
extends Control
## The dash on the HUD (#330, look from #395): a round sewn badge next to the health bar with a
## felt sneaker in it and the dash key on a little tag under it. After a dash the sneaker is dim
## and a thread ring winds back round the badge; when the dash is ready the ring is full, the
## sneaker lights up and the badge pops. Dark HUD felt like the other backings, never a danger
## colour.

const SIZE: Vector2 = Vector2(66.0, 78.0)
const CENTER: Vector2 = Vector2(33.0, 31.0)
## The badge, its outline and the charge ring running inside it.
const RADIUS: float = 30.0
const INK_WIDTH: float = 3.0
const RING_RADIUS: float = 23.5
const RING_WIDTH: float = 5.0
const RING_STEPS: int = 48
const FILL: Color = UiColors.HUD_FELT
const INK: Color = UiColors.HUD_OUTLINE
const STITCH: Color = UiColors.HUD_STITCH
## The empty ring, the ring while it winds back and the full ring.
const TRACK_COLOR: Color = Color(0.11, 0.095, 0.15, 0.9)
const CHARGE_COLOR: Color = Color(0.66, 0.6, 0.8, 0.85)
const FULL_COLOR: Color = UiColors.STICKER_TEAL
## The sneaker and its speed lines: bright when ready, dim while it recharges.
const READY_COLOR: Color = UiColors.HUD_TEXT
const WAITING_COLOR: Color = Color(0.66, 0.6, 0.8, 0.5)
const KEY_FONT_SIZE: int = 15
## The key tag under the badge: its middle, height and the room left and right of the key.
const TAG_MIDDLE: float = 66.0
const TAG_HEIGHT: float = 22.0
const TAG_PADDING: float = 9.0
## The patch grows by `POP_GROW` and settles back over `POP_SECONDS` when the dash is ready.
const POP_SECONDS: float = 0.3
const POP_GROW: float = 0.25

var key_label: Label
## Pops since the run started (for tests).
var pops: int = 0

var _player: Player
var _was_ready: bool = true
var _pop_left: float = 0.0
## The key tag is drawn on its own node, so it lies over the badge and under the key.
var _tag: Control = Control.new()


func _init() -> void:
	add_to_group(KeyBindings.HINTS)
	name = "DashPatch"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = SIZE
	size = SIZE
	_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tag.draw.connect(_draw_tag)
	add_child(_tag)
	key_label = Label.new()
	key_label.add_theme_font_size_override("font_size", KEY_FONT_SIZE)
	key_label.add_theme_color_override("font_color", UiColors.HUD_TEXT)
	key_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	key_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	key_label.position = Vector2(0.0, TAG_MIDDLE - TAG_HEIGHT / 2.0)
	key_label.size = Vector2(SIZE.x, TAG_HEIGHT)
	key_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(key_label)


## Shows `player`'s dash.
func follow(player: Player) -> void:
	_player = player
	show_keys()


## Keys were changed in Settings.
func show_keys() -> void:
	if _player != null:
		key_label.text = _player.key_text("dash")
		_tag.queue_redraw()


## 0 right after a dash, 1 when it is ready.
func charge() -> float:
	return _player.dash_ready_ratio() if _player != null else 1.0


func is_ready() -> bool:
	return charge() >= 1.0


func is_popping() -> bool:
	return _pop_left > 0.0


## How wide the key tag is: it grows with a long key name.
func tag_width() -> float:
	var font: Font = key_label.get_theme_font(&"font")
	var words: Vector2 = font.get_string_size(
		key_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, KEY_FONT_SIZE
	)
	return clampf(words.x + TAG_PADDING * 2.0, TAG_HEIGHT + 6.0, SIZE.x)


func _process(delta: float) -> void:
	var ready_now: bool = is_ready()
	if ready_now and not _was_ready:
		_pop_left = POP_SECONDS
		pops += 1
	_was_ready = ready_now
	_pop_left = maxf(_pop_left - delta, 0.0)
	queue_redraw()


func _draw() -> void:
	# Containers reset a child's scale, so the pop is drawn bigger around the middle instead.
	var grow: float = 1.0 + POP_GROW * sin(PI * _pop_left / POP_SECONDS)
	draw_set_transform(CENTER * (1.0 - grow), 0.0, Vector2.ONE * grow)
	var share: float = charge()
	var full: bool = share >= 1.0
	FeltDraw.fill(self, FeltDraw.circle(CENTER, RADIUS), INK)
	FeltDraw.fill(self, FeltDraw.circle(CENTER, RADIUS - INK_WIDTH), FILL)
	draw_arc(CENTER, RING_RADIUS, 0.0, TAU, RING_STEPS, TRACK_COLOR, RING_WIDTH, true)
	if share > 0.0:
		var start: float = -PI / 2.0
		var end: float = start + TAU * share
		var ring: Color = FULL_COLOR if full else CHARGE_COLOR
		draw_arc(CENTER, RING_RADIUS, start, end, RING_STEPS, ring, RING_WIDTH, true)
	var mark: Color = READY_COLOR if full else WAITING_COLOR
	FeltDraw.fill(self, shoe_points(), mark)
	draw_multiline(lace_lines(), INK, 1.5, true)
	draw_multiline(speed_lines(), mark, 2.5, true)
	draw_set_transform(Vector2.ZERO)


## The key's little felt tag, sewn over the bottom of the badge.
func _draw_tag() -> void:
	var tag_size: Vector2 = Vector2(tag_width(), TAG_HEIGHT)
	var rect: Rect2 = Rect2(Vector2(CENTER.x, TAG_MIDDLE) - tag_size / 2.0, tag_size)
	FeltDraw.fill(_tag, FeltDraw.rounded(rect, 8.0), INK)
	var inner: Rect2 = rect.grow(-2.0)
	FeltDraw.fill(_tag, FeltDraw.rounded(inner, 6.0), FILL)
	var stitch: PackedVector2Array = FeltDraw.rounded(inner.grow(-1.5), 5.0)
	_tag.draw_multiline(FeltDraw.dashes(stitch, 3.0, 3.0), STITCH, 1.0)


## A felt sneaker with its toes to the right, in the middle of the badge.
static func shoe_points() -> PackedVector2Array:
	return _around_center(
		[
			Vector2(-5.5, -9.0),
			Vector2(0.5, -9.0),
			Vector2(2.5, -5.0),
			Vector2(7.5, -1.0),
			Vector2(13.5, 1.0),
			Vector2(16.0, 4.0),
			Vector2(15.0, 8.0),
			Vector2(-6.5, 8.0),
			Vector2(-8.0, 5.0),
			Vector2(-7.5, -3.0),
		]
	)


## Two laces and the sole's seam, sewn over the sneaker (pairs of points).
static func lace_lines() -> PackedVector2Array:
	return _around_center(
		[
			Vector2(1.0, -2.5),
			Vector2(4.5, -5.0),
			Vector2(4.0, 0.0),
			Vector2(7.5, -2.5),
			Vector2(-6.5, 4.0),
			Vector2(15.0, 4.0),
		]
	)


## Three speed lines behind the heel (pairs of points).
static func speed_lines() -> PackedVector2Array:
	return _around_center(
		[
			Vector2(-15.0, -5.0),
			Vector2(-10.0, -5.0),
			Vector2(-17.0, 1.0),
			Vector2(-11.0, 1.0),
			Vector2(-14.0, 7.0),
			Vector2(-10.0, 7.0),
		]
	)


static func _around_center(offsets: Array[Vector2]) -> PackedVector2Array:
	var points: PackedVector2Array = []
	for offset: Vector2 in offsets:
		points.append(CENTER + offset)
	return points
