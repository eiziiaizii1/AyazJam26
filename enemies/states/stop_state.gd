extends EnemyState
## Stands still. Entered when the target gets caught (by this enemy or another one).
## The enemy leaves it when the target is revived.

@export var animation_name: StringName = &"idle"


func enter(_previous: StringName) -> void:
	enemy.movement.stop()
	enemy.animation.sprite.position = Vector2.ZERO
	enemy.animation.play(animation_name, enemy.movement.facing)
