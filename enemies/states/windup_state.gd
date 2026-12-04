extends EnemyState
## Stands still and aims at the target, showing a warning line, then goes to `next_state`.
## Stops tracking `lock_time` seconds before the end so the player can dodge.

@export var duration: float = 0.6
@export var lock_time: float = 0.15
@export var animation_name: StringName = &"windup"
@export var next_state: StringName = &"Leap"
## 0 = no limit. Otherwise the aim point is pulled in to this distance.
@export var max_distance: float = 0.0
## 0 = line ends at the aim point. Otherwise a fixed-length line in that direction.
@export var line_length: float = 0.0
## Size of the circle drawn at the aim point (e.g. the Leaper's landing/catch area).
@export var marker_radius: float = 5.0
@export var telegraph_color: Color = Color(1.0, 0.9, 0.2, 0.8)
@export var blink: bool = false
## Move the aim point to the closest walkable spot (so a jump never lands inside an obstacle).
@export var snap_to_navigation: bool = false

var _time_left: float = 0.0


func enter(_previous: StringName) -> void:
	_time_left = duration
	enemy.movement.stop()
	_aim()
	enemy.animation.play(animation_name, enemy.movement.facing)


func exit() -> void:
	if enemy.telegraph:
		enemy.telegraph.hide_line()
	enemy.animation.sprite.modulate = Color.WHITE


func physics_update(delta: float) -> void:
	_time_left -= delta
	if _time_left > lock_time:
		_aim()
	if enemy.telegraph:
		enemy.telegraph.show_line(enemy.aim_point, telegraph_color, line_length, marker_radius)
	if blink:
		var on := fmod(_time_left, 0.2) > 0.1
		enemy.animation.sprite.modulate = Color(1, 1, 1, 1.0 if on else 0.35)
	if _time_left <= 0.0:
		machine.change_to(next_state)


func _aim() -> void:
	var origin := enemy.global_position
	var point := enemy.target.get_target_position()
	if max_distance > 0.0 and origin.distance_to(point) > max_distance:
		point = origin + origin.direction_to(point) * max_distance
	if snap_to_navigation and enemy.pathfinding:
		point = enemy.pathfinding.closest_walkable(point)
	enemy.aim_point = point
	var dir := origin.direction_to(point)
	if not dir.is_zero_approx():
		enemy.movement.facing = dir
