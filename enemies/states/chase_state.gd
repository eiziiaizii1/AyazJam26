extends EnemyState
## Walks toward the target.
## If `exit_state` is set, switches to it when the target is within `exit_range`
## (after spending at least `exit_min_time` seconds in this state).

@export var animation_name: StringName = &"walk"
@export var exit_state: StringName = &""
@export var exit_range: float = 0.0
@export var exit_min_time: float = 0.0

var _time: float = 0.0


func enter(_previous: StringName) -> void:
	_time = 0.0


func physics_update(delta: float) -> void:
	_time += delta
	if not enemy.target.has_target():
		enemy.movement.move(Vector2.ZERO, delta)
		return
	if exit_state != &"" and _time >= exit_min_time and enemy.target.distance_to_target() <= exit_range:
		machine.change_to(exit_state)
		return
	enemy.movement.move(enemy.target.direction_to_target(), delta)
	enemy.animation.play(animation_name, enemy.movement.facing)
