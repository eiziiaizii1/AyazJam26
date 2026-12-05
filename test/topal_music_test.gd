extends Node2D
## Topal song: loops, gets quieter near animals, stops in the outro.

const PLAYER := preload("res://player/player.tscn")
const KOYUN := preload("res://animals/koyun.tscn")


func _log(ok: bool, text: String) -> void:
	print("[TOPAL TEST] %s: %s" % ["PASS" if ok else "FAIL", text])


func _peak(bus: StringName) -> float:
	var i := AudioServer.get_bus_index(bus)
	return maxf(AudioServer.get_bus_peak_volume_left_db(i, 0), AudioServer.get_bus_peak_volume_right_db(i, 0))


func _avg_peak(bus: StringName, seconds: float) -> float:
	var total := 0.0
	var n := 0
	var end := Time.get_ticks_msec() + seconds * 1000.0
	while Time.get_ticks_msec() < end:
		await get_tree().process_frame
		total += db_to_linear(_peak(bus))
		n += 1
	return linear_to_db(total / maxi(n, 1))


func _ready() -> void:
	_log(AudioServer.get_bus_index(&"Music") != -1 and AudioServer.get_bus_index(&"Ambient") != -1,
		"Music and Ambient buses exist")
	var player: Player = PLAYER.instantiate()
	add_child(player)
	var cam := Camera2D.new()
	player.add_child(cam)
	await get_tree().process_frame
	var lame: Debuff
	for d in player.debuffs.get_children():
		if d is Debuff and d.get_script().resource_path.ends_with("lame_debuff.gd"):
			lame = d
	lame.apply(player)
	await get_tree().process_frame
	var songs := get_tree().get_nodes_in_group(&"debuff_music")
	_log(songs.size() == 1 and songs[0].playing and songs[0].bus == &"Music", "Topal song plays on Music bus")
	var song: AudioStreamPlayer2D = songs[0]
	song.seek(song.stream.get_length() - 0.2)
	await get_tree().create_timer(0.6).timeout
	_log(is_instance_valid(song) and song.playing and song.get_playback_position() < 1.0,
		"song starts over after it ends (pos %.2f)" % song.get_playback_position())

	var quiet := await _avg_peak(&"Music", 1.0)
	var koyun: Node2D = KOYUN.instantiate()
	koyun.position = Vector2(20, 0)
	add_child(koyun)
	await get_tree().process_frame
	_log(koyun.get_node("Voice").bus == &"Ambient", "animal voice on Ambient bus")
	koyun.call(&"make_sound")
	await get_tree().create_timer(0.15).timeout
	var ducked := await _avg_peak(&"Music", 0.5)
	_log(ducked < quiet - 2.0, "Topal gets quieter near a sound (%.1f dB -> %.1f dB)" % [quiet, ducked])
	koyun.queue_free()

	get_node("/root/Outro").call(&"play_ending")
	await get_tree().process_frame
	await get_tree().process_frame
	_log(get_tree().get_nodes_in_group(&"debuff_music").is_empty(), "outro stops the Topal song")
	_log(get_node("/root/Outro/Music").playing, "outro music plays")
	print("[TOPAL TEST] DONE")
