extends Debuff
## Sarhoş: controls are reversed (up <-> down, left <-> right),
## and the screen gets a light, breathing fish-eye look.

const SHADER := preload("res://debuffs/drunk_fisheye.gdshader")

@export_group("Fish-eye")
## How much the middle of the screen bulges (0 = off).
@export_range(0.0, 0.5) var fisheye_strength: float = 0.12
## How much the bulge grows and shrinks over time.
@export_range(0.0, 0.2) var fisheye_wobble: float = 0.04
@export var fisheye_wobble_speed: float = 1.3
## Seconds to fade the effect in.
@export var fade_in_time: float = 1.0

var _layer: CanvasLayer


func _on_apply() -> void:
	player.input.add_direction_modifier(id, func(dir: Vector2) -> Vector2: return -dir)
	_layer = CanvasLayer.new()
	_layer.layer = 1  # above the world, under door prompts (5) and the wheel (10)
	var rect := ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter(&"strength", 0.0)
	material.set_shader_parameter(&"wobble", fisheye_wobble)
	material.set_shader_parameter(&"wobble_speed", fisheye_wobble_speed)
	rect.material = material
	_layer.add_child(rect)
	add_child(_layer)
	var t := _layer.create_tween()
	t.tween_property(material, "shader_parameter/strength", fisheye_strength, fade_in_time)


func _on_remove() -> void:
	player.input.remove_direction_modifier(id)
	if is_instance_valid(_layer):
		_layer.queue_free()
