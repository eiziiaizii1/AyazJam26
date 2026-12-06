@tool
class_name Door
extends StaticBody2D
## A door/gate obstacle. Closed: blocks. Open: shows the open frame and lets you through.
## Near a closed door the Prompt label shows; pressing E (action "interact") opens it and
## a reward (a Collectible by default) flies out of the door to the player.
## Look: Sprite2D (frame 0 = closed, frame 1 = open). Blocking shape: CollisionShape2D.
## Interaction range: InteractArea's shape. Prompt text/position: the Prompt label.

signal opened
signal closed

@export var open: bool = false:
	set(value):
		open = value
		_apply()
## Can the player open it with E?
@export var player_can_open: bool = true
## Flies out of the door to the player when opened by the player. Empty = nothing.
@export var reward_scene: PackedScene = preload("res://world/collectible.tscn")
## Where the reward starts, relative to the door.
@export var reward_offset: Vector2 = Vector2.ZERO
## Hidden enemies (eye icon off in the editor) this close wake up when the door opens.
## Each hidden enemy belongs to its nearest door only. 0 = wakes nobody.
@export var reveal_radius: float = 160.0
## Opening this door saves a checkpoint (where you come back after being caught).
@export var is_checkpoint: bool = true
## Checkpoint spot relative to the door (0,0 = in the doorway).
@export var checkpoint_offset: Vector2 = Vector2.ZERO

var _player: Node2D
var _rewarded: bool = false

@onready var prompt: CanvasItem = get_node_or_null(^"Prompt")
@onready var interact_area: Area2D = get_node_or_null(^"InteractArea")


func _ready() -> void:
	_apply()
	if Engine.is_editor_hint():
		return
	add_to_group(&"door")
	if prompt:
		prompt.visible = false
		# Draw the prompt on a screen layer so the text is sharp (not zoomed by the camera).
		var ui := CanvasLayer.new()
		ui.layer = 5
		add_child(ui)
		prompt.reparent.call_deferred(ui, false)
	if interact_area:
		interact_area.body_entered.connect(_on_area_entered)
		interact_area.body_exited.connect(_on_area_exited)


func _process(_delta: float) -> void:
	if Engine.is_editor_hint() or _player == null or open or not player_can_open:
		return
	if prompt and prompt.visible:
		_place_prompt()
	if Input.is_action_just_pressed(&"interact"):
		open_door()
		_give_reward()
		_save_checkpoint()


func open_door() -> void:
	if open:
		return
	open = true
	_update_prompt()
	if not Engine.is_editor_hint():
		VFX.door_opened(global_position)
	_reveal_hidden_enemies()
	opened.emit()


func close_door() -> void:
	if not open:
		return
	open = false
	_update_prompt()
	closed.emit()


## Wakes hidden enemies within reveal_radius whose nearest door is this one.
func _reveal_hidden_enemies() -> void:
	if Engine.is_editor_hint() or reveal_radius <= 0.0:
		return
	var doors := get_tree().get_nodes_in_group(&"door")
	for enemy in get_tree().get_nodes_in_group(&"hidden_enemy"):
		var pos: Vector2 = enemy.global_position
		if pos.distance_to(global_position) > reveal_radius:
			continue
		var nearest: Node2D = self
		for d in doors:
			if (d as Node2D).global_position.distance_to(pos) < nearest.global_position.distance_to(pos):
				nearest = d
		if nearest == self:
			enemy.call(&"reveal")


## The open doorway becomes the player's new checkpoint.
func _save_checkpoint() -> void:
	if is_checkpoint and is_instance_valid(_player) and _player.has_method(&"set_checkpoint"):
		_player.call(&"set_checkpoint", to_global(checkpoint_offset))


func _give_reward() -> void:
	if _rewarded or reward_scene == null or not is_instance_valid(_player):
		return
	_rewarded = true
	var reward := reward_scene.instantiate() as Node2D
	get_parent().add_child(reward)
	reward.global_position = to_global(reward_offset)
	if reward.has_method(&"launch_to"):
		reward.call(&"launch_to", _player)


func _on_area_entered(body: Node2D) -> void:
	if body.is_in_group(&"player"):
		_player = body
		_update_prompt()


func _on_area_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		_update_prompt()


func _update_prompt() -> void:
	if prompt == null or Engine.is_editor_hint():
		return
	prompt.visible = _player != null and not open and player_can_open
	if prompt.visible:
		_place_prompt()


## Puts the prompt on screen, centered just above the door (works for scaled doors too).
func _place_prompt() -> void:
	var label := prompt as Control
	if label == null:
		return
	var top := global_position.y
	var shape := get_node_or_null(^"CollisionShape2D") as CollisionShape2D
	if shape and shape.shape:
		var r := shape.shape.get_rect()
		var xf := shape.global_transform
		top = minf((xf * r.position).y, (xf * r.end).y)
	var screen := get_viewport().get_canvas_transform() * Vector2(global_position.x, top)
	label.size = label.get_minimum_size()
	label.position = (screen - Vector2(label.size.x * 0.5, label.size.y + 10.0)).round()


func _apply() -> void:
	if not is_inside_tree():
		return
	var sprite := get_node_or_null(^"Sprite2D") as Sprite2D
	if sprite:
		sprite.frame = 1 if open else 0
	for child in get_children():
		if child is CollisionShape2D or child is CollisionPolygon2D:
			child.set_deferred(&"disabled", open)
