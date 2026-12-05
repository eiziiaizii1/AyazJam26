extends Node2D
## Automated check for the honey puddle. Results: res://test/honey_test_result.txt

const PLAYER := preload("res://player/player.tscn")
const HONEY := preload("res://world/honey.tscn")
const RESULT := "res://test/honey_test_result.txt"


func _ready() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(RESULT))
	var player: Player = PLAYER.instantiate()
	add_child(player)
	var honey: Honey = HONEY.instantiate()
	add_child(honey)
	honey.global_position = Vector2(200, 0)
	await _frames(3)
	var base := player.movement.get_max_speed()

	player.global_position = honey.global_position
	await _physics(4)
	var on := player.movement.get_max_speed()
	_check("slower on honey (%.0f -> %.0f)" % [base, on], is_equal_approx(on, base * honey.slow))
	_check("sticky: slow start, quick stop (accel %.0f, friction %.0f)" % [player.movement.get_acceleration(), player.movement.get_friction()],
		player.movement.get_acceleration() < player.movement.acceleration and player.movement.get_friction() > player.movement.friction)
	# Walk on it: speed should wobble (feet pulling free).
	Input.action_press(&"move_right")
	var lo := 999.0
	var hi := 0.0
	for i in 40:
		await get_tree().physics_frame
		var s := player.movement.get_max_speed()
		lo = minf(lo, s)
		hi = maxf(hi, s)
	Input.action_release(&"move_right")
	_check("sticky steps wobble (%.0f..%.0f)" % [lo, hi], hi - lo > 10.0 and hi < base)

	player.global_position = Vector2.ZERO
	await _physics(4)
	_check("still slow right after leaving", player.movement.get_max_speed() < base)
	await get_tree().create_timer(honey.linger + 0.2).timeout
	_check("normal speed after linger", is_equal_approx(player.movement.get_max_speed(), base))
	_check("grip back to normal", is_equal_approx(player.movement.get_acceleration(), player.movement.acceleration))
	get_tree().quit()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _physics(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _check(label: String, ok: bool) -> void:
	var line := "%s: %s" % ["PASS" if ok else "FAIL", label]
	print("[HONEY TEST] " + line)
	var f := FileAccess.open(RESULT, FileAccess.READ_WRITE)
	if f == null:
		f = FileAccess.open(RESULT, FileAccess.WRITE)
	f.seek_end()
	f.store_line(line)
	f.close()
