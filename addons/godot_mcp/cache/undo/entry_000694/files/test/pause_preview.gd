extends Node
## Loads level_1 and opens the pause menu, for a screenshot.

func _ready() -> void:
	await get_tree().process_frame
	var level: Node = load("res://level_1.tscn").instantiate()
	get_tree().root.add_child(level)
	get_tree().current_scene = level
	level.get_node("Player").capture.set_invulnerable(999.0)
	await get_tree().create_timer(0.5).timeout
	get_node("/root/PauseMenu").call(&"open")
