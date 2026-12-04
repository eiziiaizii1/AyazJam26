extends EnemyState
## Slides away from a push while stunned, then returns to `return_state`.

@export var stun_time: float = 0.6
@export var friction: float = 700.0
@export var animation_name: StringName = &"stun"
@export var return_state: StringName = &"Chase"

var _time_left: float = 0.0


func enter(_previous: StringName) -> void:
	_time_left = stun_time
	enemy.velocity = enemy.last_push
	enemy.animation.sprite.position = Vector2.ZERO
	enemy.animation.play(animation_name, enemy.movement.facing)


func physics_update(delta: float) -> void:
	_time_left -= delta
	enemy.velocity = enemy.velocity.move_toward(Vector2.ZERO, friction * delta)
	enemy.move_and_slide()
	if _time_left <= 0.0:
		machine.change_to(return_state)
