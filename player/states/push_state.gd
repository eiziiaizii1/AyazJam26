extends PlayerState
## Short lock while the push animation plays. Player can't be caught during it.

@export var duration: float = 0.25
@export var invulnerability: float = 0.4

var _time_left: float = 0.0


func enter(_previous: StringName) -> void:
	_time_left = duration
	player.movement.stop()
	player.capture.set_invulnerable(invulnerability)
	player.animation.play(&"push", player.movement.facing)


func physics_update(delta: float) -> void:
	_time_left -= delta
	if _time_left <= 0.0:
		machine.change_to(&"Idle")
