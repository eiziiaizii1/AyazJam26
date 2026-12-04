class_name CaptureComponent
extends Node2D
## Emits `caught` when an enemy body touches the Hurtbox.
## Overlaps are polled, so an enemy still touching after invulnerability ends also counts.

signal caught(by: Node2D)

@export var enemy_group: StringName = &"enemy"

var is_caught: bool = false
var _invulnerable_until_ms: float = 0.0

@onready var hurtbox: Area2D = $Hurtbox


func _physics_process(_delta: float) -> void:
	if is_caught or is_invulnerable():
		return
	for body in hurtbox.get_overlapping_bodies():
		if body.is_in_group(enemy_group) and catch(body):
			return


## Catch right now. Used by contact above and by enemies that catch in a
## special way (e.g. Leaper on landing). Returns false if already caught or invulnerable.
func catch(by: Node2D) -> bool:
	if is_caught or is_invulnerable():
		return false
	is_caught = true
	caught.emit(by)
	return true


func set_invulnerable(seconds: float) -> void:
	_invulnerable_until_ms = Time.get_ticks_msec() + seconds * 1000.0


func is_invulnerable() -> bool:
	return Time.get_ticks_msec() < _invulnerable_until_ms


func reset() -> void:
	is_caught = false
