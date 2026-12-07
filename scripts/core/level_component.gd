class_name LevelComponent
extends Node
## Experiencia y nivel del personaje.

signal xp_changed(xp: int, xp_to_next: int)
signal leveled_up(new_level: int)

@export var level: int = 1
@export var max_level: int = 50
@export var base_xp: int = 30
@export var xp_growth: int = 20

var xp: int = 0


func xp_to_next() -> int:
	return base_xp + xp_growth * (level - 1)


func add_xp(amount: int) -> void:
	if amount <= 0 or level >= max_level:
		return
	xp += amount
	while level < max_level and xp >= xp_to_next():
		xp -= xp_to_next()
		level += 1
		leveled_up.emit(level)
	xp_changed.emit(xp, xp_to_next())


func get_progress() -> float:
	return float(xp) / float(xp_to_next())
