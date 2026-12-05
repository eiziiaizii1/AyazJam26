@tool
class_name Door
extends StaticBody2D
## A door/gate obstacle. Closed: blocks. Open: shows the open frame and lets you through.
## Tick `open` in the Inspector to try it in the editor; call open_door()/close_door() in game.
## Look: Sprite2D (frame 0 = closed, frame 1 = open). Blocking shape: CollisionShape2D.

signal opened
signal closed

@export var open: bool = false:
	set(value):
		open = value
		_apply()


func _ready() -> void:
	_apply()


func open_door() -> void:
	if open:
		return
	open = true
	opened.emit()


func close_door() -> void:
	if not open:
		return
	open = false
	closed.emit()


func _apply() -> void:
	if not is_inside_tree():
		return
	var sprite := get_node_or_null(^"Sprite2D") as Sprite2D
	if sprite:
		sprite.frame = 1 if open else 0
	for child in get_children():
		if child is CollisionShape2D or child is CollisionPolygon2D:
			child.set_deferred(&"disabled", open)
