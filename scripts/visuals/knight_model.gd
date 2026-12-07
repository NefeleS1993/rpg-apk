class_name KnightModel
extends Node3D
## Modelo provisional del caballero, construido con primitivas estilizadas
## (proporciones "chibi": cabeza grande, cuerpo compacto).
##
## Interfaz pública para el animador (se mantendrá al cambiar a un .glb):
##   rig   → balanceo, inclinación y aplastamiento de todo el cuerpo.
##   body  → pivote central para la voltereta de la esquiva.
##   head, cape, leg_l, leg_r, arm_l (escudo), arm_r (espada), sword.
## Mira hacia +Z.

const CENTER_Y := 0.7

@export var tunic_color := Color(0.22, 0.4, 0.82)
@export var cape_color := Color(0.85, 0.22, 0.25)
@export var metal_color := Color(0.78, 0.82, 0.9)
@export var skin_color := Color(1.0, 0.82, 0.68)
@export var leather_color := Color(0.42, 0.27, 0.18)
@export var gold_color := Color(1.0, 0.78, 0.3)

var rig: Node3D
var body: Node3D
var head: Node3D
var cape: Node3D
var leg_l: Node3D
var leg_r: Node3D
var arm_l: Node3D
var arm_r: Node3D
var sword: Node3D

var _meshes: Array[MeshInstance3D] = []
var _blade_parts: Array[MeshInstance3D] = []


func _ready() -> void:
	_build()


func get_meshes() -> Array[MeshInstance3D]:
	return _meshes


## Aplica los colores del arma equipada (hoja y detalles) y el brillo de su calidad.
func set_weapon_visual(weapon: WeaponInstance) -> void:
	if weapon == null or weapon.data == null:
		return
	var glow := WeaponQuality.color(weapon.quality)
	var energy := 0.15 + 0.25 * weapon.quality
	var blade := ToonMaterials.toon(weapon.data.blade_color, 0.6, true, glow, energy)
	for part in _blade_parts:
		part.material_override = blade


## Superpone un color durante `duration` segundos a todas las piezas.
func flash(color: Color, duration: float) -> void:
	var overlay := ToonMaterials.flash(color)
	for mesh in _meshes:
		mesh.material_overlay = overlay
	await get_tree().create_timer(duration, false).timeout
	if not is_inside_tree():
		return
	for mesh in _meshes:
		mesh.material_overlay = null


# --- Construcción -----------------------------------------------------------

func _pivot(parent: Node3D, node_name: String, at: Vector3) -> Node3D:
	var node := Node3D.new()
	node.name = node_name
	node.position = at
	parent.add_child(node)
	return node


func _part(parent: Node3D, mesh: Mesh, color: Color, at: Vector3, scale_: Vector3 = Vector3.ONE, rotation_: Vector3 = Vector3.ZERO, outlined: bool = true, rim: float = 0.35) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = ToonMaterials.toon(color, rim, outlined)
	instance.position = at
	instance.scale = scale_
	instance.rotation = rotation_
	parent.add_child(instance)
	_meshes.append(instance)
	return instance


static func _sphere(radius: float, segments: int = 12) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = segments
	mesh.rings = maxi(4, int(segments / 2.0))
	return mesh


static func _capsule(radius: float, height: float) -> CapsuleMesh:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 10
	mesh.rings = 4
	return mesh


static func _cylinder(top: float, bottom: float, height: float, segments: int = 10) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = segments
	mesh.rings = 1
	return mesh


static func _box(size: Vector3) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = size
	return mesh


## Convierte una altura sobre el suelo en coordenada local del pivote `body`.
static func _y(height: float) -> float:
	return height - CENTER_Y


func _build() -> void:
	rig = _pivot(self, "Rig", Vector3.ZERO)
	body = _pivot(rig, "Body", Vector3(0, CENTER_Y, 0))

	# Piernas (pivote en la cadera).
	leg_l = _pivot(body, "LegL", Vector3(0.13, _y(0.52), 0))
	leg_r = _pivot(body, "LegR", Vector3(-0.13, _y(0.52), 0))
	for leg in [leg_l, leg_r]:
		_part(leg, _capsule(0.1, 0.46), leather_color.darkened(0.2), Vector3(0, -0.2, 0))
		_part(leg, _sphere(0.12, 8), leather_color.darkened(0.45), Vector3(0, -0.44, 0.04), Vector3(1.0, 0.7, 1.35))

	# Torso.
	_part(body, _capsule(0.27, 0.74), tunic_color, Vector3(0, _y(0.84), 0), Vector3(1, 1, 0.86))
	_part(body, _sphere(0.25), metal_color, Vector3(0, _y(0.94), 0.06), Vector3(1.08, 0.95, 0.72))
	_part(body, _cylinder(0.285, 0.3, 0.09), leather_color, Vector3(0, _y(0.62), 0), Vector3(1, 1, 0.88), Vector3.ZERO, false)
	_part(body, _box(Vector3(0.1, 0.08, 0.04)), gold_color, Vector3(0, _y(0.62), 0.26), Vector3.ONE, Vector3.ZERO, false)

	# Capa.
	cape = _pivot(body, "Cape", Vector3(0, _y(1.12), -0.2))
	_part(cape, _box(Vector3(0.5, 0.72, 0.04)), cape_color, Vector3(0, -0.36, -0.03), Vector3.ONE, Vector3(0.12, 0, 0))

	# Cabeza.
	head = _pivot(body, "Head", Vector3(0, _y(1.14), 0))
	_part(head, _sphere(0.29, 14), skin_color, Vector3(0, 0.19, 0))
	_part(head, _sphere(0.33, 14), metal_color, Vector3(0, 0.32, -0.02), Vector3(1.05, 0.74, 1.05))
	_part(head, _cylinder(0.37, 0.37, 0.04, 14), metal_color.darkened(0.15), Vector3(0, 0.24, -0.01), Vector3.ONE, Vector3.ZERO, false)
	_part(head, _box(Vector3(0.06, 0.2, 0.42)), cape_color, Vector3(0, 0.6, -0.04), Vector3.ONE, Vector3(-0.15, 0, 0))
	for side in [-1.0, 1.0]:
		var eye := _part(head, _capsule(0.034, 0.11), Color(0.08, 0.06, 0.1), Vector3(0.1 * side, 0.16, 0.27), Vector3.ONE, Vector3.ZERO, false, 0.0)
		eye.material_override = ToonMaterials.unshaded(Color(0.08, 0.06, 0.1))
		var cheek := _part(head, _sphere(0.045, 8), Color(1, 0.55, 0.55), Vector3(0.17 * side, 0.08, 0.24), Vector3(1, 0.6, 0.4), Vector3.ZERO, false, 0.0)
		cheek.material_override = ToonMaterials.unshaded(Color(1.0, 0.62, 0.6))

	# Brazo izquierdo con escudo (+X es la izquierda del personaje al mirar a +Z).
	arm_l = _pivot(body, "ArmL", Vector3(0.34, _y(1.02), 0))
	_part(arm_l, _sphere(0.13), metal_color, Vector3.ZERO)
	_part(arm_l, _capsule(0.085, 0.4), tunic_color, Vector3(0, -0.19, 0))
	_part(arm_l, _sphere(0.085, 8), leather_color, Vector3(0, -0.39, 0))
	var shield := _pivot(arm_l, "Shield", Vector3(0.1, -0.28, 0.06))
	shield.rotation = Vector3(0, -0.45, 0)
	_part(shield, _cylinder(0.31, 0.31, 0.05, 14), gold_color, Vector3.ZERO, Vector3.ONE, Vector3(0, 0, PI * 0.5))
	_part(shield, _cylinder(0.27, 0.27, 0.07, 14), tunic_color.darkened(0.1), Vector3(0.012, 0, 0), Vector3.ONE, Vector3(0, 0, PI * 0.5), false)
	_part(shield, _sphere(0.08, 8), gold_color, Vector3(0.05, 0, 0), Vector3(0.5, 1, 1), Vector3.ZERO, false)

	# Brazo derecho con espada.
	arm_r = _pivot(body, "ArmR", Vector3(-0.34, _y(1.02), 0))
	_part(arm_r, _sphere(0.13), metal_color, Vector3.ZERO)
	_part(arm_r, _capsule(0.085, 0.4), tunic_color, Vector3(0, -0.19, 0))
	_part(arm_r, _sphere(0.085, 8), leather_color, Vector3(0, -0.39, 0))
	sword = _pivot(arm_r, "Sword", Vector3(0, -0.4, 0.02))
	sword.rotation = Vector3(0.2, 0, 0)
	_part(sword, _cylinder(0.03, 0.03, 0.16, 6), leather_color, Vector3(0, 0.02, 0), Vector3.ONE, Vector3.ZERO, false)
	_part(sword, _sphere(0.045, 6), gold_color, Vector3(0, 0.12, 0), Vector3.ONE, Vector3.ZERO, false)
	_part(sword, _box(Vector3(0.28, 0.05, 0.07)), gold_color, Vector3(0, -0.08, 0))
	_blade_parts.append(_part(sword, _box(Vector3(0.075, 0.66, 0.025)), metal_color, Vector3(0, -0.44, 0)))
	var tip := PrismMesh.new()
	tip.size = Vector3(0.075, 0.13, 0.025)
	_blade_parts.append(_part(sword, tip, metal_color, Vector3(0, -0.835, 0), Vector3.ONE, Vector3(0, 0, PI)))
