class_name Collectible
extends Area2D
## Something to pick up. When a body in `collector_group` touches it, calls
## `collect(self)` on that body (Player has it), emits `collected`, then disappears.
## Look and size are set in the scene: edit the Sprite2D and CollisionShape2D children.
## launch_to(target) makes it fly in an arc to a node (e.g. out of a door to the player).

signal collected(by: Node2D)

@export var collector_group: StringName = &"player"
## Up-down float of the sprite (pixels). 0 = no float.
@export var bob_height: float = 1.5
@export var bob_speed: float = 3.0

@export_group("Launch")
## Flight speed when launched toward something (pixels per second).
@export var fly_speed: float = 110.0
## Height of the flight arc (pixels).
@export var arc_height: float = 14.0

var _time: float = 0.0
var _taken: bool = false
var _sprite_y: float = 0.0
var _fly_target: Node2D
var _fly_start_distance: float = 0.0

@onready var sprite: Node2D = get_node_or_null(^"Sprite2D")


func _ready() -> void:
	if sprite:
		_sprite_y = sprite.position.y
	body_entered.connect(_on_body_entered)


## Fly from where it is now to `target`, following it if it moves. Picked up on arrival.
func launch_to(target: Node2D) -> void:
	_fly_target = target
	_fly_start_distance = maxf(global_position.distance_to(target.global_position), 1.0)


func _process(delta: float) -> void:
	if _fly_target and not _taken:
		_fly(delta)
		return
	if sprite == null or bob_height == 0.0:
		return
	_time += delta
	sprite.position.y = _sprite_y + sin(_time * bob_speed) * bob_height


func _fly(delta: float) -> void:
	if not is_instance_valid(_fly_target):
		_fly_target = null
		return
	var goal := _fly_target.global_position
	global_position = global_position.move_toward(goal, fly_speed * delta)
	var dist := global_position.distance_to(goal)
	_fly_start_distance = maxf(_fly_start_distance, dist)
	var progress := 1.0 - dist / _fly_start_distance
	if sprite:
		sprite.position.y = _sprite_y - sin(progress * PI) * arc_height
	if dist < 1.0:
		_on_body_entered(_fly_target)  # arrived: make sure it counts as picked up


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
