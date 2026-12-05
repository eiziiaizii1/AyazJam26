extends Node2D
## Automated check for animals. Results: res://test/animal_test_result.txt

const SCENES := [preload("res://animals/fok.tscn"), preload("res://animals/koyun.tscn"), preload("res://animals/domuz.tscn")]
const SOUND := preload("res://ui/jumpscare/placeholder_scare.wav")
const RESULT := "res://test/animal_test_result.txt"


func _ready() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(RESULT))
	var cam := Camera2D.new()
	cam.zoom = Vector2(4, 4)
	add_child(cam)
	var animals: Array[Animal] = []
	for i in SCENES.size():
		var a: Animal = SCENES[i].instantiate()
		a.position = Vector2(-40 + i * 40, 0)
		a.sounds = [SOUND]
		a.sound_interval = Vector2(0.3, 0.5)
		add_child(a)
		animals.append(a)
	await get_tree().process_frame
	for a in animals:
		_check("%s animating (%s)" % [a.name, a.sprite.animation], a.sprite.is_playing() and a.sprite.sprite_frames.get_frame_count(&"idle") >= 2)
	var heard := {}
	var t := 0.0
	while t < 1.5:
		await get_tree().process_frame
		t += get_process_delta_time()
		for a in animals:
			if a.voice.playing:
				heard[a.name] = true
	_check("all made a sound %s" % heard.keys(), heard.size() == 3)
	await get_tree().create_timer(1.0).timeout


func _check(label: String, ok: bool) -> void:
	var line := "%s: %s" % ["PASS" if ok else "FAIL", label]
	print("[ANIMAL TEST] " + line)
	var f := FileAccess.open(RESULT, FileAccess.READ_WRITE)
	if f == null:
		f = FileAccess.open(RESULT, FileAccess.WRITE)
	f.seek_end()
	f.store_line(line)
	f.close()
