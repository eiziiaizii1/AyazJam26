extends Node2D
## Automated check for collectibles + inherited debuff wheel. Results: res://test/debuff_test_result.txt

const PLAYER := preload("res://player/player.tscn")
const WHEEL := preload("res://ui/debuff_wheel/debuff_wheel.tscn")
const RESULT := "res://test/debuff_test_result.txt"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.remove_absolute(ProjectSettings.globalize_path(RESULT))
	await _run_wheel_flow()
	await _run_effects()
	get_tree().paused = false
	get_tree().quit()


func _run_wheel_flow() -> void:
	var wheel: DebuffWheel = WHEEL.instantiate()
	wheel.spin_time = 0.4
	wheel.pause_after_stop = 0.05
	wheel.message_time = 0.2
	add_child(wheel)
	var player: Player = PLAYER.instantiate()
	add_child(player)
	await _frames(3)

	var seen := {}
	var no_repeat := true
	var pointer_ok := true
	var total := player.debuffs.get_all().size()
	for i in total:
		var pool_list := player.debuffs.get_pool()
		var pool_before := pool_list.size()
		player.collect(self)
		await _frames(2)
		_check("pick %d: game paused while spinning" % (i + 1), get_tree().paused and wheel.visible)
		await wheel.finished
		await _frames(2)
		var view: Node2D = wheel.get_node("Center/Wheel")
		var active := player.debuffs.get_active()
		var newest: Debuff = null
		for d in active:
			if not seen.has(d.id):
				newest = d
		if newest == null:
			no_repeat = false
		else:
			seen[newest.id] = true
			# The slice that won must be the one under the pointer (top = -PI/2).
			var index := pool_list.find(newest)
			var step := TAU / pool_before
			var angle: float = float(view.call(&"slice_center_angle", index)) + view.rotation
			var off := absf(angle_difference(angle, -PI / 2.0))
			if off > step * 0.35:
				pointer_ok = false
		_check("pick %d: unpaused, pool %d -> %d, active %d" % [i + 1, pool_before,
			player.debuffs.get_pool().size(), active.size()],
			not get_tree().paused and player.debuffs.get_pool().size() == pool_before - 1 and active.size() == i + 1)
	_check("all %d debuffs received, none twice" % total, no_repeat and seen.size() == total)
	_check("wheel always stopped on the applied debuff", pointer_ok)
	_check("pool is empty", player.debuffs.is_pool_empty())

	player.collect(self)
	await _frames(3)
	_check("extra pickup: no spin, no pause", not get_tree().paused and not wheel.center.visible)
	_check("extra pickup: shows 'nothing left' message", wheel.message.visible and wheel.message.text.begins_with("Babandan"))
	await get_tree().create_timer(0.3).timeout
	player.queue_free()
	wheel.queue_free()
	await _frames(2)


func _run_effects() -> void:
	var player: Player = PLAYER.instantiate()
	var cam := Camera2D.new()
	player.add_child(cam)
	add_child(player)
	cam.make_current()
	await _frames(3)
	var d := player.debuffs

	Input.action_press(&"move_right")
	await _frames(1)
	var normal := player.input.get_direction()

	d.apply(d.get_debuff(&"drunk"))
	_check("Sarhoş: right becomes left (%s)" % player.input.get_direction(), player.input.get_direction().is_equal_approx(-normal))
	d.remove(&"drunk")
	_check("Sarhoş removed: back to normal, still out of pool",
		player.input.get_direction().is_equal_approx(normal) and d.has_received(&"drunk") and not d.is_active(&"drunk"))

	d.apply(d.get_debuff(&"lame"))
	var veer := rad_to_deg(absf(normal.angle_to(player.input.get_direction())))
	_check("Topal: walking right veers %.0f deg" % veer, veer > 15.0 and veer < 30.0)
	d.remove(&"lame")

	d.apply(d.get_debuff(&"fat"))
	_check("Şişman: speed %.0f -> %.0f" % [player.movement.max_speed, player.movement.get_max_speed()],
		is_equal_approx(player.movement.get_max_speed(), player.movement.max_speed * 0.6))

	d.apply(d.get_debuff(&"blind"))
	await _frames(2)
	var blind := d.get_debuff(&"blind")
	var has_overlay := false
	for c in blind.get_children():
		if c is CanvasLayer:
			has_overlay = true
	_check("Kör: dark overlay on screen", has_overlay)

	d.apply(d.get_debuff(&"parkinson"))
	var shook := false
	for i in 20:
		await get_tree().physics_frame
		if cam.offset.length() > 0.01:
			shook = true
	_check("Parkinson: camera shakes while moving", shook)
	Input.action_release(&"move_right")
	await get_tree().create_timer(0.4).timeout
	_check("Parkinson: shake settles when standing still (%.2f)" % cam.offset.length(), cam.offset.length() < 0.05)
	_check("re-applying a received debuff is refused", not d.apply(d.get_debuff(&"drunk")))
	player.queue_free()
	await _frames(2)
	await _run_erratic()


func _run_erratic() -> void:
	var player: Player = PLAYER.instantiate()
	add_child(player)
	await _frames(3)
	var d := player.debuffs
	var erratic := d.get_debuff(&"erratic")
	# Faster timers so the test doesn't wait long.
	erratic.set(&"dash_every", Vector2(0.4, 0.6))
	erratic.set(&"glitch_every", Vector2(0.3, 0.5))
	erratic.set(&"speed_change_every", Vector2(0.1, 0.2))
	var base_scale := player.animation.sprite.scale
	d.apply(erratic)

	var min_speed := INF
	var max_speed := 0.0
	var extreme_dash := false
	var glitched := false
	var t := 0.0
	while t < 2.5:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		var s := player.movement.get_max_speed()
		min_speed = minf(min_speed, s)
		max_speed = maxf(max_speed, s)
		if player.velocity.length() > player.dash.speed * 1.8:
			extreme_dash = true
		if not player.animation.sprite.scale.is_equal_approx(base_scale):
			glitched = true
	var base := player.movement.max_speed
	_check("Ayarsız: speed drifts %.0f..%.0f (base %.0f)" % [min_speed, max_speed, base],
		min_speed < base * 0.7 and max_speed > base * 1.3)
	_check("Ayarsız: random extreme dash happened", extreme_dash)
	_check("Ayarsız: sprite size glitched", glitched)

	# Push key throws the player instead of pushing.
	erratic.set(&"random_dash", false)
	await get_tree().create_timer(0.6).timeout
	var start := player.global_position
	Input.action_press(&"push")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release(&"push")
	var threw := player.state_machine.get_current_name() == &"Dash"
	await get_tree().create_timer(0.3).timeout
	_check("Ayarsız: push key throws you (moved %.1f px)" % player.global_position.distance_to(start),
		threw and player.global_position.distance_to(start) > 20.0)

	d.remove(&"erratic")
	await get_tree().create_timer(0.3).timeout
	_check("Ayarsız removed: speed and size back to normal",
		is_equal_approx(player.movement.get_max_speed(), base) and player.animation.sprite.scale.is_equal_approx(base_scale))


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _check(label: String, ok: bool) -> void:
	var line := "%s: %s" % ["PASS" if ok else "FAIL", label]
	print("[DEBUFF TEST] " + line)
	var f := FileAccess.open(RESULT, FileAccess.READ_WRITE)
	if f == null:
		f = FileAccess.open(RESULT, FileAccess.WRITE)
	f.seek_end()
	f.store_line(line)
	f.close()
