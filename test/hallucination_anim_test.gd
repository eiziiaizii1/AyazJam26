extends Node2D
## Fake (Şizofren) enemies play their walk animation like real ones.
## Results: res://test/hallucination_anim_test_result.txt

const PLAYER := preload("res://player/player.tscn")
const FAKE_CHASER := preload("res://enemies/hallucination/hallucination_chaser.tscn")
const CHASER := preload("res://enemies/chaser/chaser.tscn")
const RESULT := "res://test/hallucination_anim_test_result.txt"


func _ready() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(RESULT))
	var player: Player = PLAYER.instantiate()
	add_child(player)
	var fake: Enemy = FAKE_CHASER.instantiate()
	fake.position = Vector2(150, 0)
	add_child(fake)
	var real: Enemy = CHASER.instantiate()
	real.position = Vector2(-60, 0)
	add_child(real)
	var fake_frames := {}
	var real_frames := {}
	for i in 60:
		await get_tree().process_frame
		fake_frames[fake.animation.sprite.frame] = true
		real_frames[real.animation.sprite.frame] = true
	_check("fake chaser walk animates (%s, playing %s, frames seen %s)" % [fake.animation.sprite.animation, fake.animation.sprite.is_playing(), fake_frames.keys()],
		fake.animation.sprite.animation == &"walk" and fake.animation.sprite.is_playing() and fake_frames.size() > 1)
	_check("real chaser walk still animates (frames seen %s)" % [real_frames.keys()], real_frames.size() > 1)
	get_tree().quit()


func _check(label: String, ok: bool) -> void:
	var line := "%s: %s" % ["PASS" if ok else "FAIL", label]
	print("[HALLU ANIM TEST] " + line)
	var f := FileAccess.open(RESULT, FileAccess.READ_WRITE)
	if f == null:
		f = FileAccess.open(RESULT, FileAccess.WRITE)
	f.seek_end()
	f.store_line(line)
	f.close()
