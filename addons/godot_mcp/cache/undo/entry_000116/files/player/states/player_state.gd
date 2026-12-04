class_name PlayerState
extends State
## Base for player states. Gives typed access to the Player and shared helpers.

var player: Player:
	get:
		return actor as Player


## Shared by Idle and Run: push if the button was pressed and PushComponent allows it.
func try_push() -> bool:
	if not player.input.is_push_just_pressed():
		return false
	if not player.push.try_push(player.movement.facing):
		return false
	machine.change_to(&"Push")
	return true
