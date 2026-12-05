class_name Honey
extends Area2D
## Honey puddle. On it the player is slow and feels sticky:
## - slow to get moving, stops fast (grip),
## - speed pulses like pulling your feet off the honey each step,
## - stepping off yanks you back a bit, then you leave sticky drops for a moment.
## Several puddles share one effect, so overlapping puddles don't stack.

const KEY := &"honey"
const COUNT_META := &"honey_count"
const LEAVE_META := &"honey_left_ms"

## Speed while on honey (0.45 = 45% of normal speed).
@export_range(0.05, 1.0) var slow: float = 0.45
## How long the effect lasts after stepping off (seconds).
@export var linger: float = 0.6

@export_group("Sticky feel")
## How fast you speed up on honey (lower = slower start).
@export var accel_multiplier: float = 0.25
## How fast you stop on honey (higher = stops sooner).
@export var friction_multiplier: float = 2.5
## Speed wobble per step (0 = off). Like pulling your feet free each step.
@export_range(0.0, 0.9) var step_pull: float = 0.5
## Steps per second.
@export var step_rate: float = 3.0
## Speed kept when stepping off (0.35 = keeps 35%, feels like it holds you back).
@export_range(0.0, 1.0) var exit_tug: float = 0.35
## Sticky drops left behind after stepping off.
@export var drop_color: Color = Color(1.0, 0.7, 0.15, 0.85)
@export var drop_every: float = 0.1

var _players: Array[Player] = []
var _time: float = 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _physics_process(delta: float) -> void:
	if _players.is_empty():
		return
	_time += delta
	for player in _players:
		var moving := player.velocity.length() > 5.0
		var wobble := 1.0 + step_pull * sin(_time * step_rate * TAU) if moving else 1.0
		player.movement.set_speed_multiplier(KEY, slow * wobble)


func _on_body_entered(body: Node2D) -> void:
	var player := body as Player
	if player == null:
		return
	_players.append(player)
	player.set_meta(COUNT_META, int(player.get_meta(COUNT_META, 0)) + 1)
	player.movement.set_speed_multiplier(KEY, slow)
	player.movement.set_grip(KEY, accel_multiplier, friction_multiplier)


func _on_body_exited(body: Node2D) -> void:
	var player := body as Player
	if player == null:
		return
	_players.erase(player)
	var count := maxi(int(player.get_meta(COUNT_META, 0)) - 1, 0)
	player.set_meta(COUNT_META, count)
	if count > 0:
		return
	# Tug back: the honey holds on to you for a moment.
	player.velocity *= exit_tug
	player.movement.set_speed_multiplier(KEY, slow)
	var left_ms := Time.get_ticks_msec()
	player.set_meta(LEAVE_META, left_ms)
	_leave_drops(player, left_ms)
	await get_tree().create_timer(linger).timeout
	# Still off every puddle after the linger time? Then back to normal.
	if is_instance_valid(player) and int(player.get_meta(COUNT_META, 0)) == 0 \
			and player.get_meta(LEAVE_META, 0) == left_ms:
		player.movement.remove_speed_multiplier(KEY)
		player.movement.remove_grip(KEY)


## Leaves small fading honey drops at the player's feet while the effect lingers.
func _leave_drops(player: Player, left_ms: int) -> void:
	var t := 0.0
	while t < linger:
		if not is_instance_valid(player) or player.get_meta(LEAVE_META, 0) != left_ms \
				or int(player.get_meta(COUNT_META, 0)) > 0:
			return
		if player.velocity.length() > 5.0:
			_spawn_drop(player.global_position + Vector2(0, 6))
		await get_tree().create_timer(drop_every).timeout
		t += drop_every


func _spawn_drop(pos: Vector2) -> void:
	var drop := Polygon2D.new()
	var r := randf_range(1.2, 2.2)
	var points := PackedVector2Array()
	for i in 6:
		points.append(Vector2.RIGHT.rotated(TAU * i / 6.0) * r)
	drop.polygon = points
	drop.color = drop_color
	drop.z_index = -1
	drop.top_level = true
	add_child(drop)
	drop.global_position = pos
	var tween := drop.create_tween()
	tween.tween_interval(0.4)
	tween.tween_property(drop, "modulate:a", 0.0, 0.5)
	tween.tween_callback(drop.queue_free)
