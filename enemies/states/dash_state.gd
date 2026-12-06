extends EnemyState
## Flies in a straight line toward enemy.aim_point at high speed and never turns.
## A push changes its direction. Removed when it hits a wall or after `lifetime`.

@export var speed: float = 220.0
@export var lifetime: float = 4.0
@export var animation_name: StringName = &"dash"

var _direction: Vector2 = Vector2.RIGHT
var _time_left: float = 0.0
var _trail_left: float = 0.0


func enter(_previous: StringName) -> void:
	_time_left = lifetime
	var dir := enemy.global_position.direction_to(enemy.aim_point)
	if not dir.is_zero_approx():
		_direction = dir
	enemy.pushed.connect(_on_pushed)
	enemy.animation.play(animation_name, _direction)
	_point_sprite()


func exit() -> void:
	if enemy.pushed.is_connected(_on_pushed):
		enemy.pushed.disconnect(_on_pushed)


func physics_update(delta: float) -> void:
	_time_left -= delta
	enemy.velocity = _direction * speed * enemy.time_scale
	enemy.move_and_slide()
	_trail_left -= delta
	if _trail_left <= 0.0:
		_trail_left = VFX.drone_trail_every
		VFX.drone_trail_puff(enemy.global_position, _direction)
	if enemy.get_slide_collision_count() > 0:
		VFX.drone_crash(enemy.global_position + _direction * 4.0)
	if enemy.get_slide_collision_count() > 0 or _time_left <= 0.0:
		enemy.queue_free()


func _on_pushed(force: Vector2) -> void:
	if not force.is_zero_approx():
		_direction = force.normalized()
		_point_sprite()


func _point_sprite() -> void:
	var sprite := enemy.animation.sprite
	sprite.flip_h = false
	sprite.rotation = _direction.angle()
	# Art points right; when flying left, flip vertically so it isn't upside down.
	sprite.flip_v = _direction.x < 0.0
