extends EnemyState
## Waits in place until the target comes within `detect_range`, then switches to
## `next_state` (Chase, Charge...). Used as the first state so enemies don't all
## come at you the moment the level starts.

## How close the target must get before this enemy notices it (pixels).
@export var detect_range: float = 90.0
@export var next_state: StringName = &"Chase"
@export var animation_name: StringName = &"idle"


func enter(_previous: StringName) -> void:
	enemy.movement.stop()
	enemy.animation.play(animation_name, enemy.movement.facing)


func physics_update(_delta: float) -> void:
	if enemy.target.distance_to_target() <= detect_range:
		enemy.alerted = true
		machine.change_to(next_state)
