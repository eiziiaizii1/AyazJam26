extends Node2D
## TEMP visual check: the 4 obstacle prefabs, and drones frozen mid-dash in 4 directions.

const OBSTACLES := ["kaya", "sandik_tahta", "sandik_metal", "cit"]
const DRONE := preload("res://enemies/drone/drone.tscn")


func _ready() -> void:
	var cam := Camera2D.new()
	cam.zoom = Vector2(4, 4)
	add_child(cam)
	for i in OBSTACLES.size():
		var o: Node2D = load("res://world/obstacles/%s.tscn" % OBSTACLES[i]).instantiate()
		o.position = Vector2(-75 + i * 50, -35)
		add_child(o)
	var dirs := [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]
	for i in dirs.size():
		var d: Enemy = DRONE.instantiate()
		d.position = Vector2(-75 + i * 50, 25)
		add_child(d)
		d.get_node("StateMachine/Dash").set(&"speed", 0.0)
		d.get_node("StateMachine/Dash").set(&"lifetime", 999.0)
		_start_dash.call_deferred(d, dirs[i])


func _start_dash(d: Enemy, dir: Vector2) -> void:
	d.aim_point = d.global_position + dir * 50.0
	d.state_machine.change_to(&"Dash")
