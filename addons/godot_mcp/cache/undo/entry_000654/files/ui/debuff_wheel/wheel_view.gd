extends Node2D
## Draws the wheel: one colored slice per entry, with its name. Rotate this node to spin.
## Slice i covers angles [i * step, (i + 1) * step] (0 = right, clockwise).
## The frame around it (slot çerçevesi) is a separate Sprite2D that doesn't spin.

@export var radius: float = 228.0
@export var font: Font = preload("res://fonts/Contra.ttf")
## Contra is an 8px pixel font: multiples of 8 look sharpest (8, 16, 24...).
## Long names shrink automatically so they fit in their slice.
@export var font_size: int = 24
@export var min_font_size: int = 12
@export var text_color: Color = Color.BLACK
@export var separator_color: Color = Color(0, 0, 0, 0.6)
## With only one debuff left: how many light/dark stripe pairs, and how much darker
## the dark ones are (so the spin is visible without divider lines).
@export var single_stripes: int = 4
@export_range(0.0, 0.5) var single_stripe_shade: float = 0.12

## The winning slice pulses with this color after the wheel stops.
@export var highlight_color: Color = Color(1, 1, 1, 0.45)

var _slices: Array = []  # [{ "name": String, "color": Color }]
var _highlight: int = -1
var _hl_time: float = 0.0


func set_slices(slices: Array) -> void:
	_slices = slices
	_highlight = -1
	queue_redraw()


## Makes slice `index` pulse (the winner). -1 = off.
func highlight(index: int) -> void:
	_highlight = index
	_hl_time = 0.0
	queue_redraw()


func slice_count() -> int:
	return _slices.size()


## Center angle of slice `index`, in this node's local space.
func slice_center_angle(index: int) -> float:
	var step := TAU / maxi(_slices.size(), 1)
	return (index + 0.5) * step


func _process(delta: float) -> void:
	_hl_time += delta
	if _slices.size() == 1 or _highlight >= 0:
		queue_redraw()  # single name stays level while spinning / winner pulses


func _draw_highlight(a0: float, sweep: float) -> void:
	if _highlight < 0:
		return
	var c := highlight_color
	c.a *= 0.5 + 0.5 * sin(_hl_time * 10.0)
	if sweep >= TAU - 0.001:
		draw_circle(Vector2.ZERO, radius, c)
		return
	var pts := PackedVector2Array([Vector2.ZERO])
	for k in 25:
		pts.append(Vector2.RIGHT.rotated(a0 + sweep * k / 24.0) * radius)
	draw_colored_polygon(pts, c)


func _draw() -> void:
	var n := _slices.size()
	if n == 0:
		return
	if n == 1:
		# One slice = the whole wheel: no divider lines, name written level.
		# Light/dark stripes of the same color (no lines) so you can see it spinning.
		var c: Color = _slices[0]["color"]
		var stripes := single_stripes * 2
		var s := TAU / stripes
		for k in stripes:
			var pts := PackedVector2Array([Vector2.ZERO])
			for j in 9:
				pts.append(Vector2.RIGHT.rotated(k * s + s * j / 8.0) * radius)
			draw_colored_polygon(pts, c if k % 2 == 0 else c.darkened(single_stripe_shade))
		_draw_highlight(0.0, TAU)
		var size := _fit_size(_slices[0]["name"], radius * 1.6)
		var w := font.get_string_size(_slices[0]["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		draw_set_transform(Vector2.ZERO, -rotation)
		draw_string(font, Vector2(-w * 0.5, size * 0.35), _slices[0]["name"],
			HORIZONTAL_ALIGNMENT_LEFT, -1, size, text_color)
		draw_set_transform(Vector2.ZERO, 0.0)
		return
	var step := TAU / n
	for i in n:
		var a0 := i * step
		var points := PackedVector2Array([Vector2.ZERO])
		for k in 25:
			points.append(Vector2.RIGHT.rotated(a0 + step * k / 24.0) * radius)
		draw_colored_polygon(points, _slices[i]["color"])
		draw_line(Vector2.ZERO, Vector2.RIGHT.rotated(a0) * radius, separator_color, 2.0)
	if _highlight >= 0 and _highlight < n:
		_draw_highlight(_highlight * step, step)
	for i in n:
		var name_text: String = _slices[i]["name"]
		var avail := radius * 0.8
		var size := _fit_size(name_text, avail)
		# Name along the slice, reading outward from the center.
		draw_set_transform(Vector2.ZERO, i * step + step * 0.5)
		draw_string(font, Vector2(radius * 0.15, size * 0.35), name_text,
			HORIZONTAL_ALIGNMENT_LEFT, -1, size, text_color)
		draw_set_transform(Vector2.ZERO, 0.0)


## Biggest size (up to font_size) at which `text` fits in `width` pixels.
func _fit_size(text: String, width: float) -> int:
	var size := font_size
	while size > min_font_size:
		if font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x <= width:
			break
		size -= 2
	return size
