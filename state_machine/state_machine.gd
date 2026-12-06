class_name StateMachine
extends Node
## Generic state machine. Every child that extends State is registered by its node name.
## If the owner has a `time_scale` property (enemies), states get a scaled delta,
## so that owner can run slower or faster than the rest of the game.

signal state_changed(from: StringName, to: StringName)

@export var initial_state: StringName = &"Idle"

var current: State
var _states: Dictionary = {}


func _ready() -> void:
	for child in get_children():
		if child is State:
			_states[child.name] = child
			child.machine = self
			child.actor = owner
	if owner and not owner.is_node_ready():
		await owner.ready
	change_to(initial_state)


func _process(delta: float) -> void:
	if current:
		current.update(delta * _time_scale())


func _physics_process(delta: float) -> void:
	if current:
		current.physics_update(delta * _time_scale())


func change_to(state_name: StringName) -> void:
	var next: State = _states.get(state_name)
	if next == null:
		push_warning("StateMachine: unknown state '%s'" % state_name)
		return
	var previous: StringName = current.name if current else &""
	if current:
		current.exit()
	current = next
	current.enter(previous)
	state_changed.emit(previous, state_name)


func has_state(state_name: StringName) -> bool:
	return _states.has(state_name)


func get_current_name() -> StringName:
	return current.name if current else &""


func _time_scale() -> float:
	if owner and &"time_scale" in owner:
		return owner.time_scale
	return 1.0
