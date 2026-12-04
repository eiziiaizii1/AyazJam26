extends Node
## Runs the "inherited debuff wheel" flow when the player collects something:
## pause the game -> spin the wheel over the remaining pool -> apply the winner -> resume.
## When the pool is empty, the wheel doesn't spin; a short message is shown instead.
## Works without a wheel in the level too (the debuff is applied directly).

@export var wheel_group: StringName = &"debuff_wheel"
@export_multiline var empty_pool_message: String = "Babandan alacağın başka bir miras kalmadı."
## Pause enemies and the player while the wheel spins.
@export var pause_while_spinning: bool = true

var _busy: bool = false

@onready var player: Player = owner as Player


func _ready() -> void:
	if not player.is_node_ready():
		await player.ready
	player.collected.connect(_on_collected)


func _on_collected(_item: Node) -> void:
	if _busy:
		return
	var debuffs := player.debuffs
	var wheel := get_tree().get_first_node_in_group(wheel_group)
	if debuffs.is_pool_empty():
		if wheel:
			wheel.call(&"show_message", empty_pool_message, "")
		return
	_busy = true
	var pool := debuffs.get_pool()
	var winner := debuffs.pick_from_pool()
	if wheel:
		if pause_while_spinning:
			get_tree().paused = true
		wheel.call(&"spin", pool, winner)
		await Signal(wheel, &"finished")
		if pause_while_spinning:
			get_tree().paused = false
	debuffs.apply(winner)
	_busy = false
