extends CanvasLayer
## Pause menu (autoload "PauseMenu"). ESC or P (action "pause") opens and closes it
## while playing a level. Resume / Main menu / Exit. Exit is hidden on the web build.
## It doesn't open on menus, during the debuff wheel or during the ending
## (those already freeze the game themselves).

## The main menu scene.
@export_file("*.tscn") var menu_scene: String = "res://ui/main_menu/main_menu.tscn"
@export var pause_action: StringName = &"pause"

var _open: bool = false

@onready var root: Control = $Root
@onready var resume_button: Button = %ResumeButton
@onready var menu_button: Button = %MenuButton
@onready var exit_button: Button = %ExitButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	root.visible = false
	resume_button.pressed.connect(close)
	menu_button.pressed.connect(_to_menu)
	exit_button.pressed.connect(func(): get_tree().quit())
	if OS.has_feature("web"):
		exit_button.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if event.is_action_pressed(pause_action):
		if _open:
			close()
		elif _can_open():
			open()
		get_viewport().set_input_as_handled()
	elif _open and event.is_action_pressed(&"interact"):
		# E presses the selected button, like in the main menu.
		var focused := get_viewport().gui_get_focus_owner() as Button
		if focused and focused.visible:
			focused.pressed.emit()
		get_viewport().set_input_as_handled()


## Only in a level (a player exists) and only if nothing else has frozen the game.
func _can_open() -> bool:
	if get_tree().paused:
		return false
	return get_tree().get_first_node_in_group(&"player") != null


func open() -> void:
	_open = true
	get_tree().paused = true
	root.visible = true
	root.modulate.a = 0.0
	create_tween().tween_property(root, "modulate:a", 1.0, 0.15)
	resume_button.grab_focus()


func close() -> void:
	if not _open:
		return
	_open = false
	root.visible = false
	get_tree().paused = false


func is_open() -> bool:
	return _open


func _to_menu() -> void:
	_open = false
	root.visible = false
	# Undo everything a run may have changed before leaving.
	get_tree().call_group(&"audio_fx", &"clear_audio_fx")
	for song in get_tree().get_nodes_in_group(&"debuff_music"):
		song.stop()
		song.queue_free()
	Engine.time_scale = 1.0
	AudioServer.playback_speed_scale = 1.0
	var fx := get_node_or_null(^"/root/PostFX")
	if fx and fx.has_method(&"set_tv"):
		fx.call(&"set_tv", false, true)
	get_tree().paused = false
	get_tree().change_scene_to_file(menu_scene)
