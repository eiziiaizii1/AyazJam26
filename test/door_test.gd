extends Node2D
## Checks door prefabs. Results: res://test/door_test_result.txt

const DOORS := [preload("res://world/obstacles/elektronik_kapi.tscn"), preload("res://world/obstacles/cit_kapisi.tscn")]
const RESULT := "res://test/door_test_result.txt"


func _ready() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(RESULT))
	var space := get_world_2d().direct_space_state
	for i in DOORS.size():
		var door: Door = DOORS[i].instantiate()
		door.position = Vector2(i * 100, 0)
		add_child(door)
		await get_tree().physics_frame
		await get_tree().physics_frame
		var shape: CollisionShape2D = door.get_node(^"CollisionShape2D")
		var q := PhysicsPointQueryParameters2D.new()
		q.position = shape.global_position
		q.collision_mask = 16
		_check("%s closed: frame 0 and solid" % door.name, door.get_node(^"Sprite2D").frame == 0 and not space.intersect_point(q).is_empty())
		door.open_door()
		await get_tree().physics_frame
		await get_tree().physics_frame
		_check("%s open: frame 1 and passable" % door.name, door.get_node(^"Sprite2D").frame == 1 and space.intersect_point(q).is_empty())
		door.close_door()
		await get_tree().physics_frame
		await get_tree().physics_frame
		_check("%s closed again" % door.name, not space.intersect_point(q).is_empty())
	get_tree().quit()


func _check(label: String, ok: bool) -> void:
	var line := "%s: %s" % ["PASS" if ok else "FAIL", label]
	print("[DOOR TEST] " + line)
	var f := FileAccess.open(RESULT, FileAccess.READ_WRITE)
	if f == null:
		f = FileAccess.open(RESULT, FileAccess.WRITE)
	f.seek_end()
	f.store_line(line)
	f.close()
