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
@export var animal_gap_min: float = 3.0
@export var animal_gap_max: float = 6.0
## First animal voice comes after this many seconds.
@export var first_animal_delay: float = 1.0
## How much the speaking animal "jumps" in size.
@export var talk_bounce: float = 0.25

@export_group("Fok")
## Chance (0-1) that the next animal to speak is the seal.
@export_range(0.0, 1.0, 0.05) var fok_chance: float = 0.6
## The seal barks this many times in a row (random between min and max).
@export var fok_burst_min: int = 2
@export var fok_burst_max: int = 4
## Seconds between barks in a burst.
@export var fok_burst_gap: float = 0.12
## Chance (0-1) that a bark is a slap instead.
@export_range(0.0, 1.0, 0.05) var fok_slap_chance: float = 0.3
## Extra loudness for the seal (dB), on top of Sound Volume Db.
@export var fok_extra_db: float = 3.0
## "Şağ şağ": the slap sound plays every time the seal's animation hits this frame
## (0 = first frame). -1 = off.
@export var fok_slap_frame: int = 2
## Loudness of the "şağ şağ" slaps (dB), on top of Sound Volume Db.
@export var fok_slap_extra_db: float = 0.0

var _dir: float = 1.0
var _time: float = 0.0
var _hop_left: float = 0.0
var _hop_t: float = -1.0
var _drone_y: float = 0.0
var _leaper_y: float = 0.0
var _animal_left: float = 0.0
var _last_animal: int = -1
var _burst_left: int = 0
var _burst_wait: float = 0.0
var _leap_player: AudioStreamPlayer
var _animal_player: AudioStreamPlayer
var _slap_player: AudioStreamPlayer
var _base_scales: Dictionary = {}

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
	_slap_player = _make_player()
	for a in [fok, koyun, domuz]:
		_base_scales[a] = a.scale
	fok.frame_changed.connect(_on_fok_frame)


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


## "Şağ şağ": the seal slaps in sync with its animation, like in the game.
func _on_fok_frame() -> void:
	if fok_slap_frame < 0 or fok.frame != fok_slap_frame:
		return
	_play(_slap_player, fok_slap_sound, randf_range(0.95, 1.08), sound_volume_db + fok_slap_extra_db)


func _update_hop(delta: float) -> void:
	if _hop_t < 0.0:
		_hop_left -= delta
		if _hop_left <= 0.0:
			_hop_t = 0.0
			leaper.play(&"leap")
			if randf() < leap_sound_chance and _leaper_on_screen():
				_play(_leap_player, leap_sound, randf_range(0.9, 1.15), sound_volume_db)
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
	if _burst_left > 0:
		_update_burst(delta)
		return
	if _animal_player.playing:
		return
	_animal_left -= delta
	if _animal_left > 0.0:
		return
	_animal_left = randf_range(animal_gap_min, animal_gap_max)
	if randf() < fok_chance:
		# The seal barks a few times in a row (handled frame by frame in _update_burst).
		_last_animal = 0
		_burst_left = randi_range(fok_burst_min, maxi(fok_burst_min, fok_burst_max))
		_burst_wait = 0.0
		_update_burst(0.0)
		return
	# Sheep or pig, not the same one twice in a row.
	var pick := 1 + randi() % 2
	if pick == _last_animal:
		pick = 3 - pick
	_last_animal = pick
	if pick == 1:
		_talk(koyun, koyun_sound, sound_volume_db)
	else:
		_talk(domuz, domuz_sound, sound_volume_db)


## Next bark of the seal's burst, once the previous one has finished.
func _update_burst(delta: float) -> void:
	if _animal_player.playing:
		return
	_burst_wait -= delta
	if _burst_wait > 0.0:
		return
	var s := fok_slap_sound if fok_slap_sound and randf() < fok_slap_chance else fok_sound
	if not _talk(fok, s, sound_volume_db + fok_extra_db):
		_burst_left = 0
		return
	_burst_left -= 1
	_burst_wait = fok_burst_gap


func _talk(animal: AnimatedSprite2D, stream: AudioStream, volume: float) -> bool:
	if not _play(_animal_player, stream, randf_range(0.92, 1.1), volume):
		return false
	var base: Vector2 = _base_scales.get(animal, animal.scale)
	var tw := create_tween()
	tw.tween_property(animal, "scale", base * (1.0 + talk_bounce), 0.08)
	tw.tween_property(animal, "scale", base, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return true


func _play(p: AudioStreamPlayer, stream: AudioStream, pitch: float, volume: float) -> bool:
	if not sounds_on or stream == null:
		return false
	p.stream = stream
	p.volume_db = volume
	p.pitch_scale = pitch
	p.play()
	return true
