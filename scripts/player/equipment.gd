class_name Equipment
extends Node
## Equipamiento del personaje. En el MVP sólo hay un hueco: el arma.
## Futuro: armadura, accesorios; cada hueco aportará modificadores a las estadísticas.

signal weapon_changed(weapon: WeaponInstance)

var weapon: WeaponInstance


func equip(new_weapon: WeaponInstance) -> void:
	weapon = new_weapon
	weapon_changed.emit(weapon)


func get_weapon_data() -> WeaponData:
	return weapon.data if weapon else null
