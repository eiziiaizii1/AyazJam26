extends Node2D
## Shows the debuff wheel with all slices, then with only one, for screenshots.

const PLAYER := preload("res://player/player.tscn")
const WHEEL := preload("res://ui/debuff_wheel/debuff_wheel.tscn")


func _ready() -> void:
	var player: Player = PLAYER.instantiate()
	add_child(player)
	var wheel := WHEEL.instantiate()
	add_child(wheel)
	await get_tree().process_frame
	var pool := player.debuffs.get_children().filter(func(c): return c is Debuff)
	print("WHEEL_POOL ", pool.size())
	wheel.set(&"spin_time", 3.0)
	wheel.set(&"message_time", 1.0)
	wheel.call(&"spin", pool, pool[0])
	await get_tree().create_timer(4.6).timeout
	wheel.set(&"spin_time", 3.0)
	wheel.call(&"spin", [pool[2]], pool[2])
