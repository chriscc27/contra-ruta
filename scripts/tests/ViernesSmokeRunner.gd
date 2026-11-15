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
	check(not vp.is_inside_shop, "Samuel inicia afuera en la acera sur de El Prado (X=240)")
	check(vp.player.visible, "Samuel está visible en pantalla")
	check(vp.camera.position.length() < 30.0, "Cámara correctamente centrada en Samuel (offset local Vector2(0, -10))")
	check(vp.v_phase == vp.ViernesPhase.LLEGADA_PRADO, "Fase inicial es LLEGADA_PRADO")
	check(is_instance_valid(vp.vagoneta_valdivia_prop), "Vagoneta Valdivia estacionada en la rampa exterior")
	check(is_instance_valid(vp.escolta_viernes), "Escolta armado de Valdivia custodiando afuera")
	check(is_instance_valid(vp.varita), "Varita de Tránsito presente en el cruce central de El Prado")
	await screenshot("01_viernes_prado_inicio_samuel")

	await finish_dialogue()

	# Intentar entrar antes de distraer al escolta debe estar bloqueado
	print("\n--- 3b. Intento de entrada y avistamiento de vagoneta ---")
	vp.enter_shop()
	await get_tree().process_frame
	check(not vp.is_inside_shop, "Entrada a cafetería bloqueada mientras el escolta vigila la rampa")

	# Avistar vagoneta y pasar a AVISAR_VARITA
	vp._spot_vagoneta()
	check(vp.v_phase == vp.ViernesPhase.AVISAR_VARITA, "Fase avanzada a AVISAR_VARITA al divisar la vagoneta mal aparcada")
	await finish_dialogue()

	# 4. Denuncia al Varita de Tránsito y discusión con el escolta
	print("\n--- 4. Denuncia al Varita y despeje de la rampa ---")
	vp._trigger_varita_distraction()
	await get_tree().process_frame
	check(vp.v_phase == vp.ViernesPhase.DISCUSION_TRANSITO, "Fase avanzada a DISCUSION_TRANSITO con Varita confrontando al chofer")
	await finish_dialogue()

	# Entrada limpia a la cafetería con los guardias distraídos
	vp.enter_shop()
	await get_tree().process_frame
	check(vp.is_inside_shop, "Samuel entra a la Cafetería de Doña Julia")
	check(vp.v_phase == vp.ViernesPhase.HABLAR_CON_JULIA, "Fase inicial en cafetería es HABLAR_CON_JULIA (movimiento libre sin bloqueo)")

	# Samuel se aproxima a Doña Julia y presiona [E]
	vp._talk_julia()
	await get_tree().process_frame
	check(not vp.tray_hud.visible, "Bandeja oculta durante saludo de Doña Julia (no tapa diálogos)")
	await finish_dialogue()
	check(vp.v_phase == vp.ViernesPhase.PREPARAR_PEDIDO, "Fase avanzada a PREPARAR_PEDIDO tras hablar con Doña Julia")
	check(vp.tray_hud.visible, "Bandeja visible al preparar pedido de café y queque para Méndez")

	# Esperar llegada de Méndez al mostrador
	guard = 0
	while (vp.contador == null or not is_instance_valid(vp.contador)) and guard < 100:
		await wait(0.05)
		guard += 1
	check(is_instance_valid(vp.contador), "Lic. Méndez entra físicamente a la cafetería")

	# Esperar a que Méndez llegue al mostrador y active SERVIR_CAFE
	guard = 0
	while vp.v_phase != vp.ViernesPhase.SERVIR_CAFE and guard < 100:
		await wait(0.05)
		guard += 1
	check(vp.v_phase == vp.ViernesPhase.SERVIR_CAFE, "Fase avanzada a SERVIR_CAFE con Méndez en el mostrador")
	await wait(0.1)
	await finish_dialogue()
	check(vp.tray_hud.visible, "Bandeja visible con pedido activo de Méndez en el mostrador")

	# 5. Fase 3: Servicio de Café y Manchón Accidental
	print("\n--- 5. Probando Servicio de Café y Manchón Accidental ---")
	check(not vp._mendez_coffee_delivered, "Méndez aún no atendido")
	vp._pick_up_queque()
	check(vp.tray_hud.has_item("queque"), "Queque casero añadido a la bandeja durante SERVIR_CAFE")
	vp.tray_hud.add_item("cafe_negro")
	vp._deliver_mendez_coffee()
	await get_tree().process_frame
	await finish_dialogue()

	# Méndez sale al baño exterior y Julia da la instrucción
	guard = 0
	while vp.v_phase != vp.ViernesPhase.BANO_FOTO and guard < 100:
		if is_instance_valid(game.level) and game.level.dialogue.active:
			await finish_dialogue()
		await wait(0.05)
		guard += 1
	check(vp.v_phase == vp.ViernesPhase.BANO_FOTO, "Fase avanzada a BANO_FOTO tras tropiezo y salida de Méndez al baño")
	check(is_instance_valid(vp.saco_mendez_prop) and vp.saco_mendez_prop.visible, "Saco del Contador apoyado en el mostrador")
	if is_instance_valid(game.level) and game.level.dialogue.active:
		await finish_dialogue()
	check(not vp.tray_hud.visible, "Bandeja oculta tras entregar pedido durante minijuego de foto")

	# 6. Fase 4: Minijuego Cenital de Foto en el Mostrador
	print("\n--- 6. Probando Minijuego KeyPhotoMinigame ---")
	vp._open_photo_minigame()
	await get_tree().process_frame
	check(is_instance_valid(vp.active_photo_mg), "KeyPhotoMinigame activo en pantalla")
	var mg: KeyPhotoMinigame = vp.active_photo_mg as KeyPhotoMinigame

	# Simular botón de pánico
	mg._toggle_newspaper_cover()
	check(mg._is_covered, "Botón de pánico [Shift]: mostrador tapado con el paño")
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

	# Simular devolución de la llave al saco de Méndez con el ratón
	mg._snap_key_to_saco(true)

	# Esperar cierre del minijuego
	guard = 0
	while is_instance_valid(vp.active_photo_mg) and guard < 60:
		await wait(0.05)
		guard += 1

	check(gm.has_item("has_photo_key"), "Inventario registra 'has_photo_key'")
	check(gm.has_plan(&"foto_llave"), "Libreta completa la pieza del plan 'foto_llave'")

	# Verificación anti-bugs/huecos: no debe permitirse reabrir el minijuego de fotos ni interactuar de nuevo con el saco
	vp._open_photo_minigame()
	check(not is_instance_valid(vp.active_photo_mg), "Hueco evitado: KeyPhotoMinigame no se puede reabrir una vez obtenida la foto")
	check(not vp.mendez_bano_active, "Temporizador de baño desactivado tras tomar la foto")

	if is_instance_valid(game.level) and game.level.dialogue.active:
		await finish_dialogue()

	# 7. Fase 5: Salida del Contador, Despacho de Doña Julia (18:00) y Merienda
	print("\n--- 7. Probando Salida Limpia del Contador y Recogida del Saco ---")
	guard = 0
	while vp.v_phase != vp.ViernesPhase.DESPACHO_JULIA and guard < 160:
		if is_instance_valid(game.level) and game.level.dialogue.active:
			await finish_dialogue()
		await wait(0.05)
		guard += 1
	check(vp.v_phase == vp.ViernesPhase.DESPACHO_JULIA, "Fase avanzada a DESPACHO_JULIA tras salida física total de Méndez")
	check(not is_instance_valid(vp.contador), "Lic. Méndez ha salido completamente de la cafetería")
	check(not vp.saco_mendez_prop.visible, "Saco recogido del mostrador por Méndez (ya no está visible)")
	if is_instance_valid(game.level) and game.level.dialogue.active:
		await finish_dialogue()

	# 7b. Salida a El Prado al atardecer (18:00) y Compra de Merienda
	print("\n--- 7b. Salida a El Prado (18:00) y Compra de Merienda en La Alameda ---")
	vp.exit_shop()
	await get_tree().process_frame
	check(not vp.is_inside_shop, "Samuel sale a El Prado a las 18:00")
	check(vp.v_phase == vp.ViernesPhase.MERIENDA_PRADO, "Fase avanzada a MERIENDA_PRADO al salir a la calle")
	if is_instance_valid(game.level) and game.level.dialogue.active:
		await finish_dialogue()

	# Comprar Api caliente en el puesto tradicional
	check(is_instance_valid(vp.puesto_api_prop), "Puesto de Api de Doña Gregoria presente en La Alameda")
	vp._buy_merienda_api()
	await get_tree().process_frame
	if is_instance_valid(game.level) and game.level.dialogue.active:
		await finish_dialogue()
	check(vp.v_phase == vp.ViernesPhase.BANCA_TIME_LAPSE, "Fase avanzada a BANCA_TIME_LAPSE tras comprar api")

	# 7c. Sentarse en la banca, Time-lapse de 18:00 a 19:00 y Encendido Nocturno
	print("\n--- 7c. Descanso en Banca de La Alameda y Caída de la Noche (18:00 a 19:00) ---")
	vp.on_sat_down()
	await get_tree().process_frame
	if is_instance_valid(game.level) and game.level.dialogue.active:
		await finish_dialogue()

	# Esperar a que el time-lapse complete la transición hacia las 19:00
	guard = 0
	while vp.v_phase != vp.ViernesPhase.RUMBO_PARAGUAS and guard < 180:
		if is_instance_valid(game.level) and game.level.dialogue.active:
			await finish_dialogue()
		await wait(0.05)
		guard += 1

	check(vp.v_phase == vp.ViernesPhase.RUMBO_PARAGUAS, "Fase avanzada a RUMBO_PARAGUAS a las 19:00")
	check(vp._night_active, "Sistema de iluminación nocturna activado en El Prado")
	check(TrafficVehicle.night_mode_enabled, "Tráfico vehicular con faros y luces traseras nocturnas activadas")
	check(vp.prado_lights.size() > 0 and vp.prado_lights[0].enabled, "Faroles de La Alameda y aceras encendidos")
	if is_instance_valid(game.level) and game.level.dialogue.active:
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
