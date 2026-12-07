class_name PlayerMovement
extends Node
## Aceleración y frenado hacia la velocidad deseada.
## Valores altos = respuesta inmediata (lo esperado en un móvil), pero sin
## los saltos bruscos de asignar la velocidad directamente.

@export var acceleration: float = 55.0
@export var deceleration: float = 70.0


func compute_velocity(current: Vector3, direction: Vector3, max_speed: float, delta: float) -> Vector3:
	var target := direction * max_speed
	var rate := acceleration if direction.length_squared() > 0.0001 else deceleration
	return current.move_toward(target, rate * delta)
