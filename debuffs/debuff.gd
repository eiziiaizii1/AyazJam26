class_name Debuff
extends Node
## Base for one inherited debuff. Lives as a child of DebuffComponent.
## Subclasses override _on_apply() / _on_remove(), and may use _process()
## (it only runs while the debuff is active).

## Group of every looping debuff song, so the outro can stop them all.
const MUSIC_GROUP := &"debuff_music"

## Unique key, also used for input/speed modifiers.
@export var id: StringName
## Name on the wheel slice.
@export var display_name: String = ""
## Shown when the wheel stops on this debuff.
@export_multiline var message: String = ""
## Short gameplay hint under the message.
@export var hint: String = ""
## Wheel slice color.
@export var color: Color = Color.GRAY
## How likely the wheel picks this debuff compared to the others.
## 1 = normal, 2 = twice as likely, 0.5 = half as likely, 0 = never (while others can come).
@export_range(0.0, 10.0, 0.05, "or_greater") var chance_multiplier: float = 1.0

@export_group("Sound")
## Played (from the player, 2D) when this debuff is received. Empty = silent.
@export var apply_sound: AudioStream
@export var apply_sound_volume_db: float = 0.0
## Keep repeating the sound for as long as the debuff is active (like a song).
@export var loop_apply_sound: bool = false
## Audio bus for the sound. "Music" gets quieter by itself when animals are heard
## (set up in the Audio tab at the bottom of the editor).
@export var apply_sound_bus: StringName = &"Music"

var active: bool = false
var player: Player
var _sound: AudioStreamPlayer2D


func _ready() -> void:
	set_process(false)


func apply(target: Player) -> void:
	if active:
		return
	player = target
	active = true
	_on_apply()
	_play_apply_sound()
	VFX.debuff_received(player.global_position, color)
	set_process(true)


func remove() -> void:
	if not active:
		return
	set_process(false)
	_on_remove()
	if is_instance_valid(_sound):
		_sound.queue_free()
	active = false


func _on_apply() -> void:
	pass


func _on_remove() -> void:
	pass


func _play_apply_sound() -> void:
	if apply_sound == null:
		return
	# Child of the player so the 2D sound comes from where the player is.
	_sound = AudioStreamPlayer2D.new()
	_sound.stream = apply_sound
	_sound.volume_db = apply_sound_volume_db
	_sound.bus = apply_sound_bus
	_sound.process_mode = Node.PROCESS_MODE_ALWAYS  # plays even while the wheel pauses the game
	if loop_apply_sound:
		_sound.add_to_group(MUSIC_GROUP)
		_sound.finished.connect(_sound.play)  # start over when it ends
	else:
		_sound.finished.connect(_sound.queue_free)
	player.add_child(_sound)
	_sound.play()
