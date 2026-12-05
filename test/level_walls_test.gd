extends Node2D
## Checks level_1 walls: physics blocks player/enemies/drone, navigation avoids them.
## Results: res://test/level_walls_test_result.txt

const LEVEL := preload("res://level_1.tscn")
const RESULT := "res://test/level_walls_test_result.txt"


func _ready() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(RESULT))
	var level := LEVEL.instantiate()
	add_child(level)
	var walls: TileMapLayer = level.get_node(^"WallsTileMap")
	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().create_timer(0.5).timeout  # let navigation bake

	var space := get_world_2d().direct_space_state
	for cell in [Vector2i(-3, 9), Vector2i(71, 40)]:
		var p := walls.to_global(walls.map_to_local(cell))
		var q := PhysicsPointQueryParameters2D.new()
		q.position = p
		q.collision_mask = 16
		var hit_obstacle := not space.intersect_point(q).is_empty()
		q.collision_mask = 1
		var hit_world := not space.intersect_point(q).is_empty()
		_check("wall %s solid for player/enemies (layer 16): %s, drone (layer 1): %s" % [cell, hit_obstacle, hit_world], hit_obstacle and hit_world)

	var map := get_world_2d().navigation_map
	var regions := NavigationServer2D.map_get_regions(map)
	_check("navigation exists (%d regions)" % regions.size(), regions.size() > 0)
	var wall_p := walls.to_global(walls.map_to_local(Vector2i(-3, 9)))
	var closest := NavigationServer2D.map_get_closest_point(map, wall_p)
	_check("nav mesh avoids walls (wall->nearest walkable %.1f px)" % wall_p.distance_to(closest), wall_p.distance_to(closest) > 6.0)
	get_tree().quit()


func _check(label: String, ok: bool) -> void:
	var line := "%s: %s" % ["PASS" if ok else "FAIL", label]
	print("[WALLS TEST] " + line)
	var f := FileAccess.open(RESULT, FileAccess.READ_WRITE)
	if f == null:
		f = FileAccess.open(RESULT, FileAccess.WRITE)
	f.seek_end()
	f.store_line(line)
	f.close()
