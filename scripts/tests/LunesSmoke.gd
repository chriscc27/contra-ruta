extends SceneTree
## Smoke test exhaustivo para Día 1 (Lunes: "El Ultimátum") y despertar del Martes.
var game: Node
var failures := 0
var capture := false


func _initialize() -> void:
	capture = "--capture" in OS.get_cmdline_user_args()
	_run.call_deferred()


func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error("LUNES SMOKE FAIL: " + message)


func screenshot(filename: String) -> void:
	if capture and DisplayServer.get_name() != "headless":
		await process_frame
		await RenderingServer.frame_post_draw
		DirAccess.make_dir_recursive_absolute("res://export/lunes")
		root.get_texture().get_image().save_png("res://export/lunes/" + filename + ".png")


func press_action(action: String) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	Input.parse_input_event(ev)
	var rel := InputEventAction.new()
	rel.action = action
	rel.pressed = false
	Input.parse_input_event(rel)


func wait_until(cond: Callable, max_sec: float = 10.0) -> bool:
	var elapsed := 0.0
	while not cond.call() and elapsed < max_sec:
		await create_timer(0.05).timeout
		elapsed += 0.05
	return cond.call()


func complete_dialogue() -> void:
	var box: DialogueBox = game.dialogue
	var guard_iters := 0
	while is_instance_valid(box) and box.active and guard_iters < 40:
		guard_iters += 1
		await process_frame
		check(box.body.get_content_height() <= box.body.size.y, "Texto desbordado: " + box.body.text)
		box.advance()
		box.advance()
	await process_frame
	check(not is_instance_valid(box) or not box.active, "La conversación no cerró correctamente")


func _run() -> void:
	game = load("res://scenes/core/Main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	var gm := root.get_node("GameManager")
	game.audio.enabled = false

	# 1. Verifica fuente y SFX del Día Lunes (incluyendo nuevos de ambientación)
	var font := game.ui.theme.default_font as FontFile
	for ch in "ñáéíóúü¿¡ÑÁÉÍÓÚÜ·[]":
		check(font.has_char(ch.unicode_at(0)), "Falta glifo en m5x7.ttf: " + ch)
	for cue in ["blip", "knock", "alarm", "door", "door_close", "door_locked", "paper", "cloth", "footstep", "ceramic", "wood_tap", "notebook", "bed_tuck", "switch", "night_breeze", "sleep_chime", "radio_tune", "water_splash", "tea_sip", "alarm_clock", "yawn"]:
		var wav: AudioStreamWAV = game.audio._make(cue)
		check(wav.format == AudioStreamWAV.FORMAT_16_BITS and wav.data.size() > 0, "SFX válido requerido: " + cue)

	# 2. Inicia partida desde menú
	if game.stage == game.Stage.SPLASH:
		game._finish_splash()
		await process_frame
	check(game.stage == game.Stage.TITLE, "Debe comenzar en TITLE")
	game._start_game()
	await process_frame
	check(game.world.scene_file_path.ends_with("Prologo.tscn"), "Debe cargar Prologo.tscn")
	check(game.world.get("valdivia") == null and game.world.get("badge") == null, "No deben existir restos de Fiscal Valdivia ni placa")
	check(game.world.in_intro and not game.player.can_move, "Debe iniciar en introducción de tarde 18:00 sin movimiento libre")
	check(game.world.sunset_overlay.visible and game.world.room_modulate.color.r > 0.95, "Debe iniciar con iluminación cálida de tarde 18:00")
	await create_timer(0.65).timeout
	await screenshot("01_tarde_1800")

	# 3. Termina intro de tarde -> entra Don Torrico y Doña Julia
	await complete_dialogue()
	var ok := await wait_until(func(): return game.conversation == "visita_ultimatum" and game.dialogue.active, 10.0)
	check(ok, "Debe iniciar visita_ultimatum tras entrar Torrico y Julia (stage=%s conv=%s)" % [game.stage, game.conversation])
	await process_frame
	check(game.objective.text == "Escucha a Don Torrico y Doña Julia", "HUD debe indicar escuchar la visita (got: %s)" % game.objective.text)
	check(game.world.torrico.visible and game.world.julia.visible, "Don Torrico y Doña Julia deben entrar al cuarto")
	check(game.world.torrico.texture_path.ends_with("torrico_32x48.png"), "Sprite correcto para Torrico")
	check(game.world.julia.texture_path.ends_with("vendedora_32x48.png"), "Sprite correcto para Doña Julia")
	
	for line in game.dialogue.lines:
		var t: String = str(line.get("text", ""))
		check(not ("Samu" in t), "Apodo prohibido 'Samu' encontrado en visita_ultimatum")
		check("Fiscal" not in t and "Caimán" not in t and "placa" not in t, "Rastro v1 encontrado en visita_ultimatum")
	game.dialogue.advance()
	game.dialogue.advance()
	game.dialogue.advance()
	game.dialogue.advance()
	await create_timer(0.45).timeout
	check(game.world.embargo_sprite.visible, "Sobre de embargo debe aparecer al mencionarse")
	check(game.world.torrico.facing == CharacterNPC.Facing.SIDE, "Torrico debe volver a mirar a Sam tras apoyar el sobre")
	await screenshot("02_visita_torrico_julia")
	await complete_dialogue()

	# 4. Esperar despedida hasta modo exploración libre
	var reached_explore := false
	var t_exp := 0.0
	while not game.world.exploration_active and t_exp < 10.0:
		if is_instance_valid(game.dialogue) and game.dialogue.active:
			await complete_dialogue()
		await create_timer(0.05).timeout
		t_exp += 0.05
	reached_explore = game.world.exploration_active
	check(reached_explore, "Debe entrar en modo exploración tras despedida_lunes")
	check(game.player.can_move, "Al terminar despedida Sam debe poder moverse")
	check(game.world.embargo_sprite.visible, "Sobre de embargo debe quedar visible en escritorio")
	await screenshot("03_exploracion_cuarto")

	# 5. Colisión física del escritorio
	game.player.position = Vector2(300, 210)
	Input.action_press("move_up")
	await create_timer(0.6).timeout
	Input.action_release("move_up")
	check(game.player.position.y >= 180.0, "El escritorio debe bloquear físicamente a Sam (y=" + str(game.player.position.y) + ")")

	# 6. Puerta bloqueada en Lunes
	game.player.position = Vector2(559, 148)
	await process_frame
	press_action("interact")
	await process_frame
	check(game.conversation == "puerta_bloqueada_falta", "La puerta debe bloquearse antes de alistar cosas")
	await complete_dialogue()
	check(game.stage == game.Stage.PROLOGUE, "La puerta jamás debe cambiar al Martes en Lunes")

	# 7. Cama bloqueada si falta el embargo
	game.player.position = Vector2(172, 168)
	await process_frame
	press_action("interact")
	await process_frame
	check(game.conversation == "cama_incompleta_embargo", "Cama debe avisar si falta leer el embargo")
	await complete_dialogue()

	# 8. Inspección de la chamarra colgada en el perchero (NO se la pone el lunes)
	game.player.position = Vector2(492, 134)
	await process_frame
	var spot: Dictionary = game.world.nearest_hotspot()
	check(spot.get("id", "") in ["perchero", "chamarra"], "Debe detectar perchero junto a la puerta principal")
	press_action("interact")
	await process_frame
	check(game.conversation == "perchero_inspeccion_lunes", "El lunes debe inspeccionar la chamarra en el perchero")
	check(not gm.has_item("chamarra"), "El lunes NO debe ponerse la chamarra en el inventario")
	check(game.player.sprite.material != null, "Sam debe conservar la chompa de entrecasa durante todo el lunes")
	await complete_dialogue()
	await process_frame
	await screenshot("03b_chamarra_inspeccionada")

	# 9. Nuevos objetos interactivos: Té, Radio en mesa auxiliar (múltiples emisoras), Ventana, Croquis táctico
	# 9a. Caldera (Tomar té caliente)
	game.player.position = Vector2(220, 200)
	await process_frame
	press_action("interact")
	await process_frame
	check(game.conversation == "caldera_beber", "Debe interactuar tomando té caliente")
	await complete_dialogue()

	# 9b. Radio en mesa auxiliar dedicada (Sintonía rotativa multi-estación)
	# Estación 1: Radio Panamericana
	game.player.position = Vector2(473, 172)
	await process_frame
	press_action("interact")
	await process_frame
	check(game.conversation == "radio_panamericana", "1ª sintonía debe ser Radio Panamericana (noticiero)")
	await complete_dialogue()

	# Estación 2: Radio Fides
	press_action("interact")
	await process_frame
	check(game.conversation == "radio_fides", "2ª sintonía debe ser Radio Fides (denuncias agiotistas)")
	await complete_dialogue()

	# Estación 3: Radio Folclore (Altiplano)
	press_action("interact")
	await process_frame
	check(game.conversation == "radio_folclore", "3ª sintonía debe ser Radio Altiplano (música y recuerdo del padre)")
	await complete_dialogue()

	# 9c. Ventana (Mirador nocturno)
	game.player.position = Vector2(270, 200)
	await process_frame
	press_action("interact")
	await process_frame
	check(game.conversation == "ventana_reflexion", "Debe interactuar mirando por el ventanal")
	await complete_dialogue()

	# 9d. Croquis ampliado (Plano táctico ruta 131)
	game.player.position = Vector2(280, 200)
	await process_frame
	press_action("interact")
	await process_frame
	check(game.conversation == "croquis_plan", "Debe interactuar con el croquis táctico de la 131")
	await complete_dialogue()

	# 9e. Colisión física de la mesa auxiliar de radio y retiro de lavamanos roto
	check(game.world.get("espejo_sprite") == null, "El sprite defectuoso de espejo/palangana no debe existir")
	game.player.position = Vector2(473, 175)
	Input.action_press("move_up")
	await create_timer(0.4).timeout
	Input.action_release("move_up")
	check(game.player.position.y >= 148.0, "La mesa auxiliar de radio debe bloquear a Sam (y=" + str(game.player.position.y) + ")")

	# 10. Leer aviso de embargo en escritorio (DocumentViewer)
	game.player.position = Vector2(349, 200)
	await process_frame
	press_action("interact")
	await process_frame
	check(game.doc_viewer.visible, "Debe abrir DocumentViewer del aviso de embargo")
	await screenshot("04_visor_embargo")
	game.doc_viewer.close()
	await process_frame
	check(gm.has_item("aviso_embargo"), "Cerrar DocumentViewer debe marcar aviso_embargo como leído")

	# 11. Restricción de hora: Si intenta dormir antes de las 22:00
	if not game.world.is_bedtime():
		game.player.position = Vector2(172, 168)
		await process_frame
		press_action("interact")
		await process_frame
		check(game.conversation == "cama_demasiado_temprano", "Debe impedir dormir antes de las 22:00")
		await complete_dialogue()

	# Avanzamos el reloj de Lunes para superar las 22:00
	game.world.advance_time_minutes(90.0)
	await process_frame
	check(game.world.is_bedtime(), "El reloj debe haber superado las 22:00 (ahora: %s)" % game.world.get_clock_text())
	check(game.world.can_sleep(), "Con embargo leído y >22:00 debe poder dormir")
	await screenshot("05_noche_avanzada_2200")

	# 12. Confirmación de descanso pasadas las 22:00 -> Dormir
	game.player.position = Vector2(104, 250)
	await process_frame
	press_action("interact")
	await process_frame
	check(game.stage == game.Stage.CHOICE and game.choice_nodes.size() > 0, "Cama lista debe abrir confirmación de descanso")
	await screenshot("05b_confirmacion_dormir")
	game._cancel_sleep_choice()
	await process_frame
	check(game.stage == game.Stage.PROLOGUE and game.world.exploration_active, "Seguir en el cuarto reactiva exploración")

	press_action("interact")
	await process_frame
	check(game.stage == game.Stage.CHOICE, "Debe reabrir confirmación")
	game._confirm_sleep()
	ok = await wait_until(func(): return is_instance_valid(game.dialogue) and game.dialogue.active and game.conversation == "cama_dormir", 6.0)
	check(ok, "Debe activar diálogo cama_dormir tras acostarse")
	check(game.world.sleeping_sprite.visible and game.world.sleeping_sprite.hframes == 4, "Sam debe mostrar sprite animado al dormir")
	check(game.world.perchero_sprite.visible, "La chamarra sigue colgada en el perchero junto a la puerta")
	check(game.world.room_modulate.color.r < 0.4, "Cuarto oscurecido en modo noche")
	await complete_dialogue()

	# 13. Transición de calendario -> Despertar en el cuarto a las 05:30 AM (Martes)
	ok = await wait_until(func(): return game.world.get("_is_tuesday_morning") == true and is_instance_valid(game.dialogue) and game.dialogue.active and game.conversation == "martes_despertar", 10.0)
	check(ok, "Debe despertar en el cuarto el Martes por la mañana a las 05:30 AM con diálogo martes_despertar")
	check("05:30" in game.lunes_day_lbl.text, "HUD debe marcar Martes 05:30 AM")
	check(game.player.sprite.material != null, "Sam despierta en chompa de entrecasa")
	check(not gm.has_item("chamarra"), "Sam aún no tiene la chamarra equipada al despertar")
	await complete_dialogue()  # Cierra diálogo martes_despertar
	await process_frame
	check(game.player.can_move and game.world.exploration_active, "Sam debe poder moverse tras despertar")
	# Comprobar movimiento físico real (que no esté encajado entre la cama y el escritorio)
	var x_before: float = game.player.position.x
	Input.action_press("move_right")
	await create_timer(0.35).timeout
	Input.action_release("move_right")
	check(game.player.position.x > x_before + 10.0, "Sam debe poder caminar físicamente tras despertar sin atascarse (x=" + str(game.player.position.x) + ")")
	await screenshot("06_despertar_martes_0530")

	# 14. Interacciones matutinas del Martes (Radio con reporte de frío, Ventana, Croquis y Té de Sultana)
	# 14a. Radio matutina (Reporte del clima 05:35 y emisora matutina)
	game.player.position = Vector2(473, 172)
	await process_frame
	press_action("interact")
	await process_frame
	check(game.conversation == "radio_martes_manana", "1ª sintonía matutina debe ser Radio Panamericana con reporte de helada")
	await complete_dialogue()

	# 14b. Radio matutina 2ª sintonía (Fides matutina / ahorro de pilas)
	press_action("interact")
	await process_frame
	check(game.conversation == "radio_martes_manana_2", "2ª sintonía matutina debe ser Radio Fides y ahorro de pilas")
	await complete_dialogue()

	# 14c. Ventana matutina
	game.player.position = Vector2(270, 200)
	await process_frame
	press_action("interact")
	await process_frame
	check(game.conversation == "ventana_martes_manana", "Ventana matutina debe mostrar alba paceña sobre techos de San Pedro")
	await complete_dialogue()

	# 14d. Croquis táctico en la mañana
	game.player.position = Vector2(280, 200)
	await process_frame
	press_action("interact")
	await process_frame
	check(game.conversation == "croquis_martes_manana", "Croquis matutino debe repasar tramo de San Pedro")
	await complete_dialogue()

	# 15. Intento de salir a la calle sin chamarra en Martes mañana
	game.player.position = Vector2(559, 148)
	await process_frame
	press_action("interact")
	await process_frame
	check(game.conversation == "puerta_martes_bloqueada_sin_chamarra", "La puerta debe advertir que falta la chamarra para el frío")
	await complete_dialogue()

	# 16. Equipar chamarra del perchero el Martes por la mañana
	game.player.position = Vector2(492, 134)
	await process_frame
	press_action("interact")
	await process_frame
	check(game.conversation == "perchero_equipar_martes", "Debe activar diálogo de equipar chamarra en Martes")
	check(gm.has_item("chamarra"), "Chamarra equipada en inventario")
	check(game.player.sprite.material == null, "Sam se quita la chompa al ponerse la chamarra para salir")
	await complete_dialogue()
	await screenshot("07_chamarra_equipada_martes")

	# 17. Intento de salir a la calle con chamarra pero SIN haber tomado el tecito de sultana
	game.player.position = Vector2(559, 148)
	await process_frame
	press_action("interact")
	await process_frame
	check(game.conversation == "puerta_martes_bloqueada_sin_te", "La puerta debe impedir salir sin calentarse con el tecito de sultana")
	await complete_dialogue()

	# 18. Tomar tecito de sultana caliente de la caldera
	game.player.position = Vector2(220, 200)
	await process_frame
	press_action("interact")
	await process_frame
	check(game.conversation == "caldera_sultana_martes", "Debe tomar el té de sultana caliente con clavo y canela")
	check(bool(game.world.drank_morning_tea), "Bandera drank_morning_tea debe estar activa")
	await complete_dialogue()

	# Repetir interacción con la caldera (ya tomó su taza)
	press_action("interact")
	await process_frame
	check(game.conversation == "caldera_sultana_martes_repetir", "Segunda toma de sultana debe avisar que ya se tomó su taza")
	await complete_dialogue()

	check("¡Listo y abrigado!" in game.objective.text, "HUD debe confirmar listo y abrigado para salir (got: %s)" % game.objective.text)

	# 19. Salir por la puerta hacia la Plaza San Pedro (con chamarra y con té de sultana)
	game.player.position = Vector2(559, 148)
	await process_frame
	press_action("interact")
	await process_frame
	ok = await wait_until(func(): return game.stage == game.Stage.DEPARTURE, 6.0)
	check(ok, "Debe concluir el prólogo y llegar a la pantalla de fin del Lunes")
	await process_frame
	await screenshot("08_fin_lunes")

	# 20. Verificar overflow en todas las entradas de lunes.json
	var layout_box := DialogueBox.new()
	game.ui.add_child(layout_box)
	for key in game.data:
		for entry in game.data[key]:
			var text_val := str(entry.get("text", ""))
			check("Samu" not in text_val, "Sin 'Samu' en " + key)
			layout_box.start([entry])
			await process_frame
			check(layout_box.body.get_content_height() <= layout_box.body.size.y, "Desborde en lunes.json[" + key + "]: " + text_val)
	layout_box.queue_free()

	print("LUNES SMOKE: %s" % ("OK" if failures == 0 else "%d fallos" % failures))
	quit(1 if failures else 0)
