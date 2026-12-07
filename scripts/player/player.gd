class_name Player
extends CharacterBody3D
## Orquestador del personaje jugable.
## Lee la entrada, decide el orden de actualización de los componentes y
## gestiona lo que comparten (resistencia, orientación, recibir golpes).
## Cada responsabilidad concreta vive en su propio nodo hijo.

signal stamina_changed(current: float, maximum: float)
signal died

@export var base_stats: StatBlock
@export var starting_weapon: WeaponData
@export var turn_sharpness: float = 16.0
@export var hurt_invulnerability: float = 0.6
@export var knockback_damping: float = 9.0

@onready var model: KnightModel = $Model
@onready var health: HealthComponent = $Health
@onready var level: LevelComponent = $Level
@onready var equipment: Equipment = $Equipment
@onready var movement: PlayerMovement = $Movement
@onready var dodge: PlayerDodge = $Dodge
@onready var combat: PlayerCombat = $Combat
@onready var animator: PlayerAnimator = $Animator

var stamina: float = 0.0
## Dirección de movimiento deseada en el mundo (longitud 0..1).
var move_input: Vector3 = Vector3.ZERO
## Dirección hacia la que mira el personaje.
var facing: Vector3 = Vector3(0, 0, 1)

var _move_velocity: Vector3 = Vector3.ZERO
var _knockback: Vector3 = Vector3.ZERO
var _stamina_regen_wait: float = 0.0
var _dodge_requested: bool = false


func _ready() -> void:
	InputSetup.ensure_actions()
	add_to_group(&"player")
	if base_stats == null:
		base_stats = StatBlock.new()
	if starting_weapon:
		equipment.equip(WeaponInstance.create(starting_weapon))
	health.set_max_health(get_max_health(), true)
	stamina = get_max_stamina()
	health.damaged.connect(_on_damaged)
	health.died.connect(_on_died)
	level.leveled_up.connect(_on_leveled_up)
	equipment.weapon_changed.connect(model.set_weapon_visual)
	model.set_weapon_visual(equipment.weapon)
	dodge.setup(self)
	combat.setup(self)
	animator.setup(self)


# --- Estadísticas derivadas ----------------------------------------------------

func get_max_health() -> int:
	return base_stats.max_health + base_stats.health_per_level * (level.level - 1)


func get_max_stamina() -> float:
	return base_stats.max_stamina


func get_move_speed() -> float:
	return base_stats.move_speed


func get_attack_bonus() -> int:
	return base_stats.attack_power + base_stats.attack_per_level * (level.level - 1)


# --- Bucle principal -------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(InputSetup.DODGE) and not event.is_echo():
		request_dodge()


## Punto de entrada común para teclado, mando y botón táctil.
func request_dodge() -> void:
	_dodge_requested = true


func _physics_process(delta: float) -> void:
	if health.is_dead:
		_move_velocity = _move_velocity.move_toward(Vector3.ZERO, 30.0 * delta)
		velocity = _move_velocity
		move_and_slide()
		return
	move_input = _read_move_input()
	if _dodge_requested:
		_dodge_requested = false
		if dodge.try_dodge(move_input):
			combat.cancel_attack()
	dodge.tick(delta)
	if dodge.is_active:
		_move_velocity = dodge.get_velocity()
	else:
		var speed := get_move_speed() * combat.get_move_multiplier()
		_move_velocity = movement.compute_velocity(_move_velocity, move_input, speed, delta)
	velocity = _move_velocity + _knockback
	velocity.y = 0.0
	_knockback *= exp(-knockback_damping * delta)
	move_and_slide()
	global_position.y = 0.0
	combat.tick(delta)
	_update_facing(delta)
	_regen_stamina(delta)


func _read_move_input() -> Vector3:
	var input := Input.get_vector(InputSetup.MOVE_LEFT, InputSetup.MOVE_RIGHT, InputSetup.MOVE_UP, InputSetup.MOVE_DOWN)
	if input == Vector2.ZERO:
		return Vector3.ZERO
	# Relativo a la cámara: "arriba" en pantalla es "al fondo" en el mundo.
	var right := Vector3.RIGHT
	var forward := Vector3.FORWARD
	var camera := get_viewport().get_camera_3d()
	if camera:
		right = Vector3(camera.global_basis.x.x, 0, camera.global_basis.x.z).normalized()
		forward = Vector3(-camera.global_basis.z.x, 0, -camera.global_basis.z.z).normalized()
	return (right * input.x - forward * input.y).limit_length(1.0)


func _update_facing(delta: float) -> void:
	var desired := facing
	var aim := combat.get_aim_direction()
	if dodge.is_active:
		desired = dodge.direction
	elif aim != Vector3.ZERO:
		desired = aim
	elif move_input.length_squared() > 0.01:
		desired = move_input.normalized()
	facing = desired
	var target_angle := atan2(desired.x, desired.z)
	model.rotation.y = lerp_angle(model.rotation.y, target_angle, 1.0 - exp(-turn_sharpness * delta))


# --- Resistencia -------------------------------------------------------------------

func consume_stamina(amount: float) -> bool:
	if stamina < amount:
		return false
	stamina -= amount
	_stamina_regen_wait = base_stats.stamina_regen_delay
	stamina_changed.emit(stamina, get_max_stamina())
	return true


func _regen_stamina(delta: float) -> void:
	if _stamina_regen_wait > 0.0:
		_stamina_regen_wait -= delta
		return
	if stamina < get_max_stamina():
		stamina = minf(get_max_stamina(), stamina + base_stats.stamina_regen * delta)
		stamina_changed.emit(stamina, get_max_stamina())


# --- Recibir daño ------------------------------------------------------------------

## Llamado por los ataques enemigos. Devuelve true si el golpe se aplicó.
func receive_hit(amount: int, source_position: Vector3, knockback_force: float) -> bool:
	if health.is_dead:
		return false
	if not health.can_be_damaged():
		if dodge.is_active:
			CombatFX.floating_text(global_position + Vector3(0, 1.8, 0), "¡Esquivado!", Color(0.55, 0.95, 1.0))
		return false
	var final_damage := maxi(1, amount - base_stats.defense)
	if not health.take_damage(final_damage, source_position):
		return false
	var away := global_position - source_position
	away.y = 0.0
	if away.length_squared() > 0.0001:
		_knockback = away.normalized() * knockback_force
	health.grant_iframes(hurt_invulnerability)
	return true


func _on_damaged(amount: int, _source_position: Vector3) -> void:
	CombatFX.damage_number(global_position + Vector3(0, 1.7, 0), amount, false, Color(1.0, 0.35, 0.3))
	CombatFX.shake(0.55)
	animator.play_hurt()


func _on_died() -> void:
	combat.cancel_attack()
	animator.play_death()
	died.emit()


func _on_leveled_up(_new_level: int) -> void:
	health.set_max_health(get_max_health(), true)
	stamina = get_max_stamina()
	stamina_changed.emit(stamina, get_max_stamina())
	CombatFX.level_up(global_position)
