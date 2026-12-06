extends Node2D
## Animated background for the main menu.
## The "Parade" (Sherro running, the enemies chasing him) runs across the bottom of the
## screen, then turns around and comes back; the leaper hops now and then and the drone
## bobs in the air. Animals idle on the sides. Move/scale the nodes freely in the editor.

## Running speed of the chase (pixels per second).
@export var speed: float = 280.0
## How far past the screen edge the chase goes before turning around.
@export var edge_margin: float = 350.0
## Seconds between the leaper's hops.
@export var hop_every: float = 1.6
@export var hop_height: float = 70.0
@export var hop_time: float = 0.55
## Up-down bob of the drone (pixels).
@export var drone_bob: float = 14.0

@export_group("Sounds")
## Turns all menu sounds on/off.
@export var sounds_on: bool = true
## Loudness of all menu sounds (dB). Lower = quieter.
@export_range(-40.0, 10.0, 0.5) var sound_volume_db: float = -8.0
## Leaper jump sound.
@export var leap_sound: AudioStream
## Chance (0-1) that a hop makes a sound, so it doesn't play on every hop.
@export_range(0.0, 1.0, 0.05) var leap_sound_chance: float = 0.5
## Animal voices. Only one animal speaks at a time.
@export var fok_sound: AudioStream
@export var fok_slap_sound: AudioStream
@export var koyun_sound: AudioStream
@export var domuz_sound: AudioStream
## Seconds between animal voices (random between min and max).
@export var animal_gap_min: float = 4.0
@export var animal_gap_max: float = 8.0
## First animal voice comes after this many seconds.
@export var first_animal_delay: float = 1.5
## How much the speaking animal "jumps" in size.
@export var talk_bounce: float = 0.25

var _dir: float = 1.0
var _time: float = 0.0
var _hop_left: float = 0.0
var _hop_t: float = -1.0
var _drone_y: float = 0.0
var _leaper_y: float = 0.0
var _animal_left: float = 0.0
var _last_animal: int = -1
var _leap_player: AudioStreamPlayer
var _animal_player: AudioStreamPlayer

@onready var parade: Node2D = $Parade
@onready var sherro: AnimatedSprite2D = $Parade/Sherro
@onready var leaper: AnimatedSprite2D = $Parade/Leaper
@onready var drone: AnimatedSprite2D = $Parade/Drone
@onready var fok: AnimatedSprite2D = $Fok
@onready var koyun: AnimatedSprite2D = $Koyun
@onready var domuz: AnimatedSprite2D = $Domuz


func _ready() -> void:
	for s in find_children("*", "AnimatedSprite2D", true, false):
		(s as AnimatedSprite2D).play()
	_drone_y = drone.position.y
	_leaper_y = leaper.position.y
	_hop_left = hop_every
	parade.position.x = -edge_margin
	_animal_left = first_animal_delay
	_leap_player = _make_player()
	_animal_player = _make_player()


func _make_player() -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	add_child(p)
	return p


func _process(delta: float) -> void:
	_time += delta
	var width := get_viewport_rect().size.x
	parade.position.x += _dir * speed * delta
	if _dir > 0.0 and parade.position.x > width + edge_margin:
		_turn(-1.0)
	elif _dir < 0.0 and parade.position.x < -edge_margin:
		_turn(1.0)
	drone.position.y = _drone_y + sin(_time * 4.0) * drone_bob
	_update_hop(delta)
	_update_animals(delta)


## Turns the whole chase around (mirrored, so the chasers stay behind Sherro).
func _turn(dir: float) -> void:
	_dir = dir
	parade.scale.x = dir


func _update_hop(delta: float) -> void:
	if _hop_t < 0.0:
		_hop_left -= delta
		if _hop_left <= 0.0:
			_hop_t = 0.0
			leaper.play(&"leap")
			if randf() < leap_sound_chance and _leaper_on_screen():
				_play(_leap_player, leap_sound, randf_range(0.9, 1.15))
		return
	_hop_t += delta
	var k := clampf(_hop_t / hop_time, 0.0, 1.0)
	leaper.position.y = _leaper_y - sin(k * PI) * hop_height
	if k >= 1.0:
		_hop_t = -1.0
		_hop_left = hop_every
		leaper.position.y = _leaper_y
		leaper.play(&"walk")


func _leaper_on_screen() -> bool:
	var x := leaper.global_position.x
	return x > 0.0 and x < get_viewport_rect().size.x


func _update_animals(delta: float) -> void:
	_animal_left -= delta
	if _animal_left > 0.0 or _animal_player.playing:
		return
	_animal_left = randf_range(animal_gap_min, animal_gap_max)
	# Pick a different animal than last time.
	var pick := randi() % 3
	if pick == _last_animal:
		pick = (pick + 1 + randi() % 2) % 3
	_last_animal = pick
	match pick:
		0:
			var s := fok_slap_sound if randf() < 0.35 and fok_slap_sound else fok_sound
			_talk(fok, s)
		1:
			_talk(koyun, koyun_sound)
		2:
			_talk(domuz, domuz_sound)


func _talk(animal: AnimatedSprite2D, stream: AudioStream) -> void:
	if not _play(_animal_player, stream, randf_range(0.92, 1.1)):
		return
	var base := animal.scale
	var tw := create_tween()
	tw.tween_property(animal, "scale", base * (1.0 + talk_bounce), 0.08)
	tw.tween_property(animal, "scale", base, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _play(p: AudioStreamPlayer, stream: AudioStream, pitch: float) -> bool:
	if not sounds_on or stream == null:
		return false
	p.stream = stream
	p.volume_db = sound_volume_db
	p.pitch_scale = pitch
	p.play()
	return true
