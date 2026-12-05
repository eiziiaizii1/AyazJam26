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


## Shared by Idle and Run: start dancing when 0 is pressed.
func try_dance() -> bool:
	if not player.input.is_dance_just_pressed():
		return false
	machine.change_to(&"Dance")
	return true


## Shared by Idle and Run: dash toward the held direction (or facing if none).
func try_dash() -> bool:
	if not player.input.is_dash_just_pressed():
		return false
	var direction := player.input.get_direction()
	if direction == Vector2.ZERO:
		direction = player.movement.facing
	if not player.dash.try_start(direction):
		return false
	machine.change_to(&"Dash")
	return true
