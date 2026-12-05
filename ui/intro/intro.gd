extends Control
## Start screen: page 1 = intro picture, page 2 = story text on black.
## E (action "interact") goes to the next page; after the last page the level starts.
## Pages are the children of Pages/ in order; edit their text/pictures in the editor.
## A page can have an AudioStreamPlayer child (e.g. your voice-over): it plays when the page shows.

## Scene loaded after the last page.
@export_file("*.tscn") var next_scene: String = "res://level_1.tscn"
## Fade between pages (seconds).
@export var fade_time: float = 0.4

var _index: int = 0
var _busy: bool = false

@onready var pages: Array[Node] = $Pages.get_children()


func _ready() -> void:
	for p in pages:
		(p as CanvasItem).visible = false
	_show(0)


func _process(_delta: float) -> void:
	if _busy or not Input.is_action_just_pressed(&"interact"):
		return
	if _index + 1 < pages.size():
		_go_to(_index + 1)
	else:
		_finish()


func _go_to(i: int) -> void:
	_busy = true
	var old := pages[_index] as CanvasItem
	_stop_audio(old)
	var tween := create_tween()
	tween.tween_property(old, "modulate:a", 0.0, fade_time)
	tween.tween_callback(func():
		old.visible = false
		_show(i)
		_busy = false)


func _show(i: int) -> void:
	_index = i
	var page := pages[i] as CanvasItem
	page.visible = true
	page.modulate.a = 0.0
	create_tween().tween_property(page, "modulate:a", 1.0, fade_time)
	for c in page.get_children():
		if c is AudioStreamPlayer and c.stream:
			c.play()


func _finish() -> void:
	_busy = true
	_stop_audio(pages[_index])
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, fade_time)
	tween.tween_callback(func(): get_tree().change_scene_to_file(next_scene))


func _stop_audio(page: Node) -> void:
	for c in page.get_children():
		if c is AudioStreamPlayer:
			c.stop()
