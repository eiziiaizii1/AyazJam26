extends Node
## All visual effects of the game (autoload "VFX").
## Other scripts call e.g. VFX.dust(pos) or VFX.enemy_alert(enemy); every effect's look
## (colors, sizes, amounts, on/off) is set here, on the VFX node (ui: vfx/vfx.tscn).

#region Settings
@export_group("Player")
@export var footstep_dust: bool = true
## Seconds between dust puffs while walking.
@export var footstep_every: float = 0.22
@export var dust_color: Color = Color(0.85, 0.8, 0.7, 0.8)
@export var push_shockwave: bool = true
@export var push_color: Color = Color(1.0, 1.0, 1.0, 0.9)
@export var push_radius: float = 26.0
@export var caught_effect: bool = true
@export var caught_flash_color: Color = Color(1.0, 0.1, 0.1, 0.45)
@export var caught_shake: float = 3.0
## Game speed for a moment after being caught (1 = no slow-motion).
@export_range(0.05, 1.0) var caught_slowmo: float = 0.3
@export var caught_slowmo_time: float = 0.45
@export var respawn_effect: bool = true
@export var respawn_color: Color = Color(1.0, 1.0, 1.0, 1.0)

@export_group("Enemies")
@export var leaper_landing: bool = true
@export var leaper_landing_shake: float = 1.2
@export var drone_trail: bool = true
@export var drone_trail_color: Color = Color(0.4, 1.0, 1.0, 0.9)
@export var drone_trail_every: float = 0.04
@export var drone_crash_color: Color = Color(1.0, 0.9, 0.3, 1.0)
@export var alert_mark: bool = true
@export var alert_color: Color = Color(1.0, 0.25, 0.2, 1.0)
@export var push_hit_flash: bool = true
@export var push_hit_flash_time: float = 0.18

@export_group("World")
@export var door_effect: bool = true
@export var door_spark_color: Color = Color(1.0, 0.85, 0.3, 1.0)
@export var door_smoke_color: Color = Color(0.6, 0.6, 0.65, 0.6)
@export var dna_glow: bool = false
@export var dna_glow_color: Color = Color(0.4, 0.85, 1.0, 0.45)
@export var dna_glow_radius: float = 10.0
## Little burst when the DNA is picked up.
@export var dna_pickup_effect: bool = false
@export var dna_pickup_color: Color = Color(0.5, 0.9, 1.0, 1.0)
@export var honey_bubbles: bool = true
## Average bubbles per second per honey puddle.
@export var honey_bubble_rate: float = 1.5
@export var honey_color: Color = Color(1.0, 0.75, 0.2, 0.9)
@export var animal_notes: bool = true
@export var note_color: Color = Color(1.0, 1.0, 1.0, 0.95)

@export_group("Debuffs")
@export var debuff_burst: bool = true
@export var hallucination_poof: bool = true
@export var hallucination_color: Color = Color(0.55, 0.3, 0.8, 0.9)
@export var lame_step_dust: bool = true
@export var parkinson_ghosts: bool = true
@export var parkinson_ghost_every: float = 0.08
@export var parkinson_ghost_color: Color = Color(1.0, 1.0, 1.0, 0.35)

@export_group("Wheel")
@export var wheel_confetti: bool = true
@export var confetti_amount: int = 90
@export var wheel_winner_glow: bool = true
#endregion

var _shake_left: float = 0.0
var _shake_time: float = 0.0
var _shake_amount: float = 0.0
var _shake_applied: Vector2 = Vector2.ZERO
var _shake_camera: Camera2D
var _flash_layer: CanvasLayer
var _flash_rect: ColorRect


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_flash_layer = CanvasLayer.new()
	_flash_layer.layer = 9
	add_child(_flash_layer)
	_flash_rect = ColorRect.new()
	_flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash_rect.color = Color(1, 1, 1, 0)
	_flash_layer.add_child(_flash_rect)


func _process(delta: float) -> void:
	_update_shake(delta)


#region Game events (called from gameplay scripts)

func footstep(pos: Vector2) -> void:
	if footstep_dust:
		dust(pos, 3, 10.0)


func player_push(pos: Vector2) -> void:
	if not push_shockwave:
		return
	ring(pos, push_color, push_radius, 0.25, 2.0)
	burst(pos, push_color, 14, 70.0, 0.35, 1.0, 180.0)


func player_caught(pos: Vector2) -> void:
	if not caught_effect:
		return
	screen_flash(caught_flash_color, 0.5)
	shake(caught_shake, 0.35)
	burst(pos, Color(1, 0.2, 0.2), 18, 60.0, 0.5, 1.2, 180.0)
	if caught_slowmo < 1.0:
		slowmo(caught_slowmo, caught_slowmo_time)


func player_respawn(player: Node2D, sprite: CanvasItem) -> void:
	if not respawn_effect:
		return
	ring(player.global_position, respawn_color, 22.0, 0.4, 2.0)
	burst(player.global_position, respawn_color, 20, 45.0, 0.5, 1.0, 180.0)
	if sprite:
		flash(sprite, 0.4)


func leaper_land(pos: Vector2) -> void:
	if not leaper_landing:
		return
	ring(pos + Vector2(0, 4), dust_color, 16.0, 0.3, 2.0)
	dust(pos + Vector2(0, 4), 10, 40.0)
	if leaper_landing_shake > 0.0:
		shake(leaper_landing_shake, 0.15)


func drone_trail_puff(pos: Vector2, direction: Vector2) -> void:
	if drone_trail:
		burst(pos, drone_trail_color, 2, 15.0, 0.3, 1.0, 40.0, -direction)


func drone_crash(pos: Vector2) -> void:
	if drone_trail:
		burst(pos, drone_crash_color, 16, 80.0, 0.35, 1.0, 180.0)
		burst(pos, drone_trail_color, 8, 40.0, 0.4, 1.0, 180.0)


func enemy_alert(enemy: Node2D) -> void:
	if alert_mark:
		mark(enemy, Mark.ALERT, alert_color, Vector2(0, -16))


func enemy_pushed(sprite: CanvasItem) -> void:
	if push_hit_flash and sprite:
		flash(sprite, push_hit_flash_time)


func door_opened(pos: Vector2) -> void:
	if not door_effect:
		return
	burst(pos, door_spark_color, 18, 70.0, 0.4, 1.0, 180.0, Vector2.UP, Vector2(0, 120))
	burst(pos, door_smoke_color, 10, 12.0, 1.0, 2.5, 180.0, Vector2.UP, Vector2(0, -15))


func dna_attach_glow(collectible: Node2D) -> void:
	if not dna_glow:
		return
	var glow := Glow.new()
	glow.color = dna_glow_color
	glow.radius = dna_glow_radius
	glow.show_behind_parent = true
	collectible.add_child(glow)


func dna_picked(pos: Vector2) -> void:
	if not dna_pickup_effect:
		return
	burst(pos, dna_pickup_color, 20, 60.0, 0.45, 1.0, 180.0)
	ring(pos, dna_pickup_color, 14.0, 0.3, 1.5)


func honey_bubble(pos: Vector2) -> void:
	if not honey_bubbles:
		return
	var b := Bubble.new()
	b.color = honey_color
	_add_to_world(b, pos, -1)


func honey_drip(pos: Vector2) -> void:
	if honey_bubbles:
		burst(pos, honey_color, 2, 10.0, 0.4, 1.0, 60.0, Vector2.DOWN, Vector2(0, 40), -1)


func animal_sound(animal: Node2D) -> void:
	if animal_notes:
		mark(animal, Mark.NOTE, note_color, Vector2(randf_range(-4, 4), -12))


func debuff_received(pos: Vector2, color: Color) -> void:
	if not debuff_burst:
		return
	var c := color
	c.a = 1.0
	ring(pos, c, 24.0, 0.45, 2.5)
	burst(pos, c, 28, 70.0, 0.6, 1.3, 180.0)


func hallucination_gone(pos: Vector2) -> void:
	if hallucination_poof:
		burst(pos, hallucination_color, 16, 35.0, 0.5, 1.5, 180.0, Vector2.UP, Vector2(0, -20))


func lame_step(pos: Vector2) -> void:
	if lame_step_dust:
		dust(pos, 4, 18.0)


func parkinson_ghost(sprite: AnimatedSprite2D) -> void:
	if parkinson_ghosts:
		afterimage(sprite, parkinson_ghost_color, 0.18, Vector2(randf_range(-1.5, 1.5), randf_range(-1, 1)))


## Confetti from the top of the wheel screen. `layer` = the wheel's CanvasLayer.
func wheel_stopped(layer: CanvasLayer, center: Vector2) -> void:
	if not wheel_confetti:
		return
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = maxi(confetti_amount, 1)
	p.lifetime = 2.2
	p.direction = Vector2.UP
	p.spread = 70.0
	p.initial_velocity_min = 420.0
	p.initial_velocity_max = 870.0
	p.gravity = Vector2(0, 1000)
	p.angular_velocity_min = -360.0
	p.angular_velocity_max = 360.0
	p.scale_amount_min = 8.0
	p.scale_amount_max = 15.0
	p.damping_min = 70.0
	p.damping_max = 150.0
	var colors := Gradient.new()
	colors.offsets = PackedFloat32Array([0.0, 0.2, 0.4, 0.6, 0.8, 1.0])
	colors.colors = PackedColorArray([Color("ff4d6d"), Color("ffd166"), Color("06d6a0"),
		Color("118ab2"), Color("c77dff"), Color("ffffff")])
	p.color_initial_ramp = colors
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.75, 1.0])
	fade.colors = PackedColorArray([Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
	p.color_ramp = fade
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	layer.add_child(p)
	p.position = center + Vector2(0, -100)
	p.emitting = true
	_free_after(p, p.lifetime + 0.3)

#endregion


#region Building blocks

## One-shot spray of square pixels. `spread` in degrees around `direction`.
func burst(pos: Vector2, color: Color, amount: int, speed: float, life: float, size: float = 1.0,
		spread: float = 180.0, direction: Vector2 = Vector2.UP, gravity: Vector2 = Vector2.ZERO,
		z: int = 5) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = maxi(amount, 1)
	p.lifetime = maxf(life, 0.05)
	p.direction = direction
	p.spread = spread
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.gravity = gravity
	p.damping_min = speed * 0.8
	p.damping_max = speed * 1.6
	p.scale_amount_min = size
	p.scale_amount_max = size * 1.6
	p.color = color
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.6, 1.0])
	fade.colors = PackedColorArray([Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
	p.color_ramp = fade
	p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_add_to_world(p, pos, z)
	p.emitting = true
	_free_after(p, p.lifetime + 0.2)
	return p


## Little dust puff at the feet (drawn under characters).
func dust(pos: Vector2, amount: int = 4, speed: float = 12.0) -> void:
	burst(pos, dust_color, amount, speed, 0.45, 1.5, 180.0, Vector2.UP, Vector2(0, -6), -1)


## Expanding circle outline that fades.
func ring(pos: Vector2, color: Color, radius: float, time: float, width: float = 1.5) -> void:
	var r := Ring.new()
	r.color = color
	r.max_radius = radius
	r.time = time
	r.width = width
	_add_to_world(r, pos, 5)


## Brief white flash on a sprite.
func flash(item: CanvasItem, time: float = 0.15) -> void:
	if not is_instance_valid(item):
		return
	item.self_modulate = Color(3.0, 3.0, 3.0, item.self_modulate.a)
	var t := item.create_tween()
	t.tween_property(item, "self_modulate", Color(1, 1, 1, item.self_modulate.a), time)


## Fading copy of an animated sprite's current frame.
func afterimage(sprite: AnimatedSprite2D, color: Color, fade: float, offset: Vector2 = Vector2.ZERO) -> void:
	if not is_instance_valid(sprite) or sprite.sprite_frames == null:
		return
	var tex := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	if tex == null:
		return
	var g := Sprite2D.new()
	g.texture = tex
	g.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	g.flip_h = sprite.flip_h
	g.flip_v = sprite.flip_v
	g.offset = sprite.offset
	g.centered = sprite.centered
	g.modulate = color
	_add_to_world(g, sprite.global_position + offset, sprite.z_index)
	g.global_rotation = sprite.global_rotation
	g.global_scale = sprite.global_scale
	var t := g.create_tween()
	t.tween_property(g, "modulate:a", 0.0, fade)
	t.tween_callback(g.queue_free)


## Whole-screen color flash.
func screen_flash(color: Color, time: float = 0.3) -> void:
	_flash_rect.color = color
	var t := create_tween()
	t.tween_property(_flash_rect, "color:a", 0.0, time)


## Camera shake (world pixels).
func shake(amount: float, time: float) -> void:
	if amount <= _shake_amount * (_shake_left / maxf(_shake_time, 0.01)):
		return
	_shake_amount = amount
	_shake_time = time
	_shake_left = time


## Slows the whole game for `time` real seconds.
func slowmo(scale: float, time: float) -> void:
	Engine.time_scale = scale
	await get_tree().create_timer(time, true, false, true).timeout
	Engine.time_scale = 1.0


enum Mark { ALERT, NOTE }

## Small icon that pops up above `target`, follows it, and fades.
func mark(target: Node2D, kind: Mark, color: Color, offset: Vector2) -> void:
	if not is_instance_valid(target):
		return
	var m := MarkIcon.new()
	m.kind = kind
	m.color = color
	m.position = offset
	m.z_index = 10
	m.z_as_relative = false
	target.add_child(m)

#endregion


func _add_to_world(node: Node2D, pos: Vector2, z: int) -> void:
	var parent := get_tree().current_scene
	if parent == null:
		parent = get_tree().root
	node.z_index = z
	node.z_as_relative = false
	parent.add_child(node)
	node.global_position = pos


## Frees a one-shot particle node when it's done (the node frees itself, so nothing
## breaks if its scene is closed first).
func _free_after(node: Node, _seconds: float) -> void:
	var p := node as CPUParticles2D
	if p:
		p.finished.connect(p.queue_free)


func _update_shake(delta: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam != _shake_camera:
		_shake_camera = cam
		_shake_applied = Vector2.ZERO
	if cam == null:
		return
	cam.offset -= _shake_applied
	_shake_applied = Vector2.ZERO
	if _shake_left <= 0.0:
		_shake_amount = 0.0
		return
	_shake_left -= delta
	var k := clampf(_shake_left / maxf(_shake_time, 0.01), 0.0, 1.0)
	_shake_applied = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shake_amount * k
	cam.offset += _shake_applied


#region Small drawn effects

class Ring extends Node2D:
	var color := Color.WHITE
	var max_radius := 20.0
	var time := 0.3
	var width := 1.5
	var _t := 0.0

	func _process(delta: float) -> void:
		_t += delta
		if _t >= time:
			queue_free()
			return
		queue_redraw()

	func _draw() -> void:
		var k := clampf(_t / time, 0.0, 1.0)
		var c := color
		c.a *= 1.0 - k
		draw_arc(Vector2.ZERO, lerpf(2.0, max_radius, ease(k, 0.4)), 0.0, TAU, 32, c, width)


class Glow extends Node2D:
	var color := Color(1, 1, 1, 0.4)
	var radius := 10.0
	var _t := 0.0

	func _ready() -> void:
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = mat

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var pulse := 0.8 + 0.2 * sin(_t * 4.0)
		for i in 4:
			var c := color
			c.a *= 0.35 * pulse
			draw_circle(Vector2.ZERO, radius * pulse * (1.0 - i * 0.2), c)


class Bubble extends Node2D:
	var color := Color(1, 0.75, 0.2, 0.9)
	var _t := 0.0
	var _life := randf_range(0.6, 1.1)
	var _size := randf_range(0.8, 1.8)

	func _process(delta: float) -> void:
		_t += delta
		if _t >= _life:
			queue_free()
			return
		position.y -= delta * 2.0
		queue_redraw()

	func _draw() -> void:
		var k := _t / _life
		var r := _size * minf(k * 3.0, 1.0)
		if k > 0.85:  # pop
			draw_arc(Vector2.ZERO, r + (k - 0.85) * 12.0, 0.0, TAU, 10, color, 0.5)
		else:
			draw_arc(Vector2.ZERO, r, 0.0, TAU, 10, color, 0.6)
			draw_rect(Rect2(Vector2(-r * 0.4, -r * 0.6), Vector2(0.5, 0.5)), Color(1, 1, 1, 0.9))


class MarkIcon extends Node2D:
	var kind := 0
	var color := Color.WHITE
	var _t := 0.0
	const LIFE := 0.9

	func _process(delta: float) -> void:
		_t += delta
		if _t >= LIFE:
			queue_free()
			return
		position.y -= delta * (14.0 if kind == 1 else 4.0)
		if kind == 1:
			position.x += sin(_t * 8.0) * 0.15
		modulate.a = 1.0 - maxf(_t - LIFE * 0.6, 0.0) / (LIFE * 0.4)
		var pop := minf(_t / 0.12, 1.0)
		scale = Vector2.ONE * lerpf(1.6, 1.0, pop) if kind == 0 else Vector2.ONE
		queue_redraw()

	func _draw() -> void:
		var outline := Color(0, 0, 0, color.a)
		if kind == 0:  # "!"
			draw_rect(Rect2(-1.5, -9.5, 3, 8), outline)
			draw_rect(Rect2(-1.5, -0.5, 3, 3), outline)
			draw_rect(Rect2(-0.5, -8.5, 1, 6), color)
			draw_rect(Rect2(-0.5, 0.5, 1, 1), color)
		else:  # music note
			draw_circle(Vector2(-1, 0), 1.6, outline)
			draw_circle(Vector2(-1, 0), 1.0, color)
			draw_rect(Rect2(0, -6, 1, 6), color)
			draw_rect(Rect2(0, -6, 3, 1), color)
			draw_rect(Rect2(2, -6, 1, 2), color)

#endregion
