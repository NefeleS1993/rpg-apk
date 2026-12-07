extends SceneTree
## Test de humo de la escena principal (headless):
## carga, simula unos segundos, comprueba que aparecen enemigos, mata al
## jugador, comprueba la pantalla de derrota y reinicia.
## Uso: godot --headless --path . -s res://tests/smoke_main.gd

var _failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, message: String) -> void:
	print(("  ✓ " if condition else "  ✗ ") + message)
	if not condition:
		_failures.append(message)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _run() -> void:
	var main := (load("res://scenes/main/main.tscn") as PackedScene).instantiate()
	root.add_child(main)
	current_scene = main
	await _frames(5)
	_check(main != null and main.is_inside_tree(), "la escena principal carga")
	var player := main.get_node("Player") as Player
	_check(player.health.current == player.health.max_health, "el jugador empieza con la vida completa")
	await _frames(180)
	_check(get_nodes_in_group(&"enemies").size() > 0, "aparecen enemigos")
	var stamina_before := player.stamina
	player.request_dodge()
	await _frames(2)
	_check(player.dodge.is_active or player.stamina < stamina_before, "la esquiva se activa y consume resistencia")
	_check(player.stamina <= stamina_before - player.dodge.stamina_cost + 1.0, "la esquiva cuesta %d de resistencia" % player.dodge.stamina_cost)
	await _frames(60)
	player.health.invulnerable = false
	player.health.grant_iframes(0.0)
	player.health.take_damage(99999, player.global_position)
	await _frames(120)
	var hud := main.get_node("HUD") as Hud
	var found_retry := false
	for button in hud.find_children("*", "Button", true, false):
		found_retry = found_retry or (button as Button).text.strip_edges() == "Reintentar"
	_check(found_retry, "aparece la pantalla de derrota con 'Reintentar'")
	hud.restart_requested.emit()
	await _frames(10)
	var new_player := current_scene.get_node("Player") as Player
	_check(new_player != null and not new_player.health.is_dead, "el reinicio crea un jugador vivo")
	print("\nSmoke: %s" % ("OK" if _failures.is_empty() else "%d fallos" % _failures.size()))
	quit(0 if _failures.is_empty() else 1)
