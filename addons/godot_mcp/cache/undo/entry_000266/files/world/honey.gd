class_name Honey
extends Area2D
## Honey puddle: the player walks slower while on it, and for a short moment after leaving.
## Several puddles share one slowdown, so overlapping puddles don't stack.

const KEY := &"honey"
const COUNT_META := &"honey_count"

## Speed while on honey (0.45 = 45% of normal speed).
@export_range(0.05, 1.0) var slow: float = 0.45
## How long the slowdown lasts after stepping off (seconds).
@export var linger: float = 0.6


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	var player := body as Player
	if player == null:
		return
	player.set_meta(COUNT_META, int(player.get_meta(COUNT_META, 0)) + 1)
	player.movement.set_speed_multiplier(KEY, slow)


func _on_body_exited(body: Node2D) -> void:
	var player := body as Player
	if player == null:
		return
	var count := maxi(int(player.get_meta(COUNT_META, 0)) - 1, 0)
	player.set_meta(COUNT_META, count)
	if count > 0:
		return
	await get_tree().create_timer(linger).timeout
	# Still off every puddle after the linger time? Then speed back to normal.
	if is_instance_valid(player) and int(player.get_meta(COUNT_META, 0)) == 0:
		player.movement.remove_speed_multiplier(KEY)
