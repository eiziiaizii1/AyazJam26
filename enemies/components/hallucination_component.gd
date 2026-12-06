class_name HallucinationComponent
extends Node
## Makes an Enemy "not real". It moves and attacks like the real enemy, but:
##  - it can't catch (the enemy scene has catches_on_contact = false),
##  - reaching the target shows the jumpscare instead, then it vanishes,
##  - a push makes it vanish (there was nothing there),
##  - it vanishes by itself after `lifetime` seconds.
## Enemies that catch in a special way (Leaper landing) call scare() via
## Enemy.try_catch_target() instead of catching.

## Scare when it gets this close. Turn off for enemies that only "catch" on a special move.
@export var scare_on_touch: bool = true
@export var touch_distance: float = 9.0
@export var lifetime: float = 14.0
@export var jumpscare_group: StringName = &"jumpscare"
## Rare one-frame transparency blips: a small hint that it isn't real. 0 = never.
@export_range(0.0, 1.0) var flicker_chance: float = 0.01

var _time_left: float = 0.0
var _gone: bool = false

@onready var enemy: Enemy = owner as Enemy


func _ready() -> void:
	_time_left = lifetime
	if not enemy.is_node_ready():
		await enemy.ready
	enemy.pushed.connect(func(_force: Vector2): vanish())


func _physics_process(delta: float) -> void:
	if _gone:
		return
	_time_left -= delta
	if _time_left <= 0.0:
		vanish()
		return
	var sprite := enemy.animation.sprite
	sprite.modulate.a = 0.55 if randf() < flicker_chance else 1.0
	if not scare_on_touch or enemy.state_machine.get_current_name() == &"Stop":
		return  # Stop = the target is already caught by a real enemy
	var target := enemy.target.get_target()
	if target and enemy.global_position.distance_to(target.global_position) <= touch_distance:
		scare()


## Show the jumpscare and disappear (the "catch" of a fake enemy).
func scare() -> void:
	if _gone:
		return
	var screen := get_tree().get_first_node_in_group(jumpscare_group)
	if screen:
		screen.call(&"play")
	vanish(0.05)


func is_gone() -> bool:
	return _gone


func vanish(fade: float = 0.25) -> void:
	if _gone:
		return
	_gone = true
	enemy.collision_layer = 0
	enemy.remove_from_group(&"pushable")
	VFX.hallucination_gone(enemy.global_position)
	if enemy.state_machine.has_state(&"Stop"):
		enemy.state_machine.change_to(&"Stop")
	var tween := enemy.create_tween()
	tween.tween_property(enemy, "modulate:a", 0.0, fade)
	tween.tween_callback(enemy.queue_free)
