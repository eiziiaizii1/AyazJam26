class_name Telegraph
extends Node2D
## PLACEHOLDER: dashed warning line from the enemy toward an attack point.
## length > 0 draws a fixed-length line in that direction (used by the Drone).

var _active: bool = false
var _point: Vector2 = Vector2.ZERO
var _color: Color = Color.WHITE
var _length: float = 0.0


func show_line(global_point: Vector2, color: Color, length: float = 0.0) -> void:
	_active = true
	_point = global_point
	_color = color
	_length = length
	queue_redraw()


func hide_line() -> void:
	_active = false
	queue_redraw()


func _process(_delta: float) -> void:
	if _active:
		queue_redraw()


func _draw() -> void:
	if not _active:
		return
	var to := to_local(_point)
	if to.is_zero_approx():
		return
	if _length > 0.0:
		to = to.normalized() * _length
	draw_dashed_line(Vector2.ZERO, to, _color, 1.0, 3.0)
	if _length <= 0.0:
		draw_arc(to, 5.0, 0.0, TAU, 16, _color, 1.0)
