extends Node2D
## Enemies wait until the player is near; hidden enemies wake when a nearby door opens.
## Results: res://test/aggro_test_result.txt

const PLAYER := preload("res://player/player.tscn")
const CHASER := preload("res://enemies/chaser/chaser.tscn")
const DRONE := preload("res://enemies/drone/drone.tscn")
const DOOR := preload("res://world/obstacles/elektronik_kapi.tscn")
const RESULT := "res://test/aggro_test_result.txt"


func _ready() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(RESULT))
	var player: Player = PLAYER.instantiate()
	add_child(player)

	var chaser: Enemy = CHASER.instantiate()
	chaser.position = Vector2(200, 0)
	add_child(chaser)
	var drone: Enemy = DRONE.instantiate()
	drone.position = Vector2(0, 250)
	add_child(drone)

	var door: Door = DOOR.instantiate()
	door.position = Vector2(-300, 0)
	add_child(door)
	var hidden: Enemy = CHASER.instantiate()
	hidden.position = Vector2(-340, 0)
	hidden.visible = false
	add_child(hidden)
	var far_hidden: Enemy = CHASER.instantiate()
	far_hidden.position = Vector2(-300, 400)  # too far from the door
	far_hidden.visible = false
	add_child(far_hidden)

	await get_tree().create_timer(1.0).timeout
	_check("far chaser waits (%s, moved %.0f px)" % [chaser.state_machine.get_current_name(), chaser.position.distance_to(Vector2(200, 0))],
		chaser.state_machine.get_current_name() == &"Guard" and chaser.position.distance_to(Vector2(200, 0)) < 1.0)
	_check("far drone waits (%s)" % drone.state_machine.get_current_name(), drone.state_machine.get_current_name() == &"Guard")
	_check("hidden enemy asleep (invisible, no collision)", not hidden.visible and hidden.collision_layer == 0 and hidden.is_hidden_enemy())

	player.global_position = Vector2(130, 0)
	await get_tree().create_timer(0.3).timeout
	_check("chaser notices when close (%s)" % chaser.state_machine.get_current_name(), chaser.state_machine.get_current_name() == &"Chase")

	player.global_position = Vector2(-270, 0)
	await get_tree().create_timer(0.3).timeout
	_check("hidden enemy still asleep before door opens", hidden.is_hidden_enemy() and hidden.position.distance_to(Vector2(-340, 0)) < 1.0)
	door.open_door()
	await get_tree().create_timer(0.3).timeout
	_check("door open wakes nearby hidden enemy (%s, visible %s)" % [hidden.state_machine.get_current_name(), hidden.visible],
		hidden.visible and not hidden.is_hidden_enemy() and hidden.collision_layer != 0 and hidden.state_machine.get_current_name() == &"Chase")
	_check("far hidden enemy stays asleep", far_hidden.is_hidden_enemy() and not far_hidden.visible)
	get_tree().quit()


func _check(label: String, ok: bool) -> void:
	var line := "%s: %s" % ["PASS" if ok else "FAIL", label]
	print("[AGGRO TEST] " + line)
	var f := FileAccess.open(RESULT, FileAccess.READ_WRITE)
	if f == null:
		f = FileAccess.open(RESULT, FileAccess.WRITE)
	f.seek_end()
	f.store_line(line)
	f.close()
