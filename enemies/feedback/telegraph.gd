class_name Telegraph
extends Node2D
## PLACEHOLDER attack warnings.
## show_line: dashed line toward an attack point, with a circle marking the hit area.
##   length > 0 draws a fixed-length line in that direction instead (Drone).
## flash_circle: short fading filled circle, e.g. the Leaper's landing impact.

const FLASH_TIME: float = 0.3

var _active: bool = false
var _point: Vector2 = Vector2.ZERO
var _color: Color = Color.WHITE
var _length: float = 0.0
var _marker_radius: float = 5.0

var _flash_left: float = 0.0
var _flash_point: Vector2 = Vector2.ZERO
var _flash_radius: float = 0.0
var _flash_color: Color = Color.WHITE


func show_line(global_point: Vector2, color: Color, length: float = 0.0, marker_radius: float = 5.0) -> void:
	_active = true
	_point = global_point
	_color = color
	_length = length
	_marker_radius = marker_radius
	queue_redraw()


func hide_line() -> void:
	_active = false
	queue_redraw()


func flash_circle(global_point: Vector2, radius: float, color: Color) -> void:
	_flash_point = global_point
	_flash_radius = radius
	_flash_color = color
	_flash_left = FLASH_TIME
	queue_redraw()


func _process(delta: float) -> void:
	if _flash_left > 0.0:
		_flash_left = maxf(0.0, _flash_left - delta)
		queue_redraw()
	elif _active:
		queue_redraw()


func _draw() -> void:
	if _active:
		var to := to_local(_point)
		if not to.is_zero_approx():
			if _length > 0.0:
				to = to.normalized() * _length
			draw_dashed_line(Vector2.ZERO, to, _color, 1.0, 3.0)
		if _length <= 0.0:
			draw_circle(to, _marker_radius, Color(_color, _color.a * 0.2))
			draw_arc(to, _marker_radius, 0.0, TAU, 24, _color, 1.0)
	if _flash_left > 0.0:
		var k := _flash_left / FLASH_TIME
		var center := to_local(_flash_point)
		var radius := _flash_radius * (1.0 + 0.3 * (1.0 - k))
		draw_circle(center, radius, Color(_flash_color, 0.35 * k))
		draw_arc(center, radius, 0.0, TAU, 24, Color(_flash_color, k), 1.5)
