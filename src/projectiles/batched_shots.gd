class_name BatchedShots
extends Node2D
## Draws every visible shot of one hidden layer itself, as texture rects. Godot's Compatibility
## renderer draws sprites with differing tints one draw call each, and pops and floor marks all fade
## at their own pace; rects drawn by one node batch into one call. The shots stay ordinary sprites
## (position, scale, tint), only this node puts them on screen. Each must be an uncentred FeltAtlas
## sprite without children.

## The hidden node whose children are drawn.
var source: Node2D

var _was_drawing: bool = false


func _init(of: Node2D = null) -> void:
	source = of
	if source != null:
		source.visible = false
		name = "%sDraw" % source.name


func _process(_delta: float) -> void:
	var drawing: bool = false
	for shot: Node in source.get_children():
		if (shot as CanvasItem).visible:
			drawing = true
			break
	if drawing or _was_drawing:
		queue_redraw()
	_was_drawing = drawing


func _draw() -> void:
	for node: Node in source.get_children():
		var shot: Sprite2D = node as Sprite2D
		if not shot.visible:
			continue
		draw_set_transform_matrix(shot.transform)
		var box: Rect2 = Rect2(shot.offset, shot.region_rect.size)
		var tint: Color = shot.modulate * shot.self_modulate
		draw_texture_rect_region(shot.texture, box, shot.region_rect, tint)
