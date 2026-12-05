extends Node2D
## Shows the debuff wheel with all slices, then with only one, for screenshots.

const PLAYER := preload("res://player/player.tscn")
const WHEEL := preload("res://ui/debuff_wheel/debuff_wheel.tscn")

var step: int = 0


func _ready() -> void:
	var player: Player = PLAYER.instantiate()
	add_child(player)
	var wheel := WHEEL.instantiate()
	add_child(wheel)
	await get_tree().process_frame
	var pool := player.debuffs.get_children().filter(func(c): return c is Debuff)
	wheel.set(&"spin_time", 0.5)
	wheel.set(&"message_time", 2.5)
	wheel.call(&"spin", pool, pool[0])
	step = 1
	await get_tree().create_timer(3.6).timeout
	wheel.call(&"spin", [pool[2]], pool[2])
	step = 2
