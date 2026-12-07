class_name Hud
extends CanvasLayer
## Interfaz de juego. Conecta los controles con el jugador y muestra
## avisos (subida de nivel, ayuda inicial, derrota).

signal restart_requested

@onready var enemy_bars: EnemyBarsOverlay = $EnemyBars
@onready var status_panel: StatusPanel = $StatusPanel
@onready var joystick: TouchJoystick = $Joystick
@onready var dodge_button: DodgeButton = $DodgeButton

var _player: Player
var _vignette: TextureRect
var _toast: Label
var _counter: Label
var _fps: Label
var _game_over: Control
var _kills: int = 0


func _ready() -> void:
	_build_vignette()
	_build_labels()


func bind(player: Player, camera: Camera3D) -> void:
	_player = player
	enemy_bars.camera = camera
	enemy_bars.combat = player.combat
	status_panel.bind(player)
	dodge_button.pressed.connect(player.request_dodge)
	player.dodge.dodge_failed.connect(dodge_button.flash_denied)
	player.health.damaged.connect(_on_player_damaged)
	player.level.leveled_up.connect(func(level: int) -> void: show_toast("¡NIVEL %d!" % level, Color(1.0, 0.82, 0.3)))
	player.died.connect(_on_player_died)
	var hint := "Muévete con el joystick · Pulsa ESQUIVA" if OS.has_feature("mobile") else "WASD para moverte · ESPACIO para esquivar"
	show_toast(hint, Color(1, 1, 1), 3.5)


func show_update(info: UpdateChecker.ReleaseInfo) -> void:
	if _player and _player.health.is_dead:
		return
	var dialog := UpdateDialog.new()
	add_child(dialog)
	dialog.open(info)


func register_kill() -> void:
	_kills += 1
	_counter.text = "✦ %d" % _kills
	var tween := _counter.create_tween()
	_counter.scale = Vector2(1.3, 1.3)
	tween.tween_property(_counter, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(_delta: float) -> void:
	if _player:
		dodge_button.cooldown_ratio = _player.dodge.get_cooldown_ratio()
		dodge_button.has_stamina = _player.stamina >= _player.dodge.stamina_cost
	if _fps.visible:
		_fps.text = "%d FPS" % Engine.get_frames_per_second()


# --- Avisos -----------------------------------------------------------------------

func show_toast(text: String, color: Color, duration: float = 1.6) -> void:
	_toast.text = text
	_toast.modulate = Color(color, 0.0)
	_toast.pivot_offset = _toast.size * 0.5
	_toast.scale = Vector2(0.7, 0.7)
	var tween := _toast.create_tween()
	tween.set_parallel(true)
	tween.tween_property(_toast, "modulate:a", 1.0, 0.15)
	tween.tween_property(_toast, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.chain().tween_interval(duration)
	tween.chain().tween_property(_toast, "modulate:a", 0.0, 0.4)


func _on_player_damaged(_amount: int, _source: Vector3) -> void:
	_vignette.modulate.a = 0.85
	var tween := _vignette.create_tween()
	tween.tween_property(_vignette, "modulate:a", 0.0, 0.5)


func _on_player_died() -> void:
	joystick.visible = false
	dodge_button.visible = false
	await get_tree().create_timer(1.0).timeout
	_build_game_over()


# --- Construcción --------------------------------------------------------------

func _build_vignette() -> void:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(0.85, 0.05, 0.05, 0.0))
	gradient.set_color(1, Color(0.85, 0.05, 0.05, 0.7))
	gradient.add_point(0.55, Color(0.85, 0.05, 0.05, 0.0))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.05, 1.05)
	texture.width = 256
	texture.height = 256
	_vignette = TextureRect.new()
	_vignette.texture = texture
	_vignette.stretch_mode = TextureRect.STRETCH_SCALE
	_vignette.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vignette.modulate.a = 0.0
	add_child(_vignette)
	move_child(_vignette, 0)
	_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)


func _make_label(font_size: int, outline: int) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_constant_override("outline_size", outline)
	label.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.1, 0.9))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	return label


func _build_labels() -> void:
	_toast = _make_label(40, 12)
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_toast.offset_left = -400
	_toast.offset_right = 400
	_toast.offset_top = 120
	_toast.offset_bottom = 180
	_toast.modulate.a = 0.0

	_counter = _make_label(26, 8)
	_counter.text = "✦ 0"
	_counter.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_counter.offset_left = -180
	_counter.offset_right = -30
	_counter.offset_top = 26
	_counter.offset_bottom = 60
	_counter.pivot_offset = Vector2(150, 17)
	_counter.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45))

	_fps = _make_label(14, 4)
	_fps.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_fps.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_fps.offset_left = -180
	_fps.offset_right = -30
	_fps.offset_top = 62
	_fps.offset_bottom = 80
	_fps.modulate.a = 0.6
	_fps.visible = OS.is_debug_build()


func _build_game_over() -> void:
	_game_over = Control.new()
	_game_over.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_game_over)
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.02, 0.08, 0.0)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_game_over.add_child(dim)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 18)
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	_game_over.add_child(box)
	var title := Label.new()
	title.text = "HAS CAÍDO"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_constant_override("outline_size", 16)
	title.add_theme_color_override("font_color", Color(1.0, 0.42, 0.38))
	title.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.05))
	box.add_child(title)
	var summary := Label.new()
	summary.text = "Nivel %d  ·  %d slimes derrotados" % [_player.level.level, _kills]
	summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	summary.add_theme_font_size_override("font_size", 22)
	box.add_child(summary)
	var button := Button.new()
	button.text = "  Reintentar  "
	button.custom_minimum_size = Vector2(260, 72)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", 28)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.95, 0.72, 0.25)
	normal.set_corner_radius_all(36)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(1.0, 0.82, 0.4)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	button.add_theme_color_override("font_color", Color(0.15, 0.08, 0.05))
	button.add_theme_color_override("font_hover_color", Color(0.15, 0.08, 0.05))
	button.add_theme_color_override("font_pressed_color", Color(0.15, 0.08, 0.05))
	button.pressed.connect(func() -> void: restart_requested.emit())
	box.add_child(button)
	box.modulate.a = 0.0
	var tween := _game_over.create_tween()
	tween.set_parallel(true)
	tween.tween_property(dim, "color:a", 0.65, 0.5)
	tween.tween_property(box, "modulate:a", 1.0, 0.5)
