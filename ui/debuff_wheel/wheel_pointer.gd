extends Node2D
## The fixed arrow at the top of the wheel. The winning slice stops under it.

## Distance from the center to the arrow's tip.
@export var tip_distance: float = 205.0
@export var length: float = 64.0
@export var half_width: float = 22.0
@export var outline_width: float = 5.0
@export var color: Color = Color(1.0, 0.95, 0.85)


func _draw() -> void:
	var tip := Vector2(0, -tip_distance)
	var base_y := -tip_distance - length
	var pts := PackedVector2Array([tip, Vector2(-half_width, base_y), Vector2(half_width, base_y)])
	draw_colored_polygon(pts, color)
	draw_polyline(pts + PackedVector2Array([tip]), Color(0.1, 0.05, 0.05), outline_width)
