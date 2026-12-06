extends Node
## Debuff chance multipliers: 0 never comes (while others remain), 3 comes ~3x as often.

const PLAYER := preload("res://player/player.tscn")


func _log(ok: bool, text: String) -> void:
	print("[CHANCE TEST] %s: %s" % ["PASS" if ok else "FAIL", text])


func _ready() -> void:
	var player: Player = PLAYER.instantiate()
	add_child(player)
	await get_tree().process_frame
	var comp := player.debuffs
	var all := comp.get_all()
	for d in all:
		d.chance_multiplier = 1.0
	var big: Debuff = comp.get_node("Fat")
	var never: Debuff = comp.get_node("Blind")
	big.chance_multiplier = 3.0
	never.chance_multiplier = 0.0
	var counts := {}
	var n := 20000
	for i in n:
		var d := comp.pick_from_pool()
		counts[d.name] = counts.get(d.name, 0) + 1
	var normal: int = counts.get("Lame", 0)
	_log(counts.get("Blind", 0) == 0, "chance 0 never picked")
	var ratio := float(counts.get("Fat", 0)) / maxf(normal, 1)
	_log(ratio > 2.6 and ratio < 3.4, "chance 3 picked ~3x as often (%.2fx)" % ratio)
	var expected := 3.0 / (all.size() - 2 + 3.0)
	_log(absf(comp.get_chance(big) - expected) < 0.001, "get_chance(Fat) = %.1f%%" % (comp.get_chance(big) * 100.0))
	# Only zero-chance debuffs left: the wheel still gives something.
	for d in all:
		if d != never:
			comp.apply(d)
	_log(comp.pick_from_pool() == never, "when only 0-chance ones are left, still picks one")
	print("[CHANCE TEST] DONE")
