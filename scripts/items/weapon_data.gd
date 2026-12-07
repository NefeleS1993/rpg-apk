class_name WeaponData
extends Resource
## Definición estática de una VARIANTE de arma (p. ej. "Espada del Caballero").
## Es un dato de diseño: no cambia durante la partida. Cada ejemplar que posee
## el jugador es un WeaponInstance que apunta a uno de estos recursos.

## Identificador único de la variante. Es la clave que usa la fusión:
## sólo se fusionan armas con el mismo variant_id y el mismo grado.
@export var variant_id: StringName
## Familia (espadas, hachas…). Sirve para agrupar y filtrar, NUNCA para fusionar.
@export var family_id: StringName
@export var display_name: String = ""
@export_multiline var description: String = ""

@export_group("Combate")
@export var base_damage: int = 10
@export var damage_per_level: int = 2
@export var attacks_per_second: float = 1.5
## Alcance del golpe en metros, medido desde el centro del portador.
@export var attack_range: float = 2.2
## Apertura del arco de golpe, en grados.
@export_range(10.0, 360.0) var arc_degrees: float = 140.0
@export var knockback: float = 5.0

@export_group("Progresión")
@export var max_level: int = 30
@export var base_upgrade_gold: int = 50
## Crecimiento geométrico del coste en oro por nivel.
@export var gold_growth: float = 1.25
@export var upgrade_material_id: StringName = &"iron_ore"
@export var base_upgrade_materials: int = 2
@export var materials_per_level: int = 1

@export_group("Visual")
@export var blade_color: Color = Color(0.85, 0.9, 1.0)
@export var accent_color: Color = Color(1.0, 0.78, 0.3)
## Color del tajo (efecto visual) al atacar.
@export var slash_color: Color = Color(0.75, 0.92, 1.0)


func is_valid() -> bool:
	return variant_id != &"" and base_damage > 0 and attacks_per_second > 0.0
