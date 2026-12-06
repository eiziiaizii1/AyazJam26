extends Debuff
## Vertigo: the camera keeps tilting left and right, to random angles at random speeds,
## sometimes holding a tilt for a moment. A light zoom "breathing" adds to the dizzy feel.
## Everything fades in when received and smoothly levels out when removed.

@export_group("Tilt")
## Smallest and biggest tilt to each side (degrees).
@export var min_angle: float = 4.0
@export var max_angle: float = 16.0
## Seconds one swing takes (min, max). Lower = faster, more violent swings.
@export var swing_time: Vector2 = Vector2(0.7, 2.4)
## Seconds it may stay tilted before the next swing (min, max).
@export var hold_time: Vector2 = Vector2(0.0, 0.7)
## Chance that the next swing goes the same side again (less predictable).
@export_range(0.0, 1.0) var same_side_chance: float = 0.25

@export_group("Zoom")
## How much the zoom breathes in and out (0 = off, 0.05 = 5%).
@export_range(0.0, 0.3) var zoom_wobble: float = 0.04
@export var zoom_speed: float = 0.5

@export_group("Fade")
## Seconds for the effect to build up after receiving it.
@export var fade_in_time: float = 1.5
## Seconds for the camera to level out when the debuff is removed.
@export var fade_out_time: float = 0.6

var _camera: Camera2D
var _base_zoom: Vector2 = Vector2.ONE
var _saved_ignore_rotation: bool = true
var _from: float = 0.0
var _to: float = 0.0
var _swing_t: float = 0.0
var _swing_len: float = 1.0
var _hold_left: float = 0.0
var _strength: float = 0.0
var _time: float = 0.0


func _on_apply() -> void:
	_strength = 0.0
	_time = 0.0
	_from = 0.0
	_to = 0.0
	_swing_t = 0.0
	_swing_len = 0.01
	_hold_left = 0.0
	_grab_camera()


func _on_remove() -> void:
	var cam := _camera
	_camera = null
	if not is_instance_valid(cam):
		return
	var t := cam.create_tween().set_parallel()
	t.tween_property(cam, "rotation", 0.0, fade_out_time).set_trans(Tween.TRANS_SINE)
	t.tween_property(cam, "zoom", _base_zoom, fade_out_time).set_trans(Tween.TRANS_SINE)
	var restore := _saved_ignore_rotation
	t.chain().tween_callback(func(): cam.ignore_rotation = restore)


func _process(delta: float) -> void:
	if get_viewport().get_camera_2d() != _camera:
		_release_camera()
		_grab_camera()
	if _camera == null:
		return
	_time += delta
	_strength = minf(_strength + delta / maxf(fade_in_time, 0.01), 1.0)
	_update_swing(delta)
	var k := smoothstep(0.0, 1.0, clampf(_swing_t / _swing_len, 0.0, 1.0))
	_camera.rotation = lerpf(_from, _to, k) * _strength
	var breath := 1.0 + sin(_time * TAU * zoom_speed) * zoom_wobble * _strength
	_camera.zoom = _base_zoom * breath


func _exit_tree() -> void:
	_release_camera()


func _update_swing(delta: float) -> void:
	if _swing_t < _swing_len:
		_swing_t += delta
		return
	if _hold_left > 0.0:
		_hold_left -= delta
		return
	# Pick the next tilt: usually to the other side, sometimes the same side again.
	var side: float = -signf(_to) if _to != 0.0 else [-1.0, 1.0].pick_random()
	if randf() < same_side_chance:
		side = -side
	_from = _to
	_to = side * deg_to_rad(randf_range(min_angle, max_angle))
	_swing_t = 0.0
	_swing_len = randf_range(swing_time.x, swing_time.y)
	_hold_left = randf_range(hold_time.x, hold_time.y)


func _grab_camera() -> void:
	_camera = get_viewport().get_camera_2d()
	if _camera == null:
		return
	_base_zoom = _camera.zoom
	_saved_ignore_rotation = _camera.ignore_rotation
	_camera.ignore_rotation = false  # Camera2D only rotates the view when this is off


func _release_camera() -> void:
	if not is_instance_valid(_camera):
		_camera = null
		return
	_camera.rotation = 0.0
	_camera.zoom = _base_zoom
	_camera.ignore_rotation = _saved_ignore_rotation
	_camera = null
