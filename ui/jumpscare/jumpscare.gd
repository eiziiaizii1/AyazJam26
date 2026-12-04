class_name Jumpscare
extends CanvasLayer
## Full-screen jumpscare: image slams in with a shake while the sound plays, then fades.
## Swap `image` and `sound` in the Inspector for the real assets.
## Anything can trigger it by calling play() on the node in group "jumpscare".

signal played

@export var image: Texture2D
@export var sound: AudioStream
@export var hold_time: float = 0.6
@export var fade_time: float = 0.3
@export var shake_strength: float = 18.0
## Ignore new play() calls for this long after one starts.
@export var cooldown: float = 1.0

var _busy_until_ms: int = 0
var _shake_left: float = 0.0

@onready var flash: ColorRect = $Flash
@onready var picture: TextureRect = $Picture
@onready var audio: AudioStreamPlayer = $Sound


func _ready() -> void:
	add_to_group(&"jumpscare")
	visible = false


func play() -> void:
	var now := Time.get_ticks_msec()
	if now < _busy_until_ms:
		return
	_busy_until_ms = now + int(cooldown * 1000.0)
	played.emit()
	if image:
		picture.texture = image
	if sound:
		audio.stream = sound
		audio.play()
	visible = true
	flash.modulate.a = 1.0
	picture.modulate.a = 1.0
	picture.pivot_offset = picture.size * 0.5
	picture.scale = Vector2(1.6, 1.6)
	_shake_left = hold_time
	var tween := create_tween()
	tween.tween_property(picture, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(hold_time)
	tween.tween_property(picture, "modulate:a", 0.0, fade_time)
	tween.parallel().tween_property(flash, "modulate:a", 0.0, fade_time)
	tween.tween_callback(func(): visible = false)


func _process(delta: float) -> void:
	if _shake_left <= 0.0:
		picture.position = Vector2.ZERO
		return
	_shake_left -= delta
	picture.position = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake_strength
