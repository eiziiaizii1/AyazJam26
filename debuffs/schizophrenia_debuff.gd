extends Debuff
## Şizofren: the screen gets a bit darker, and fake enemies keep appearing around the
## player. Each spawn picks a random type (chaser / drone / leaper) by weight.
## They act like the real ones, but reaching you only triggers a jumpscare.

@export_range(0.0, 1.0) var darken: float = 0.28
@export var spawn_every: Vector2 = Vector2(3.5, 7.0)
@export var first_spawn_after: float = 1.5
@export var spawn_distance: Vector2 = Vector2(90.0, 130.0)
@export var max_alive: int = 3

@export_group("Fake enemy types")
## Scenes that can be spawned. Each needs a HallucinationComponent.
@export var hallucination_scenes: Array[PackedScene] = [
	preload("res://enemies/hallucination/hallucination_chaser.tscn"),
	preload("res://enemies/hallucination/hallucination_drone.tscn"),
	preload("res://enemies/hallucination/hallucination_leaper.tscn"),
]
## How often each type appears (same order as above). Higher = more often.
@export var weights: Array[float] = [0.5, 0.3, 0.2]

var _overlay: CanvasLayer
var _alive: Array = []
var _spawn_left: float = 0.0


func _on_apply() -> void:
	_overlay = CanvasLayer.new()
	_overlay.layer = 1
	var rect := ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.color = Color(0, 0, 0, darken)
	_overlay.add_child(rect)
	add_child(_overlay)
	_spawn_left = first_spawn_after


func _on_remove() -> void:
	if is_instance_valid(_overlay):
		_overlay.queue_free()
	for h in _alive:
		if is_instance_valid(h):
			h.queue_free()
	_alive.clear()


func _process(delta: float) -> void:
	_spawn_left -= delta
	if _spawn_left > 0.0:
		return
	_spawn_left = randf_range(spawn_every.x, spawn_every.y)
	spawn_one()


## Spawns one fake enemy around the player. `scene` forces a type (else random by weight).
## Returns it, or null when at the limit.
func spawn_one(scene: PackedScene = null) -> Node2D:
	_alive = _alive.filter(func(n): return is_instance_valid(n))
	if _alive.size() >= max_alive or player.capture.is_caught:
		return null
	if scene == null:
		scene = pick_scene()
	if scene == null:
		return null
	var dist := randf_range(spawn_distance.x, spawn_distance.y)
	var pos := player.global_position + Vector2.RIGHT.rotated(randf() * TAU) * dist
	var map := player.get_world_2d().navigation_map
	if not NavigationServer2D.map_get_regions(map).is_empty():
		pos = NavigationServer2D.map_get_closest_point(map, pos)  # never inside an obstacle
	var h: Node2D = scene.instantiate()
	player.get_parent().add_child(h)
	h.global_position = pos
	_alive.append(h)
	return h


## Weighted random pick from hallucination_scenes.
func pick_scene() -> PackedScene:
	if hallucination_scenes.is_empty():
		return null
	var total := 0.0
	for i in hallucination_scenes.size():
		total += _weight(i)
	if total <= 0.0:
		return hallucination_scenes.pick_random()
	var roll := randf() * total
	for i in hallucination_scenes.size():
		roll -= _weight(i)
		if roll <= 0.0:
			return hallucination_scenes[i]
	return hallucination_scenes.back()


func _weight(i: int) -> float:
	return maxf(weights[i], 0.0) if i < weights.size() else 1.0
