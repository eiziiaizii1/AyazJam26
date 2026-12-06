extends Debuff
## Parkinson: the camera shakes while the player is moving.

## Shake size in world pixels (the camera is zoomed, so this looks bigger on screen).
@export var strength: float = 0.5
@export var min_speed: float = 5.0

var _camera: Camera2D
var _ghost_left: float = 0.0


func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam != _camera:
		_reset_camera()
		_camera = cam
	if _camera == null:
		return
	if player.velocity.length() > min_speed:
		_camera.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * strength
		_ghost_left -= _delta
		if _ghost_left <= 0.0:
			_ghost_left = VFX.parkinson_ghost_every
			VFX.parkinson_ghost(player.animation.sprite)
	else:
		_camera.offset = _camera.offset.lerp(Vector2.ZERO, 0.5)


func _on_remove() -> void:
	_reset_camera()


func _reset_camera() -> void:
	if is_instance_valid(_camera):
		_camera.offset = Vector2.ZERO
