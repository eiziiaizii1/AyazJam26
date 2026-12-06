class_name DebuffComponent
extends Node
## State manager for inherited debuffs. Every child Debuff is one possible debuff.
##
## Rules:
## - pool     = debuffs never received yet. Only these can be rolled.
## - received = once rolled, a debuff leaves the pool forever (even if removed later).
## - active   = debuffs currently affecting the player.

signal debuff_applied(debuff: Debuff)
signal debuff_removed(debuff: Debuff)

var _received: Dictionary = {}  # id -> true

@onready var player: Player = owner as Player


func get_all() -> Array[Debuff]:
	var result: Array[Debuff] = []
	for child in get_children():
		if child is Debuff:
			result.append(child)
	return result


func get_pool() -> Array[Debuff]:
	var result: Array[Debuff] = []
	for d in get_all():
		if not _received.has(d.id):
			result.append(d)
	return result


func get_active() -> Array[Debuff]:
	var result: Array[Debuff] = []
	for d in get_all():
		if d.active:
			result.append(d)
	return result


func is_pool_empty() -> bool:
	return get_pool().is_empty()


func has_received(id: StringName) -> bool:
	return _received.has(id)


func is_active(id: StringName) -> bool:
	var d := get_debuff(id)
	return d != null and d.active


func get_debuff(id: StringName) -> Debuff:
	for d in get_all():
		if d.id == id:
			return d
	return null


## Random debuff from the pool (does not apply it). null when the pool is empty.
func pick_from_pool() -> Debuff:
	var pool := get_pool()
	if pool.is_empty():
		return null
	# Weighted by each debuff's chance_multiplier (set in the Inspector).
	var total := 0.0
	for d in pool:
		total += maxf(d.chance_multiplier, 0.0)
	if total <= 0.0:
		return pool.pick_random()  # every remaining one is 0: pick any so the wheel still works
	var roll := randf() * total
	for d in pool:
		roll -= maxf(d.chance_multiplier, 0.0)
		if roll < 0.0:
			return d
	return pool.back()


## Chance (0-1) that the next spin picks `debuff`, given the current pool.
func get_chance(debuff: Debuff) -> float:
	var pool := get_pool()
	if not pool.has(debuff):
		return 0.0
	var total := 0.0
	for d in pool:
		total += maxf(d.chance_multiplier, 0.0)
	if total <= 0.0:
		return 1.0 / pool.size()
	return maxf(debuff.chance_multiplier, 0.0) / total


## Applies a debuff and removes it from the pool for good. False if it was already received.
func apply(debuff: Debuff) -> bool:
	if debuff == null or _received.has(debuff.id):
		return false
	_received[debuff.id] = true
	debuff.apply(player)
	debuff_applied.emit(debuff)
	return true


## Turns a debuff off. It still does NOT go back to the pool.
func remove(id: StringName) -> void:
	var d := get_debuff(id)
	if d and d.active:
		d.remove()
		debuff_removed.emit(d)


## { id: {"received": bool, "active": bool} } for debugging / UI.
func get_state() -> Dictionary:
	var state := {}
	for d in get_all():
		state[d.id] = {"received": _received.has(d.id), "active": d.active}
	return state
