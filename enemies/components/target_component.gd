class_name TargetComponent
extends Node
## Finds what to chase by group name ("player" by default).
## Does not depend on the Player script, so any node in that group works.
## If the target has `caught` / `revived` signals, they are re-emitted here
## so enemies can stop when the target is caught and resume when it comes back.

signal target_caught(by: Node2D)
signal target_revived

@export var target_group: StringName = &"player"

var _target: Node2D

@onready var body: Node2D = owner as Node2D


func _ready() -> void:
	get_target.call_deferred()


func get_target() -> Node2D:
	if not is_instance_valid(_target):
		_target = get_tree().get_first_node_in_group(target_group) as Node2D
		if _target:
			_watch(_target)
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


func _watch(t: Node) -> void:
	if t.has_signal(&"caught") and not t.is_connected(&"caught", _on_target_caught):
		t.connect(&"caught", _on_target_caught)
	if t.has_signal(&"revived") and not t.is_connected(&"revived", _on_target_revived):
		t.connect(&"revived", _on_target_revived)


func _on_target_caught(by: Node2D) -> void:
	target_caught.emit(by)


func _on_target_revived() -> void:
	target_revived.emit()
