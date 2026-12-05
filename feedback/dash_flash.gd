extends Node
## PLACEHOLDER: tints the player sprite while dashing, then fades back to normal.
## Uses self_modulate so it doesn't fight other effects that use modulate.

@export var color: Color = Color(0.55, 0.9, 1.0)
## Part of the dash that stays fully tinted (0-1); the rest fades back.
@export_range(0.0, 1.0) var hold: float = 0.5

var _tween: Tween

@onready var player: Player = owner as Player


func _ready() -> void:
	if not player.is_node_ready():
		await player.ready
	player.dash.dashed.connect(_on_dashed)


func _on_dashed(_direction: Vector2) -> void:
	var sprite := player.animation.sprite
	var duration := player.dash.current_duration()
	if _tween:
		_tween.kill()
	sprite.self_modulate = color
	_tween = create_tween()
	_tween.tween_interval(duration * hold)
	_tween.tween_property(sprite, "self_modulate", Color.WHITE, duration * (1.0 - hold) + 0.1)
