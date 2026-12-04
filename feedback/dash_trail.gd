extends Node2D
## PLACEHOLDER: while dashing, leaves fading bluish copies of the sprite behind.

@export var color: Color = Color(0.5, 0.8, 1.0, 0.6)
@export var spawn_every: float = 0.03
@export var fade_time: float = 0.25

var _time_left: float = 0.0
var _spawn_left: float = 0.0

@onready var player: Player = owner as Player


func _ready() -> void:
	if not player.is_node_ready():
		await player.ready
	player.dash.dashed.connect(_on_dashed)


func _process(delta: float) -> void:
	if _time_left <= 0.0:
		return
	_time_left -= delta
	_spawn_left -= delta
	if _spawn_left <= 0.0:
		_spawn_left = spawn_every
		_spawn_ghost()


func _on_dashed(_direction: Vector2) -> void:
	_time_left = player.dash.current_duration()
	_spawn_left = 0.0


func _spawn_ghost() -> void:
	var sprite := player.animation.sprite
	if sprite.sprite_frames == null:
		return
	var ghost := Sprite2D.new()
	ghost.texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	ghost.flip_h = sprite.flip_h
	ghost.offset = sprite.offset
	ghost.top_level = true
	ghost.global_position = sprite.global_position
	ghost.global_scale = sprite.global_scale
	ghost.global_rotation = sprite.global_rotation
	ghost.modulate = color
	ghost.z_index = -1
	add_child(ghost)
	var tween := ghost.create_tween()
	tween.tween_property(ghost, "modulate:a", 0.0, fade_time)
	tween.tween_callback(ghost.queue_free)
