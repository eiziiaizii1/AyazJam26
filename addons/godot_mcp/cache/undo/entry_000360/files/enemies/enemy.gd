class_name Enemy
extends CharacterBody2D
## Base script for every enemy type. Knows nothing about the Player class:
## TargetComponent finds the target by group, and pushes arrive via apply_push().
## Behaviour lives in the StateMachine's states, so each enemy type is just
## a different set of states and settings in its own scene.
## Each enemy scene sets `pushable` / `catches_on_contact` on its root.

signal pushed(force: Vector2)

## Player's PushComponent affects it (joins group "pushable").
@export var pushable: bool = true
## Touching the player catches them (joins group "enemy", read by CaptureComponent).
## Turn off for enemies that only catch in a special way (Leaper: on landing).
@export var catches_on_contact: bool = true

## Shared data between states: Windup writes it, Leap / Dash read it.
var aim_point: Vector2 = Vector2.ZERO
var last_push: Vector2 = Vector2.ZERO

@onready var target: TargetComponent = $Components/TargetComponent
@onready var movement: MovementComponent = $Components/MovementComponent
@onready var animation: AnimationComponent = $Components/AnimationComponent
@onready var state_machine: StateMachine = $StateMachine
@onready var telegraph: Telegraph = get_node_or_null(^"Feedback/Telegraph") as Telegraph
## Optional: enemies without it (Drone) move in straight lines.
@onready var pathfinding: PathfindingComponent = get_node_or_null(^"Components/Pathfinding") as PathfindingComponent


func _ready() -> void:
	if catches_on_contact:
		add_to_group(&"enemy")
	if pushable:
		add_to_group(&"pushable")
	target.target_caught.connect(_on_target_caught)
	target.target_revived.connect(_on_target_revived)


## Direction to walk toward the target: around obstacles if this enemy has Pathfinding.
func direction_to_target() -> Vector2:
	if pathfinding:
		return pathfinding.direction_to(target.get_target_position())
	return target.direction_to_target()


## For enemies that catch with a special move (Leaper landing). A real enemy catches;
## a hallucination (has Components/Hallucination) shows the jumpscare instead.
func try_catch_target(t: Node) -> void:
	var fake := get_node_or_null(^"Components/Hallucination")
	if fake:
		fake.call(&"scare")
		return
	if t.has_method(&"try_catch"):
		t.call(&"try_catch", self)


## The target was caught (by any enemy): everyone stops where they are.
func _on_target_caught(_by: Node2D) -> void:
	if state_machine.has_state(&"Stop"):
		state_machine.change_to(&"Stop")


func _on_target_revived() -> void:
	state_machine.change_to(state_machine.initial_state)


## Called by the player's PushComponent. Goes to Knockback if this enemy has it;
## otherwise only emits `pushed` (the Drone uses that to change direction).
func apply_push(force: Vector2) -> void:
	if not pushable:
		return
	last_push = force
	pushed.emit(force)
	if state_machine.has_state(&"Knockback"):
		state_machine.change_to(&"Knockback")
