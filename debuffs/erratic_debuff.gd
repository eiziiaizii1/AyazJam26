extends Debuff
## Ayarsız: the body does random things on its own.
##  - Random extreme dash in a random direction every few seconds.
##  - The push key (Space/J) throws you in a random direction instead of pushing.
##  - Walk speed keeps drifting between very slow and very fast.
##  - The sprite suddenly stretches/squashes to odd sizes for a moment.
## Each part can be turned off and tuned in the Inspector.
## Ranges are Vector2(min, max) in seconds or multipliers.

@export_group("Random extreme dash")
@export var random_dash: bool = true
@export var dash_every: Vector2 = Vector2(6.0, 11.0)
@export var dash_speed_multiplier: float = 1.6
@export var dash_duration_multiplier: float = 1.2

@export_group("Push key throws you")
@export var push_key_throws: bool = true
## Chance (0-1) that the push key throws you instead of pushing.
@export_range(0.0, 1.0) var throw_chance: float = 0.35
@export var throw_speed_multiplier: float = 1.1
@export var throw_cooldown: float = 0.4

@export_group("Speed drift")
@export var speed_drift: bool = true
@export var speed_range: Vector2 = Vector2(0.7, 1.3)
@export var speed_change_every: Vector2 = Vector2(1.0, 2.5)
@export var speed_smoothing: float = 6.0

@export_group("Size glitch")
@export var size_glitch: bool = true
@export var glitch_every: Vector2 = Vector2(4.0, 8.0)
@export var glitch_scale_range: Vector2 = Vector2(0.75, 1.4)
@export var glitch_hold: Vector2 = Vector2(0.25, 0.6)

const ACTIVE_STATES: Array[StringName] = [&"Idle", &"Run", &"Push"]

var _dash_left: float = 0.0
var _throw_left: float = 0.0
var _speed_left: float = 0.0
var _speed_target: float = 1.0
var _speed_now: float = 1.0
var _glitch_left: float = 0.0
var _glitch_tween: Tween
var _base_scale: Vector2 = Vector2.ONE


func _on_apply() -> void:
	_dash_left = _rand(dash_every)
	_speed_left = 0.0
	_speed_now = 1.0
	_glitch_left = _rand(glitch_every)
	_base_scale = player.animation.sprite.scale
	_set_tv(true)


func _on_remove() -> void:
	_set_tv(false)
	player.movement.remove_speed_multiplier(id)
	if _glitch_tween:
		_glitch_tween.kill()
	player.animation.sprite.scale = _base_scale


func _process(delta: float) -> void:
	if speed_drift:
		_update_speed(delta)
	if size_glitch:
		_glitch_left -= delta
		if _glitch_left <= 0.0:
			_glitch_left = _rand(glitch_every)
			_size_glitch()


func _physics_process(delta: float) -> void:
	if not active:
		return
	_throw_left -= delta
	if push_key_throws and _throw_left <= 0.0 and player.input.is_push_just_pressed() and randf() < throw_chance:
		if _force_dash(_random_direction(), throw_speed_multiplier, 1.0):
			_throw_left = throw_cooldown
	if random_dash:
		_dash_left -= delta
		if _dash_left <= 0.0:
			_dash_left = _rand(dash_every)
			_force_dash(_random_direction(), dash_speed_multiplier, dash_duration_multiplier)


func _force_dash(direction: Vector2, speed_mult: float, duration_mult: float) -> bool:
	if not ACTIVE_STATES.has(player.state_machine.get_current_name()):
		return false
	player.dash.force(direction, speed_mult, duration_mult)
	player.state_machine.change_to(&"Dash")
	return true


func _update_speed(delta: float) -> void:
	_speed_left -= delta
	if _speed_left <= 0.0:
		_speed_left = _rand(speed_change_every)
		_speed_target = _rand(speed_range)
	_speed_now = lerpf(_speed_now, _speed_target, clampf(speed_smoothing * delta, 0.0, 1.0))
	player.movement.set_speed_multiplier(id, _speed_now)


func _size_glitch() -> void:
	var sprite := player.animation.sprite
	if _glitch_tween:
		_glitch_tween.kill()
		sprite.scale = _base_scale
	_base_scale = sprite.scale
	# x and y picked separately, so it's out of proportion.
	var odd := Vector2(_rand(glitch_scale_range), _rand(glitch_scale_range))
	_glitch_tween = create_tween()
	_glitch_tween.tween_property(sprite, "scale", _base_scale * odd, 0.08)
	_glitch_tween.tween_interval(_rand(glitch_hold))
	_glitch_tween.tween_property(sprite, "scale", _base_scale, 0.15)


## Turns the old-TV screen look (PostFX autoload) on/off.
func _set_tv(on: bool) -> void:
	var fx := get_node_or_null(^"/root/PostFX")
	if fx and fx.has_method(&"set_tv"):
		fx.call(&"set_tv", on)


func _random_direction() -> Vector2:
	return Vector2.RIGHT.rotated(randf() * TAU)


func _rand(range_: Vector2) -> float:
	return randf_range(range_.x, range_.y)
