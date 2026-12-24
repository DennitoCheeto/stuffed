class_name ChainThreads
extends Node2D
## Draws the quick silver zig-zags of one Pincushion Volley's chain jumps (spec 11 §4.7): from the
## zombie that fell to the zombie the new pin hits. All of them in one `draw_multiline_colors`
## (one draw call), on the own-shots layer, under the zombies. Only a look.

const NAME: StringName = &"ChainThreads"
## Zig-zag legs per thread.
const LEGS: int = 4

## Threads on screen: from, to and age in seconds.
var threads: Array[Dictionary] = []

var _rules: ChainPins


func _init(rules: ChainPins = null) -> void:
	_rules = rules
	name = NAME
	top_level = true
	z_as_relative = false
	z_index = WorldLayers.OWN_SHOTS


func add(from: Vector2, to: Vector2) -> void:
	if threads.size() >= _rules.max_threads:
		threads.pop_front()
	threads.append({"from": from, "to": to, "age": 0.0})
	queue_redraw()


## The zig-zag from `from` to `to` as segment pairs, ending exactly on both.
func zigzag(from: Vector2, to: Vector2) -> PackedVector2Array:
	var result: PackedVector2Array = []
	var side: Vector2 = from.direction_to(to).orthogonal() * _rules.zigzag_width
	var last: Vector2 = from
	for i: int in range(1, LEGS + 1):
		var point: Vector2 = from.lerp(to, float(i) / LEGS)
		if i < LEGS:
			point += side if i % 2 == 1 else -side
		result.append(last)
		result.append(point)
		last = point
	return result


func _process(delta: float) -> void:
	if threads.is_empty():
		return
	for i: int in range(threads.size() - 1, -1, -1):
		threads[i]["age"] += delta
		if threads[i]["age"] >= _rules.thread_seconds:
			threads.remove_at(i)
	modulate.a = GameSettings.own_effects
	queue_redraw()


func _draw() -> void:
	if threads.is_empty():
		return
	var points: PackedVector2Array = []
	var colors: PackedColorArray = []
	for thread: Dictionary in threads:
		var left: float = 1.0 - float(thread["age"]) / _rules.thread_seconds
		var color: Color = _rules.thread_color
		color.a *= clampf(left * 2.0, 0.0, 1.0)
		points.append_array(zigzag(thread["from"], thread["to"]))
		for i: int in LEGS:
			colors.append(color)
	draw_multiline_colors(points, colors, _rules.thread_width)
