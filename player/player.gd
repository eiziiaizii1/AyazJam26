class_name Player
extends CharacterBody2D
## Thin coordinator: holds references to components and wires them together.
## Gameplay logic lives in components (Components/) and states (StateMachine/).

signal caught(by: Node2D)
signal revived
## A collectible was picked up (InheritanceRoulette listens to this).
signal collected(item: Node)

## Seconds the player can't be caught right after revive() (enemies may still be on top).
@export var revive_grace: float = 1.5

@onready var input: InputComponent = $Components/InputComponent
@onready var movement: MovementComponent = $Components/MovementComponent
@onready var animation: AnimationComponent = $Components/AnimationComponent
@onready var push: PushComponent = $Components/PushComponent
@onready var dash: DashComponent = $Components/DashComponent
@onready var debuffs: DebuffComponent = $Components/DebuffComponent
@onready var capture: CaptureComponent = $Components/CaptureComponent
@onready var state_machine: StateMachine = $StateMachine


func _ready() -> void:
	capture.caught.connect(_on_caught)


## Called by Collectible when the player picks it up.
func collect(item: Node) -> void:
	if capture.is_caught:
		return
	collected.emit(item)


## Public entry point for enemies that catch in a special way (e.g. Leaper landing).
func try_catch(by: Node2D) -> bool:
	return capture.catch(by)


func revive() -> void:
	capture.reset()
	capture.set_invulnerable(revive_grace)
	state_machine.change_to(&"Idle")
	revived.emit()


func _on_caught(by: Node2D) -> void:
	state_machine.change_to(&"Caught")
	caught.emit(by)
