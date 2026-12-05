extends Node2D
## Opening a door saves a checkpoint; when caught you come back there after respawn_delay.
## Results: res://test/checkpoint_test_result.txt

const PLAYER := preload("res://player/player.tscn")
const DOOR := preload("res://world/obstacles/elektronik_kapi.tscn")
const CHASER := preload("res://enemies/chaser/chaser.tscn")
const RESULT := "res://test/checkpoint_test_result.txt"


func _ready() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(RESULT))
	var player: Player = PLAYER.instantiate()
	player.position = Vector2(-200, 0)
	add_child(player)
	player.respawn_delay = 0.8
	var door: Door = DOOR.instantiate()
	door.position = Vector2(100, 0)
	door.reward_scene = null
	add_child(door)
	await _physics(3)
	_check("start position is the first checkpoint (%s)" % player.checkpoint, player.checkpoint.is_equal_approx(Vector2(-200, 0)))

	player.global_position = Vector2(80, 0)
	await _physics(3)
	Input.action_press(&"interact")
	await get_tree().process_frame
	await get_tree().process_frame
	Input.action_release(&"interact")
	await _physics(2)
	_check("opening the door saves a checkpoint there (%s)" % player.checkpoint, player.checkpoint.is_equal_approx(door.global_position))

	var hidden_one: Enemy = CHASER.instantiate()
	hidden_one.position = Vector2(600, 300)
	hidden_one.visible = false
	add_child(hidden_one)

	# Walk on and get caught somewhere else.
	player.global_position = Vector2(400, 0)
	var chaser: Enemy = CHASER.instantiate()
	chaser.position = Vector2(430, 0)
	add_child(chaser)
	var t := 0.0
	while not player.capture.is_caught and t < 4.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_check("caught (state %s)" % player.state_machine.get_current_name(), player.capture.is_caught and player.state_machine.get_current_name() == &"Caught")
	_check("caught sound plays", (player.get_node(^"CaughtSound") as AudioStreamPlayer2D).playing)
	await get_tree().create_timer(0.4).timeout
	_check("still caught before the delay", player.capture.is_caught and player.global_position.distance_to(door.global_position) > 100.0)
	await get_tree().create_timer(0.6).timeout
	_check("back at the door checkpoint after the delay (%s)" % player.global_position,
		not player.capture.is_caught and player.global_position.distance_to(door.global_position) < 2.0)
	_check("can move again (%s)" % player.state_machine.get_current_name(), player.state_machine.get_current_name() == &"Idle")
	_check("enemy back at its start, calm (%s at %s)" % [chaser.state_machine.get_current_name(), chaser.global_position],
		chaser.global_position.distance_to(Vector2(430, 0)) < 2.0 and chaser.state_machine.get_current_name() == &"Guard" and not chaser.alerted)
	_check("hidden enemy still hidden", hidden_one.is_hidden_enemy() and not hidden_one.visible)
	get_tree().quit()


func _physics(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _check(label: String, ok: bool) -> void:
	var line := "%s: %s" % ["PASS" if ok else "FAIL", label]
	print("[CHECKPOINT TEST] " + line)
	var f := FileAccess.open(RESULT, FileAccess.READ_WRITE)
	if f == null:
		f = FileAccess.open(RESULT, FileAccess.WRITE)
	f.seek_end()
	f.store_line(line)
	f.close()
