class_name DebuffWheel
extends CanvasLayer
## The "Kalıtsal Debuff Çarkı" screen. Runs while the game is paused (process_mode Always).
## spin(): shows the wheel with the given debuffs, stops on `winner`, shows its message,
## then hides and emits `finished`. Knows nothing about the player.
## Pressing E (interact) while it spins makes it spin fast to the end;
## pressing E on the message closes it right away.

signal finished

@export var spin_time: float = 4.4
@export var extra_turns: int = 5
@export var pause_after_stop: float = 0.35
@export var message_time: float = 2.8
## How many times faster the wheel goes after pressing E while it spins.
@export var fast_spin_speed: float = 8.0
## Input action that speeds up / skips.
@export var skip_action: StringName = &"interact"

@export_group("Spin sound")
@export var spin_sound: AudioStream = preload("res://sfx/spinning-wheel_kisa.mp3")
@export var spin_sound_volume_db: float = 0.0
## Second in the sound where the last click is. The sound is sped up or slowed
## down so this moment lands exactly when the wheel stops (fits any spin_time).
@export var spin_sound_stop_at: float = 4.4

enum Phase { IDLE, SPINNING, MESSAGE }

var _spin_player: AudioStreamPlayer
var _phase: Phase = Phase.IDLE
var _spin_tween: Tween
var _skip_message: bool = false

@onready var dim: ColorRect = $Dim
@onready var title: Label = $Title
@onready var center: Node2D = $Center
@onready var wheel: Node2D = $Center/Wheel
@onready var message: Label = $Message
@onready var hint: Label = $Hint
@onready var skip_hint: Label = get_node_or_null(^"SkipHint")


func _ready() -> void:
	add_to_group(&"debuff_wheel")
	_spin_player = AudioStreamPlayer.new()
	_spin_player.name = "SpinSound"
	add_child(_spin_player)
	_hide_all()


func _input(event: InputEvent) -> void:
	if _phase == Phase.IDLE or event.is_echo() or not event.is_action_pressed(skip_action):
		return
	get_viewport().set_input_as_handled()  # so nothing else reacts to this E
	if _phase == Phase.SPINNING:
		speed_up()
	elif _phase == Phase.MESSAGE:
		_skip_message = true


## Makes the current spin finish quickly (same as pressing E).
func speed_up() -> void:
	if _phase != Phase.SPINNING or _spin_tween == null or not _spin_tween.is_valid():
		return
	_spin_tween.set_speed_scale(fast_spin_speed)
	_spin_player.stop()


## `pool`: Array of Debuff (each needs display_name, color). `winner` must be in `pool`.
func spin(pool: Array, winner: Node) -> void:
	_layout()
	visible = true
	dim.visible = true
	title.visible = true
	center.visible = true
	message.visible = false
	hint.visible = false
	_set_skip_hint(true)
	var slices := []
	for d in pool:
		slices.append({"name": d.display_name, "color": d.color})
	wheel.call(&"set_slices", slices)

	var index := pool.find(winner)
	var step := TAU / pool.size()
	var jitter := randf_range(-0.3, 0.3) * step
	# Slice center must end at the top (-PI/2) under the pointer.
	var wanted: float = -PI / 2.0 - float(wheel.call(&"slice_center_angle", index)) + jitter
	var start := wheel.rotation
	var target := start + extra_turns * TAU + fposmod(wanted - start, TAU)

	_phase = Phase.SPINNING
	_spin_tween = create_tween()
	_spin_tween.tween_property(wheel, "rotation", target, spin_time) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_play_spin_sound()
	await _spin_tween.finished
	_phase = Phase.IDLE
	if VFX.wheel_winner_glow:
		wheel.call(&"highlight", index)
	VFX.wheel_stopped(self, center.position)
	await get_tree().create_timer(pause_after_stop).timeout

	_show_text(str(winner.get(&"message")), str(winner.get(&"hint")))
	_skip_message = false
	_phase = Phase.MESSAGE
	var timer := get_tree().create_timer(message_time)
	while timer.time_left > 0.0 and not _skip_message:
		await get_tree().process_frame
	_phase = Phase.IDLE
	# One more frame so the same E press doesn't also open a door when the game resumes.
	await get_tree().process_frame
	_hide_all()
	finished.emit()


## Just a message, no wheel (e.g. "nothing left to inherit"). Does not pause anything.
func show_message(text: String, sub: String) -> void:
	_hide_all()
	visible = true
	_show_text(text, sub)
	await get_tree().create_timer(message_time).timeout
	_hide_all()


func _show_text(text: String, sub: String) -> void:
	message.text = text
	hint.text = sub
	message.visible = true
	hint.visible = sub != ""


func _set_skip_hint(on: bool) -> void:
	if skip_hint:
		skip_hint.visible = on


func _play_spin_sound() -> void:
	if spin_sound == null:
		return
	_spin_player.stream = spin_sound
	_spin_player.volume_db = spin_sound_volume_db
	# Divide by the global sound speed (Sarhoş slows it) so the last click still lands on the stop.
	var speed := maxf(AudioServer.playback_speed_scale, 0.05)
	_spin_player.pitch_scale = clampf(spin_sound_stop_at / maxf(spin_time, 0.05) / speed, 0.25, 4.0)
	_spin_player.play()


func _layout() -> void:
	var size := get_viewport().get_visible_rect().size
	center.position = Vector2(size.x * 0.5, size.y * 0.47)


func _hide_all() -> void:
	visible = false
	dim.visible = false
	title.visible = false
	center.visible = false
	message.visible = false
	hint.visible = false
	_set_skip_hint(false)
