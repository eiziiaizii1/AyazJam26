extends Node2D
## Fires the burst effects over and over next to the player, for screenshots.

const PLAYER := preload("res://player/player.tscn")
const CHASER := preload("res://enemies/chaser/chaser.tscn")
const KOYUN := preload("res://animals/koyun.tscn")

var player: Player


func _ready() -> void:
	player = PLAYER.instantiate()
	add_child(player)
	player.capture.set_invulnerable(999.0)
	var cam := Camera2D.new()
	cam.zoom = Vector2(5, 5)
	player.add_child(cam)
	var koyun: Node2D = KOYUN.instantiate()
	koyun.position = Vector2(45, -20)
	add_child(koyun)
	var chaser: Enemy = CHASER.instantiate()
	chaser.position = Vector2(80, 30)
	chaser.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(chaser)
	while true:
		await get_tree().create_timer(0.3).timeout
		VFX.player_push(player.global_position)
		VFX.enemy_alert(chaser)
		VFX.enemy_pushed(chaser.animation.sprite)
		VFX.animal_sound(koyun)
		VFX.door_opened(Vector2(-45, -25))
		VFX.debuff_received(Vector2(-50, 25), Color(0.8, 0.4, 1.0))
		VFX.leaper_land(Vector2(35, 25))
		for i in 8:
			VFX.drone_trail_puff(Vector2(-95 + i * 5, 0), Vector2.RIGHT)
		VFX.drone_crash(Vector2(-55, 0))
		VFX.hallucination_gone(Vector2(15, -30))
		VFX.dust(player.global_position + Vector2(0, 7), 6, 14.0)
		await get_tree().create_timer(0.13).timeout
