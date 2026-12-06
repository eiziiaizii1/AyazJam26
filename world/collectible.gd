class_name Collectible
extends Area2D
## Something to pick up. When a body in `collector_group` touches it, calls
## `collect(self)` on that body (Player has it), emits `collected`, then disappears.
## Look and size are set in the scene: edit the Sprite2D and CollisionShape2D children.
## launch_to(target): pops out big, hangs in the air for a moment so you can see what it
## is, then flies in an arc to the target leaving a trail, and is picked up on landing.

signal collected(by: Node2D)

@export var collector_group: StringName = &"player"
## Up-down float of the sprite (pixels). 0 = no float.
@export var bob_height: float = 1.5
@export var bob_speed: float = 3.0

@export_group("Launch")
## How much bigger it is while showing off and flying (1 = normal size).
@export var show_scale: float = 2.0
## Pops up out of the door this many pixels before flying.
@export var pop_height: float = 14.0
## Time to pop out (seconds).
@export var pop_time: float = 0.25
## Time it hangs in the air so you can see it (seconds).
@export var hang_time: float = 0.35
## Time of the flight to the target (seconds).
@export var flight_time: float = 0.55
## Height of the flight arc (pixels).
@export var arc_height: float = 24.0
## Fading copies left behind while flying. 0 = no trail.
@export var trail_every: float = 0.1
@export var trail_color: Color = Color(0.6, 0.85, 1.0, 0.25)
## How long each trail copy takes to fade (seconds).
@export var trail_fade: float = 0.15

enum Phase { IDLE, POP, HANG, FLY }

var _time: float = 0.0
var _taken: bool = false
var _sprite_y: float = 0.0
var _sprite_scale: Vector2 = Vector2.ONE
var _phase: Phase = Phase.IDLE
var _phase_t: float = 0.0
var _fly_target: Node2D
var _fly_from: Vector2
var _trail_left: float = 0.0

@onready var sprite: Node2D = get_node_or_null(^"Sprite2D")


func _ready() -> void:
	if sprite:
		_sprite_y = sprite.position.y
		_sprite_scale = sprite.scale
	body_entered.connect(_on_body_entered)
	VFX.dna_attach_glow(self)


## Pop out, hang for a moment, then fly to `target` (following it if it moves).
func launch_to(target: Node2D) -> void:
	_fly_target = target
	_phase = Phase.POP
	_phase_t = 0.0


func _process(delta: float) -> void:
	if _phase != Phase.IDLE and not _taken:
		_update_launch(delta)
		return
	if sprite == null or bob_height == 0.0:
		return
	_time += delta
	sprite.position.y = _sprite_y + sin(_time * bob_speed) * bob_height


func _update_launch(delta: float) -> void:
	if not is_instance_valid(_fly_target):
		_phase = Phase.IDLE
		return
	_phase_t += delta
	match _phase:
		Phase.POP:
			var k := minf(_phase_t / maxf(pop_time, 0.01), 1.0)
			_set_look(ease(k, 0.4) * show_scale, -ease(k, 0.4) * pop_height)
			if k >= 1.0:
				_next(Phase.HANG)
		Phase.HANG:
			_set_look(show_scale + sin(_phase_t * 12.0) * 0.1, -pop_height + sin(_phase_t * 6.0) * 1.5)
			if _phase_t >= hang_time:
				_fly_from = global_position + Vector2(0, -pop_height)
				global_position = _fly_from
				_set_look(show_scale, 0.0)
				_next(Phase.FLY)
		Phase.FLY:
			var k := minf(_phase_t / maxf(flight_time, 0.05), 1.0)
			global_position = _fly_from.lerp(_fly_target.global_position, ease(k, -1.8))
			_set_look(lerpf(show_scale, 1.0, k), -sin(k * PI) * arc_height)
			_trail(delta)
			if k >= 1.0:
				_pick_up(_fly_target)


func _next(phase: Phase) -> void:
	_phase = phase
	_phase_t = 0.0


func _set_look(size: float, lift: float) -> void:
	if sprite == null:
		return
	sprite.scale = _sprite_scale * maxf(size, 0.01)
	sprite.position.y = _sprite_y + lift


func _trail(delta: float) -> void:
	var s := sprite as Sprite2D
	if trail_every <= 0.0 or s == null or s.texture == null:
		return
	_trail_left -= delta
	if _trail_left > 0.0:
		return
	_trail_left = trail_every
	var ghost := Sprite2D.new()
	ghost.texture = s.texture
	ghost.texture_filter = s.texture_filter
	ghost.top_level = true
	ghost.global_position = s.global_position
	ghost.global_scale = s.global_scale
	ghost.modulate = trail_color
	get_parent().add_child(ghost)
	var tween := ghost.create_tween()
	tween.tween_property(ghost, "modulate:a", 0.0, trail_fade)
	tween.tween_callback(ghost.queue_free)


func _on_body_entered(body: Node2D) -> void:
	if _phase != Phase.IDLE:
		return  # still on its way: only counts when it lands
	_pick_up(body)


func _pick_up(body: Node2D) -> void:
	if _taken or not body.is_in_group(collector_group):
		return
	_taken = true
	set_deferred(&"monitoring", false)
	if body.has_method(&"collect"):
		body.call(&"collect", self)
	collected.emit(body)
	VFX.dna_picked(global_position)
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(1.8, 1.8), 0.15)
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.15)
	tween.tween_callback(queue_free)
