extends Node2D
## Checks that sounds play at the right moments. Results: res://test/sound_test_result.txt

const PLAYER := preload("res://player/player.tscn")
const FOK := preload("res://animals/fok.tscn")
const KOYUN := preload("res://animals/koyun.tscn")
const DOMUZ := preload("res://animals/domuz.tscn")
const CHASER := preload("res://enemies/chaser/chaser.tscn")
const LEAPER := preload("res://enemies/leaper/leaper.tscn")
const RESULT := "res://test/sound_test_result.txt"


func _ready() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(RESULT))
	var player: Player = PLAYER.instantiate()
	add_child(player)

	# Animals
	var fok: Animal = FOK.instantiate()
	fok.position = Vector2(-300, 0)
	add_child(fok)
	var koyun: Animal = KOYUN.instantiate()
	add_child(koyun)
	var domuz: Animal = DOMUZ.instantiate()
	add_child(domuz)
	await _frames(3)
	_check("animal sounds set (fok %s, koyun %s, domuz %s)" % [fok.sounds.size(), koyun.sounds.size(), domuz.sounds.size()],
		fok.sounds.size() == 1 and koyun.sounds.size() == 1 and domuz.sounds.size() == 1)
	var slap_on_frame := -1
	var slap_off_frame := false
	var t := 0.0
	var was := false
	while t < 2.0:
		await get_tree().process_frame
		t += get_process_delta_time()
		var now := fok.frame_voice.playing
		if now and not was:
			if slap_on_frame == -1:
				slap_on_frame = fok.sprite.frame
			elif fok.sprite.frame != 2:
				slap_off_frame = true
		was = now
	_check("fok slap plays on the belly-slap frame (frame %d)" % slap_on_frame, slap_on_frame == 2 and not slap_off_frame)
	_check("animal voices are 2D", fok.voice is AudioStreamPlayer2D and fok.frame_voice is AudioStreamPlayer2D)

	# Footsteps
	await _frames(2)
	var steps: AudioStreamPlayer2D = player.get_node(^"WalkSound")
	Input.action_press(&"move_right")
	await _physics(5)
	_check("footsteps while walking", steps.playing)
	Input.action_release(&"move_right")
	await _physics(5)
	_check("footsteps stop when standing", not steps.playing)

	# Topal music when the debuff is received
	var lame := player.debuffs.get_debuff(&"lame")
	player.debuffs.apply(lame)
	await _frames(2)
	var lame_sound: AudioStreamPlayer2D = null
	for c in player.get_children():
		if c is AudioStreamPlayer2D and c.stream == lame.get(&"apply_sound"):
			lame_sound = c
	_check("Topal music plays when Topal is received", lame_sound != null and lame_sound.playing)
	player.debuffs.remove(&"lame")

	# Leaper jump sound
	var leaper: Enemy = LEAPER.instantiate()
	leaper.position = Vector2(0, 200)
	add_child(leaper)
	await _frames(3)
	leaper.aim_point = leaper.global_position + Vector2(40, 0)
	leaper.state_machine.change_to(&"Leap")
	await _frames(1)
	_check("leaper jump sound", (leaper.get_node(^"LeapSound") as AudioStreamPlayer2D).playing)

	# Chaser catch sound
	var chaser: Enemy = CHASER.instantiate()
	chaser.position = player.global_position + Vector2(30, 0)
	add_child(chaser)
	t = 0.0
	while not player.capture.is_caught and t < 4.0:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	await _frames(1)
	_check("chaser catch sound (caught %s)" % player.capture.is_caught, player.capture.is_caught and (chaser.get_node(^"CatchSound") as AudioStreamPlayer2D).playing)
	get_tree().quit()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _physics(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


func _check(label: String, ok: bool) -> void:
	var line := "%s: %s" % ["PASS" if ok else "FAIL", label]
	print("[SOUND TEST] " + line)
	var f := FileAccess.open(RESULT, FileAccess.READ_WRITE)
	if f == null:
		f = FileAccess.open(RESULT, FileAccess.WRITE)
	f.seek_end()
	f.store_line(line)
	f.close()
