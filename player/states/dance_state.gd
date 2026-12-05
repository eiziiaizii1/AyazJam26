extends PlayerState
## Dance (key 0). Plays the dance animation and music on loop.
## Any move, push or dash stops it.

@export var music: AudioStream = preload("res://sfx/fortinayti.mp3")
@export var volume_db: float = -4.0

var _player: AudioStreamPlayer


func _ready() -> void:
	_player = AudioStreamPlayer.new()
	_player.stream = music
	_player.volume_db = volume_db
	_player.finished.connect(_on_music_finished)
	add_child(_player)


func enter(_previous: StringName) -> void:
	player.animation.play(&"dance")
	_player.play()


func exit() -> void:
	_player.stop()


func physics_update(delta: float) -> void:
	if try_push() or try_dash():
		return
	if player.input.get_direction() != Vector2.ZERO:
		machine.change_to(&"Run")
		return
	if player.input.is_dance_just_pressed():  # press 0 again to stop
		machine.change_to(&"Idle")
		return
	player.movement.move(Vector2.ZERO, delta)


func _on_music_finished() -> void:
	if machine.current == self:
		_player.play()  # loop while still dancing
