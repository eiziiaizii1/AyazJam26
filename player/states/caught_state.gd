extends PlayerState
## Terminal state: no input, no movement. Leave it with Player.revive().


func enter(_previous: StringName) -> void:
	player.movement.stop()
	player.input.enabled = false
	player.animation.play(&"caught", player.movement.facing)


func exit() -> void:
	player.input.enabled = true
