extends Node2D
## Automated check for the player dash. Results: res://test/dash_test_result.txt

const PLAYER := preload("res://player/player.tscn")
const OBSTACLE := preload("res://world/obstacle.tscn")
const RESULT := "res://test/dash_test_result.txt"

var player: Player


func _ready() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(RESULT))
	player = PLAYER.instantiate()
	add_child(player)
	await _frames(3)
	await _run()
	get_tree().quit()


func _run() -> void:
	# A) Dash with no key held goes the way the player faces
	player.movement.face(Vector2.RIGHT)
	var start := player.global_position
	await _press(&"dash")
	await _frames(2)
	_check("enters Dash state", player.state_machine.get_current_name() == &"Dash")
	_check("invulnerable while dashing", player.capture.is_invulnerable())
	var tint := player.animation.sprite.self_modulate
	_check("tinted while dashing (%s)" % tint, tint.r < 0.9)
	await get_tree().create_timer(0.3).timeout
	var moved := player.global_position - start
	_check("dashed right (%.1f px)" % moved.x, moved.x > 30.0 and absf(moved.y) < 1.0)
	_check("back to Idle after dash", player.state_machine.get_current_name() == &"Idle")
	_check("tint back to normal", player.animation.sprite.self_modulate.is_equal_approx(Color.WHITE))

	# B) Cooldown blocks a second dash
	await _press(&"dash")
	await _frames(3)
	_check("cooldown blocks dash", player.state_machine.get_current_name() != &"Dash")
	await get_tree().create_timer(1.2).timeout
	_check("ready again after cooldown", player.dash.is_ready())

	# C) Diagonal dash toward the held keys
	Input.action_press(&"move_left")
	Input.action_press(&"move_up")
	await _frames(2)
	start = player.global_position
	await _press(&"dash")
	await get_tree().create_timer(0.2).timeout
	Input.action_release(&"move_left")
	Input.action_release(&"move_up")
	moved = player.global_position - start
	_check("diagonal dash up-left (%s)" % moved, moved.x < -15.0 and moved.y < -15.0)
	await get_tree().create_timer(1.3).timeout

	# D) Obstacles still block a dash
	var wall: Obstacle = OBSTACLE.instantiate()
	wall.position = player.global_position + Vector2(35, 0)
	wall.size = Vector2(12, 80)
	add_child(wall)
	await _frames(2)
	start = player.global_position
	player.movement.face(Vector2.RIGHT)
	await _press(&"dash")
	await get_tree().create_timer(0.3).timeout
	moved = player.global_position - start
	_check("wall stops dash (%.1f px)" % moved.x, moved.x < 26.0)


func _press(action: StringName) -> void:
	Input.action_press(action)
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release(action)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _check(label: String, ok: bool) -> void:
	var line := "%s: %s" % ["PASS" if ok else "FAIL", label]
	print("[DASH TEST] " + line)
	var f := FileAccess.open(RESULT, FileAccess.READ_WRITE)
	if f == null:
		f = FileAccess.open(RESULT, FileAccess.WRITE)
	f.seek_end()
	f.store_line(line)
	f.close()
