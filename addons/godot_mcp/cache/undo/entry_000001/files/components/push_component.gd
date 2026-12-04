class_name PushComponent
extends Node2D
## Pushes nearby enemies away, on a cooldown.
## Only works while an enemy is inside DangerZone ("about to be caught"),
## unless require_danger is turned off.
## Enemies receive the push through an `apply_push(force: Vector2)` method.

signal pushed(targets: Array)
signal danger_changed(in_danger: bool)
signal cooldown_finished

@export var cooldown: float = 3.0
@export var push_force: float = 260.0
@export var require_danger: bool = true
@export var enemy_group: StringName = &"enemy"

var _threats: Array[Node2D] = []

@onready var danger_zone: Area2D = $DangerZone
@onready var cooldown_timer: Timer = $CooldownTimer


func _ready() -> void:
	cooldown_timer.one_shot = true
	cooldown_timer.timeout.connect(cooldown_finished.emit)
	danger_zone.body_entered.connect(_on_body_entered)
	danger_zone.body_exited.connect(_on_body_exited)


func is_ready() -> bool:
	return cooldown_timer.is_stopped()


func is_in_danger() -> bool:
	return not _threats.is_empty()


func can_push() -> bool:
	return is_ready() and (is_in_danger() or not require_danger)


func get_cooldown_left() -> float:
	return cooldown_timer.time_left


func try_push(fallback_direction: Vector2 = Vector2.DOWN) -> bool:
	if not can_push():
		return false
	var targets: Array = []
	for threat in _threats:
		if not is_instance_valid(threat):
			continue
		var dir := global_position.direction_to(threat.global_position)
		if dir.is_zero_approx():
			dir = fallback_direction
		if threat.has_method(&"apply_push"):
			threat.apply_push(dir * push_force)
		targets.append(threat)
	cooldown_timer.start(cooldown)
	pushed.emit(targets)
	return true


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group(enemy_group) or _threats.has(body):
		return
	_threats.append(body)
	if _threats.size() == 1:
		danger_changed.emit(true)


func _on_body_exited(body: Node2D) -> void:
	if not _threats.has(body):
		return
	_threats.erase(body)
	if _threats.is_empty():
		danger_changed.emit(false)
