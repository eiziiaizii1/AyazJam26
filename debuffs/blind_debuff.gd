extends Debuff
## Kör: the screen goes dark except a small circle around the player.

const SHADER := preload("res://debuffs/blind_vignette.gdshader")

@export var radius: float = 0.24
@export var softness: float = 0.16
## How dark it gets outside the circle (0 = not at all, 1 = pitch black).
@export_range(0.0, 1.0) var darkness: float = 0.8

var _layer: CanvasLayer
var _material: ShaderMaterial


func _on_apply() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 1
	var rect := ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	_material.set_shader_parameter(&"radius", radius)
	_material.set_shader_parameter(&"softness", softness)
	_material.set_shader_parameter(&"darkness", darkness)
	rect.material = _material
	_layer.add_child(rect)
	add_child(_layer)


func _process(_delta: float) -> void:
	var size := get_viewport().get_visible_rect().size
	var screen_pos := player.get_global_transform_with_canvas().origin
	_material.set_shader_parameter(&"center", screen_pos / size)
	_material.set_shader_parameter(&"aspect", size.x / size.y)


func _on_remove() -> void:
	if is_instance_valid(_layer):
		_layer.queue_free()
