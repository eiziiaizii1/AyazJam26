extends EnemyState
## Jumps to enemy.aim_point in `duration` seconds.
## The sprite follows a hop arc so it reads as a jump in top-down view.

@export var duration: float = 0.35
@export var hop_height: float = 10.0
@export var animation_name: StringName = &"leap"
@export var next_state: StringName = &"Recover"

var _time: float = 0.0
var _velocity: Vector2 = Vector2.ZERO


func enter(_previous: StringName) -> void:
	_time = 0.0
	_velocity = (enemy.aim_point - enemy.global_position) / duration
	enemy.animation.play(animation_name, enemy.movement.facing)


func exit() -> void:
	enemy.animation.sprite.position = Vector2.ZERO
	enemy.velocity = Vector2.ZERO


func physics_update(delta: float) -> void:
	_time += delta
	var t := clampf(_time / duration, 0.0, 1.0)
	enemy.animation.sprite.position.y = -sin(t * PI) * hop_height
	enemy.velocity = _velocity
	enemy.move_and_slide()
	if t >= 1.0:
		machine.change_to(next_state)
