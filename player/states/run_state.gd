extends PlayerState
## Walking. Footstep sound loops while in this state.

@export var walk_sound: AudioStream = preload("res://sfx/walkkk.mp3")
@export var walk_volume_db: float = -6.0
## Hearing distance of the 2D footsteps (pixels).
@export var max_distance: float = 300.0

var _steps: AudioStreamPlayer2D
var _dust_left: float = 0.0


func _ready() -> void:
	# A 2D sound must sit under the Player (a Node2D) to play from its position.
	_steps = AudioStreamPlayer2D.new()
	_steps.name = "WalkSound"
	_steps.stream = walk_sound
	_steps.volume_db = walk_volume_db
	_steps.max_distance = max_distance
	_steps.finished.connect(_on_steps_finished)
	owner.add_child.call_deferred(_steps)


func enter(_previous: StringName) -> void:
	if walk_sound and not _steps.playing:
		_steps.play()


func exit() -> void:
	_steps.stop()


func physics_update(delta: float) -> void:
	if try_push() or try_dash() or try_dance():
		return
	var direction := player.input.get_direction()
	if direction == Vector2.ZERO:
		machine.change_to(&"Idle")
		return
	player.movement.move(direction, delta)
	player.animation.play(&"run", player.movement.facing)
	_dust_left -= delta
	if _dust_left <= 0.0 and player.velocity.length() > 10.0:
		_dust_left = VFX.footstep_every
		VFX.footstep(player.global_position + Vector2(0, 7))


func _on_steps_finished() -> void:
	if machine.current == self:
		_steps.play()  # loop while still walking
