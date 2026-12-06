extends Node2D
## Dancing slows every enemy down (chaser walk, drone charge, leaper leap), and stopping
## the dance brings them back to normal.

const PLAYER := preload("res://player/player.tscn")
const CHASER := preload("res://enemies/chaser/chaser.tscn")
const DRONE := preload("res://enemies/drone/drone.tscn")


func _log(ok: bool, text: String) -> void:
	print("[DANCE SLOW TEST] %s: %s" % ["PASS" if ok else "FAIL", text])


func _speed(e: Node2D, seconds: float) -> float:
	var from := e.global_position
	await get_tree().create_timer(seconds).timeout
	return e.global_position.distance_to(from) / seconds


func _ready() -> void:
	var player: Player = PLAYER.instantiate()
	add_child(player)
	player.capture.set_invulnerable(999.0)
	var chaser: Enemy = CHASER.instantiate()
	chaser.position = Vector2(100, 0)
	add_child(chaser)
	var drone: Enemy = DRONE.instantiate()
	drone.position = Vector2(0, -150)
	add_child(drone)
	await get_tree().create_timer(0.6).timeout
	var normal := await _speed(chaser, 0.6)

	player.state_machine.change_to(&"Dance")
	await get_tree().create_timer(0.2).timeout
	var slow := await _speed(chaser, 0.6)
	_log(slow < normal * 0.35, "chaser much slower while dancing (%.1f -> %.1f px/s)" % [normal, slow])
	_log(chaser.time_scale < 0.5 and drone.time_scale < 0.5, "all enemies slowed (chaser %.2f, drone %.2f)" % [chaser.time_scale, drone.time_scale])
	_log(chaser.animation.sprite.modulate.is_equal_approx(Color.WHITE), "slowed enemies keep their normal colors")

	player.state_machine.change_to(&"Idle")
	await get_tree().create_timer(0.3).timeout
	var back := await _speed(chaser, 0.6)
	_log(back > normal * 0.8 and is_equal_approx(chaser.time_scale, 1.0), "normal again after the dance (%.1f px/s)" % back)
	_log(chaser.animation.sprite.modulate.is_equal_approx(Color.WHITE), "tint gone")
	print("[DANCE SLOW TEST] DONE")
