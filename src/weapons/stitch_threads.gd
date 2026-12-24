class_name StitchThreads
extends Node2D
## Draws the threads of one Sewing Storm in one go: the stitch-up threads of its flung needles
## (spec 10 §3) and every needle's short tail (spec 11 §4.7), all in one `draw_multiline_colors`,
## so the whole storm costs one draw call. Sits on the own-shots layer, under the zombies.

var storm: SewingStorm
## Stitch-thread segments drawn in the last frame (for tests): pairs of points.
var segments: PackedVector2Array = []
## Needle-tail segments drawn in the last frame.
var tails: PackedVector2Array = []


func _init() -> void:
	name = "StitchThreads"
	top_level = true
	z_as_relative = false
	z_index = WorldLayers.OWN_SHOTS


func _process(_delta: float) -> void:
	var was_drawing: bool = not (segments.is_empty() and tails.is_empty())
	_collect()
	if was_drawing or not (segments.is_empty() and tails.is_empty()):
		modulate.a = GameSettings.own_effects
		queue_redraw()


func _collect() -> void:
	segments = PackedVector2Array()
	tails = PackedVector2Array()
	if storm == null or storm.stats.stitch_up == null:
		return
	for needle: StormNeedleProjectile in storm.needles():
		_append_line(segments, needle.thread_points())
		_append_line(tails, needle.tail_points(storm.stats.stitch_up.tail_length))


static func _append_line(into: PackedVector2Array, points: PackedVector2Array) -> void:
	for i: int in range(1, points.size()):
		into.append(points[i - 1])
		into.append(points[i])


func _draw() -> void:
	if segments.is_empty() and tails.is_empty():
		return
	var stitch: StitchUp = storm.stats.stitch_up
	var points: PackedVector2Array = tails + segments
	var colors: PackedColorArray = []
	for i: int in tails.size() / 2:
		colors.append(stitch.tail_color)
	for i: int in segments.size() / 2:
		colors.append(stitch.thread_color)
	draw_multiline_colors(points, colors, stitch.thread_width)
