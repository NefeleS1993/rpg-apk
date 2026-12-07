class_name MeshBatcher
extends RefCounted
## Agrupa instancias de la misma malla+material en un MultiMeshInstance3D.
## Cientos de piezas de decorado cuestan unas pocas llamadas de dibujo.

var _batches: Dictionary = {}


func add(mesh: Mesh, material: Material, xform: Transform3D, color: Color = Color.WHITE, cast_shadow: bool = true) -> void:
	var key := "%d|%d|%s" % [mesh.get_instance_id(), material.get_instance_id(), cast_shadow]
	if not _batches.has(key):
		_batches[key] = {"mesh": mesh, "material": material, "shadow": cast_shadow, "xforms": [], "colors": []}
	_batches[key]["xforms"].append(xform)
	_batches[key]["colors"].append(color)


func commit(parent: Node3D) -> void:
	for key: String in _batches:
		var batch: Dictionary = _batches[key]
		var xforms: Array = batch["xforms"]
		var multimesh := MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.use_colors = true
		multimesh.mesh = batch["mesh"]
		multimesh.instance_count = xforms.size()
		for i in xforms.size():
			multimesh.set_instance_transform(i, xforms[i])
			multimesh.set_instance_color(i, batch["colors"][i])
		var instance := MultiMeshInstance3D.new()
		instance.multimesh = multimesh
		instance.material_override = batch["material"]
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if batch["shadow"] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(instance)
	_batches.clear()
