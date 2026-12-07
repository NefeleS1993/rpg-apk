class_name WeaponQuality
extends RefCounted
## Grados de calidad de un arma. La calidad sólo aumenta mediante fusión
## (ver WeaponFusion). Es el único sistema de "rareza" del juego.

enum Grade { COMMON, UNCOMMON, RARE, EPIC, LEGENDARY }

## Unidades idénticas necesarias para subir un grado. Nunca cambia con el grado.
const FUSION_COST := 3

const _NAMES: Array[String] = ["Común", "Poco común", "Rara", "Épica", "Legendaria"]
const _COLORS: Array[Color] = [
	Color(0.78, 0.8, 0.84),
	Color(0.4, 0.85, 0.42),
	Color(0.32, 0.6, 1.0),
	Color(0.72, 0.4, 1.0),
	Color(1.0, 0.7, 0.2),
]
## Multiplicador aplicado a las estadísticas base del arma.
const _STAT_MULTIPLIERS: Array[float] = [1.0, 1.25, 1.6, 2.1, 2.8]


static func is_valid(grade: int) -> bool:
	return grade >= Grade.COMMON and grade <= Grade.LEGENDARY


static func is_max(grade: int) -> bool:
	return grade == Grade.LEGENDARY


static func next_grade(grade: int) -> int:
	assert(is_valid(grade) and not is_max(grade), "No existe un grado superior a %d" % grade)
	return grade + 1


static func display_name(grade: int) -> String:
	return _NAMES[grade] if is_valid(grade) else "?"


static func color(grade: int) -> Color:
	return _COLORS[grade] if is_valid(grade) else Color.WHITE


static func stat_multiplier(grade: int) -> float:
	return _STAT_MULTIPLIERS[grade] if is_valid(grade) else 1.0
