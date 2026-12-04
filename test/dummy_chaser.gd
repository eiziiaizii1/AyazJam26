extends CharacterBody2D
## TEST ONLY: walks toward the first node in group "player".
## Implements apply_push(force) so PushComponent can knock it back.

@export var speed: float = 55.0
@export var stun_time: float = 0.6
@export var push_friction: float = 700.0

var _push_velocity: Vector2 = Vector2.ZERO
var _stun_left: float = 0.0
var _target: Node2D


func _ready() -> void:
	add_to_group(&"enemy")


func _physics_process(delta: float) -> void:
	if _target == null:
		_target = get_tree().get_first_node_in_group(&"player") as Node2D
	if _stun_left > 0.0:
		_stun_left -= delta
		_push_velocity = _push_velocity.move_toward(Vector2.ZERO, push_friction * delta)
		velocity = _push_velocity
	elif _target:
		velocity = global_position.direction_to(_target.global_position) * speed
	else:
		velocity = Vector2.ZERO
	move_and_slide()


func apply_push(force: Vector2) -> void:
	_push_velocity = force
	_stun_left = stun_time
