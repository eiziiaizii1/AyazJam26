class_name PathfindingComponent
extends NavigationAgent2D
## Gives a direction toward a goal that walks around obstacles.
## Falls back to a straight line when there is no navigation in the level yet.
## Must sit under a Node2D that moves with the enemy (Components).

## How often the path is recalculated, in seconds.
@export var repath_interval: float = 0.2

var _next_repath_ms: int = 0

@onready var body: Node2D = owner as Node2D


func _ready() -> void:
	path_desired_distance = 4.0
	target_desired_distance = 4.0


func direction_to(goal: Vector2) -> Vector2:
	var from := body.global_position
	if not is_map_ready():
		return from.direction_to(goal)
	var now := Time.get_ticks_msec()
	if now >= _next_repath_ms:
		target_position = goal
		_next_repath_ms = now + int(repath_interval * 1000.0)
	var next := get_next_path_position()
	if is_navigation_finished() or next.distance_to(from) < 0.5:
		return from.direction_to(goal)
	return from.direction_to(next)


## Closest walkable point to `point` (used to keep jump landings out of obstacles).
func closest_walkable(point: Vector2) -> Vector2:
	if not is_map_ready():
		return point
	return NavigationServer2D.map_get_closest_point(get_navigation_map(), point)


func is_map_ready() -> bool:
	var map := get_navigation_map()
	return map.is_valid() and NavigationServer2D.map_get_iteration_id(map) > 0
