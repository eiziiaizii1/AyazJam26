class_name Enemy
extends CharacterBody2D
## Base script for every enemy type. Knows nothing about the Player class:
## TargetComponent finds the target by group, and pushes arrive via apply_push().
## Behaviour lives in the StateMachine's states, so each enemy type is just
## a different set of states and settings in its own scene.
## Each enemy scene sets `pushable` / `catches_on_contact` on its root.
## Hidden in the editor (eye icon off) = sleeps until reveal() (a nearby Door calls it).

signal pushed(force: Vector2)

## Player's PushComponent affects it (joins group "pushable").
@export var pushable: bool = true
## Touching the player catches them (joins group "enemy", read by CaptureComponent).
## Turn off for enemies that only catch in a special way (Leaper: on landing).
@export var catches_on_contact: bool = true

## Shared data between states: Windup writes it, Leap / Dash read it.
var aim_point: Vector2 = Vector2.ZERO
var last_push: Vector2 = Vector2.ZERO

## True once this enemy has noticed the target (left Guard or was revealed).
var alerted: bool = false
## 1 = normal speed. Lower = everything this enemy does runs slower (set_time_scale).
var time_scale: float = 1.0
## Tint while slowed down (e.g. when the player dances).
const SLOW_TINT := Color(0.7, 0.85, 1.25)
var _saved_layer: int = 0
var _spawn_position: Vector2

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
	state_machine.state_changed.connect(func(from: StringName, to: StringName):
		if from == &"Guard" and to != &"Guard" and to != &"Stop":
			alerted = true
			VFX.enemy_alert(self))
	add_to_group(&"enemies_all")
	_spawn_position = global_position
	if not visible:
		_sleep()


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


func is_hidden_enemy() -> bool:
	return is_in_group(&"hidden_enemy")


## Hidden enemy: invisible, frozen and untouchable until reveal().
func _sleep() -> void:
	add_to_group(&"hidden_enemy")
	_saved_layer = collision_layer
	collision_layer = 0
	process_mode = Node.PROCESS_MODE_DISABLED


## Wakes a hidden enemy: fades in and comes straight for the target.
func reveal() -> void:
	if not is_hidden_enemy():
		return
	remove_from_group(&"hidden_enemy")
	collision_layer = _saved_layer
	process_mode = Node.PROCESS_MODE_INHERIT
	visible = true
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.35)
	alerted = true
	var guard := state_machine.get_node_or_null(^"Guard")
	if guard:
		state_machine.change_to(guard.get(&"next_state"))


## Called when the player respawns at a checkpoint: back to where it started, calm again.
## Hallucinations just fade away. Enemies still hidden behind a door stay hidden.
func reset_to_spawn() -> void:
	var fake := get_node_or_null(^"Components/Hallucination")
	if fake:
		fake.call(&"vanish")
		return
	if has_meta(&"spawned"):  # made by an EnemySpawner: it never had a start position
		queue_free()
		return
	alerted = false
	global_position = _spawn_position
	velocity = Vector2.ZERO
	aim_point = _spawn_position
	animation.sprite.position = Vector2.ZERO
	if not is_hidden_enemy():
		state_machine.change_to(state_machine.initial_state)


## Slows this enemy down (or back to normal with 1.0): movement, timers, attacks
## and animation. Used by the player's dance.
func set_time_scale(speed: float) -> void:
	if is_equal_approx(speed, time_scale):
		return
	time_scale = speed
	var slowed := speed < 0.999
	if slowed:
		movement.set_speed_multiplier(&"time_scale", speed)
	else:
		movement.remove_speed_multiplier(&"time_scale")
	var sprite := animation.sprite
	sprite.speed_scale = speed
	var a := sprite.modulate.a
	sprite.modulate = (SLOW_TINT if slowed else Color.WHITE)
	sprite.modulate.a = a


## Plays a child AudioStreamPlayer2D by name if the scene has one (e.g. "LeapSound").
## Sounds live as nodes in the enemy scene, so they're set up in the editor.
func play_sound(node_name: StringName) -> void:
	var p := get_node_or_null(NodePath(node_name)) as AudioStreamPlayer2D
	if p and p.stream:
		p.play()


## The target was caught (by any enemy): everyone stops where they are.
func _on_target_caught(by: Node2D) -> void:
	if by == self:
		play_sound(&"CatchSound")
	if state_machine.has_state(&"Stop"):
		state_machine.change_to(&"Stop")


func _on_target_revived() -> void:
	# Enemies that had already noticed the player go right back to the hunt.
	var guard := state_machine.get_node_or_null(^"Guard")
	if alerted and guard:
		state_machine.change_to(guard.get(&"next_state"))
	else:
		state_machine.change_to(state_machine.initial_state)


## Called by the player's PushComponent. Goes to Knockback if this enemy has it;
## otherwise only emits `pushed` (the Drone uses that to change direction).
func apply_push(force: Vector2) -> void:
	if not pushable:
		return
	last_push = force
	VFX.enemy_pushed(animation.sprite)
	pushed.emit(force)
	if state_machine.has_state(&"Knockback"):
		state_machine.change_to(&"Knockback")
