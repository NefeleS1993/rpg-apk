class_name PropFactory
extends RefCounted
## Mallas low-poly facetadas para decorado provisional, generadas a partir de
## primitivas de Godot. Se cachean: cada malla se crea una sola vez.
## Sustituibles por modelos .glb CC0 sin cambiar ArenaBuilder (ver docs/ASSETS.md).

static var _cache: Dictionary = {}


## Convierte una primitiva en una malla de caras planas (look low-poly) y,
## opcionalmente, desplaza sus vértices para que parezca irregular.
static func faceted(source: PrimitiveMesh, jitter: float = 0.0, jitter_seed: int = 0) -> ArrayMesh:
	var arrays := source.get_mesh_arrays()
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var displaced := PackedVector3Array()
	displaced.resize(vertices.size())
	var bounds := AABB(vertices[0], Vector3.ZERO)
	for i in vertices.size():
		var vertex := vertices[i]
		bounds = bounds.expand(vertex)
		if jitter > 0.0:
			# Semilla por posición: vértices duplicados se desplazan igual (sin grietas).
			var key := Vector3i(roundi(vertex.x * 1000.0), roundi(vertex.y * 1000.0), roundi(vertex.z * 1000.0))
			var rng := RandomNumberGenerator.new()
			rng.seed = hash(key) ^ jitter_seed
			vertex += Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * jitter
		displaced[i] = vertex
	var center := bounds.get_center()
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for t in range(0, indices.size(), 3):
		var a := displaced[indices[t]]
		var b := displaced[indices[t + 1]]
		var c := displaced[indices[t + 2]]
		var normal := (b - a).cross(c - a)
		if normal.length_squared() < 1e-10:
			continue
		normal = normal.normalized()
		if normal.dot((a + b + c) / 3.0 - center) < 0.0:
			normal = -normal
		for vertex in [a, b, c]:
			tool.set_normal(normal)
			tool.add_vertex(vertex)
	return tool.commit()


## Une varias mallas (con su transformación) en una sola.
static func merge(parts: Array) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for part: Array in parts:
		tool.append_from(part[0], 0, part[1])
	return tool.commit()


static func _cached(key: String, builder: Callable) -> Mesh:
	if not _cache.has(key):
		_cache[key] = builder.call()
	return _cache[key]


static func cone(radial_segments: int = 7) -> Mesh:
	return _cached("cone%d" % radial_segments, func() -> Mesh:
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.0
		mesh.bottom_radius = 1.0
		mesh.height = 1.0
		mesh.radial_segments = radial_segments
		mesh.rings = 1
		return faceted(mesh, 0.05, radial_segments))


static func trunk() -> Mesh:
	return _cached("trunk", func() -> Mesh:
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.6
		mesh.bottom_radius = 1.0
		mesh.height = 1.0
		mesh.radial_segments = 6
		mesh.rings = 1
		return faceted(mesh))


## Esfera irregular facetada: copas de árbol, arbustos, rocas.
static func blob(variant: int = 0, roughness: float = 0.12) -> Mesh:
	return _cached("blob%d_%.2f" % [variant, roughness], func() -> Mesh:
		var mesh := SphereMesh.new()
		mesh.radius = 1.0
		mesh.height = 2.0
		mesh.radial_segments = 8
		mesh.rings = 5
		return faceted(mesh, roughness, 1000 + variant))


static func prism_column(variant: int = 0) -> Mesh:
	return _cached("column%d" % variant, func() -> Mesh:
		var mesh := CylinderMesh.new()
		mesh.top_radius = 1.0
		mesh.bottom_radius = 1.0
		mesh.height = 1.0
		mesh.radial_segments = 8
		mesh.rings = 2
		return faceted(mesh, 0.06, 2000 + variant))


static func flagstone() -> Mesh:
	return _cached("flagstone", func() -> Mesh:
		var mesh := CylinderMesh.new()
		mesh.top_radius = 1.0
		mesh.bottom_radius = 1.0
		mesh.height = 1.0
		mesh.radial_segments = 6
		mesh.rings = 1
		return faceted(mesh, 0.05, 77))


static func crystal() -> Mesh:
	return _cached("crystal", func() -> Mesh:
		var mesh := SphereMesh.new()
		mesh.radius = 1.0
		mesh.height = 2.0
		mesh.radial_segments = 6
		mesh.rings = 2
		return faceted(mesh))


static func box() -> Mesh:
	return _cached("box", func() -> Mesh:
		var mesh := BoxMesh.new()
		mesh.size = Vector3.ONE
		return mesh)


static func grass_tuft() -> Mesh:
	return _cached("grass", func() -> Mesh:
		var blade := PrismMesh.new()
		blade.size = Vector3(0.1, 0.32, 0.02)
		var parts := []
		for i in 3:
			var angle := TAU * i / 3.0
			var xform := Transform3D(Basis(Vector3.UP, angle).rotated(Vector3(cos(angle), 0, sin(angle)), 0.25), Vector3(cos(angle) * 0.05, 0.16, sin(angle) * 0.05))
			parts.append([blade, xform])
		return merge(parts))


static func flower() -> Mesh:
	return _cached("flower", func() -> Mesh:
		var petal := SphereMesh.new()
		petal.radius = 0.05
		petal.height = 0.06
		petal.radial_segments = 5
		petal.rings = 2
		var parts := []
		for i in 5:
			var angle := TAU * i / 5.0
			parts.append([petal, Transform3D(Basis(), Vector3(cos(angle) * 0.055, 0.12, sin(angle) * 0.055))])
		return merge(parts))
