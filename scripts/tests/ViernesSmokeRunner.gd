extends Node
## Recorrido automatizado completo del Día 5 (Viernes: El Prado · La Foto + Calle Linares · La Cita).

var game: Node
var gm: Node
var failures := 0
var capture := false


func _ready() -> void:
	capture = "--capture" in OS.get_cmdline_user_args()
	_run.call_deferred()


func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("  FAIL · ", message)
	else:
		print("  ok · ", message)


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func screenshot(filename: String) -> void:
	if capture and DisplayServer.get_name() != "headless":
		DirAccess.make_dir_recursive_absolute("res://export/viernes")
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_tree().root.get_texture().get_image().save_png("res://export/viernes/" + filename + ".png")


func finish_dialogue() -> void:
	var guard := 0
	while is_instance_valid(game.level) and game.level.dialogue.active and guard < 150:
		var box: DialogueBox = game.level.dialogue
		check(box.body.get_content_height() <= box.body.size.y + 1, "Texto cabe: " + box.body.text.substr(0, 40))
		box.advance()
		box.advance()
		await get_tree().process_frame
		guard += 1


func _run() -> void:
	print("==================================================")
	print("SMOKE TEST: DÍA 5 · VIERNES COMPLETO")
	print("==================================================")

	gm = get_tree().root.get_node("GameManager")
	game = load("res://scenes/core/Main.tscn").instantiate()
	get_tree().root.add_child(game)
	await get_tree().process_frame
	game.audio.enabled = false

	# 1. Validar síntesis de audio procedural nuevo del Viernes
	print("\n--- 1. Validando audio procedural de Viernes ---")
	for cue in ["camera_shutter", "water_faucet"]:
		var s: AudioStreamWAV = game.audio._make(cue)
		check(s != null and s.data.size() > 0, "SFX nuevo de Viernes sintetizado: " + cue)

	# 2. Iniciar Viernes desde el menú de capítulos
	print("\n--- 2. Iniciando Viernes desde Checkpoint ---")
	game.start_day_from_menu(GameManager.Day.VIERNES)
	await get_tree().process_frame
	await wait(0.1)

	# Cerrar cortina de transición de día si está presente
	for c in game.ui.get_children():
		if c is DayTransition:
			c.close()
	await wait(0.15)

	check(gm.current_day == GameManager.Day.VIERNES, "Día actual es VIERNES")
	check(gm.money_bs >= 60, "Samuel posee fondos suficientes para la semana (%d Bs.)" % gm.money_bs)
	check(gm.inventory.get("has_mm_template", false), "Samuel porta la plantilla milimetrada de El Choco")
	check(gm.inventory.get("saw_contador_key", false), "Samuel tiene memorizado el llavero del Contador")

	# 3. Validar Acto 1: Viernes Prado (Av. 16 de Julio · 16:45)
	print("\n--- 3. Validando Acto 1: El Prado (La Foto en el Mostrador) ---")
	var guard := 0
	while not (is_instance_valid(game.level) and game.level is ViernesPrado) and guard < 100:
		await wait(0.05)
		guard += 1

	check(game.level is ViernesPrado, "Nivel instanciado es ViernesPrado")
	var vp: ViernesPrado = game.level as ViernesPrado

	check(vp.world_width == 3200 and vp.world_height == 960, "Mapa de El Prado cargado con tamaño completo (3200x960)")
	check(not vp.is_inside_shop, "Samuel inicia afuera en la acera de El Prado (X=140)")
	check(vp.player.visible, "Samuel está visible en pantalla")
	check(vp.camera.position.length() < 30.0, "Cámara correctamente centrada en Samuel (offset local Vector2(0, -10))")
	check(vp.v_phase == vp.ViernesPhase.LLEGADA_PRADO, "Fase inicial es LLEGADA_PRADO")
	check(is_instance_valid(vp.vagoneta_valdivia_prop), "Vagoneta Valdivia estacionada en la rampa exterior")
	check(is_instance_valid(vp.escolta_viernes), "Escolta armado de Valdivia custodiando afuera")
	check(is_instance_valid(vp.cajas_distraccion), "Cajas de archivo presentes en la rampa como distracción")
	await screenshot("01_viernes_prado_inicio_samuel")

	await finish_dialogue()

	# Entrada a la confitería y briefing de Doña Julia
	print("\n--- 3b. Entrada a la Confitería y Briefing de Doña Julia ---")
	vp.enter_shop()
	await get_tree().process_frame
	check(vp.is_inside_shop, "Samuel entra a la Confitería de Doña Julia")
	check(vp.v_phase == vp.ViernesPhase.BRIEFING or vp.v_phase == vp.ViernesPhase.DISTRACCION, "Fase de briefing o distracción activa")
	await finish_dialogue()
	check(vp.v_phase == vp.ViernesPhase.DISTRACCION, "Fase avanzada a DISTRACCION tras el diálogo de Doña Julia")

	# 4. Fase 2: Distracción de la Esquina
	print("\n--- 4. Probando Distracción en la Rampa ---")
	vp._trigger_distraction()
	await get_tree().process_frame
	check(vp.v_phase == vp.ViernesPhase.PREPARAR_PEDIDO, "Fase avanzada a PREPARAR_PEDIDO tras caída de cajas")
	check(vp.distraction_timer > 0.0, "Temporizador de distracción activo")
	await finish_dialogue()

	# Esperar llegada de Méndez al mostrador
	guard = 0
	while (vp.contador == null or not is_instance_valid(vp.contador)) and guard < 100:
		await wait(0.05)
		guard += 1
	check(is_instance_valid(vp.contador), "Lic. Méndez entra físicamente a la confitería")

	# Esperar a que Méndez llegue al mostrador y active SERVIR_CAFE
	guard = 0
	while vp.v_phase != vp.ViernesPhase.SERVIR_CAFE and guard < 100:
		await wait(0.05)
		guard += 1
	check(vp.v_phase == vp.ViernesPhase.SERVIR_CAFE, "Fase avanzada a SERVIR_CAFE con Méndez en el mostrador")
	await wait(0.1)
	await finish_dialogue()

	# 5. Fase 3: Servicio de Café y Manchón Accidental
	print("\n--- 5. Probando Servicio de Café y Manchón Accidental ---")
	vp.tray_hud.add_item("cafe_negro")
	vp.tray_hud.add_item("diario")
	vp._deliver_mendez_coffee()
	await get_tree().process_frame
	check(vp.v_phase == vp.ViernesPhase.BANO_FOTO, "Fase avanzada a BANO_FOTO tras tropiezo y manchón")
	check(is_instance_valid(vp.saco_mendez_prop) and vp.saco_mendez_prop.visible, "Saco del Contador apoyado en el mostrador")
	await finish_dialogue()

	# 6. Fase 4: Minijuego Cenital de Foto en el Mostrador
	print("\n--- 6. Probando Minijuego KeyPhotoMinigame ---")
	vp._open_photo_minigame()
	await get_tree().process_frame
	check(is_instance_valid(vp.active_photo_mg), "KeyPhotoMinigame activo en pantalla")
	var mg: KeyPhotoMinigame = vp.active_photo_mg as KeyPhotoMinigame

	# Simular botón de pánico
	mg._toggle_newspaper_cover()
	check(mg._is_covered, "Botón de pánico [Shift]: mostrador tapado con El Diario")
	mg._toggle_newspaper_cover()
	check(not mg._is_covered, "Botón de pánico liberado: mostrador expuesto para fotografiar")

	# Simular calibración y captura Cara A
	mg._key_pos = mg._target_slot
	mg._focus_val = mg._target_focus
	mg._attempt_capture_photo()
	check(mg._side_a_done, "Foto Cara A capturada exitosamente")

	# Simular volteo de llave y captura Cara B
	mg._flip_key()
	check(mg._is_flipped, "Llave volteada con tecla [F]")
	mg._focus_val = mg._target_focus
	mg._attempt_capture_photo()
	check(mg._side_b_done, "Foto Cara B capturada exitosamente")

	# Esperar cierre del minijuego
	guard = 0
	while is_instance_valid(vp.active_photo_mg) and guard < 60:
		await wait(0.05)
		guard += 1

	check(gm.has_item("has_photo_key"), "Inventario registra 'has_photo_key'")
	check(gm.has_plan(&"foto_llave"), "Libreta completa la pieza del plan 'foto_llave'")
	await finish_dialogue()

	# 7. Fase 5: Salida del Contador y Cierre hacia Calle Linares
	print("\n--- 7. Probando Salida Limpia del Contador ---")
	guard = 0
	while vp.v_phase != vp.ViernesPhase.DESPACHO_LINARES and guard < 120:
		if is_instance_valid(game.level) and game.level.dialogue.active:
			await finish_dialogue()
		await wait(0.05)
		guard += 1
	check(vp.v_phase == vp.ViernesPhase.DESPACHO_LINARES, "Fase avanzada a DESPACHO_LINARES tras despedida de Méndez")
	await finish_dialogue()

	# Ejecutar salida a Calle Linares
	vp._exit_to_calle_linares()
	await get_tree().process_frame
	check(vp.finished, "Acto 1 de Viernes marcado como completado")

	# 8. Validar Transición Automática a Acto 2 (Calle Linares Noche)
	print("\n--- 8. Validando Transición al Acto 2: Calle Linares ---")
	guard = 0
	while not (is_instance_valid(game.level) and game.level is ViernesLinaresNoche) and guard < 160:
		if game.stage == game.Stage.DAY_TRANSITION:
			for c in game.ui.get_children():
				if c is DayTransition:
					c.close()
		await wait(0.05)
		guard += 1

	check(game.level is ViernesLinaresNoche, "Main.gd avanzó automáticamente al Acto 2: Calle Linares")
	check(gm.has_item("has_photo_key"), "Samuel mantiene 'has_photo_key' en Calle Linares")

	# 9. Validar que todas las líneas de viernes_prado.json caben en DialogueBox
	print("\n--- 9. Validando ajuste de textos en DialogueBox ---")
	var box := DialogueBox.new()
	game.ui.add_child(box)
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogues/viernes_prado.json"))
	for k in data.keys():
		for entry in data[k]:
			box.start([entry])
			box.advance()
			check(box.body.get_content_height() <= box.body.size.y + 1, "Cabe viernes_prado[%s]: %s" % [k, entry["text"].substr(0, 32)])
	box.queue_free()

	# 10. Reporte final
	print("\n==================================================")
	if failures == 0:
		print("VIERNES COMPLETO: TODO OK (0 fallos)")
		print("==================================================")
		get_tree().quit(0)
	else:
		printerr("VIERNES COMPLETO: FALLARON %d PRUEBAS" % failures)
		print("==================================================")
		get_tree().quit(1)
