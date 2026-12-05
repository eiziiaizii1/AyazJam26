class_name Debuff
extends Node
## Base for one inherited debuff. Lives as a child of DebuffComponent.
## Subclasses override _on_apply() / _on_remove(), and may use _process()
## (it only runs while the debuff is active).

## Unique key, also used for input/speed modifiers.
@export var id: StringName
## Name on the wheel slice.
@export var display_name: String = ""
## Shown when the wheel stops on this debuff.
@export_multiline var message: String = ""
## Short gameplay hint under the message.
@export var hint: String = ""
## Wheel slice color.
@export var color: Color = Color.GRAY

var active: bool = false
var player: Player


func _ready() -> void:
	set_process(false)


func apply(target: Player) -> void:
	if active:
		return
	player = target
	active = true
	_on_apply()
	set_process(true)


func remove() -> void:
	if not active:
		return
	set_process(false)
	_on_remove()
	active = false


func _on_apply() -> void:
	pass


func _on_remove() -> void:
	pass
