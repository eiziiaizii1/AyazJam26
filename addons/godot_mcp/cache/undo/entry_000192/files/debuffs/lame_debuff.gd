extends Debuff
## Topal: movement always veers a bit to one side (left or right of where you walk).

@export var veer_degrees: float = 22.0

var _side: float = 1.0


func _on_apply() -> void:
	_side = [-1.0, 1.0].pick_random()
	var angle := deg_to_rad(veer_degrees) * _side
	player.input.add_direction_modifier(id, func(dir: Vector2) -> Vector2: return dir.rotated(angle))


func _on_remove() -> void:
	player.input.remove_direction_modifier(id)
