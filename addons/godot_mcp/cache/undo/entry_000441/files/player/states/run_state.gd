extends PlayerState


func physics_update(delta: float) -> void:
	if try_push() or try_dash() or try_dance():
		return
	var direction := player.input.get_direction()
	if direction == Vector2.ZERO:
		machine.change_to(&"Idle")
		return
	player.movement.move(direction, delta)
	player.animation.play(&"run", player.movement.facing)
