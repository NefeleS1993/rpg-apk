class_name StatusPanel
extends Control
## Panel superior izquierdo: insignia de nivel con anillo de experiencia,
## barra de vida (con "rastro" del daño reciente) y barra de resistencia.

const GOLD := Color(1.0, 0.8, 0.32)
const HP_FILL := Color(0.92, 0.26, 0.3)
const HP_TRAIL := Color(1.0, 0.85, 0.6)
const STAMINA_FILL := Color(0.4, 0.88, 0.55)
const XP_FILL := Color(0.5, 0.88, 1.0)
const BACK := Color(0.06, 0.06, 0.12, 0.78)

@export var origin: Vector2 = Vector2(26, 22)
@export var health_width: float = 290.0
@export var stamina_width: float = 220.0

var _player: Player
var _hp: float = 1.0
var _hp_trail: float = 1.0
var _trail_wait: float = 0.0
var _stamina: float = 1.0
var _xp: float = 0.0
var _stamina_flash: float = 0.0
var _level_pop: float = 0.0
var _boxes: Dictionary = {}


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func bind(player: Player) -> void:
	_player = player
	player.health.damaged.connect(func(_amount: int, _source: Vector3) -> void: _trail_wait = 0.45)
	player.dodge.dodge_failed.connect(func() -> void: _stamina_flash = 1.0)
	player.level.leveled_up.connect(func(_level: int) -> void: _level_pop = 1.0)


func _process(delta: float) -> void:
	if _player == null:
		return
	var smooth := 1.0 - exp(-14.0 * delta)
	_hp = lerpf(_hp, _player.health.get_ratio(), smooth)
	if _trail_wait > 0.0:
		_trail_wait -= delta
	elif _hp_trail > _hp:
		_hp_trail = maxf(_hp, _hp_trail - delta * 0.6)
	if _hp_trail < _hp:
		_hp_trail = _hp
	_stamina = lerpf(_stamina, _player.stamina / _player.get_max_stamina(), smooth)
	_xp = lerpf(_xp, _player.level.get_progress(), smooth)
	_stamina_flash = maxf(0.0, _stamina_flash - delta * 2.5)
	_level_pop = maxf(0.0, _level_pop - delta * 1.5)
	queue_redraw()


func _box(color: Color, radius: int, border: Color = Color.TRANSPARENT) -> StyleBoxFlat:
	var key := "%s|%d|%s" % [color.to_html(), radius, border.to_html()]
	if not _boxes.has(key):
		var box := StyleBoxFlat.new()
		box.bg_color = color
		box.set_corner_radius_all(radius)
		box.anti_aliasing = true
		if border.a > 0.0:
			box.border_color = border
			box.set_border_width_all(2)
		_boxes[key] = box
	return _boxes[key]


func _draw_bar(rect: Rect2, fill: Color, ratio: float, trail_ratio: float = -1.0, trail_color: Color = Color.WHITE) -> void:
	var radius := int(rect.size.y * 0.5)
	draw_style_box(_box(BACK, radius, Color(1, 1, 1, 0.18)), rect.grow(3.0))
	var inner := rect
	if trail_ratio > ratio and trail_ratio * inner.size.x >= rect.size.y:
		draw_style_box(_box(trail_color, radius), Rect2(inner.position, Vector2(inner.size.x * trail_ratio, inner.size.y)))
	if ratio * inner.size.x >= rect.size.y:
		var fill_rect := Rect2(inner.position, Vector2(inner.size.x * ratio, inner.size.y))
		draw_style_box(_box(fill, radius), fill_rect)
		# Reflejo superior para dar volumen.
		var shine := Rect2(fill_rect.position + Vector2(4, 2), Vector2(maxf(0.0, fill_rect.size.x - 8.0), fill_rect.size.y * 0.32))
		draw_style_box(_box(Color(1, 1, 1, 0.22), int(shine.size.y * 0.5)), shine)


func _draw() -> void:
	if _player == null:
		return
	var font := get_theme_default_font()
	var badge := origin + Vector2(38, 38)
	var badge_radius := 34.0 * (1.0 + 0.18 * _level_pop)
	draw_circle(badge, badge_radius + 6.0, BACK)
	draw_arc(badge, badge_radius + 3.0, -PI * 0.5, -PI * 0.5 + TAU * _xp, 48, XP_FILL, 5.0, true)
	draw_circle(badge, badge_radius - 4.0, Color(0.16, 0.13, 0.24))
	draw_arc(badge, badge_radius - 4.0, 0.0, TAU, 48, GOLD, 3.0, true)
	var level_text := str(_player.level.level)
	draw_string(font, badge + Vector2(-40, -17), "NV", HORIZONTAL_ALIGNMENT_CENTER, 80, 12, Color(GOLD, 0.9))
	draw_string_outline(font, badge + Vector2(-40, 15), level_text, HORIZONTAL_ALIGNMENT_CENTER, 80, 30, 6, Color(0, 0, 0, 0.5))
	draw_string(font, badge + Vector2(-40, 15), level_text, HORIZONTAL_ALIGNMENT_CENTER, 80, 30, Color(1, 1, 1))

	var bar_x := origin.x + 92.0
	var hp_rect := Rect2(bar_x, origin.y + 14.0, health_width, 22.0)
	_draw_bar(hp_rect, HP_FILL, _hp, _hp_trail, HP_TRAIL)
	var hp_text := "%d / %d" % [_player.health.current, _player.health.max_health]
	draw_string_outline(font, Vector2(hp_rect.position.x + 10, hp_rect.position.y + 17), hp_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 5, Color(0, 0, 0, 0.6))
	draw_string(font, Vector2(hp_rect.position.x + 10, hp_rect.position.y + 17), hp_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1, 1, 1))

	var stamina_rect := Rect2(bar_x, origin.y + 46.0, stamina_width, 11.0)
	var stamina_color := STAMINA_FILL.lerp(Color(1.0, 0.3, 0.25), _stamina_flash)
	_draw_bar(stamina_rect, stamina_color, _stamina)
	# Marcas de coste de esquiva sobre la barra de resistencia.
	var cost_ratio := _player.dodge.stamina_cost / _player.get_max_stamina()
	var mark := cost_ratio
	while mark < 0.999:
		var x := stamina_rect.position.x + stamina_rect.size.x * mark
		draw_line(Vector2(x, stamina_rect.position.y), Vector2(x, stamina_rect.end.y), Color(0, 0, 0, 0.45), 2.0)
		mark += cost_ratio
