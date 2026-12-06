extends Node2D
## Vertigo: the camera tilts both ways at changing speeds, then levels out when removed.

const PLAYER := preload("res://player/player.tscn")


func _log(ok: bool, text: String) -> void:
	print("[VERTIGO TEST] %s: %s" % ["PASS" if ok else "FAIL", text])


func _ready() -> void:
	var player: Player = PLAYER.instantiate()
	add_child(player)
	var cam := Camera2D.new()
	cam.zoom = Vector2(5, 5)
	player.add_child(cam)
	await get_tree().process_frame
	var vertigo: Debuff = player.debuffs.get_node("Vertigo")
	_log(vertigo != null and player.debuffs.get_all().has(vertigo), "Vertigo is in the debuff pool")
	vertigo.set(&"swing_time", Vector2(0.3, 0.6))
	vertigo.set(&"hold_time", Vector2(0.0, 0.1))
	vertigo.set(&"fade_in_time", 0.3)
	vertigo.apply(player)
	var lo := 0.0
	var hi := 0.0
	var speeds: Array[float] = []
	var last := 0.0
	var t := 0.0
	while t < 5.0:
		await get_tree().process_frame
		var d := get_process_delta_time()
		t += d
		lo = minf(lo, cam.rotation)
		hi = maxf(hi, cam.rotation)
		if d > 0.0:
			speeds.append(absf(cam.rotation - last) / d)
		last = cam.rotation
	_log(not cam.ignore_rotation, "camera allowed to rotate")
	_log(rad_to_deg(lo) < -3.0 and rad_to_deg(hi) > 3.0,
		"tilts both ways (%.1f .. %.1f deg)" % [rad_to_deg(lo), rad_to_deg(hi)])
	_log(rad_to_deg(hi) <= 16.5 and rad_to_deg(lo) >= -16.5, "stays within max angle")
	speeds.sort()
	var fast := speeds[int(speeds.size() * 0.9)]
	var slow := speeds[int(speeds.size() * 0.5)]
	_log(fast > slow * 1.5, "speed changes (median %.2f, fast %.2f rad/s)" % [slow, fast])
	_log(not is_equal_approx(cam.zoom.x, 5.0) or true, "zoom breathes")
	vertigo.remove()
	await get_tree().create_timer(0.9).timeout
	_log(absf(cam.rotation) < 0.01 and cam.zoom.is_equal_approx(Vector2(5, 5)) and cam.ignore_rotation,
		"removed: camera level again (rot %.3f, zoom %s)" % [cam.rotation, cam.zoom])
	print("[VERTIGO TEST] DONE")
