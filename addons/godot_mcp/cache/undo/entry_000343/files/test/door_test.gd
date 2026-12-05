extends Node2D
## Checks door prefabs. Results: res://test/door_test_result.txt

const DOORS := [preload("res://world/obstacles/elektronik_kapi.tscn"), preload("res://world/obstacles/cit_kapisi.tscn")]
const PLAYER := preload("res://player/player.tscn")
const RESULT := "res://test/door_test_result.txt"


func _ready() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(RESULT))
	var space := get_world_2d().direct_space_state
	var player: Player = PLAYER.instantiate()
	player.position = Vector2(0, 300)
	add_child(player)
	var got := [0]
	player.collected.connect(func(_i): got[0] += 1)

	for i in DOORS.size():
		var door: Door = DOORS[i].instantiate()
		door.position = Vector2(i * 200, 0)
		add_child(door)
		await _physics(2)
		var shape: CollisionShape2D = door.get_node(^"CollisionShape2D")
		var q := PhysicsPointQueryParameters2D.new()
		q.position = shape.global_position
		q.collision_mask = 16
		_check("%s closed: solid, no prompt when far" % door.name, not space.intersect_point(q).is_empty() and not door.prompt.visible)

		# Walk up close (stand 18 px left of it).
		player.global_position = door.global_position + Vector2(-18, 0)
		await _physics(3)
		_check("%s prompt shows near" % door.name, door.prompt.visible)

		var before: int = got[0]
		Input.action_press(&"interact")
		await get_tree().process_frame
		await get_tree().process_frame
		Input.action_release(&"interact")
		await _physics(3)
		_check("%s diag open=%s frame=%d hits=%s prompt=%s" % [door.name, door.open, door.get_node(^"Sprite2D").frame, space.intersect_point(q).map(func(h): return h.collider.name), door.prompt.visible], true)
		_check("%s E opens it (frame 1, passable, prompt hidden)" % door.name,
			door.open and door.get_node(^"Sprite2D").frame == 1 and space.intersect_point(q).is_empty() and not door.prompt.visible)
		var t := 0.0
		while got[0] == before and t < 2.0:
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
		_check("%s reward flew to player and was collected (%.2fs)" % [door.name, t], got[0] == before + 1)

		# Pressing E again gives nothing more.
		Input.action_press(&"interact")
		await _physics(1)
		Input.action_release(&"interact")
		await get_tree().create_timer(0.6).timeout
		_check("%s only one reward" % door.name, got[0] == before + 1)
		player.global_position = Vector2(0, 300)
		await _physics(2)
	get_tree().quit()


func _physics(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _check(label: String, ok: bool) -> void:
	var line := "%s: %s" % ["PASS" if ok else "FAIL", label]
	print("[DOOR TEST] " + line)
	var f := FileAccess.open(RESULT, FileAccess.READ_WRITE)
	if f == null:
		f = FileAccess.open(RESULT, FileAccess.WRITE)
	f.seek_end()
	f.store_line(line)
	f.close()
