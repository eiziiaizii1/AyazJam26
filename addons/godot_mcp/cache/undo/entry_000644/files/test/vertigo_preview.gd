extends Node
## Loads level_1, spins the wheel onto Vertigo, for screenshots.

func _ready() -> void:
	var level: Node = load("res://level_1.tscn").instantiate()
	add_child(level)
	await get_tree().create_timer(0.5).timeout
	var player: Player = level.get_node("Player")
	player.capture.set_invulnerable(999.0)
	var wheel := get_tree().get_first_node_in_group(&"debuff_wheel")
	var pool := player.debuffs.get_all()
	var vertigo: Debuff = player.debuffs.get_node("Vertigo")
	wheel.set(&"spin_time", 1.0)
	wheel.set(&"message_time", 2.5)
	get_tree().paused = true
	await wheel.call(&"spin", pool, vertigo)
	get_tree().paused = false
	vertigo.apply(player)
