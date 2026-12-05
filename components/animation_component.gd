class_name AnimationComponent
extends Node
## Plays "<action>_<dir>" on an AnimatedSprite2D (idle_down, run_up, push_right...).
## If "<action>_left" is missing, plays "<action>_right" flipped.
## If no directional version exists, plays plain "<action>" (e.g. "caught").

@export var sprite_path: NodePath = ^"../../AnimatedSprite2D"

@onready var sprite: AnimatedSprite2D = get_node(sprite_path)


func play(action: StringName, facing: Vector2 = Vector2.DOWN) -> void:
	var frames := sprite.sprite_frames
	if frames == null:
		return
	var dir := direction_suffix(facing)
	var anim := StringName("%s_%s" % [action, dir])
	var flip := false
	if not frames.has_animation(anim) and dir == "left":
		anim = StringName("%s_right" % action)
		flip = true
	if not frames.has_animation(anim):
		anim = action
		flip = dir == "left"
	if not frames.has_animation(anim):
		return
	sprite.flip_h = flip
	# Also start it if it's already selected but not running (e.g. a scene that starts on
	# "walk" without autoplay). Finished one-shot animations are left alone.
	if sprite.animation != anim or (not sprite.is_playing() and frames.get_animation_loop(anim)):
		sprite.play(anim)


static func direction_suffix(facing: Vector2) -> String:
	if absf(facing.x) > absf(facing.y):
		return "right" if facing.x > 0.0 else "left"
	return "down" if facing.y >= 0.0 else "up"
