extends Node2D
## PLACEHOLDER: shows the push range. Faint white normally, pulsing red when an enemy is inside.

@export var idle_color: Color = Color(1, 1, 1, 0.12)
@export var danger_color: Color = Color(1, 0.2, 0.2, 0.7)

var _in_danger: bool = false
var _time: float = 0.0

@onready var player: Player = owner as Player


func _ready() -> void:
	z_index = -1
	if not player.is_node_ready():
		await player.ready
	player.push.danger_changed.connect(_on_danger_changed)


func _process(delta: float) -> void:
	_time += delta
	if _in_danger:
		queue_redraw()


func _draw() -> void:
	var radius := player.push.get_range()
	if _in_danger:
		var c := danger_color
		c.a *= 0.6 + 0.4 * sin(_time * 12.0)
		draw_circle(Vector2.ZERO, radius, Color(c, c.a * 0.15))
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, c, 1.0)
	else:
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, idle_color, 1.0)


func _on_danger_changed(in_danger: bool) -> void:
	_in_danger = in_danger
	queue_redraw()
