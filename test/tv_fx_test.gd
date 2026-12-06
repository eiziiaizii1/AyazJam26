extends Node2D
## Old-TV look: off at the start, fades in with Ayarsız, fades out when it's removed.

const PLAYER := preload("res://player/player.tscn")


func _log(ok: bool, text: String) -> void:
	print("[TV FX TEST] %s: %s" % ["PASS" if ok else "FAIL", text])


func _ready() -> void:
	var fx := get_node("/root/PostFX")
	var player: Player = PLAYER.instantiate()
	add_child(player)
	await get_tree().process_frame
	_log(not fx.is_tv_on(), "TV look off at the start")
	var erratic: Debuff
	for d in player.debuffs.get_children():
		if d is Debuff and d.get_script().resource_path.ends_with("erratic_debuff.gd"):
			erratic = d
	erratic.apply(player)
	await get_tree().create_timer(1.5).timeout
	var amount: float = fx.effect.material.get_shader_parameter(&"amount")
	_log(fx.is_tv_on() and amount > 0.99, "Ayarsız turns it on (amount %.2f)" % amount)
	erratic.remove()
	await get_tree().create_timer(1.5).timeout
	_log(not fx.is_tv_on(), "removing Ayarsız turns it off")
	print("[TV FX TEST] DONE")
