extends Node2D
## Wheel: E speeds up the spin, E closes the message, still lands on the winner,
## and a one-slice wheel visibly spins.

const PLAYER := preload("res://player/player.tscn")
const WHEEL := preload("res://ui/debuff_wheel/debuff_wheel.tscn")


func _log(ok: bool, text: String) -> void:
	print("[WHEEL SKIP TEST] %s: %s" % ["PASS" if ok else "FAIL", text])


func _press_e() -> void:
	var down := InputEventKey.new()
	down.keycode = KEY_E
	down.physical_keycode = KEY_E
	down.pressed = true
	Input.parse_input_event(down)
	await get_tree().process_frame
	await get_tree().process_frame
	var up := down.duplicate()
	up.pressed = false
	Input.parse_input_event(up)
	await get_tree().process_frame


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var player: Player = PLAYER.instantiate()
	add_child(player)
	var wheel: DebuffWheel = WHEEL.instantiate()
	add_child(wheel)
	wheel.message_time = 10.0
	await get_tree().process_frame
	var pool := player.debuffs.get_children().filter(func(c): return c is Debuff)
	var winner: Debuff = pool[4]
	var t0 := Time.get_ticks_msec()
	var done := [false]
	wheel.finished.connect(func(): done[0] = true)
	wheel.spin(pool, winner)
	await get_tree().create_timer(0.5).timeout
	_log(wheel.skip_hint.visible, "'E'ye bas' shown in the corner")
	await _press_e()
	var view: Node2D = wheel.wheel
	while not wheel.message.visible and Time.get_ticks_msec() - t0 < 8000:
		await get_tree().process_frame
	var spin_ms := Time.get_ticks_msec() - t0
	_log(spin_ms < 2000, "E made the spin fast (message after %d ms, normal ~4700)" % spin_ms)
	var angle: float = float(view.call(&"slice_center_angle", pool.find(winner))) + view.rotation
	_log(absf(angle_difference(angle, -PI / 2.0)) < TAU / pool.size() * 0.35, "still stopped on the winner")
	await get_tree().create_timer(0.3).timeout
	var t1 := Time.get_ticks_msec()
	await _press_e()
	while not done[0] and Time.get_ticks_msec() - t1 < 3000:
		await get_tree().process_frame
	_log(done[0] and not wheel.visible, "E closed the message (%d ms)" % (Time.get_ticks_msec() - t1))

	# One slice left: it must still visibly turn.
	wheel.spin([pool[2]], pool[2])
	await get_tree().create_timer(0.3).timeout
	var r1 := view.rotation
	await get_tree().create_timer(0.3).timeout
	var r2 := view.rotation
	_log(absf(r2 - r1) > 0.5, "one-slice wheel spins (%.1f rad in 0.3 s)" % absf(r2 - r1))
	print("[WHEEL SKIP TEST] DONE")
