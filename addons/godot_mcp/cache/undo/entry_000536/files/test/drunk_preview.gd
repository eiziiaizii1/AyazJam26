extends Node
## Loads level_1 and gives the player Sarhoş, for a screenshot.

func _ready() -> void:
	var level: Node = load("res://level_1.tscn").instantiate()
	add_child(level)
	await get_tree().create_timer(0.8).timeout
	print("ZOOM ", level.get_node("Player/Camera2D").zoom)
	var player: Player = level.get_node("Player")
	for d in player.debuffs.get_children():
		if d is Debuff and d.get_script().resource_path.ends_with("drunk_debuff.gd"):
			d.apply(player)
