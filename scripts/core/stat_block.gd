class_name StatBlock
extends Resource
## Estadísticas base de un personaje y su crecimiento por nivel.
## El arma aporta el daño; estas estadísticas lo modifican.

@export_group("Vida")
@export var max_health: int = 120
@export var health_per_level: int = 15
@export var defense: int = 0

@export_group("Resistencia")
@export var max_stamina: float = 100.0
## Puntos por segundo.
@export var stamina_regen: float = 28.0
## Segundos sin gastar resistencia antes de empezar a regenerar.
@export var stamina_regen_delay: float = 0.7

@export_group("Movimiento")
@export var move_speed: float = 5.6

@export_group("Ataque")
@export var attack_power: int = 0
@export var attack_per_level: int = 2
@export_range(0.0, 1.0) var crit_chance: float = 0.12
@export var crit_multiplier: float = 1.8
