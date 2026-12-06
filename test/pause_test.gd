extends Node
## Pause menu: ESC opens/closes, blocked while the wheel freezes the game,
## Main menu button goes back to the main menu unfrozen.

const PLAYER := preload("res://player/player.tscn")


func _log(ok: bool, text: String) -> void:
	print("[PAUSE TEST] %s: %s" % ["PASS" if ok else "FAIL", text])


func _key(code: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = true
	Input.parse_input_event(e)
	await get_tree().process_frame
	var up := e.duplicate()
	up.pressed = false
	Input.parse_input_event(up)
	await get_tree().process_frame
	await get_tree().process_frame


func _ready() -> void:
	await get_tree().process_frame
	# A stand-in "level" so scene changes don't free this test.
	var level := Node2D.new()
	get_tree().root.add_child(level)
	get_tree().current_scene = level
	level.add_child(PLAYER.instantiate())
	var pause := get_node("/root/PauseMenu")
	await get_tree().process_frame

	await _key(KEY_ESCAPE)
	_log(pause.is_open() and get_tree().paused, "ESC opens the pause menu and freezes the game")
	await _key(KEY_ESCAPE)
	_log(not pause.is_open() and not get_tree().paused, "ESC again closes it")
	await _key(KEY_P)
	_log(pause.is_open(), "P also opens it")
	pause.call(&"close")

	get_tree().paused = true  # like the debuff wheel
	await _key(KEY_ESCAPE)
	_log(not pause.is_open(), "doesn't open while the wheel has the game frozen")
	get_tree().paused = false

	await _key(KEY_ESCAPE)
	pause.get_node("%MenuButton").pressed.emit()
	await get_tree().create_timer(1.0).timeout
	var scene := get_tree().current_scene
	_log(scene != null and scene.name == &"MainMenu" and not get_tree().paused and not pause.is_open(),
		"Main menu button goes to the main menu, unfrozen")
	await _key(KEY_ESCAPE)
	_log(not pause.is_open(), "doesn't open on the main menu")
	print("[PAUSE TEST] DONE")
	get_tree().quit()
