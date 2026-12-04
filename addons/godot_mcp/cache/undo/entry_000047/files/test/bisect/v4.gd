extends CharacterBody2D

signal pushed(force: Vector2)

@export var pushable: bool = true
var last_push: Vector2 = Vector2.ZERO
@onready var state_machine: StateMachine = $StateMachine


func apply_push(force: Vector2) -> void:
	if not pushable:
		return
	last_push = force
	pushed.emit(force)
	if state_machine.has_state(&"Knockback"):
		state_machine.change_to(&"Knockback")
