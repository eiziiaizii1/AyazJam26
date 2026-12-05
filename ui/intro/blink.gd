extends CanvasItem
## Gently fades in and out (for "press E" prompts).

@export var speed: float = 2.5
@export_range(0.0, 1.0) var min_alpha: float = 0.35

var _t: float = 0.0


func _process(delta: float) -> void:
	_t += delta
	self_modulate.a = lerpf(min_alpha, 1.0, 0.5 + 0.5 * sin(_t * speed))
