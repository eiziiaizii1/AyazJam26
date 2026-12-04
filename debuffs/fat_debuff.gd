extends Debuff
## Şişman: lower base move speed. The sprite also gets wider.

@export var speed_multiplier: float = 0.6
## Width multiplier on top of the sprite's normal scale.
@export var width_scale: float = 1.3

var _base_scale_x: float = 1.0


func _on_apply() -> void:
	player.movement.set_speed_multiplier(id, speed_multiplier)
	var sprite := player.animation.sprite
	_base_scale_x = sprite.scale.x
	sprite.scale.x = _base_scale_x * width_scale


func _on_remove() -> void:
	player.movement.remove_speed_multiplier(id)
	player.animation.sprite.scale.x = _base_scale_x
