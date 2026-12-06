extends Node2D
## Animated background for the main menu.
## The "Parade" (Sherro running, the enemies chasing him) runs across the bottom of the
## screen, then turns around and comes back; the leaper hops now and then and the drone
## bobs in the air. Animals idle on the sides. Move/scale the nodes freely in the editor.

## Running speed of the chase (pixels per second).
@export var speed: float = 280.0
## How far past the screen edge the chase goes before turning around.
@export var edge_margin: float = 350.0
## Seconds between the leaper's hops.
@export var hop_every: float = 1.6
@export var hop_height: float = 70.0
@export var hop_time: float = 0.55
## Up-down bob of the drone (pixels).
@export var drone_bob: float = 14.0

var _dir: float = 1.0
var _time: float = 0.0
var _hop_left: float = 0.0
var _hop_t: float = -1.0
var _drone_y: float = 0.0
var _leaper_y: float = 0.0

@onready var parade: Node2D = $Parade
@onready var sherro: AnimatedSprite2D = $Parade/Sherro
@onready var leaper: AnimatedSprite2D = $Parade/Leaper
@onready var drone: AnimatedSprite2D = $Parade/Drone


func _ready() -> void:
	for s in find_children("*", "AnimatedSprite2D", true, false):
		(s as AnimatedSprite2D).play()
	_drone_y = drone.position.y
	_leaper_y = leaper.position.y
	_hop_left = hop_every
	parade.position.x = -edge_margin


func _process(delta: float) -> void:
	_time += delta
	var width := get_viewport_rect().size.x
	parade.position.x += _dir * speed * delta
	if _dir > 0.0 and parade.position.x > width + edge_margin:
		_turn(-1.0)
	elif _dir < 0.0 and parade.position.x < -edge_margin:
		_turn(1.0)
	drone.position.y = _drone_y + sin(_time * 4.0) * drone_bob
	_update_hop(delta)


## Turns the whole chase around (mirrored, so the chasers stay behind Sherro).
func _turn(dir: float) -> void:
	_dir = dir
	parade.scale.x = dir


func _update_hop(delta: float) -> void:
	if _hop_t < 0.0:
		_hop_left -= delta
		if _hop_left <= 0.0:
			_hop_t = 0.0
			leaper.play(&"leap")
		return
	_hop_t += delta
	var k := clampf(_hop_t / hop_time, 0.0, 1.0)
	leaper.position.y = _leaper_y - sin(k * PI) * hop_height
	if k >= 1.0:
		_hop_t = -1.0
		_hop_left = hop_every
		leaper.position.y = _leaper_y
		leaper.play(&"walk")
