extends EnemyState
## Jumps to enemy.aim_point in `duration` seconds (hop arc on the sprite).
## In the air it has no collision, so it passes over the player.
## On landing it catches the target only if the target is within `catch_radius`.
## The target must have a `try_catch(by)` method (Player does).

@export var duration: float = 0.35
@export var hop_height: float = 10.0
@export var animation_name: StringName = &"leap"
@export var next_state: StringName = &"Recover"
## 0 = landing never catches.
@export var catch_radius: float = 16.0
@export var disable_collision_in_air: bool = true
@export var landing_color: Color = Color(1.0, 0.6, 0.1)

var _time: float = 0.0
var _velocity: Vector2 = Vector2.ZERO
var _saved_layer: int = 0
var _saved_mask: int = 0


func enter(_previous: StringName) -> void:
	_time = 0.0
	_velocity = (enemy.aim_point - enemy.global_position) / duration
	if disable_collision_in_air:
		# Layer off: nothing bumps into it. Mask off: it flies over obstacles.
		_saved_layer = enemy.collision_layer
		_saved_mask = enemy.collision_mask
		enemy.collision_layer = 0
		enemy.collision_mask = 0
	enemy.animation.play(animation_name, enemy.movement.facing)
	enemy.play_sound(&"LeapSound")


func exit() -> void:
	enemy.animation.sprite.position = Vector2.ZERO
	enemy.velocity = Vector2.ZERO
	if disable_collision_in_air:
		enemy.collision_layer = _saved_layer
		enemy.collision_mask = _saved_mask


func physics_update(delta: float) -> void:
	_time += delta
	var t := clampf(_time / duration, 0.0, 1.0)
	enemy.animation.sprite.position.y = -sin(t * PI) * hop_height
	enemy.velocity = _velocity * enemy.time_scale
	enemy.move_and_slide()
	if t >= 1.0:
		_land()
		# Landing may have caught the target, which already moved us to Stop.
		if machine.current == self:
			machine.change_to(next_state)


func _land() -> void:
	VFX.leaper_land(enemy.global_position)
	if enemy.telegraph:
		enemy.telegraph.flash_circle(enemy.global_position, catch_radius, landing_color)
	if catch_radius <= 0.0:
		return
	var target := enemy.target.get_target()
	if target == null:
		return
	if enemy.global_position.distance_to(target.global_position) <= catch_radius:
		enemy.try_catch_target(target)
