extends Node2D
## Fires the effects one after another next to the player, for screenshots.

const PLAYER := preload("res://player/player.tscn")
const CHASER := preload("res://enemies/chaser/chaser.tscn")
const HONEY := preload("res://world/honey.tscn")
const KOYUN := preload("res://animals/koyun.tscn")
const DNA := preload("res://world/collectible.tscn")
const WHEEL := preload("res://ui/debuff_wheel/debuff_wheel.tscn")

var player: Player


func _ready() -> void:
	player = PLAYER.instantiate()
	add_child(player)
	var cam := Camera2D.new()
	cam.zoom = Vector2(5, 5)
	player.add_child(cam)
	var honey := HONEY.instantiate()
	honey.position = Vector2(-40, 15)
	honey.set(&"step_pull", 0.0)
	add_child(honey)
	var koyun: Node2D = KOYUN.instantiate()
	koyun.position = Vector2(40, -15)
	add_child(koyun)
	var dna: Node2D = DNA.instantiate()
	dna.position = Vector2(-35, -20)
	add_child(dna)
	var chaser: Enemy = CHASER.instantiate()
	chaser.position = Vector2(60, 25)
	add_child(chaser)
	await get_tree().create_timer(0.5).timeout
	print("VFX STEP push+alert+note")
	VFX.player_push(player.global_position)
	VFX.enemy_alert(chaser)
	VFX.enemy_pushed(chaser.animation.sprite)
	koyun.call(&"make_sound")
	VFX.door_opened(Vector2(-10, -25))
	VFX.debuff_received(player.global_position, Color(0.8, 0.4, 1.0))
	VFX.leaper_land(Vector2(30, 20))
	for i in 6:
		VFX.drone_trail_puff(Vector2(-60 + i * 5, 0), Vector2.RIGHT)
	VFX.drone_crash(Vector2(-25, 0))
	VFX.dust(player.global_position + Vector2(0, 7), 6, 14.0)
	await get_tree().create_timer(4.0).timeout
	print("VFX STEP caught")
	VFX.player_caught(player.global_position)
	await get_tree().create_timer(2.0).timeout
	var wheel := WHEEL.instantiate()
	add_child(wheel)
	var pool := player.debuffs.get_children().filter(func(c): return c is Debuff)
	wheel.set(&"spin_time", 0.6)
	wheel.call(&"spin", pool, pool[1])
	print("VFX STEP wheel")
