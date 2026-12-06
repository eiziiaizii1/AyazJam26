extends Debuff
## Topal: always pulls to one side, and limps/staggers while walking.
## The side (left or right of where you walk) is picked randomly once per run,
## so one game it pulls left, another game right. The hint text says which.

enum PullSide { RANDOM, LEFT, RIGHT }

@export var side_mode: PullSide = PullSide.RANDOM
## How hard it pulls to the side.
@export var veer_degrees: float = 35.0

@export_group("Limp")
## Limp steps per second while walking.
@export var step_rate: float = 2.6
## Speed lost on the bad leg (0 = none, 1 = full stop).
@export_range(0.0, 1.0) var limp_slowdown: float = 0.55
## Extra left-right wobble on the walking direction.
@export var wobble_degrees: float = 12.0
## How far the sprite leans/rocks.
@export var tilt_degrees: float = 14.0
## Small hop on each step, in pixels.
@export var bob_height: float = 1.5

func _init() -> void:
	# Default sound for this debuff (can be changed in the Inspector, Sound group).
	apply_sound = preload("res://sfx/Topal (trimmed).mp3")
	loop_apply_sound = true


## -1 = pulls left, +1 = pulls right (relative to the walking direction).
var side: float = 1.0
var _phase: float = 0.0
var _moving: bool = false


func _ready() -> void:
	super()
	match side_mode:
		PullSide.LEFT:
			side = -1.0
		PullSide.RIGHT:
			side = 1.0
		_:
			side = [-1.0, 1.0].pick_random()
	hint = "Hep %s çekiyorsun ve topallıyorsun." % ("sola" if side < 0.0 else "sağa")


func _on_apply() -> void:
	_phase = 0.0
	player.input.add_direction_modifier(id, _modify_direction)


func _on_remove() -> void:
	player.input.remove_direction_modifier(id)
	player.movement.remove_speed_multiplier(id)
	var sprite := player.animation.sprite
	sprite.rotation = 0.0
	sprite.offset = Vector2.ZERO


func _modify_direction(dir: Vector2) -> Vector2:
	var wobble := sin(_phase) * deg_to_rad(wobble_degrees)
	return dir.rotated(side * deg_to_rad(veer_degrees) + wobble)


func _process(delta: float) -> void:
	var sprite := player.animation.sprite
	_moving = player.velocity.length() > 5.0 and player.state_machine.get_current_name() == &"Run"
	if not _moving:
		player.movement.remove_speed_multiplier(id)
		sprite.rotation = lerpf(sprite.rotation, 0.0, clampf(10.0 * delta, 0.0, 1.0))
		sprite.offset = sprite.offset.lerp(Vector2.ZERO, clampf(10.0 * delta, 0.0, 1.0))
		return
	var was_up := sin(_phase) > 0.0
	_phase = fmod(_phase + TAU * step_rate * delta, TAU)
	if was_up and sin(_phase) <= 0.0:  # the bad leg lands: little dust puff
		VFX.lame_step(player.global_position + Vector2(side * 3.0, 7))
	var step := sin(_phase)
	# Bad leg is the positive half of the cycle: slower, and the body drops toward that side.
	var bad := maxf(step, 0.0)
	player.movement.set_speed_multiplier(id, 1.0 - limp_slowdown * bad * bad)
	var tilt := deg_to_rad(tilt_degrees)
	sprite.rotation = side * tilt * 0.4 + step * tilt * 0.6
	sprite.offset = Vector2(0.0, -absf(step) * bob_height)
