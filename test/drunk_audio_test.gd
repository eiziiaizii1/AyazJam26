extends Node2D
## Sarhoş: sounds come and go between slow-motion and normal;
## removing it or the outro brings them back.

const PLAYER := preload("res://player/player.tscn")


func _log(ok: bool, text: String) -> void:
	print("[DRUNK AUDIO TEST] %s: %s" % ["PASS" if ok else "FAIL", text])


func _master_fx() -> int:
	return AudioServer.get_bus_effect_count(AudioServer.get_bus_index(&"Master"))


func _ready() -> void:
	var player: Player = PLAYER.instantiate()
	add_child(player)
	await get_tree().process_frame
	var drunk: Debuff
	for d in player.debuffs.get_children():
		if d is Debuff and d.get_script().resource_path.ends_with("drunk_debuff.gd"):
			drunk = d
	drunk.set(&"drunk_time", Vector2(2.0, 2.0))
	drunk.set(&"normal_time", Vector2(2.0, 2.0))
	drunk.set(&"sound_fade_time", 0.5)
	var fx_before := _master_fx()
	drunk.apply(player)
	await get_tree().create_timer(1.2).timeout
	var s1 := AudioServer.playback_speed_scale
	_log(s1 < 0.93 and s1 > 0.8, "drunk wave: sounds slowed (speed %.2f)" % s1)
	_log(_master_fx() == fx_before + 2, "echo and muffle added on Master")
	await get_tree().create_timer(2.0).timeout
	var s2 := AudioServer.playback_speed_scale
	_log(s2 > 0.99, "normal wave: sounds back to normal (speed %.2f)" % s2)
	await get_tree().create_timer(2.0).timeout
	var s3 := AudioServer.playback_speed_scale
	_log(s3 < 0.93, "drunk again (speed %.2f)" % s3)
	drunk.remove()
	await get_tree().process_frame
	_log(is_equal_approx(AudioServer.playback_speed_scale, 1.0) and _master_fx() == fx_before,
		"removing Sarhoş restores sound")
	drunk.apply(player)
	await get_tree().create_timer(1.0).timeout
	get_node("/root/Outro").call(&"play_ending")
	await get_tree().process_frame
	_log(is_equal_approx(AudioServer.playback_speed_scale, 1.0) and _master_fx() == fx_before,
		"outro restores normal sound")
	print("[DRUNK AUDIO TEST] DONE")
