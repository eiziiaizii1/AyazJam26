class_name TargetComponent
extends Node
## Finds what to chase by group name ("player" by default).
## Does not depend on the Player script, so any node in that group works.

@export var target_group: StringName = &"player"

var _target: Node2D

@onready var body: Node2D = owner as Node2D


func get_target() -> Node2D:
	if not is_instance_valid(_target):
		_target = get_tree().get_first_node_in_group(target_group) as Node2D
	return _target


func has_target() -> bool:
	return get_target() != null


func get_target_position() -> Vector2:
	var t := get_target()
	return t.global_position if t else body.global_position


func direction_to_target() -> Vector2:
	return body.global_position.direction_to(get_target_position())


func distance_to_target() -> float:
	if not has_target():
		return INF
	return body.global_position.distance_to(get_target_position())
