extends Node2D
## Draws the wheel: one colored slice per entry, with its name. Rotate this node to spin.
## Slice i covers angles [i * step, (i + 1) * step] (0 = right, clockwise).
## The frame around it (slot çerçevesi) is a separate Sprite2D that doesn't spin.

@export var radius: float = 143.0
@export var font: Font = preload("res://fonts/Contra.ttf")
## Contra is an 8px pixel font: multiples of 8 stay sharp (8, 16, 24...).
@export var font_size: int = 16
@export var text_color: Color = Color.BLACK
@export var separator_color: Color = Color(0, 0, 0, 0.6)

var _slices: Array = []  # [{ "name": String, "color": Color }]


func set_slices(slices: Array) -> void:
	_slices = slices
	queue_redraw()


func slice_count() -> int:
	return _slices.size()


## Center angle of slice `index`, in this node's local space.
func slice_center_angle(index: int) -> float:
	var step := TAU / maxi(_slices.size(), 1)
	return (index + 0.5) * step


func _draw() -> void:
	var n := _slices.size()
	if n == 0:
		return
	var step := TAU / n
	for i in n:
		var a0 := i * step
		var color: Color = _slices[i]["color"]
		if n == 1:
			draw_circle(Vector2.ZERO, radius, color)  # one slice = the whole wheel, no lines
		else:
			var points := PackedVector2Array([Vector2.ZERO])
			for k in 25:
				points.append(Vector2.RIGHT.rotated(a0 + step * k / 24.0) * radius)
			draw_colored_polygon(points, color)
			draw_line(Vector2.ZERO, Vector2.RIGHT.rotated(a0) * radius, separator_color, 2.0)
	for i in n:
		var name_text: String = _slices[i]["name"]
		if n == 1:
			# Single slice: write the name straight across the middle.
			var w := font.get_string_size(name_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
			draw_string(font, Vector2(-w * 0.5, font_size * 0.35), name_text,
				HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, text_color)
			continue
		# Name along the slice, reading outward from the center.
		var mid := a0_of(i, step) + step * 0.5
		draw_set_transform(Vector2.ZERO, mid)
		draw_string(font, Vector2(radius * 0.24, font_size * 0.35), name_text,
			HORIZONTAL_ALIGNMENT_LEFT, radius * 0.72, font_size, text_color)
		draw_set_transform(Vector2.ZERO, 0.0)


func a0_of(i: int, step: float) -> float:
	return i * step
