extends CanvasLayer
## Screen effects (autoload "PostFX").
## The glow (WorldEnvironment) is always on. The old-TV look (Effect) starts hidden
## and is turned on by the Ayarsız debuff with set_tv(true).

## Seconds to fade the TV look in or out.
@export var tv_fade_time: float = 1.2
## Show the TV look from the start (handy for testing in the editor).
@export var tv_on_at_start: bool = false

@onready var effect: ColorRect = $Effect
@onready var _material: ShaderMaterial = effect.material

var _tween: Tween


func _ready() -> void:
	set_tv(tv_on_at_start, true)


## Turns the old-TV look on or off (fades unless `instant`).
func set_tv(on: bool, instant: bool = false) -> void:
	if _tween:
		_tween.kill()
	var target := 1.0 if on else 0.0
	if instant:
		_material.set_shader_parameter(&"amount", target)
		effect.visible = on
		return
	effect.visible = true
	_tween = create_tween()
	_tween.tween_property(_material, "shader_parameter/amount", target, tv_fade_time)
	if not on:
		_tween.tween_callback(effect.hide)


func is_tv_on() -> bool:
	return effect.visible and float(_material.get_shader_parameter(&"amount")) > 0.0
