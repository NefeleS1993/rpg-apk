class_name EnemyBarsOverlay
extends Control
## Barras de vida de enemigos proyectadas sobre la pantalla, más una flecha
## sobre el objetivo actual. Sólo se dibujan enemigos heridos o el objetivo,
## para no saturar la pantalla.

var camera: Camera3D
var combat: PlayerCombat

const WIDTH := 62.0
const HEIGHT := 8.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if camera == null:
		return
	var target: Enemy = combat.target if combat else null
	for node in get_tree().get_nodes_in_group(&"enemies"):
		var enemy := node as Enemy
		if enemy == null or not enemy.is_alive():
			continue
		var ratio := enemy.health.get_ratio()
		var is_target := enemy == target
		if ratio >= 1.0 and not is_target:
			continue
		var anchor := enemy.global_position + Vector3(0, enemy.get_bar_height(), 0)
		if camera.is_position_behind(anchor):
			continue
		var point := camera.unproject_position(anchor)
		var rect := Rect2(point.x - WIDTH * 0.5, point.y - HEIGHT, WIDTH, HEIGHT)
		draw_rect(rect.grow(2.0), Color(0.05, 0.04, 0.1, 0.8))
		draw_rect(Rect2(rect.position, Vector2(rect.size.x * ratio, rect.size.y)), Color(1.0, 0.32, 0.3) if is_target else Color(0.95, 0.5, 0.35))
		if is_target:
			var tip := Vector2(point.x, rect.position.y - 6.0)
			draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(-9, -12), tip + Vector2(9, -12)]), Color(1.0, 0.82, 0.3))
