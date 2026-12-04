extends Node2D
## The fixed arrow at the top of the wheel. The winning slice stops under it.

@export var radius: float = 140.0
@export var color: Color = Color(1.0, 0.95, 0.85)


func _draw() -> void:
	var tip := Vector2(0, -radius + 14)
	var pts := PackedVector2Array([tip, Vector2(-12, -radius - 14), Vector2(12, -radius - 14)])
	draw_colored_polygon(pts, color)
	draw_polyline(pts + PackedVector2Array([tip]), Color(0.1, 0.05, 0.05), 2.0)
