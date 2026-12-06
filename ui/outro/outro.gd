extends CanvasLayer
## Ending. Runs as an autoload (always present), so levels need no extra setup:
## it finds a node named `zone_name` (FinalZone) in the current scene and watches its Area2D.
## When the player steps in: the whole game freezes, the final music starts, then
## picture 1 -> picture 2 -> the closing text on black. When the music ends it goes
## back to the main menu.
## Pictures, text, times and music are set on the nodes of outro.tscn in the editor.

## Name of the node in the level that marks the end.
@export var zone_name: String = "FinalZone"
## How long each picture stays (seconds).
@export var image1_time: float = 5.0
@export var image2_time: float = 7.0
## Fade between steps (seconds).
@export var fade_time: float = 0.8
## Go back to the main menu when the music finishes.
@export var menu_when_music_ends: bool = true
## The main menu scene.
@export_file("*.tscn") var menu_scene: String = "res://ui/main_menu/main_menu.tscn"

var _scene: Node
var _started: bool = false

@onready var image1: CanvasItem = $Image1
@onready var image2: CanvasItem = $Image2
@onready var end_text: CanvasItem = $EndText
## Picture shown behind the closing text (optional).
@onready var end_image: CanvasItem = get_node_or_null(^"EndImage")
@onready var black: CanvasItem = $Black
@onready var music: AudioStreamPlayer = $Music


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # keeps running while the game is frozen
	for c: CanvasItem in [black, image1, image2, end_text, end_image]:
		if c:
			c.visible = false
	music.finished.connect(_on_music_finished)


func _process(_delta: float) -> void:
	# Watch for a new level and hook up its FinalZone.
	var scene := get_tree().current_scene
	if scene == _scene:
		return
	_scene = scene
	if scene == null:
		return
	var zone := scene.find_child(zone_name, true, false)
	if zone == null:
		return
	var area := zone as Area2D
	if area == null:
		var found := zone.find_children("*", "Area2D", true, false)
		if not found.is_empty():
			area = found[0] as Area2D
	if area == null:
		push_warning("Outro: '%s' has no Area2D" % zone_name)
		return
	area.collision_mask |= 2  # player layer
	area.monitoring = true
	area.body_entered.connect(_on_zone_entered)


func _on_zone_entered(body: Node2D) -> void:
	if body.is_in_group(&"player"):
		play_ending()


## Freezes the game and plays the ending.
func play_ending() -> void:
	if _started:
		return
	_started = true
	get_tree().paused = true
	# Silence looping debuff songs (e.g. Topal) so only the final music plays.
	# Undo sound effects like Sarhoş slow-motion so the ending music plays normally.
	get_tree().call_group(&"audio_fx", &"clear_audio_fx")
	for song in get_tree().get_nodes_in_group(&"debuff_music"):
		song.stop()
		song.queue_free()
	music.play()
	black.visible = true
	black.modulate.a = 0.0
	var t := create_tween()
	t.tween_property(black, "modulate:a", 1.0, fade_time)
	t.tween_callback(_fade_in.bind(image1))
	t.tween_interval(fade_time + image1_time)
	t.tween_callback(_fade_out.bind(image1))
	t.tween_interval(fade_time)
	t.tween_callback(_fade_in.bind(image2))
	t.tween_interval(fade_time + image2_time)
	t.tween_callback(_fade_out.bind(image2))
	t.tween_interval(fade_time)
	if end_image:
		t.tween_callback(_fade_in.bind(end_image))
	t.tween_callback(_fade_in.bind(end_text))


func _fade_in(item: CanvasItem) -> void:
	item.visible = true
	item.modulate.a = 0.0
	create_tween().tween_property(item, "modulate:a", 1.0, fade_time)


func _fade_out(item: CanvasItem) -> void:
	create_tween().tween_property(item, "modulate:a", 0.0, fade_time)


func _on_music_finished() -> void:
	if _started and menu_when_music_ends:
		return_to_menu()


## Fades out the ending, resets everything it changed, and opens the main menu.
func return_to_menu() -> void:
	var t := create_tween().set_parallel()
	t.tween_property(end_text, "modulate:a", 0.0, fade_time)
	if end_image:
		t.tween_property(end_image, "modulate:a", 0.0, fade_time)
	await t.finished
	music.stop()
	_started = false
	_scene = null
	get_tree().paused = false
	Engine.time_scale = 1.0
	AudioServer.playback_speed_scale = 1.0
	var fx := get_node_or_null(^"/root/PostFX")
	if fx and fx.has_method(&"set_tv"):
		fx.call(&"set_tv", false, true)
	get_tree().change_scene_to_file(menu_scene)
	await get_tree().process_frame
	await get_tree().process_frame
	# Uncover the menu.
	for c: CanvasItem in [image1, image2, end_text, end_image]:
		if c:
			c.visible = false
	var t2 := create_tween()
	t2.tween_property(black, "modulate:a", 0.0, fade_time)
	t2.tween_callback(func(): black.visible = false)
