extends Node
## TEMP: loads scripts one by one and logs progress to res://test/diag.txt

const PATHS := [
	"res://test/bisect/v1.gd",
	"res://test/bisect/v2.gd",
	"res://test/bisect/v3.gd",
	"res://test/bisect/v4.gd",
	"res://state_machine/state.gd",
	"res://state_machine/state_machine.gd",
	"res://components/movement_component.gd",
	"res://components/animation_component.gd",
	"res://enemies/components/target_component.gd",
	"res://enemies/feedback/telegraph.gd",
	"res://enemies/enemy.gd",
	"res://enemies/states/enemy_state.gd",
	"res://enemies/states/chase_state.gd",
	"res://enemies/states/knockback_state.gd",
	"res://enemies/states/windup_state.gd",
	"res://enemies/states/leap_state.gd",
	"res://enemies/states/wait_state.gd",
	"res://enemies/states/dash_state.gd",
	"res://enemies/chaser/chaser.tscn",
	"res://enemies/leaper/leaper.tscn",
	"res://enemies/drone/drone.tscn",
]


func _ready() -> void:
	_log("start")
	for p in PATHS:
		_log("loading " + p)
		var r = load(p)
		_log("  -> " + ("null" if r == null else ("ok, can_instantiate=%s" % (r.can_instantiate() if r is Script else true))))
	_log("done")
	get_tree().quit()


func _log(line: String) -> void:
	var f := FileAccess.open("res://test/diag.txt", FileAccess.READ_WRITE)
	if f == null:
		f = FileAccess.open("res://test/diag.txt", FileAccess.WRITE)
	f.seek_end()
	f.store_line(line)
	f.close()
