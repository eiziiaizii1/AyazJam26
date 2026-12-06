extends Debuff
## Sarhoş: controls are reversed (up <-> down, left <-> right),
## the screen gets a light, breathing fish-eye look,
## and every sound in the game goes slow-motion, deep and echoey.

const SHADER := preload("res://debuffs/drunk_fisheye.gdshader")
## The outro calls clear_audio_fx() on this group so the ending music plays normally.
const AUDIO_FX_GROUP := &"audio_fx"

@export_group("Fish-eye")
## How much the middle of the screen bulges (0 = off).
@export_range(0.0, 0.5) var fisheye_strength: float = 0.12
## How much the bulge grows and shrinks over time.
@export_range(0.0, 0.2) var fisheye_wobble: float = 0.04
@export var fisheye_wobble_speed: float = 1.3
## Seconds to fade the effect in.
@export var fade_in_time: float = 1.0

@export_group("Slow-motion sound")
## Speed of all sounds (1 = normal, 0.8 = slower and deeper).
@export_range(0.3, 1.0) var sound_speed: float = 0.88
## How much the speed sways up and down (woozy feel). 0 = steady.
@export_range(0.0, 0.2) var sound_sway: float = 0.025
@export var sound_sway_speed: float = 0.6
## Echo amount (0 = none, 1 = only echo).
@export_range(0.0, 1.0) var echo: float = 0.15
## Muffles high sounds a bit. Lower = more muffled (Hz).
@export var muffle_cutoff_hz: float = 7000.0
## The effect comes and goes: seconds of normal sound (min, max)...
@export var normal_time: Vector2 = Vector2(4.0, 7.0)
## ...then seconds of drunk sound (min, max).
@export var drunk_time: Vector2 = Vector2(3.0, 6.0)
## Seconds to slide between normal and drunk sound.
@export var sound_fade_time: float = 1.2

var _layer: CanvasLayer
var _audio_fx: Array[AudioEffect] = []
var _reverb: AudioEffectReverb
var _muffle: AudioEffectLowPassFilter
var _audio_blend: float = 0.0
var _audio_tween: Tween
var _time: float = 0.0
var _wave_left: float = 0.0
var _wave_drunk: bool = true


func _on_apply() -> void:
	player.input.add_direction_modifier(id, func(dir: Vector2) -> Vector2: return -dir)
	_add_fisheye()
	_add_audio_fx()
	add_to_group(AUDIO_FX_GROUP)


func _on_remove() -> void:
	player.input.remove_direction_modifier(id)
	if is_instance_valid(_layer):
		_layer.queue_free()
	clear_audio_fx()


func _process(delta: float) -> void:
	if _audio_fx.is_empty():
		return
	_time += delta
	# Switch between drunk and normal sound every few seconds.
	_wave_left -= delta
	if _wave_left <= 0.0:
		_wave_drunk = not _wave_drunk
		var range_ := drunk_time if _wave_drunk else normal_time
		_wave_left = randf_range(range_.x, range_.y)
		_fade_audio_to(1.0 if _wave_drunk else 0.0)
	var target := sound_speed + sin(_time * TAU * sound_sway_speed) * sound_sway
	AudioServer.playback_speed_scale = lerpf(1.0, target, _audio_blend)
	_reverb.wet = echo * _audio_blend
	_reverb.dry = 1.0 - echo * 0.4 * _audio_blend
	_muffle.cutoff_hz = lerpf(20000.0, muffle_cutoff_hz, _audio_blend)


func _fade_audio_to(value: float) -> void:
	if _audio_tween:
		_audio_tween.kill()
	_audio_tween = create_tween()
	_audio_tween.tween_property(self, "_audio_blend", value, sound_fade_time)


func _exit_tree() -> void:
	clear_audio_fx()


## Removes the slow-motion sound right away (also used by the outro).
func clear_audio_fx() -> void:
	if _audio_tween:
		_audio_tween.kill()
	AudioServer.playback_speed_scale = 1.0
	var master := AudioServer.get_bus_index(&"Master")
	for fx in _audio_fx:
		for i in AudioServer.get_bus_effect_count(master):
			if AudioServer.get_bus_effect(master, i) == fx:
				AudioServer.remove_bus_effect(master, i)
				break
	_audio_fx.clear()
	if is_in_group(AUDIO_FX_GROUP):
		remove_from_group(AUDIO_FX_GROUP)


func _add_fisheye() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 1  # above the world, under door prompts (5) and the wheel (10)
	var rect := ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter(&"strength", 0.0)
	material.set_shader_parameter(&"wobble", fisheye_wobble)
	material.set_shader_parameter(&"wobble_speed", fisheye_wobble_speed)
	rect.material = material
	_layer.add_child(rect)
	add_child(_layer)
	var t := _layer.create_tween()
	t.tween_property(material, "shader_parameter/strength", fisheye_strength, fade_in_time)


func _add_audio_fx() -> void:
	var master := AudioServer.get_bus_index(&"Master")
	_reverb = AudioEffectReverb.new()
	_reverb.room_size = 0.6
	_reverb.damping = 0.5
	_reverb.wet = 0.0
	_muffle = AudioEffectLowPassFilter.new()
	_muffle.cutoff_hz = 20000.0
	for fx: AudioEffect in [_muffle, _reverb]:
		AudioServer.add_bus_effect(master, fx)
		_audio_fx.append(fx)
	# Start with a drunk wave right away (it's the moment you get the debuff).
	_audio_blend = 0.0
	_wave_drunk = true
	_wave_left = randf_range(drunk_time.x, drunk_time.y)
	_fade_audio_to(1.0)
