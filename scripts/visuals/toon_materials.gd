class_name ToonMaterials
extends RefCounted
## Fábrica de materiales estilizados compartidos. Se cachean para que todas
## las piezas del mismo color usen el mismo material (menos cambios de estado
## en la GPU, importante en móvil).

const OUTLINE_COLOR := Color(0.1, 0.07, 0.12)

static var _cache: Dictionary = {}


## Material sombreado tipo "toon" con brillo de borde.
static func toon(color: Color, rim: float = 0.3, outlined: bool = false, emission: Color = Color.BLACK, emission_energy: float = 1.0) -> StandardMaterial3D:
	var key := "toon|%s|%.2f|%s|%s|%.2f" % [color.to_html(), rim, outlined, emission.to_html(), emission_energy]
	if _cache.has(key):
		return _cache[key]
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	material.specular_mode = BaseMaterial3D.SPECULAR_TOON
	material.roughness = 0.75
	if rim > 0.0:
		material.rim_enabled = true
		material.rim = rim
		material.rim_tint = 0.5
	if emission != Color.BLACK:
		material.emission_enabled = true
		material.emission = emission
		material.emission_energy_multiplier = emission_energy
	if outlined:
		material.next_pass = outline()
	_cache[key] = material
	return material


## Material cuyo color viene del vértice o de la instancia del MultiMesh.
static func vertex_colored(rim: float = 0.0) -> StandardMaterial3D:
	var key := "vertex|%.2f" % rim
	if _cache.has(key):
		return _cache[key]
	var material := toon(Color.WHITE, rim).duplicate() as StandardMaterial3D
	material.vertex_color_use_as_albedo = true
	_cache[key] = material
	return material


## Sin iluminación (ojos, brillos, efectos).
static func unshaded(color: Color, transparent: bool = false, additive: bool = false) -> StandardMaterial3D:
	var key := "unshaded|%s|%s|%s" % [color.to_html(), transparent, additive]
	if _cache.has(key):
		return _cache[key]
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	if transparent or additive:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.no_depth_test = false
		material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	if additive:
		material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_cache[key] = material
	return material


## Contorno por "casco invertido": se dibuja la malla engordada con las caras
## frontales ocultas. Barato y suficiente para personajes.
static func outline() -> StandardMaterial3D:
	if _cache.has("outline"):
		return _cache["outline"]
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = OUTLINE_COLOR
	material.cull_mode = BaseMaterial3D.CULL_FRONT
	material.grow = true
	material.grow_amount = 0.022
	_cache["outline"] = material
	return material


## Superposición blanca para el destello al recibir daño.
static func flash(color: Color = Color(1, 1, 1, 0.85)) -> StandardMaterial3D:
	return unshaded(color, true)
