extends EnemyState
## Stands still for `duration` seconds, then goes to `next_state`.
## Used as the Leaper's recovery after landing (its leap cooldown).

@export var duration: float = 0.8
@export var animation_name: StringName = &"recover"
@export var next_state: StringName = &"Chase"

var _time_left: float = 0.0


func enter(_previous: StringName) -> void:
	_time_left = duration
	enemy.movement.stop()
	enemy.animation.play(animation_name, enemy.movement.facing)


func physics_update(delta: float) -> void:
	_time_left -= delta
	if _time_left <= 0.0:
		machine.change_to(next_state)
