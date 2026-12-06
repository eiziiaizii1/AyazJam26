class_name Animal
extends Node2D
## Decorative animal: plays its idle animation and makes a sound every now and then.
## Optionally also plays a sound on one animation frame (Fok: belly slap).
## Set the look in AnimatedSprite2D (Sprite Frames), the sounds below, and volume /
## hearing distance on the Voice and FrameVoice nodes (2D: louder when you're close).

## Sounds to pick from at random. Drag your audio files here.
@export var sounds: Array[AudioStream] = []
## Random wait between sounds, in seconds (min, max).
@export var sound_interval: Vector2 = Vector2(4.0, 9.0)
## Small random pitch change so repeats don't sound identical (0 = off).
@export_range(0.0, 0.5) var pitch_variation: float = 0.1

@export_group("Frame sound")
## Played every time the animation reaches `frame_sound_frame` (e.g. a slap).
@export var frame_sound: AudioStream
## Animation frame (0 = first) that plays frame_sound. -1 = off.
@export var frame_sound_frame: int = -1

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var voice: AudioStreamPlayer2D = $Voice
@onready var frame_voice: AudioStreamPlayer2D = get_node_or_null(^"FrameVoice")
@onready var timer: Timer = $SoundTimer


func _ready() -> void:
	# Start each animal at a random frame so a herd doesn't move in sync.
	if sprite.sprite_frames and sprite.sprite_frames.has_animation(sprite.animation):
		sprite.frame = randi() % sprite.sprite_frames.get_frame_count(sprite.animation)
	sprite.play()
	sprite.frame_changed.connect(_on_frame_changed)
	timer.timeout.connect(_on_sound_timer)
	_restart_timer()


func _on_sound_timer() -> void:
	make_sound()
	_restart_timer()


## Plays one random sound right now (also usable from other scripts).
func make_sound() -> void:
	if sounds.is_empty():
		return
	voice.stream = sounds.pick_random()
	voice.pitch_scale = 1.0 + randf_range(-pitch_variation, pitch_variation)
	voice.play()
	VFX.animal_sound(self)


func _on_frame_changed() -> void:
	if frame_sound == null or frame_voice == null or sprite.frame != frame_sound_frame:
		return
	frame_voice.stream = frame_sound
	frame_voice.pitch_scale = 1.0 + randf_range(-pitch_variation, pitch_variation)
	frame_voice.play()
	VFX.animal_sound(self)


func _restart_timer() -> void:
	timer.start(randf_range(sound_interval.x, sound_interval.y))
