@tool
class_name Obstacle
extends StaticBody2D
## Rectangular obstacle. Blocks the player and walking enemies; the Drone flies over it.
## Change `size` in the Inspector: the collision shape and the placeholder look follow.
## Put obstacles under a NavBaker so enemies path around them.

@export var size: Vector2 = Vector2(32, 32):
	set(value):
		size = value
		_apply_size()
@export var color: Color = Color(0.35, 0.3, 0.28)
## If set, drawn instead of the placeholder box. `size` stays the collision box.
@export var texture: Texture2D:
	set(value):
		texture = value
		queue_redraw()
@export var texture_scale: float = 0.5:
	set(value):
		texture_scale = value
		queue_redraw()
## Moves the picture relative to the collision box (e.g. a tree's crown above its trunk).
@export var texture_offset: Vector2 = Vector2.ZERO:
	set(value):
		texture_offset = value
		queue_redraw()

var _shape_node: CollisionShape2D


func _ready() -> void:
	# Layer 5 "obstacle" only; obstacles don't need to detect anything.
	collision_layer = 16
	collision_mask = 0
	_apply_size()


func _apply_size() -> void:
	if not is_inside_tree():
		return
	if _shape_node == null:
		_shape_node = get_node_or_null(^"CollisionShape2D") as CollisionShape2D
	if _shape_node == null:
		_shape_node = CollisionShape2D.new()
		_shape_node.name = "CollisionShape2D"
		add_child(_shape_node)
	var rect := RectangleShape2D.new()
	rect.size = size
	_shape_node.shape = rect
	queue_redraw()


func _draw() -> void:
	if texture:
		var s := texture.get_size() * texture_scale
		draw_texture_rect(texture, Rect2(texture_offset - s * 0.5, s), false)
		return
	# PLACEHOLDER look: filled box with a darker border and a lighter top edge.
	var r := Rect2(-size * 0.5, size)
	draw_rect(r, color)
	draw_rect(Rect2(r.position, Vector2(size.x, 2)), color.lightened(0.3))
	draw_rect(r, color.darkened(0.4), false, 1.0)
