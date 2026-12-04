extends Node2D
## PLACEHOLDER: while caught, a blinking red X above the head and a sprite shake.

@export var color: Color = Color(1, 0.2, 0.2)
@export var shake_strength: float = 1.5

var _active: bool = false
var _time: float = 0.0

@onready var player: Player = owner as Player


func _ready() -> void:
	if not player.is_node_ready():
		await player.ready
	player.state_machine.state_changed.connect(_on_state_changed)


func _process(delta: float) -> void:
	if not _active:
		return
	_time += delta
	var sprite := player.animation.sprite
	sprite.position = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake_strength if _time < 0.3 else Vector2.ZERO
	queue_redraw()


func _draw() -> void:
	if not _active or fmod(_time, 0.4) > 0.25:
		return
	draw_line(Vector2(-3, -3), Vector2(3, 3), color, 1.5)
	draw_line(Vector2(3, -3), Vector2(-3, 3), color, 1.5)


func _on_state_changed(_from: StringName, to: StringName) -> void:
	_active = to == &"Caught"
	_time = 0.0
	if not _active:
		player.animation.sprite.position = Vector2.ZERO
	queue_redraw()
