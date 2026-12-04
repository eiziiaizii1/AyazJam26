extends CharacterBody2D

@export var pushable: bool = true
@export var catches_on_contact: bool = true


func _ready() -> void:
	if catches_on_contact:
		add_to_group(&"enemy")
