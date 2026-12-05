class_name Collectible
extends Area2D
## Something to pick up. When a body in `collector_group` touches it, calls
## `collect(self)` on that body (Player has it), emits `collected`, then disappears.
## Look and size are set in the scene: edit the Sprite2D and CollisionShape2D children.

signal collected(by: Node2D)

@export var collector_group: StringName = &"player"
## Up-down float of the sprite (pixels). 0 = no float.
@export var bob_height: float = 1.5
@export var bob_speed: float = 3.0

var _time: float = 0.0
var _taken: bool = false
var _sprite_y: float = 0.0

@onready var sprite: Node2D = get_node_or_null(^"Sprite2D")


func _ready() -> void:
	if sprite:
		_sprite_y = sprite.position.y
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if sprite == null or bob_height == 0.0:
		return
	_time += delta
	sprite.position.y = _sprite_y + sin(_time * bob_speed) * bob_height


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
