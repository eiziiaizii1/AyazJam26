class_name Animal
extends Node2D
## Decorative animal: plays its idle animation and makes a sound every now and then.
## Set the look in AnimatedSprite2D (Sprite Frames), the sounds in `sounds` below,
## and volume / hearing distance on the Voice node.

## Sounds to pick from at random. Drag your audio files here.
@export var sounds: Array[AudioStream] = []
## Random wait between sounds, in seconds (min, max).
@export var sound_interval: Vector2 = Vector2(4.0, 9.0)
## Small random pitch change so repeats don't sound identical (0 = off).
@export_range(0.0, 0.5) var pitch_variation: float = 0.1

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var voice: AudioStreamPlayer2D = $Voice
@onready var timer: Timer = $SoundTimer


func _ready() -> void:
	# Start each animal at a random frame so a herd doesn't move in sync.
	if sprite.sprite_frames and sprite.sprite_frames.has_animation(sprite.animation):
		sprite.frame = randi() % sprite.sprite_frames.get_frame_count(sprite.animation)
	sprite.play()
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


func _restart_timer() -> void:
	timer.start(randf_range(sound_interval.x, sound_interval.y))
