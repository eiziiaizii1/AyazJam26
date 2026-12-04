extends Node2D
## TEMP automated check for the Leaper rules. Prints PASS/FAIL lines to Output.

const PLAYER := preload("res://player/player.tscn")
const LEAPER := preload("res://enemies/leaper/leaper.tscn")
const CHASER := preload("res://enemies/chaser/chaser.tscn")
const DRONE := preload("res://enemies/drone/drone.tscn")

var player: Player
var leaper: Enemy
var chaser: Enemy


func _ready() -> void:
	_log("started")
	player = PLAYER.instantiate()
	add_child(player)
	leaper = LEAPER.instantiate()
	add_child(leaper)
	chaser = CHASER.instantiate()
	add_child(chaser)
	chaser.global_position = Vector2(500, 500)
	await _frames(3)
	await _run()
	get_tree().quit()


func _run() -> void:
	# 1) Push does not affect the Leaper (inside push range, but not touching the player)
	_freeze_leaper(Vector2(20, 0))
	await _frames(3)
	var before := leaper.global_position
	player.push.cooldown_timer.stop()
	player.push.try_push(Vector2.RIGHT)
	await _frames(10)
	_check("push ignores leaper", leaper.global_position.distance_to(before) < 0.5 and not leaper.is_in_group(&"pushable"))

	# 2) Push still works on the Chaser
	chaser.global_position = Vector2(-15, 0)
	await _frames(3)
	player.push.cooldown_timer.stop()
	player.push.try_push(Vector2.LEFT)
	await _frames(2)
	_check("push works on chaser (state %s, player %s, chaser %s, in danger %s, caught %s)" % [
		chaser.state_machine.get_current_name(), player.global_position, chaser.global_position,
		player.push.is_in_danger(), player.capture.is_caught],
		chaser.state_machine.get_current_name() == &"Knockback")
	chaser.global_position = Vector2(500, 500)

	# 3) Touching the Leaper does not catch
	player.revive()
	player.capture.set_invulnerable(0.0)
	_freeze_leaper(Vector2(4, 0))
	await _frames(20)
	_check("contact does not catch", not player.capture.is_caught)

	# 4) Landing on the player catches
	player.revive()
	player.capture.set_invulnerable(0.0)
	leaper.global_position = Vector2(60, 0)
	leaper.aim_point = player.global_position
	leaper.state_machine.change_to(&"Leap")
	await get_tree().create_timer(0.7).timeout
	_check("landing on player catches", player.capture.is_caught)

	# 5) Landing away from the player does not catch
	player.revive()
	leaper.global_position = Vector2(100, 0)
	leaper.aim_point = player.global_position + Vector2(40, 0)
	leaper.state_machine.change_to(&"Leap")
	await get_tree().create_timer(0.7).timeout
	_check("landing away does not catch", not player.capture.is_caught)

	# 6) Leaper body blocks the player
	player.revive()
	_freeze_leaper(Vector2(30, 0))
	player.global_position = Vector2.ZERO
	await _frames(3)
	for i in 30:
		player.velocity = Vector2(120, 0)
		player.move_and_slide()
		await get_tree().physics_frame
	_check("leaper blocks player (x=%.1f)" % player.global_position.x, player.global_position.x < 20.0)

	# 7) Drone catches, then it and every other enemy stop
	player.revive()
	_freeze_leaper(Vector2(-300, 0))
	chaser.global_position = Vector2(500, 500)
	var drone: Enemy = DRONE.instantiate()
	add_child(drone)
	drone.global_position = player.global_position + Vector2(60, 0)
	await get_tree().create_timer(2.8).timeout
	_check("drone catches player", player.capture.is_caught)
	_check("drone stops", drone.state_machine.get_current_name() == &"Stop")
	_check("chaser stops", chaser.state_machine.get_current_name() == &"Stop")
	_check("leaper stops", leaper.state_machine.get_current_name() == &"Stop")
	await get_tree().create_timer(0.5).timeout
	_check("drone stays on player (d=%.1f)" % drone.global_position.distance_to(player.global_position),
		is_instance_valid(drone) and drone.global_position.distance_to(player.global_position) < 14.0)

	# 8) Revive: enemies go back to their first state
	player.revive()
	await _frames(2)
	_check("chaser resumes", chaser.state_machine.get_current_name() == &"Chase")
	_check("drone restarts charge", drone.state_machine.get_current_name() == &"Charge")


func _freeze_leaper(pos: Vector2) -> void:
	leaper.global_position = pos
	leaper.state_machine.change_to(&"Recover")
	var recover := leaper.state_machine.get_node("Recover")
	recover.set("_time_left", 999.0)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _check(label: String, ok: bool) -> void:
	_log("%s: %s" % ["PASS" if ok else "FAIL", label])


func _log(line: String) -> void:
	print("[LEAPER TEST] " + line)
	var f := FileAccess.open("res://test/leaper_test_result.txt", FileAccess.READ_WRITE)
	if f == null:
		f = FileAccess.open("res://test/leaper_test_result.txt", FileAccess.WRITE)
	f.seek_end()
	f.store_line(line)
	f.close()
