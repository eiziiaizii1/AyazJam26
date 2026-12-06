extends Control
## Main menu: Start (goes to the intro) and Exit (closes the game).
## Mouse, arrow keys + Enter/Space, or E all work.
## On the web build Exit is hidden (a browser tab can't be closed by the game).

## Scene loaded when Start is pressed.
@export_file("*.tscn") var start_scene: String = "res://ui/intro/intro.tscn"
## Fade to black before changing scene (seconds).
@export var fade_time: float = 0.4

var _busy: bool = false

@onready var start_button: Button = %StartButton
@onready var exit_button: Button = %ExitButton


func _ready() -> void:
	# Coming back from the ending: make sure nothing is left frozen or slowed.
	get_tree().paused = false
	Engine.time_scale = 1.0
	start_button.pressed.connect(_on_start)
	exit_button.pressed.connect(_on_exit)
	if OS.has_feature("web"):
		exit_button.visible = false
	start_button.grab_focus()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, fade_time)


func _unhandled_input(event: InputEvent) -> void:
	# E also presses the selected button (the rest of the game uses E).
	if event.is_action_pressed(&"interact") and not event.is_echo():
		var focused := get_viewport().gui_get_focus_owner() as Button
		if focused:
			focused.pressed.emit()
			get_viewport().set_input_as_handled()


func _on_start() -> void:
	if _busy:
		return
	_busy = true
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, fade_time)
	t.tween_callback(func(): get_tree().change_scene_to_file(start_scene))


func _on_exit() -> void:
	get_tree().quit()
