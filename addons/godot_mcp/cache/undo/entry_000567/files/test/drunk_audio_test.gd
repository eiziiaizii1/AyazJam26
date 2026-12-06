extends Node2D
## Sarhoş: all sounds go slow-motion with echo; removing it or the outro brings them back.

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
	var fx_before := _master_fx()
	drunk.apply(player)
	await get_tree().create_timer(1.5).timeout
	var s := AudioServer.playback_speed_scale
	_log(s < 0.9 and s > 0.7, "sounds slowed down (speed %.2f)" % s)
	_log(_master_fx() == fx_before + 2, "echo and muffle added on Master")
	drunk.remove()
	await get_tree().process_frame
	_log(is_equal_approx(AudioServer.playback_speed_scale, 1.0) and _master_fx() == fx_before,
		"removing Sarhoş restores sound")
	drunk.apply(player)
	await get_tree().create_timer(1.2).timeout
	get_node("/root/Outro").call(&"play_ending")
	await get_tree().process_frame
	_log(is_equal_approx(AudioServer.playback_speed_scale, 1.0) and _master_fx() == fx_before,
		"outro restores normal sound")
	print("[DRUNK AUDIO TEST] DONE")
