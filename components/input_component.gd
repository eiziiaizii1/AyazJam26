class_name InputComponent
extends Node
## Reads player input only. It never moves anything itself; states ask it.

@export var enabled: bool = true
## true: 8-way movement (W+A goes up-left). false: snaps to 4 directions.
@export var allow_diagonal: bool = true


func get_direction() -> Vector2:
	if not enabled:
		return Vector2.ZERO
	var raw := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	return raw if allow_diagonal else to_four_way(raw)


func is_push_just_pressed() -> bool:
	return enabled and Input.is_action_just_pressed(&"push")


func is_dash_just_pressed() -> bool:
	return enabled and Input.is_action_just_pressed(&"dash")


## Snaps any input to one of 4 directions (no diagonals). Ties go horizontal.
static func to_four_way(v: Vector2) -> Vector2:
	if v.is_zero_approx():
		return Vector2.ZERO
	if absf(v.x) >= absf(v.y):
		return Vector2(signf(v.x), 0.0)
	return Vector2(0.0, signf(v.y))
