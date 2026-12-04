extends PlayerState
## Short burst in DashComponent.last_direction. Obstacles still block it.
## Ends in Run if a direction is held, otherwise Idle.

var _time_left: float = 0.0


func enter(_previous: StringName) -> void:
	var dash := player.dash
	_time_left = dash.current_duration()
	player.movement.face(dash.last_direction)
	if dash.current_invulnerable():
		player.capture.set_invulnerable(_time_left + 0.05)
	player.animation.play(&"dash", player.movement.facing)


func exit() -> void:
	player.dash.clear_forced()


func physics_update(delta: float) -> void:
	_time_left -= delta
	player.velocity = player.dash.last_direction * player.dash.current_speed()
	player.move_and_slide()
	if _time_left > 0.0:
		return
	# Leave at normal speed so the dash doesn't stop dead.
	player.velocity = player.dash.last_direction * player.movement.get_max_speed()
	machine.change_to(&"Run" if player.input.get_direction() != Vector2.ZERO else &"Idle")
