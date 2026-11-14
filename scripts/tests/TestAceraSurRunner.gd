extends Node

var failures := 0
var game: Node
var gm: Node

func check(cond: bool, msg: String) -> void:
	if not cond:
		failures += 1
		print("  FAIL: %s" % msg)
	else:
		print("  ok · %s" % msg)

func _ready() -> void:
	call_deferred("_run")

func wait_stage(scene_name: String) -> void:
	var guard := 0
	while not (is_instance_valid(game.level) and game.level.name == scene_name and game.stage == game.Stage.DAY) and guard < 600:
		if game.stage == game.Stage.DAY_TRANSITION:
			for c in game.ui.get_children():
				if c is DayTransition:
					c.close()
		await get_tree().process_frame
		guard += 1
	await get_tree().process_frame

func _run() -> void:
	print("--- TEST ACERA SUR INTERACCIONES Y ABORDAJE ---")
	gm = get_tree().root.get_node("GameManager")
	game = load("res://scenes/core/Main.tscn").instantiate()
	get_tree().root.add_child(game)
	await get_tree().process_frame

	game.start_day_from_menu(gm.Day.JUEVES)
	await wait_stage("JuevesPrado")

	var prado = game.level
	check(prado != null, "JuevesPrado cargado correctamente")

	# Cerrar diálogo intro
	while prado.dialogue.active:
		prado.dialogue.advance()
		prado.dialogue.advance()
		await get_tree().process_frame

	# 1. Verificar registro de paradas y vendedores
	check(prado.transit_stops.size() == 4, "Hay 4 paradas de transporte en la acera sur (total %d)" % prado.transit_stops.size())
	check(prado.ambient_vendors.size() >= 7, "Hay al menos 7 vendedores ambulantes con voceo (total %d)" % prado.ambient_vendors.size())
	gm.money_bs = 100

	# 2. Probar interacción [E] con NPCs de la acera sur
	var targets := [
		{"name": "Estudiante Sopocachi", "pos": Vector2(360, 830)},
		{"name": "Señora Parada 1", "pos": Vector2(385, 832)},
		{"name": "Heladero Ambulante", "pos": Vector2(550, 855)},
		{"name": "Carrito de Helados", "pos": Vector2(525, 860)},
		{"name": "Casera del Api", "pos": Vector2(825, 855)},
		{"name": "Chofer Trufi Miraflores", "pos": Vector2(1115, 820)},
		{"name": "Oficinista Parada 2", "pos": Vector2(1185, 830)},
		{"name": "Anticuchera", "pos": Vector2(1360, 860)},
		{"name": "Casera de Maní", "pos": Vector2(1450, 855)},
		{"name": "Voceador Minibús", "pos": Vector2(1580, 850)},
		{"name": "Canillita", "pos": Vector2(1730, 855)},
		{"name": "Oficinista Fila Calacoto", "pos": Vector2(2055, 830)},
		{"name": "Cholita Fila Calacoto", "pos": Vector2(2080, 832)},
		{"name": "Salchipapero", "pos": Vector2(2335, 855)},
		{"name": "Estudiante UMSA Parada 4", "pos": Vector2(2825, 830)},
		{"name": "Florista Sur", "pos": Vector2(2970, 855)}
	]

	for t in targets:
		prado.player.position = t["pos"] + Vector2(0, 10)
		await get_tree().process_frame
		var inter: Dictionary = prado._nearest_interactable()
		check(not inter.is_empty(), "Detecta interacción con [E] cerca de %s" % t["name"])
		if not inter.is_empty():
			inter["action"].call()
			await get_tree().process_frame
			check(prado.dialogue.active, "Abre diálogo al presionar [E] con %s" % t["name"])
			while prado.dialogue.active:
				prado.dialogue.advance()
				prado.dialogue.advance()
				await get_tree().process_frame

	# 3. Probar sistema de abordaje en Parada 1
	var stop1: Dictionary = prado.transit_stops[0]
	var initial_queue_size: int = stop1["queue"].size()
	check(initial_queue_size >= 2, "La Parada 1 tiene cola de pasajeros inicial (%d)" % initial_queue_size)
	prado.player.position = Vector2(100, 100) # lejos
	await get_tree().process_frame

	prado._trigger_passenger_board(stop1)
	check(stop1["queue"].size() == initial_queue_size - 1, "Un pasajero sale de la cola para abordar (restan %d)" % stop1["queue"].size())

	# Esperar animación de abordaje y reposición
	await get_tree().create_timer(1.6).timeout
	check(stop1["boarded_count"] == 1, "Contador de abordajes incrementa a 1")

	print("\nRESULTADO FINAL:")
	if failures == 0:
		print("TEST ACERA SUR: TODO OK (0 fallos)")
		get_tree().quit(0)
	else:
		print("TEST ACERA SUR: %d FALLOS" % failures)
		get_tree().quit(1)
