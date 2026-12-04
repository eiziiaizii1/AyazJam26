class_name State
extends Node
## Base state. StateMachine injects `machine` and `actor` (the scene owner).

var machine: StateMachine
var actor: Node


func enter(_previous: StringName) -> void:
	pass


func exit() -> void:
	pass


func update(_delta: float) -> void:
	pass


func physics_update(_delta: float) -> void:
	pass
