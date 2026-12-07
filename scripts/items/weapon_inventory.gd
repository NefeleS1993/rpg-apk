class_name WeaponInventory
extends RefCounted
## Colección de armas del jugador. Toda modificación que afecte a varios
## objetos pasa por apply_transaction(), que es atómica: o se aplica entera
## o el inventario no cambia.

signal changed

var _items: Array[WeaponInstance] = []


func add(weapon: WeaponInstance) -> bool:
	return apply_transaction([], [weapon])


func remove(weapon: WeaponInstance) -> bool:
	return apply_transaction([weapon], [])


func has(weapon: WeaponInstance) -> bool:
	return _items.has(weapon)


func size() -> int:
	return _items.size()


## Copia de la lista: modificarla no altera el inventario.
func get_all() -> Array[WeaponInstance]:
	return _items.duplicate()


func find_matching(variant_id: StringName, grade: int) -> Array[WeaponInstance]:
	var result: Array[WeaponInstance] = []
	for weapon in _items:
		if weapon.get_variant_id() == variant_id and weapon.quality == grade:
			result.append(weapon)
	return result


## Quita `removed` y añade `added` en una sola operación.
## Falla sin modificar nada si algún objeto a quitar no está (o está repetido)
## o si algún objeto a añadir es nulo o ya pertenece al inventario.
func apply_transaction(removed: Array, added: Array) -> bool:
	var next: Array[WeaponInstance] = _items.duplicate()
	var seen: Array[WeaponInstance] = []
	for item in removed:
		var weapon := item as WeaponInstance
		if weapon == null or seen.has(weapon) or not next.has(weapon):
			return false
		seen.append(weapon)
		next.erase(weapon)
	for item in added:
		var weapon := item as WeaponInstance
		if weapon == null or next.has(weapon):
			return false
		next.append(weapon)
	# Único punto de escritura: la lista se sustituye completa.
	_items = next
	changed.emit()
	return true
