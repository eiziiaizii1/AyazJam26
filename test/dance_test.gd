extends Node2D
## Automated check for dancing. Results: res://test/dance_test_result.txt

const PLAYER := preload("res://player/player.tscn")
const RESULT := "res://test/dance_test_result.txt"


func _ready() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(RESULT))
	var player: Player = PLAYER.instantiate()
	add_child(player)
	await _frames(3)
	var dance := player.state_machine.get_node(^"Dance")
	var music: AudioStreamPlayer2D = player.get_node(^"DanceMusic")

	await _press(&"dance")
	_check("0 starts dance", player.state_machine.get_current_name() == &"Dance")
	_check("dance animation (%s)" % player.animation.sprite.animation, player.animation.sprite.animation == &"dance")
	_check("music playing", music.playing)

	Input.action_press(&"move_right")
	await _physics(3)
	Input.action_release(&"move_right")
	_check("moving stops dance (%s)" % player.state_machine.get_current_name(), player.state_machine.get_current_name() != &"Dance")
	_check("music stopped", not music.playing)

	await _physics(10)
	await _press(&"dance")
	_check("dance again", player.state_machine.get_current_name() == &"Dance" and music.playing)
	await _press(&"dash")
	_check("dash stops dance (%s)" % player.state_machine.get_current_name(), player.state_machine.get_current_name() == &"Dash" and not music.playing)

	await get_tree().create_timer(0.4).timeout
	await _press(&"dance")
	await _press(&"dance")
	_check("0 again stops dance", player.state_machine.get_current_name() == &"Idle" and not music.playing)
	get_tree().quit()


func _press(action: StringName) -> void:
	Input.action_press(action)
	await _physics(2)
	Input.action_release(action)
	await _physics(2)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _physics(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _check(label: String, ok: bool) -> void:
	var line := "%s: %s" % ["PASS" if ok else "FAIL", label]
	print("[DANCE TEST] " + line)
	var f := FileAccess.open(RESULT, FileAccess.READ_WRITE)
	if f == null:
		f = FileAccess.open(RESULT, FileAccess.WRITE)
	f.seek_end()
	f.store_line(line)
	f.close()
