class_name WeaponUpgrade
extends RefCounted
## Reglas de subida de NIVEL de un arma (oro + materiales).
## El nivel mejora las estadísticas pero nunca modifica la calidad.
## El pago lo gestionará el futuro sistema de economía (Wallet): aquí sólo
## se calculan costes y se aplica el cambio.


class UpgradeCost:
	extends RefCounted
	var gold: int = 0
	var material_id: StringName = &""
	var material_amount: int = 0


static func can_level_up(weapon: WeaponInstance) -> bool:
	return weapon != null and weapon.data != null and weapon.level < weapon.data.max_level


## Coste de pasar del nivel actual al siguiente. Devuelve null si ya está al máximo.
static func get_upgrade_cost(weapon: WeaponInstance) -> UpgradeCost:
	if not can_level_up(weapon):
		return null
	var data := weapon.data
	var cost := UpgradeCost.new()
	cost.gold = roundi(data.base_upgrade_gold * pow(data.gold_growth, weapon.level - 1))
	cost.material_id = data.upgrade_material_id
	cost.material_amount = data.base_upgrade_materials + data.materials_per_level * (weapon.level - 1)
	return cost


## Sube un nivel. El llamador es responsable de haber cobrado el coste antes.
static func apply_level_up(weapon: WeaponInstance) -> bool:
	if not can_level_up(weapon):
		return false
	weapon.level += 1
	return true
