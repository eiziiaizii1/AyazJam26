class_name Collectible
extends Area2D
## Something to pick up. When a body in `collector_group` touches it, calls
## `collect(self)` on that body (Player has it), emits `collected`, then disappears.
## What happens next (the debuff wheel) is decided by the collector, not here.

signal collected(by: Node2D)

@export var collector_group: StringName = &"player"
@export var pickup_radius: float = 6.0
@export var color: Color = Color(1.0, 0.82, 0.25)
## If set, drawn instead of the placeholder gem.
@export var texture: Texture2D
@export var texture_scale: float = 0.5

var _time: float = 0.0
var _taken: bool = false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2  # player layer
	monitorable = false
	if get_node_or_null(^"CollisionShape2D") == null:
		var shape_node := CollisionShape2D.new()
		shape_node.name = "CollisionShape2D"
		var circle := CircleShape2D.new()
		circle.radius = pickup_radius
		shape_node.shape = circle
		add_child(shape_node)
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	# PLACEHOLDER look: a bobbing gem with a soft glow.
	var y := sin(_time * 3.0) * 1.5
	draw_circle(Vector2(0, y), 6.0, Color(color, 0.2))
	if texture:
		var s := texture.get_size() * texture_scale
		draw_texture_rect(texture, Rect2(Vector2(-s.x * 0.5, y - s.y * 0.5), s), false)
		return
	var gem := PackedVector2Array([Vector2(0, y - 5), Vector2(4, y), Vector2(0, y + 5), Vector2(-4, y)])
	draw_colored_polygon(gem, color)
	draw_polyline(gem + PackedVector2Array([gem[0]]), color.darkened(0.4), 1.0)


func _on_body_entered(body: Node2D) -> void:
	if _taken or not body.is_in_group(collector_group):
		return
	_taken = true
	set_deferred(&"monitoring", false)
	if body.has_method(&"collect"):
		body.call(&"collect", self)
	collected.emit(body)
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(1.8, 1.8), 0.15)
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.15)
	tween.tween_callback(queue_free)
