class_name WeaponInstance
extends Resource
## Un ejemplar concreto de arma que posee el jugador: variante + calidad + nivel.
## Es un Resource para poder guardarlo en disco cuando exista el sistema de guardado.

## Identificador del ejemplar. Mientras no haya guardado se genera en memoria;
## el sistema de guardado deberá restaurarlo al cargar.
@export var uid: int = 0
@export var data: WeaponData
@export var quality: WeaponQuality.Grade = WeaponQuality.Grade.COMMON
@export var level: int = 1

static var _next_uid: int = 1


static func create(weapon_data: WeaponData, grade: int = WeaponQuality.Grade.COMMON, weapon_level: int = 1) -> WeaponInstance:
	var instance := WeaponInstance.new()
	instance.uid = _next_uid
	_next_uid += 1
	instance.data = weapon_data
	instance.quality = grade as WeaponQuality.Grade
	instance.level = maxi(1, weapon_level)
	return instance


func get_variant_id() -> StringName:
	return data.variant_id if data else &""


## Daño final de un golpe con este arma (sin bonificaciones del personaje).
func get_damage() -> int:
	if data == null:
		return 0
	var base := data.base_damage + data.damage_per_level * (level - 1)
	return roundi(base * WeaponQuality.stat_multiplier(quality))


func get_display_name() -> String:
	var weapon_name := data.display_name if data else "?"
	return "%s (%s) Nv. %d" % [weapon_name, WeaponQuality.display_name(quality), level]
