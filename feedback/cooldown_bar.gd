extends Node2D
## PLACEHOLDER: small bar above the head. Grey while the push recharges,
## green when ready, flashes white the moment it becomes ready.

@export var size: Vector2 = Vector2(14, 2)
@export var charging_color: Color = Color(0.6, 0.6, 0.6)
@export var ready_color: Color = Color(0.3, 1.0, 0.4)
@export var flash_time: float = 0.15

var _flash_left: float = 0.0

@onready var player: Player = owner as Player


func _ready() -> void:
	if not player.is_node_ready():
		await player.ready
	player.push.cooldown_finished.connect(_on_cooldown_finished)


func _process(delta: float) -> void:
	_flash_left = maxf(0.0, _flash_left - delta)
	queue_redraw()


func _draw() -> void:
	var origin := Vector2(-size.x * 0.5, 0.0)
	var progress := player.push.get_cooldown_progress()
	draw_rect(Rect2(origin - Vector2.ONE, size + Vector2(2, 2)), Color(0, 0, 0, 0.7))
	var fill_color := ready_color if progress >= 1.0 else charging_color
	if _flash_left > 0.0:
		fill_color = Color.WHITE
	draw_rect(Rect2(origin, Vector2(size.x * progress, size.y)), fill_color)


func _on_cooldown_finished() -> void:
	_flash_left = flash_time
