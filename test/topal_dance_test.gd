extends Node2D
## Dancing pauses the Topal song; stopping the dance continues it from the same spot.

const PLAYER := preload("res://player/player.tscn")


func _log(ok: bool, text: String) -> void:
	print("[TOPAL DANCE TEST] %s: %s" % ["PASS" if ok else "FAIL", text])


func _ready() -> void:
	var player: Player = PLAYER.instantiate()
	add_child(player)
	await get_tree().process_frame
	for d in player.debuffs.get_children():
		if d is Debuff and d.get_script().resource_path.ends_with("lame_debuff.gd"):
			d.apply(player)
	await get_tree().create_timer(0.5).timeout
	var song: AudioStreamPlayer2D = get_tree().get_nodes_in_group(&"debuff_music")[0]
	player.state_machine.change_to(&"Dance")
	await get_tree().create_timer(0.3).timeout
	var pos := song.get_playback_position()
	var dance: AudioStreamPlayer2D = player.get_node("DanceMusic")
	_log(song.stream_paused and dance.playing, "dance music plays, Topal paused")
	await get_tree().create_timer(0.5).timeout
	_log(absf(song.get_playback_position() - pos) < 0.05, "Topal holds its place while dancing")
	player.state_machine.change_to(&"Idle")
	await get_tree().create_timer(0.4).timeout
	_log(not song.stream_paused and song.playing and not dance.playing
		and song.get_playback_position() > pos, "dance stopped, Topal continues (%.2f -> %.2f)" % [pos, song.get_playback_position()])
	print("[TOPAL DANCE TEST] DONE")
