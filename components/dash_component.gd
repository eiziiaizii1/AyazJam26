class_name DashComponent
extends Node
## Holds the dash settings and its cooldown. The Dash state does the actual movement.
## Same cooldown interface as PushComponent (get_cooldown_progress / cooldown_finished),
## so the same CooldownBar can show either one.

signal dashed(direction: Vector2)
signal cooldown_finished

@export var speed: float = 260.0
@export var duration: float = 0.15
@export var cooldown: float = 1.2
## Can't be caught while dashing, so you can dash through an enemy.
@export var invulnerable: bool = true

var last_direction: Vector2 = Vector2.DOWN
var _timer: Timer
# Set by force() for one dash only (e.g. the Erratic debuff); -1 = use normal values.
var _forced_speed: float = -1.0
var _forced_duration: float = -1.0
var _forced: bool = false


func _ready() -> void:
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.timeout.connect(cooldown_finished.emit)
	add_child(_timer)


func is_ready() -> bool:
	return _timer.is_stopped()


func get_cooldown_left() -> float:
	return _timer.time_left


## 0 right after a dash, 1 when ready again.
func get_cooldown_progress() -> float:
	if is_ready() or cooldown <= 0.0:
		return 1.0
	return 1.0 - _timer.time_left / cooldown


## Starts the cooldown and remembers the direction. Returns false if still cooling down.
func try_start(direction: Vector2) -> bool:
	if not is_ready() or direction.is_zero_approx():
		return false
	clear_forced()
	last_direction = direction.normalized()
	_timer.start(cooldown)
	dashed.emit(last_direction)
	return true


## Prepares a dash that ignores the cooldown, with scaled speed/duration and no
## invulnerability. The caller then switches the player to the Dash state.
func force(direction: Vector2, speed_multiplier: float = 1.0, duration_multiplier: float = 1.0) -> void:
	if direction.is_zero_approx():
		return
	last_direction = direction.normalized()
	_forced = true
	_forced_speed = speed * speed_multiplier
	_forced_duration = duration * duration_multiplier
	dashed.emit(last_direction)


func clear_forced() -> void:
	_forced = false
	_forced_speed = -1.0
	_forced_duration = -1.0


func current_speed() -> float:
	return _forced_speed if _forced else speed


func current_duration() -> float:
	return _forced_duration if _forced else duration


func current_invulnerable() -> bool:
	return invulnerable and not _forced
