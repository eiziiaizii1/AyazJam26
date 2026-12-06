extends PlayerState
## Dance (key 0). Plays the dance animation and music on loop.
## Any move, push or dash stops it.

@export var music: AudioStream = preload("res://sfx/fortinayti_yuksek.mp3")
@export var volume_db: float = 3.0
## Hearing distance of the 2D music (pixels).
@export var max_distance: float = 400.0
## While dancing every enemy runs at this speed (1 = normal, 0.2 = five times slower).
@export_range(0.0, 1.0, 0.05) var enemy_slowdown: float = 0.2

var _player: AudioStreamPlayer2D


func _ready() -> void:
	# A 2D sound must sit under the Player (a Node2D) to play from its position.
	_player = AudioStreamPlayer2D.new()
	_player.name = "DanceMusic"
	_player.stream = music
	_player.volume_db = volume_db
	_player.max_distance = max_distance
	_player.finished.connect(_on_music_finished)
	owner.add_child.call_deferred(_player)


func enter(_previous: StringName) -> void:
	player.animation.play(&"dance")
	_player.play()
	_pause_debuff_music(true)
	_slow_enemies(enemy_slowdown)


func exit() -> void:
	_player.stop()
	_pause_debuff_music(false)
	_slow_enemies(1.0)


## Every enemy (also ones that appear while dancing) runs at `speed` (1 = normal).
func _slow_enemies(speed: float) -> void:
	get_tree().call_group(&"enemies_all", &"set_time_scale", speed)


## Debuff songs (e.g. Topal) hold their place while dancing and continue afterwards.
func _pause_debuff_music(paused: bool) -> void:
	for song in get_tree().get_nodes_in_group(&"debuff_music"):
		song.stream_paused = paused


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
	_slow_enemies(enemy_slowdown)  # catches enemies that spawned during the dance


func _on_music_finished() -> void:
	if machine.current == self:
		_player.play()  # loop while still dancing
