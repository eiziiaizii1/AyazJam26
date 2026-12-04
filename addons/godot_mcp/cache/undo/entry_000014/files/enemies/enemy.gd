class_name Enemy
extends CharacterBody2D
## Base script for every enemy type. Knows nothing about the Player class:
## TargetComponent finds the target by group, and pushes arrive via apply_push().
## Behaviour lives in the StateMachine's states, so each enemy type is just
## a different set of states and settings in its own scene.

signal pushed(force: Vector2)

## Shared data between states: Windup writes it, Leap / Dash read it.
var aim_point: Vector2 = Vector2.ZERO
var last_push: Vector2 = Vector2.ZERO

@onready var target: TargetComponent = $Components/TargetComponent
@onready var movement: MovementComponent = $Components/MovementComponent
@onready var animation: AnimationComponent = $Components/AnimationComponent
@onready var state_machine: StateMachine = $StateMachine
@onready var telegraph: Telegraph = get_node_or_null(^"Feedback/Telegraph") as Telegraph


func _ready() -> void:
	add_to_group(&"enemy")


## Called by the player's PushComponent. Goes to Knockback if this enemy has it;
## otherwise only emits `pushed` (the Drone uses that to change direction).
func apply_push(force: Vector2) -> void:
	last_push = force
	pushed.emit(force)
	if state_machine.has_state(&"Knockback"):
		state_machine.change_to(&"Knockback")
