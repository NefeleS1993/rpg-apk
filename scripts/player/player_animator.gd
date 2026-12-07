class_name PlayerAnimator
extends Node
## Animación procedural del caballero a partir del estado del jugador.
## Sólo LEE estado y mueve pivotes del modelo; no toma decisiones de juego.
## Cuando haya modelo con esqueleto, se sustituye este script por uno que
## alimente un AnimationTree con las mismas señales.

const REST_ARM_R := Vector3(-0.5, 0.0, 0.12)
const REST_ARM_L := Vector3(-0.25, 0.0, -0.12)
const GHOST_INTERVAL := 0.045

var _player: Player
var _model: KnightModel
var _time: float = 0.0
var _move_blend: float = 0.0
var _swinging: bool = false
var _dead: bool = false
var _ghost_timer: float = 0.0
var _attack_tween: Tween
var _dodge_tween: Tween


func setup(player: Player) -> void:
	_player = player
	_model = player.model
	player.combat.attack_started.connect(_on_attack_started)
	player.dodge.dodge_started.connect(_on_dodge_started)
	_model.arm_r.rotation = REST_ARM_R
	_model.arm_l.rotation = REST_ARM_L


func _process(delta: float) -> void:
	if _player == null or _dead:
		return
	_time += delta
	var planar := Vector2(_player.velocity.x, _player.velocity.z).length()
	var target_blend := 0.0 if _player.dodge.is_active else clampf(planar / _player.get_move_speed(), 0.0, 1.0)
	_move_blend = lerpf(_move_blend, target_blend, 1.0 - exp(-12.0 * delta))

	var phase := _time * 10.5
	var stride := sin(phase) * _move_blend
	_model.leg_l.rotation.x = stride * 0.85
	_model.leg_r.rotation.x = -stride * 0.85
	_model.arm_l.rotation = REST_ARM_L + Vector3(-stride * 0.45, 0, 0)
	if not _swinging:
		_model.arm_r.rotation = REST_ARM_R + Vector3(stride * 0.4, 0, 0)

	var breathing := sin(_time * 2.4)
	_model.rig.position.y = absf(sin(phase)) * 0.085 * _move_blend + breathing * 0.012 * (1.0 - _move_blend)
	_model.rig.rotation.x = lerpf(_model.rig.rotation.x, 0.16 * _move_blend, 1.0 - exp(-10.0 * delta))
	_model.cape.rotation.x = 0.1 + _move_blend * 0.55 + sin(phase * 0.5) * 0.07 * _move_blend + breathing * 0.03
	_model.head.rotation.x = -0.06 * _move_blend + breathing * 0.02

	if _player.dodge.is_active:
		_ghost_timer -= delta
		if _ghost_timer <= 0.0:
			_ghost_timer = GHOST_INTERVAL
			CombatFX.afterimage(_model)
	else:
		_ghost_timer = 0.0


func _on_attack_started(_target: Enemy, duration: float) -> void:
	_swinging = true
	if _attack_tween:
		_attack_tween.kill()
	var windup := duration * 0.48
	var strike := duration * 0.14
	var recover := duration * 0.38
	_attack_tween = create_tween()
	# Preparación: brazo atrás a la derecha; golpe rápido hacia la izquierda.
	_attack_tween.tween_property(_model.arm_r, "rotation", Vector3(-1.45, -1.35, 0.0), windup).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_attack_tween.parallel().tween_property(_model.rig, "rotation:y", -0.35, windup)
	_attack_tween.tween_property(_model.arm_r, "rotation", Vector3(-1.4, 1.15, 0.0), strike).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	_attack_tween.parallel().tween_property(_model.rig, "rotation:y", 0.45, strike)
	_attack_tween.tween_property(_model.arm_r, "rotation", REST_ARM_R, recover).set_trans(Tween.TRANS_SINE)
	_attack_tween.parallel().tween_property(_model.rig, "rotation:y", 0.0, recover)
	_attack_tween.tween_callback(func() -> void: _swinging = false)


func _on_dodge_started(_direction: Vector3) -> void:
	if _attack_tween:
		_attack_tween.kill()
		_swinging = false
		_model.rig.rotation.y = 0.0
	if _dodge_tween:
		_dodge_tween.kill()
	var duration := _player.dodge.duration
	_model.body.rotation.x = 0.0
	_model.rig.scale = Vector3(1.2, 0.75, 1.2)
	_dodge_tween = create_tween()
	_dodge_tween.tween_property(_model.body, "rotation:x", TAU, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_dodge_tween.parallel().tween_property(_model.rig, "scale", Vector3.ONE, duration * 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_dodge_tween.tween_callback(func() -> void: _model.body.rotation.x = 0.0)
	CombatFX.burst(_player.global_position + Vector3(0, 0.15, 0), Color(0.85, 0.75, 0.6), 10, 2.5, 0.16, 0.4, -4.0, 80.0)


func play_hurt() -> void:
	_model.flash(Color(1.0, 0.25, 0.25, 0.75), 0.12)
	var tween := create_tween()
	tween.tween_property(_model.rig, "scale", Vector3(1.15, 0.85, 1.15), 0.05)
	tween.tween_property(_model.rig, "scale", Vector3.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func play_death() -> void:
	_dead = true
	if _attack_tween:
		_attack_tween.kill()
	if _dodge_tween:
		_dodge_tween.kill()
	_model.body.rotation.x = 0.0
	var tween := create_tween()
	tween.tween_property(_model.rig, "rotation:x", -PI * 0.5, 0.45).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(_model.rig, "position:y", 0.25, 0.45)
	tween.parallel().tween_property(_model.arm_r, "rotation", Vector3(-2.6, 0.4, 0.6), 0.4)
