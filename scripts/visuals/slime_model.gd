class_name SlimeModel
extends Node3D
## Modelo provisional de slime: cuerpo gelatinoso con brillo, ojos con cejas
## enfadadas y un brote de musgo en la cabeza (identidad del bosque de Éter).
## `rig` tiene el pivote en el suelo: escalarlo aplasta/estira sin hundirse.
## Mira hacia +Z.

var rig: Node3D
var body: MeshInstance3D

var _meshes: Array[MeshInstance3D] = []
var _body_color := Color(0.4, 0.85, 0.4)
var _built := false


func _ready() -> void:
	if not _built:
		_build()


func apply_data(data: EnemyData) -> void:
	_body_color = data.body_color
	if _built:
		for child in get_children():
			child.free()
		_meshes.clear()
	_build(data.accent_color)


func get_meshes() -> Array[MeshInstance3D]:
	return _meshes


func flash(color: Color, duration: float) -> void:
	set_overlay(ToonMaterials.flash(color))
	await get_tree().create_timer(duration, false).timeout
	if is_inside_tree():
		set_overlay(null)


func set_overlay(material: Material) -> void:
	for mesh in _meshes:
		mesh.material_overlay = material


func _part(parent: Node3D, mesh: Mesh, material: Material, at: Vector3, scale_: Vector3 = Vector3.ONE, rotation_: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	instance.scale = scale_
	instance.rotation = rotation_
	parent.add_child(instance)
	_meshes.append(instance)
	return instance


static func _sphere(radius: float, segments: int = 14) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = segments
	mesh.rings = maxi(4, int(segments / 2.0))
	return mesh


func _build(accent: Color = Color(0.3, 0.65, 0.25)) -> void:
	_built = true
	rig = Node3D.new()
	rig.name = "Rig"
	add_child(rig)
	var gel := ToonMaterials.toon(_body_color, 0.75, true)
	body = _part(rig, _sphere(0.6, 16), gel, Vector3(0, 0.46, 0), Vector3(1.0, 0.78, 1.0))
	_part(rig, _sphere(0.66, 14), ToonMaterials.toon(_body_color.darkened(0.15), 0.4), Vector3(0, 0.08, 0), Vector3(1.0, 0.18, 1.0))
	# Brillo especular falso.
	_part(rig, _sphere(0.1, 8), ToonMaterials.unshaded(Color(1, 1, 1)), Vector3(-0.24, 0.76, 0.32), Vector3(1.0, 0.65, 0.5), Vector3(0, 0, 0.5))
	_part(rig, _sphere(0.045, 6), ToonMaterials.unshaded(Color(1, 1, 1)), Vector3(-0.36, 0.64, 0.38))
	# Cara.
	var white := ToonMaterials.toon(Color(1, 1, 1), 0.0)
	var dark := ToonMaterials.unshaded(Color(0.07, 0.05, 0.1))
	for side in [-1.0, 1.0]:
		_part(rig, _sphere(0.12, 10), white, Vector3(0.19 * side, 0.58, 0.47), Vector3(1, 1.1, 0.6))
		_part(rig, _sphere(0.065, 8), dark, Vector3(0.18 * side, 0.56, 0.54), Vector3(1, 1.15, 0.6))
		var brow := BoxMesh.new()
		brow.size = Vector3(0.17, 0.035, 0.04)
		_part(rig, brow, dark, Vector3(0.18 * side, 0.73, 0.5), Vector3.ONE, Vector3(0, 0, -0.45 * side))
	var mouth := CapsuleMesh.new()
	mouth.radius = 0.03
	mouth.height = 0.16
	_part(rig, mouth, dark, Vector3(0, 0.4, 0.55), Vector3.ONE, Vector3(0, 0, PI * 0.5))
	# Brote de musgo.
	var stem := CylinderMesh.new()
	stem.top_radius = 0.02
	stem.bottom_radius = 0.035
	stem.height = 0.2
	stem.radial_segments = 6
	_part(rig, stem, ToonMaterials.toon(accent.darkened(0.2), 0.2), Vector3(0.05, 0.98, -0.02), Vector3.ONE, Vector3(0, 0, -0.2))
	var leaf := ToonMaterials.toon(accent, 0.3, true)
	_part(rig, _sphere(0.09, 8), leaf, Vector3(0.14, 1.08, -0.02), Vector3(1.4, 0.35, 0.8), Vector3(0, 0, 0.5))
	_part(rig, _sphere(0.08, 8), leaf, Vector3(-0.03, 1.1, 0.0), Vector3(1.3, 0.35, 0.8), Vector3(0, 0.4, -0.6))
