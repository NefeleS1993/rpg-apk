class_name DodgeButton
extends Control
## Botón táctil de esquiva (abajo a la derecha). Muestra el enfriamiento
## como un sector circular y se apaga si no hay resistencia suficiente.
## Gestiona su propio índice de toque para funcionar a la vez que el joystick.

signal pressed

@export var radius: float = 62.0
@export var margin: Vector2 = Vector2(70.0, 60.0)
## Zona de toque más generosa que el dibujo (dedos imprecisos).
@export var touch_scale: float = 1.35

var cooldown_ratio: float = 0.0
var has_stamina: bool = true

var _touch_index: int = -1
var _press_anim: float = 0.0
var _deny_anim: float = 0.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func get_center() -> Vector2:
	return size - margin - Vector2(radius, radius)


func flash_denied() -> void:
	_deny_anim = 1.0


func _input(event: InputEvent) -> void:
	if not event is InputEventScreenTouch:
		return
	var touch := event as InputEventScreenTouch
	if touch.pressed and _touch_index == -1 and touch.position.distance_to(get_center()) <= radius * touch_scale:
		_touch_index = touch.index
		_press_anim = 1.0
		pressed.emit()
		get_viewport().set_input_as_handled()
	elif not touch.pressed and touch.index == _touch_index:
		_touch_index = -1


func _process(delta: float) -> void:
	_press_anim = maxf(0.0, _press_anim - delta * 5.0)
	_deny_anim = maxf(0.0, _deny_anim - delta * 3.0)
	queue_redraw()


func _draw() -> void:
	var center := get_center()
	var r := radius * (1.0 - 0.08 * _press_anim)
	var ready_ := cooldown_ratio <= 0.0 and has_stamina
	var accent := Color(0.55, 0.92, 1.0) if ready_ else Color(0.6, 0.62, 0.7)
	if _deny_anim > 0.0:
		accent = accent.lerp(Color(1.0, 0.35, 0.3), _deny_anim)
	draw_circle(center, r, Color(0.06, 0.07, 0.14, 0.55))
	if cooldown_ratio > 0.0:
		var points := PackedVector2Array([center])
		var steps := 32
		for i in steps + 1:
			var angle := -PI * 0.5 + TAU * cooldown_ratio * float(i) / steps
			points.append(center + Vector2(cos(angle), sin(angle)) * r)
		draw_colored_polygon(points, Color(0, 0, 0, 0.45))
	draw_arc(center, r, 0.0, TAU, 48, accent, 4.0, true)
	if _press_anim > 0.0:
		draw_arc(center, r + 10.0 * (1.0 - _press_anim), 0.0, TAU, 48, Color(accent.r, accent.g, accent.b, _press_anim), 3.0, true)
	# Icono: doble chevrón con estela.
	var icon := Color(1, 1, 1, 0.95 if ready_ else 0.5)
	for i in 2:
		var x := center.x - 14.0 + i * 18.0
		draw_polyline(PackedVector2Array([Vector2(x - 8, center.y - 16), Vector2(x + 8, center.y), Vector2(x - 8, center.y + 16)]), icon, 6.0, true)
	for i in 3:
		var y := center.y - 10.0 + i * 10.0
		draw_line(Vector2(center.x - 40, y), Vector2(center.x - 28 + (i % 2) * 4, y), Color(icon.r, icon.g, icon.b, icon.a * 0.5), 3.0, true)
	var font := get_theme_default_font()
	draw_string_outline(font, Vector2(center.x - 60, center.y + r + 24), "ESQUIVA", HORIZONTAL_ALIGNMENT_CENTER, 120, 16, 5, Color(0, 0, 0, 0.6))
	draw_string(font, Vector2(center.x - 60, center.y + r + 24), "ESQUIVA", HORIZONTAL_ALIGNMENT_CENTER, 120, 16, Color(1, 1, 1, 0.85))
