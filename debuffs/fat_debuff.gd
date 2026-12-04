extends Debuff
## Şişman: lower base move speed. PLACEHOLDER look: sprite gets wider.

@export var speed_multiplier: float = 0.6
@export var width_scale: float = 1.3


func _on_apply() -> void:
	player.movement.set_speed_multiplier(id, speed_multiplier)
	player.animation.sprite.scale.x = width_scale


func _on_remove() -> void:
	player.movement.remove_speed_multiplier(id)
	player.animation.sprite.scale.x = 1.0
