extends Node
## Main menu flow: ending -> back to menu (unpaused, clean) -> Start -> intro.

func _log(ok: bool, text: String) -> void:
	print("[MENU TEST] %s: %s" % ["PASS" if ok else "FAIL", text])


func _ready() -> void:
	# Hand "current scene" to a stand-in so scene changes don't free this test.
	await get_tree().process_frame
	var stand_in := Node.new()
	get_tree().root.add_child(stand_in)
	get_tree().current_scene = stand_in
	var outro := get_node("/root/Outro")
	outro.call(&"play_ending")
	await get_tree().create_timer(0.5).timeout
	_log(get_tree().paused, "ending freezes the game")
	outro.call(&"return_to_menu")
	await get_tree().create_timer(2.5).timeout
	var scene := get_tree().current_scene
	_log(scene != null and scene.name == &"MainMenu", "back at the main menu (%s)" % (scene.name if scene else "none"))
	_log(not get_tree().paused and Engine.time_scale == 1.0, "game not frozen or slowed")
	_log(not outro.get_node("Black").visible and not outro.get_node("Music").playing, "ending screen and music gone")
	var start: Button = scene.get_node("%StartButton")
	_log(start.has_focus(), "Start is selected")
	var e := InputEventKey.new()
	e.keycode = KEY_E
	e.physical_keycode = KEY_E
	e.pressed = true
	Input.parse_input_event(e)
	await get_tree().process_frame
	var up := e.duplicate()
	up.pressed = false
	Input.parse_input_event(up)
	await get_tree().create_timer(1.0).timeout
	scene = get_tree().current_scene
	_log(scene != null and scene.name == &"Intro", "E on Start opens the intro (%s)" % (scene.name if scene else "none"))
	print("[MENU TEST] DONE")
	get_tree().quit()
