extends SceneTree
## Recorrido de integración: prólogo, tres paradas, sospecha, libreta y deducción.
var game: Node
var failures := 0
var capture := false

func _initialize() -> void:
	capture = "--capture" in OS.get_cmdline_user_args()
	_run.call_deferred()

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func screenshot(filename: String) -> void:
	if capture:
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://export/" + filename + ".png")

func press(action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	game._unhandled_input(event)

func dialogue_key() -> void:
	var event := InputEventKey.new()
	event.physical_keycode = KEY_E
	event.pressed = true
	Input.parse_input_event(event)
	event = InputEventKey.new()
	event.physical_keycode = KEY_E
	event.pressed = false
	Input.parse_input_event(event)

func complete_dialogue() -> void:
	var box: DialogueBox = game.dialogue
	var count := box.lines.size()
	for index in count:
		await process_frame
		check(box.body.get_content_height() <= box.body.size.y, "Texto desbordado: " + box.body.text)
		dialogue_key()
		dialogue_key()
	await process_frame
	check(not is_instance_valid(box) or not box.active, "La conversación no terminó")
	await process_frame

func npc(id: String) -> CharacterNPC:
	for actor in game.world.npcs:
		if actor.character_id == id:
			return actor
	return null

func talk(id: String) -> void:
	var actor := npc(id)
	game.player.position = actor.position + Vector2(0, 23)
	press("interact")
	check(game.dialogue.active, "No se abrió la conversación con " + id)

func _run() -> void:
	game = load("res://scenes/core/Main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.audio.enabled = false
	for cue in ["blip", "knock", "bus", "voice", "whistle", "alarm", "door"]:
		var sound: AudioStreamWAV = game.audio._make(cue)
		check(sound.format == AudioStreamWAV.FORMAT_16_BITS and sound.data.size() > 0, "SFX PCM válido: " + cue)
	check(game.stage == game.Stage.TITLE, "Debe abrir el menú")
	await screenshot("inicio_menu")
	game._start_game()
	await process_frame
	check(game.world.scene_file_path.ends_with("Prologo.tscn"), "El prólogo necesita su propio cuarto")
	check(not game.player.can_move, "El prólogo debe detener al jugador")
	game.dialogue.advance()
	check(game.dialogue.line_index == 0, "La primera pulsación solo revela")
	game.dialogue._show_line()
	# Comprueba pausa, luego muestra la entrada de Valdivia en la captura.
	game._toggle_pause()
	check(not game.dialogue.visible and not game.dialogue.is_processing(), "La pausa debe detener el texto")
	game._toggle_pause()
	game.world.enter_valdivia()
	await create_timer(1.3).timeout
	await screenshot("inicio_prologo")
	await complete_dialogue()
	# Espera la secuencia: pantalla en negro con sonido de puerta, diálogo de salida de Samuel, caminata y viaje
	while not (is_instance_valid(game.dialogue) and game.dialogue.active and game.conversation == "prologo_salida"):
		await process_frame
	await complete_dialogue()
	while game.stage != game.Stage.STREET:
		await process_frame
	check(game.stage == game.Stage.STREET and game.stop_index == 0, "Debe llegar a San Pedro")
	check(game.world.get_node("Suelo") is TileMapLayer, "Debe conservar tiles de 32")
	check(game.player.get_node("Camera2D").limit_right == 1344, "San Pedro debe tener el recorrido ampliado")
	check(game.world.get_node("Suelo").get_cell_source_id(Vector2i(40, 10)) >= 0, "El suelo debe llegar al nuevo extremo")
	check(game.world.bus.scale == Vector2.ONE, "El minibús debe usar escala nativa")
	check(game.world.bus.texture.get_size() == Vector2(128, 64), "El minibús debe medir 128×64")
	await screenshot("inicio_san_pedro")
	game.player.position = Vector2(900, 500)
	press("interact")
	check(not game.dialogue.active, "No se debe hablar a distancia")
	talk("torrico")
	check(not game.player.can_move, "Hablar debe bloquear movimiento")
	await complete_dialogue()
	check(game.met_torrico, "Debe registrar a Torrico")
	game.player.position = Vector2(900, 500)
	press("action_secondary")
	check(not game.called_route, "Vocear lejos no completa el tutorial")
	game.voice_cooldown = 0.0
	game.player.position = Vector2(432, 380)
	press("action_secondary")
	check(game.called_route and game.cover_time == 4.0, "El voceo debe dar cuatro segundos de tapadera")
	game._toggle_pause()
	var old_time: float = game.stop_time
	await create_timer(0.1).timeout
	check(game.stop_time == old_time, "La pausa debe congelar el temporizador")
	await screenshot("inicio_libreta")
	game._toggle_pause()
	# Camino sin atravesar props: acera inferior hacia la vendedora.
	game.player.position = Vector2(400, 380)
	Input.action_press("move_down")
	await create_timer(1.45).timeout
	Input.action_release("move_down")
	Input.action_press("move_left")
	await create_timer(2.0).timeout
	Input.action_release("move_left")
	check(game.player.position.distance_to(npc("api").position) < 48, "La vendedora debe ser accesible a pie")
	press("interact")
	check(game.conversation == "api", "Debe poder preguntar en el api")
	await complete_dialogue()
	check(game.heard_tip, "Debe registrar el dato de api")
	game.player.position = game.world.bus_door
	press("interact")
	check(game.conversation == "subir", "Debe poder subir tras el tutorial")
	await complete_dialogue()
	await create_timer(1.7).timeout
	check(game.stop_index == 1, "La 131 debe llegar al Obelisco")
	game.set_process(false)
	var guard: CharacterNPC = game.world.guard
	check(game.player.get_node("Camera2D").limit_right == 1344, "Obelisco debe tener el recorrido ampliado")
	game.player.position = guard.position + Vector2(0, 70)
	await physics_frame
	game.world.tick(0.5, false)
	check(root.get_node("GameManager").suspicion > 0, "El cono debe detectar sin tapadera")
	root.get_node("GameManager").reset_suspicion()
	game.world.tick(0.5, true)
	check(root.get_node("GameManager").suspicion == 0, "Vocear debe proteger dentro del cono")
	# Un obstáculo real debe cortar el raycast.
	var blocker := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(50, 10)
	shape.shape = rectangle
	blocker.add_child(shape)
	blocker.position = guard.position + Vector2(0, 30)
	game.world.add_child(blocker)
	await physics_frame
	check(not game.world.cone.sees(game.player), "Las colisiones deben tapar la visión")
	blocker.queue_free()
	await physics_frame
	game._process(0.0)
	await screenshot("inicio_obelisco")
	game.player.position = guard.position + Vector2(0, 35)
	await physics_frame
	game._start_conversation("guardia")
	game._process(0.5)
	check(root.get_node("GameManager").suspicion > 0, "Interrogar en el cono debe subir sospecha incluso durante el diálogo")
	await complete_dialogue()
	root.get_node("GameManager").reset_suspicion()
	# Pista oculta: tres segundos detrás del guardia.
	for index in 34:
		game.player.position = guard.position - Vector2(0, 24)
		game.world.tick(0.1, true)
	check(root.get_node("GameManager").clues.has(&"radio_131"), "Debe poder oír la radio desde atrás")
	game.radio_announced = true
	game.set_process(true)
	talk("pasajero_1")
	await complete_dialogue()
	check(game.traits.has("Tiene un diente de oro"), "Debe anotar el diente de oro")
	game.player.position = game.world.bus_door
	press("interact")
	await complete_dialogue()
	await create_timer(1.7).timeout
	check(game.stop_index == 2, "Debe llegar a Pérez Velasco")
	check(game.world.zebras.size() == 2, "Debe haber dos cebras")
	check(game.player.get_node("Camera2D").limit_right == 1344, "Perez Velasco debe tener el recorrido ampliado")
	game.set_process(false)
	root.get_node("GameManager").reset_suspicion()
	game.player.position = Vector2(520, 320)
	await physics_frame
	game.world.tick(0.0, true)
	check(root.get_node("GameManager").suspicion == 30, "Cruzar fuera del paso debe sumar 30")
	game.player.position = Vector2(608, 400)
	game.world.tick(0.0, true)
	root.get_node("GameManager").reset_suspicion()
	game.player.position = Vector2(608, 320)
	game.world.tick(0.0, true)
	check(root.get_node("GameManager").suspicion == 0, "El paso peatonal debe ser seguro")
	game.player.position = Vector2(675, 450)
	game._process(0.0)
	await screenshot("inicio_perez")
	game.set_process(true)
	talk("sospechoso_0")
	await complete_dialogue()
	check(game.stage == game.Stage.CHOICE, "Observar debe abrir la decisión")
	await screenshot("inicio_deduccion")
	game._identify()
	check(game.wrong_guesses == 1, "Debe contar el error de identificación")
	check(not npc("sospechoso_0").visible, "El sospechoso equivocado debe irse")
	await complete_dialogue()
	root.get_node("GameManager").add_suspicion(100)
	check(game.stage == game.Stage.CAUGHT, "La sospecha máxima debe permitir reintentar")
	game._retry()
	check(game.stop_index == 2 and root.get_node("GameManager").suspicion == 0, "Reintentar debe conservar la parada y limpiar sospecha")
	check(game.traits.has("Tiene un diente de oro"), "El checkpoint debe conservar la libreta")
	talk("sospechoso_2")
	await complete_dialogue()
	game._identify()
	await create_timer(0.9).timeout
	check(game.conversation == "choco", "Debe reconocer al único con vaso y diente de oro")
	await screenshot("inicio_entrega")
	await complete_dialogue()
	check(game.stage == game.Stage.DEPARTURE, "Debe cerrar el acto con la botella")
	await screenshot("inicio_salida")
	# El temporizador lleva a la siguiente parada, sin bloquear la ruta.
	game._enter_street(1)
	game.stop_time = 0.0
	game._process(0.0)
	await create_timer(1.7).timeout
	check(game.stop_index == 2 and game.stage == game.Stage.STREET, "El fin del tiempo debe avanzar la ruta")
	game._show_title()
	game._start_game()
	check(not game.met_torrico and not game.called_route and not game.heard_tip, "Nueva partida debe limpiar objetivos")
	check(root.get_node("GameManager").clue_count() == 0, "Nueva partida debe limpiar pistas")
	var font := game.ui.theme.default_font as FontFile
	for character in "ñáéíóúü¿¡":
		check(font.has_char(character.unicode_at(0)), "La fuente debe incluir " + character)
	var layout_box := DialogueBox.new()
	game.ui.add_child(layout_box)
	for key in game.data:
		for entry in game.data[key]:
			layout_box.start([entry])
			await process_frame
			check(layout_box.body.get_content_height() <= layout_box.body.size.y, "Desborde en " + key + ": " + entry.text)
	layout_box.queue_free()
	print("INICIO Y ACTO 1: %s" % ("OK" if failures == 0 else "%d fallos" % failures))
	quit(1 if failures else 0)

