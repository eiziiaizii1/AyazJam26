extends Node2D
## Draws the wheel: one colored slice per entry, with its name. Rotate this node to spin.
## Slice i covers angles [i * step, (i + 1) * step] (0 = right, clockwise).

@export var radius: float = 140.0
@export var font_size: int = 18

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
	var font := ThemeDB.fallback_font
	for i in n:
		var a0 := i * step
		var points := PackedVector2Array([Vector2.ZERO])
		for k in 25:
			points.append(Vector2.RIGHT.rotated(a0 + step * k / 24.0) * radius)
		var color: Color = _slices[i]["color"]
		if n == 1:
			draw_circle(Vector2.ZERO, radius, color)  # a full-circle polygon can't be triangulated
		else:
			draw_colored_polygon(points, color)
		draw_line(Vector2.ZERO, Vector2.RIGHT.rotated(a0) * radius, Color(0, 0, 0, 0.6), 2.0)
		# Name along the slice, reading outward from the center.
		var mid := a0 + step * 0.5
		draw_set_transform(Vector2.ZERO, mid)
		draw_string(font, Vector2(radius * 0.28, font_size * 0.35), _slices[i]["name"],
			HORIZONTAL_ALIGNMENT_LEFT, radius * 0.7, font_size, Color.BLACK)
		draw_set_transform(Vector2.ZERO, 0.0)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 64, Color(0.1, 0.05, 0.05), 4.0)
	draw_circle(Vector2.ZERO, radius * 0.1, Color(0.15, 0.1, 0.1))
