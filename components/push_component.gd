class_name PushComponent
extends Node2D
## Pushes enemies inside DangerZone away, on a cooldown.
## By default it can be used anytime (also with no enemy around: it just whiffs).
## Turn require_danger on to only allow it while an enemy is in range.
## Enemies receive the push through an `apply_push(force: Vector2)` method.

signal pushed(targets: Array)
signal danger_changed(in_danger: bool)
signal cooldown_finished

@export var cooldown: float = 3.0
@export var push_force: float = 260.0
@export var require_danger: bool = false
## Only nodes in this group can be pushed (enemies opt in with `pushable`).
@export var enemy_group: StringName = &"pushable"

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


## 0 right after a push, 1 when ready again.
func get_cooldown_progress() -> float:
	if is_ready() or cooldown <= 0.0:
		return 1.0
	return 1.0 - cooldown_timer.time_left / cooldown


## Radius of the DangerZone circle (push range).
func get_range() -> float:
	var shape_node := danger_zone.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node and shape_node.shape is CircleShape2D:
		return (shape_node.shape as CircleShape2D).radius
	return 0.0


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
	VFX.player_push(global_position)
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
