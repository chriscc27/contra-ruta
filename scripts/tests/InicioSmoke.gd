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
	var guard := 0
	while game.stage != game.Stage.DAY_TRANSITION and guard < 600:
		await process_frame
		guard += 1
	check(game.stage == game.Stage.DAY_TRANSITION, "El Lunes termina en el calendario de la semana")
	check(root.get_node("GameManager").current_day == 1, "Tras el prólogo empieza el Martes")
	await screenshot("inicio_calendario_martes")
	game._show_title()
	game._start_game()
	check(root.get_node("GameManager").money_bs == 0 and root.get_node("GameManager").notebook_entries.is_empty(), "Nueva partida limpia dinero y libreta")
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
	print("TÍTULO Y PRÓLOGO: %s" % ("OK" if failures == 0 else "%d fallos" % failures))
	quit(1 if failures else 0)
