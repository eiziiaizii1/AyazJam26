class_name EnemySpawner
extends Node2D
## Spawns `enemy_scene` every `interval` seconds, `spawn_distance` away from the
## first node in `target_group` (or around this node if there is none).

@export var enemy_scene: PackedScene
@export var interval: float = 4.0
@export var spawn_distance: float = 90.0
@export var max_alive: int = 3
@export var target_group: StringName = &"player"
@export var autostart: bool = true

var _alive: Array = []
var _timer: Timer


func _ready() -> void:
	_timer = Timer.new()
	_timer.wait_time = interval
	_timer.timeout.connect(spawn)
	add_child(_timer)
	if autostart:
		_timer.start()
	_watch_target.call_deferred()


## Stop spawning while the target is caught, resume when it is revived.
func _watch_target() -> void:
	var t := get_tree().get_first_node_in_group(target_group)
	if t == null:
		return
	if t.has_signal(&"caught"):
		t.connect(&"caught", func(_by): _timer.stop())
	if t.has_signal(&"revived"):
		t.connect(&"revived", func(): _timer.start())


func spawn() -> Node2D:
	_alive = _alive.filter(func(n): return is_instance_valid(n))
	if enemy_scene == null or _alive.size() >= max_alive:
		return null
	var center := global_position
	var t := get_tree().get_first_node_in_group(target_group) as Node2D
	if t:
		center = t.global_position
	var enemy := enemy_scene.instantiate() as Node2D
	enemy.set_meta(&"spawned", true)  # removed (not reset) when the player respawns
	get_parent().add_child(enemy)
	enemy.global_position = center + Vector2.RIGHT.rotated(randf() * TAU) * spawn_distance
	_alive.append(enemy)
	return enemy
