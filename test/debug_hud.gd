extends CanvasLayer
## TEST ONLY: on-screen text for state, push cooldown and danger. R restarts the scene.

@export var player_path: NodePath = ^"../Player"

@onready var player: Player = get_node(player_path) as Player
@onready var label: Label = $Label


func _process(_delta: float) -> void:
	var push := player.push
	var push_text := "HAZIR" if push.is_ready() else "%.1f sn" % push.get_cooldown_left()
	var dash := player.dash
	var dash_text := "HAZIR" if dash.is_ready() else "%.1f sn" % dash.get_cooldown_left()
	var inherited := []
	for d in player.debuffs.get_active():
		inherited.append(d.display_name)
	label.text = "Durum: %s\nItme: %s\nDash: %s\nTehlike: %s\nMiras: %s\n\nWASD / oklar: hareket\nSpace / J: it\nShift / K: dash\nR: yeniden baslat" % [
		player.state_machine.get_current_name(),
		push_text,
		dash_text,
		"VAR" if push.is_in_danger() else "yok",
		", ".join(inherited) if not inherited.is_empty() else "yok",
	]


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key and key.pressed and not key.echo and key.keycode == KEY_R:
		get_tree().reload_current_scene()
