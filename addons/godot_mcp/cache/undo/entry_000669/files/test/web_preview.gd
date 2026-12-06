extends Node
## Loads level_1, opens the wheel and stops on Vertigo, for screenshots at 1920x1080.

func _ready() -> void:
	var level: Node = load("res://level_1.tscn").instantiate()
	add_child(level)
	await get_tree().create_timer(0.5).timeout
	var player: Player = level.get_node("Player")
	player.capture.set_invulnerable(999.0)
	VFX.player_push(player.global_position)
	await get_tree().create_timer(2.5).timeout
	var wheel := get_tree().get_first_node_in_group(&"debuff_wheel")
	var pool := player.debuffs.get_all()
	wheel.set(&"spin_time", 1.0)
	wheel.set(&"message_time", 20.0)
	get_tree().paused = true
	wheel.call(&"spin", pool, player.debuffs.get_node("Parkinson"))
