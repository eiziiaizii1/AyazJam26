extends Node2D
## PLACEHOLDER: on push, an orange ring expands to the push range
## and the sprite lunges toward the facing direction.

@export var color: Color = Color(1.0, 0.75, 0.2)
@export var duration: float = 0.25
@export var lunge_distance: float = 4.0

var _progress: float = 1.0
var _lunge_tween: Tween

@onready var player: Player = owner as Player


func _ready() -> void:
	if not player.is_node_ready():
		await player.ready
	player.push.pushed.connect(_on_pushed)


func _process(delta: float) -> void:
	if _progress < 1.0:
		_progress = minf(1.0, _progress + delta / duration)
		queue_redraw()


func _draw() -> void:
	if _progress >= 1.0:
		return
	var eased := 1.0 - pow(1.0 - _progress, 3.0)
	var radius := lerpf(4.0, player.push.get_range(), eased)
	var c := Color(color, 1.0 - _progress)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, c, 2.0)
	var facing := player.movement.facing
	draw_line(facing * 6.0, facing * (6.0 + 10.0 * eased), c, 2.0)


func _on_pushed(_targets: Array) -> void:
	_progress = 0.0
	queue_redraw()
	var sprite := player.animation.sprite
	if _lunge_tween:
		_lunge_tween.kill()
	sprite.position = Vector2.ZERO
	_lunge_tween = create_tween()
	_lunge_tween.tween_property(sprite, "position", player.movement.facing * lunge_distance, duration * 0.3)
	_lunge_tween.tween_property(sprite, "position", Vector2.ZERO, duration * 0.7)
