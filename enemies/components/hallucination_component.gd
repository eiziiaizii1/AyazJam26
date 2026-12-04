class_name HallucinationComponent
extends Node
## Makes an Enemy "not real". It walks and chases like a normal enemy, but:
##  - it can't catch (the enemy scene has catches_on_contact = false),
##  - touching the target shows the jumpscare instead, then it vanishes,
##  - a push makes it vanish (there was nothing there),
##  - it vanishes by itself after `lifetime` seconds.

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
	if enemy.state_machine.get_current_name() == &"Stop":
		return  # target is already caught by a real enemy
	var target := enemy.target.get_target()
	if target and enemy.global_position.distance_to(target.global_position) <= touch_distance:
		var scare := get_tree().get_first_node_in_group(jumpscare_group)
		if scare:
			scare.call(&"play")
		vanish(0.05)


func vanish(fade: float = 0.25) -> void:
	if _gone:
		return
	_gone = true
	enemy.collision_layer = 0
	enemy.remove_from_group(&"pushable")
	if enemy.state_machine.has_state(&"Stop"):
		enemy.state_machine.change_to(&"Stop")
	var tween := enemy.create_tween()
	tween.tween_property(enemy, "modulate:a", 0.0, fade)
	tween.tween_callback(enemy.queue_free)
