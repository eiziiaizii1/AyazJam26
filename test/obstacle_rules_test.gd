extends Node2D
## Automated check for obstacles + pathfinding. Results: res://test/obstacle_test_result.txt

const PLAYER := preload("res://player/player.tscn")
const CHASER := preload("res://enemies/chaser/chaser.tscn")
const LEAPER := preload("res://enemies/leaper/leaper.tscn")
const DRONE := preload("res://enemies/drone/drone.tscn")
const OBSTACLE := preload("res://world/obstacle.tscn")
const RESULT := "res://test/obstacle_test_result.txt"

const WALL_POS := Vector2(40, 0)
const WALL_SIZE := Vector2(12, 80)

var player: Player
var caught_by: Node = null


func _ready() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(RESULT))
	var nav := NavBaker.new()
	var wall: Obstacle = OBSTACLE.instantiate()
	wall.position = WALL_POS
	wall.size = WALL_SIZE
	nav.add_child(wall)
	add_child(nav)
	player = PLAYER.instantiate()
	add_child(player)
	player.caught.connect(func(by): caught_by = by)
	await _frames(5)
	await _run()
	get_tree().quit()


func _run() -> void:
	# A) Player is blocked by the wall
	player.global_position = Vector2(20, 0)
	for i in 40:
		player.velocity = Vector2(150, 0)
		player.move_and_slide()
		await get_tree().physics_frame
	_check("player blocked by obstacle (x=%.1f)" % player.global_position.x, player.global_position.x < 31.0)
	player.global_position = Vector2.ZERO
	player.velocity = Vector2.ZERO

	# B) Chaser walks around the wall and catches the player
	var chaser: Enemy = CHASER.instantiate()
	chaser.position = Vector2(90, 0)
	add_child(chaser)
	var max_abs_y := 0.0
	var went_inside := false
	var wall_rect := Rect2(WALL_POS - WALL_SIZE * 0.5, WALL_SIZE)
	var t := 0.0
	while t < 8.0 and not player.capture.is_caught:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
		max_abs_y = maxf(max_abs_y, absf(chaser.global_position.y))
		if wall_rect.has_point(chaser.global_position):
			went_inside = true
	_check("chaser catches player around wall (%.1fs)" % t, player.capture.is_caught and caught_by == chaser)
	_check("chaser went around (max |y|=%.1f)" % max_abs_y, max_abs_y > WALL_SIZE.y * 0.5)
	_check("chaser never inside wall", not went_inside)
	chaser.queue_free()

	# C) Drone flies straight through the wall
	player.revive()
	caught_by = null
	var drone: Enemy = DRONE.instantiate()
	drone.position = Vector2(90, 0)
	add_child(drone)
	t = 0.0
	while t < 4.0 and caught_by == null:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_check("drone passes through wall and catches", caught_by == drone)

	# D) Leaper landing point is pushed out of obstacles
	var leaper: Enemy = LEAPER.instantiate()
	leaper.position = Vector2(-300, -300)
	add_child(leaper)
	await _frames(3)
	var landing := leaper.pathfinding.closest_walkable(WALL_POS)
	_check("leap landing snapped out of wall (%s)" % landing, not wall_rect.grow(10.0).has_point(landing))

	# E) Leaper jumps over the wall to the other side
	player.revive()
	player.global_position = Vector2(-60, 0)
	leaper.global_position = Vector2(80, 0)
	leaper.aim_point = Vector2(0, 0)
	leaper.state_machine.change_to(&"Leap")
	await get_tree().create_timer(0.7).timeout
	_check("leaper jumped over wall (x=%.1f)" % leaper.global_position.x, leaper.global_position.x < wall_rect.position.x)
	_check("leaper collision restored after landing", leaper.collision_mask == 17 and leaper.collision_layer == 8)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _check(label: String, ok: bool) -> void:
	var line := "%s: %s" % ["PASS" if ok else "FAIL", label]
	print("[OBSTACLE TEST] " + line)
	var f := FileAccess.open(RESULT, FileAccess.READ_WRITE)
	if f == null:
		f = FileAccess.open(RESULT, FileAccess.WRITE)
	f.seek_end()
	f.store_line(line)
	f.close()
