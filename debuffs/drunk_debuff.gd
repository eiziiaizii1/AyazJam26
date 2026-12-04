extends Debuff
## Sarhoş: controls are reversed (up <-> down, left <-> right).


func _on_apply() -> void:
	player.input.add_direction_modifier(id, func(dir: Vector2) -> Vector2: return -dir)


func _on_remove() -> void:
	player.input.remove_direction_modifier(id)
