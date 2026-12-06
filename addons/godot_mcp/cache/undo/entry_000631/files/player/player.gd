class_name Player
extends CharacterBody2D
## Thin coordinator: holds references to components and wires them together.
## Gameplay logic lives in components (Components/) and states (StateMachine/).
## Checkpoints: the start position, then every door the player opens.
## When caught, the player comes back at the last checkpoint after `respawn_delay`.

signal caught(by: Node2D)
signal revived
## A collectible was picked up (InheritanceRoulette listens to this).
signal collected(item: Node)
signal checkpoint_changed(position: Vector2)

## Seconds the player can't be caught right after revive() (enemies may still be on top).
@export var revive_grace: float = 1.5
## Come back at the last checkpoint after being caught.
@export var auto_respawn: bool = true
## Seconds to wait after being caught before going back to the checkpoint.
@export var respawn_delay: float = 2.0
## Played (2D, from the player) when caught. Empty = silent.
@export var caught_sound: AudioStream = preload("res://sfx/yakalanma.mp3.mp3")
@export var caught_sound_volume_db: float = 0.0

## Where the player comes back after being caught (global position).
var checkpoint: Vector2
var _respawn_id: int = 0
var _caught_player: AudioStreamPlayer2D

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
	checkpoint = global_position
	_caught_player = AudioStreamPlayer2D.new()
	_caught_player.name = "CaughtSound"
	_caught_player.stream = caught_sound
	_caught_player.volume_db = caught_sound_volume_db
	add_child(_caught_player)


## Called by Collectible when the player picks it up.
func collect(item: Node) -> void:
	if capture.is_caught:
		return
	collected.emit(item)


## Public entry point for enemies that catch in a special way (e.g. Leaper landing).
func try_catch(by: Node2D) -> bool:
	return capture.catch(by)


## Saves where the player comes back after being caught (a Door calls this when opened).
func set_checkpoint(pos: Vector2) -> void:
	checkpoint = pos
	checkpoint_changed.emit(pos)


func revive() -> void:
	_respawn_id += 1  # cancels a pending automatic respawn
	capture.reset()
	capture.set_invulnerable(revive_grace)
	state_machine.change_to(&"Idle")
	revived.emit()


## Moves to the last checkpoint, puts every enemy back where it started, and revives.
func respawn() -> void:
	global_position = checkpoint
	velocity = Vector2.ZERO
	get_tree().call_group(&"enemies_all", &"reset_to_spawn")
	revive()
	VFX.player_respawn(self, animation.sprite)


func _on_caught(by: Node2D) -> void:
	state_machine.change_to(&"Caught")
	VFX.player_caught(global_position)
	if caught_sound:
		_caught_player.play()
	caught.emit(by)
	if auto_respawn:
		_respawn_later()


func _respawn_later() -> void:
	_respawn_id += 1
	var id := _respawn_id
	await get_tree().create_timer(respawn_delay).timeout
	# Skip if revived some other way meanwhile, or caught again (a newer timer owns it).
	if id == _respawn_id and capture.is_caught:
		respawn()
