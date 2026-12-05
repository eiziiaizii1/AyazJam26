class_name MovementComponent
extends Node
## Moves the owning CharacterBody2D and remembers which way it faces.

signal facing_changed(facing: Vector2)

@export var max_speed: float = 80.0
@export var acceleration: float = 1000.0
@export var friction: float = 1400.0

var facing: Vector2 = Vector2.DOWN
## key -> multiplier applied to max_speed (used by debuffs, e.g. Fat).
var _speed_multipliers: Dictionary = {}
## key -> Vector2(acceleration multiplier, friction multiplier).
var _grip: Dictionary = {}

@onready var body: CharacterBody2D = owner as CharacterBody2D


## max_speed after all multipliers.
func get_max_speed() -> float:
	var speed := max_speed
	for m: float in _speed_multipliers.values():
		speed *= m
	return speed


func set_speed_multiplier(key: StringName, multiplier: float) -> void:
	_speed_multipliers[key] = multiplier


func remove_speed_multiplier(key: StringName) -> void:
	_speed_multipliers.erase(key)


func move(direction: Vector2, delta: float) -> void:
	if direction != Vector2.ZERO:
		var new_facing := _four_way_facing(direction)
		if new_facing != facing:
			facing = new_facing
			facing_changed.emit(facing)
		body.velocity = body.velocity.move_toward(direction * get_max_speed(), get_acceleration() * delta)
	else:
		body.velocity = body.velocity.move_toward(Vector2.ZERO, get_friction() * delta)
	body.move_and_slide()


## Grip changes how fast you speed up and slow down (e.g. honey: slow to start, quick to stop).
func set_grip(key: StringName, accel_multiplier: float, friction_multiplier: float) -> void:
	_grip[key] = Vector2(accel_multiplier, friction_multiplier)


func remove_grip(key: StringName) -> void:
	_grip.erase(key)


func get_acceleration() -> float:
	var a := acceleration
	for g: Vector2 in _grip.values():
		a *= g.x
	return a


func get_friction() -> float:
	var f := friction
	for g: Vector2 in _grip.values():
		f *= g.y
	return f


func stop() -> void:
	body.velocity = Vector2.ZERO


## Turn toward a direction without moving (e.g. at the start of a dash).
func face(direction: Vector2) -> void:
	if direction.is_zero_approx():
		return
	var new_facing := _four_way_facing(direction)
	if new_facing != facing:
		facing = new_facing
		facing_changed.emit(facing)


## Facing is always one of 4 directions (for 4-way sprites).
## Moving diagonally keeps the current facing if it is one of the two keys held,
## so the sprite doesn't flicker; otherwise the stronger axis wins.
func _four_way_facing(direction: Vector2) -> Vector2:
	var diagonal := absf(direction.x) > 0.01 and absf(direction.y) > 0.01
	if diagonal:
		var keeps_x := facing.x != 0.0 and signf(facing.x) == signf(direction.x)
		var keeps_y := facing.y != 0.0 and signf(facing.y) == signf(direction.y)
		if keeps_x or keeps_y:
			return facing
	if absf(direction.x) >= absf(direction.y):
		return Vector2(signf(direction.x), 0.0)
	return Vector2(0.0, signf(direction.y))
