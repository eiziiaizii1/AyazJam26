extends PlayerState


func enter(_previous: StringName) -> void:
	player.animation.play(&"idle", player.movement.facing)


func physics_update(delta: float) -> void:
	if try_push():
		return
	if player.input.get_direction() != Vector2.ZERO:
		machine.change_to(&"Run")
		return
	player.movement.move(Vector2.ZERO, delta)
	player.animation.play(&"idle", player.movement.facing)
