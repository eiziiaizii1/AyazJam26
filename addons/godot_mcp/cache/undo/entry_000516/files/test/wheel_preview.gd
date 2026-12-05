extends Node2D
## Shows the debuff wheel with all slices, for screenshots.

const PLAYER := preload("res://player/player.tscn")
const WHEEL := preload("res://ui/debuff_wheel/debuff_wheel.tscn")


func _ready() -> void:
	var player: Player = PLAYER.instantiate()
	add_child(player)
	var wheel := WHEEL.instantiate()
	add_child(wheel)
	await get_tree().process_frame
	var pool := player.debuffs.get_children().filter(func(c): return c is Debuff)
	wheel.set(&"spin_time", 4.0)
	wheel.set(&"message_time", 20.0)
	wheel.call(&"spin", pool, pool[3])
