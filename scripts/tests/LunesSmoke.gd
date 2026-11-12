extends SceneTree
## Smoke test exhaustivo para Día 1 (Lunes: "El Ultimátum").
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
	if capture:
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

	# 1. Verifica fuente y nuevos SFX del Día Lunes
	var font := game.ui.theme.default_font as FontFile
	for ch in "ñáéíóúü¿¡ÑÁÉÍÓÚÜ·[]":
		check(font.has_char(ch.unicode_at(0)), "Falta glifo en m5x7.ttf: " + ch)
	for cue in ["blip", "knock", "alarm", "door", "door_close", "door_locked", "paper", "cloth", "footstep", "ceramic", "wood_tap", "notebook", "bed_tuck", "switch", "night_breeze", "sleep_chime"]:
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
	# Avanza hasta colocar el aviso en el escritorio y toma captura de la visita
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

	# 5. Verifica colisión real contra pared superior / escritorio
	game.player.position = Vector2(300, 210)
	Input.action_press("move_up")
	await create_timer(0.6).timeout
	Input.action_release("move_up")
	check(game.player.position.y >= 180.0, "El escritorio debe bloquear físicamente a Sam (y=" + str(game.player.position.y) + ")")

	# 6. Puerta bloqueada en Lunes (nunca salta al Martes)
	game.player.position = Vector2(559, 148)
	await process_frame
	press_action("interact")
	await process_frame
	check(game.conversation == "puerta_bloqueada_falta", "La puerta debe bloquearse antes de alistar cosas")
	await complete_dialogue()
	check(game.stage == game.Stage.PROLOGUE, "La puerta jamás debe cambiar al Martes")

	# 7. Cama bloqueada si faltan requisitos
	game.player.position = Vector2(172, 168)
	await process_frame
	press_action("interact")
	await process_frame
	check(game.conversation == "cama_incompleta_ambos", "Cama debe avisar si faltan chamarra y embargo")
	await complete_dialogue()

	# 8. Recoger chamarra
	game.player.position = Vector2(168, 224)
	await process_frame
	check(game.world.nearest_hotspot().get("id", "") == "chamarra", "Debe detectar chamarra junto a los pies de la cama")
	press_action("interact")
	await process_frame
	check(gm.has_item("chamarra"), "Debe marcar chamarra en inventario")
	check(not game.world.chamarra_sprite.visible, "Chamarra debe desaparecer del cuarto")
	check(game.player.sprite.material == null, "Sam debe quitarse el shader de chompa al ponerse la chamarra")
	await complete_dialogue()
	await process_frame
	await screenshot("03b_chamarra_equipada")

	# 9. Leer aviso de embargo en escritorio (DocumentViewer)
	game.player.position = Vector2(349, 200)
	await process_frame
	press_action("interact")
	await process_frame
	check(game.doc_viewer.visible, "Debe abrir DocumentViewer del aviso de embargo")
	await screenshot("04_visor_embargo")
	game.doc_viewer.close()
	await process_frame
	check(gm.has_item("aviso_embargo"), "Cerrar DocumentViewer debe marcar aviso_embargo como leído")

	# 10. Libreta / Pausa limpia de Lunes (sin El Choco ni radio_131)
	game._toggle_pause()
	await process_frame
	check(game.paused, "Debe abrir pausa")
	var lunes_hud: Node = game.ui.get_node_or_null("LunesHUD")
	check(lunes_hud != null and not lunes_hud.visible, "LunesHUD debe ocultarse durante la pausa")
	check("DÍA 1 · LUNES" in game.pause_notes.text and "EL CHOCO" not in game.pause_notes.text, "Libreta debe mostrar datos de Lunes sin restos v1")
	await screenshot("05_libreta_lunes")
	game._toggle_pause()
	await process_frame
	check(lunes_hud.visible, "LunesHUD debe reaparecer al cerrar la pausa")

	# 11. Puerta con todo listo sigue mandando a dormir (y el ambiente ya habrá anochecido)
	ok = await wait_until(func(): return "19:35" in game.lunes_day_lbl.text and game.world.room_modulate.color.r < 0.72, 4.0)
	check(ok, "El ambiente y reloj deben haber avanzado al anochecer (19:35) tras preparar todo (hud=%s r=%.2f)" % [game.lunes_day_lbl.text, game.world.room_modulate.color.r])
	await screenshot("03c_anochecer_1935")
	game.player.position = Vector2(559, 148)
	await process_frame
	press_action("interact")
	await process_frame
	check(game.conversation == "puerta_bloqueada_lista", "Con todo listo la puerta debe recordar ir a dormir")
	await complete_dialogue()

	# 12. Confirmación de cama -> rodear cama y arroparse -> luz apagada + cama_dormir -> párpados cerrándose -> "DÍA 2 · MARTES"
	game.player.position = Vector2(104, 250)
	await process_frame
	press_action("interact")
	await process_frame
	check(game.stage == game.Stage.CHOICE and game.choice_nodes.size() > 0, "Cama lista debe abrir tarjeta de confirmación")
	await screenshot("05b_confirmacion_dormir")
	game._cancel_sleep_choice()
	await process_frame
	check(game.stage == game.Stage.PROLOGUE and game.world.exploration_active, "Seguir en el cuarto debe reactivar exploración")

	press_action("interact")
	await process_frame
	check(game.stage == game.Stage.CHOICE, "Debe reabrir confirmación al interactuar de nuevo")
	game._confirm_sleep()
	ok = await wait_until(func(): return is_instance_valid(game.dialogue) and game.dialogue.active and game.conversation == "cama_dormir", 6.0)
	check(ok, "Debe activar diálogo cama_dormir tras acostarse y apagar luz")
	check(game.world.sleeping_sprite.visible and game.world.sleeping_sprite.hframes == 4, "Sam debe mostrar sprite animado de 4 cuadros al dormir")
	check(game.world.chamarra_sprite.visible, "La chamarra debe quedar doblada a los pies de la cama")
	check(game.world.room_modulate.color.r < 0.4 and game.world.sunset_overlay.modulate.a < 0.05, "El cuarto debe oscurecerse sin luz de atardecer en modo noche")
	check(not game.ui.get_node("LunesHUD").visible, "LunesHUD debe ocultarse de noche al acostarse")
	var start_sleep_frame: int = game.world.sleeping_sprite.frame
	await create_timer(0.65).timeout
	check(game.world.sleeping_sprite.frame != start_sleep_frame, "La animación de respiración al dormir debe avanzar cuadros")
	await screenshot("06_durmiendo_y_transicion")
	await complete_dialogue()
	ok = await wait_until(func(): return is_instance_valid(game.day_transition), 5.0)
	check(ok, "Debe crear DayTransition tras cerrar los párpados")
	await create_timer(1.8).timeout
	await screenshot("07_dia_martes_negro")
	ok = await wait_until(func(): return game.stage == game.Stage.DEPARTURE, 6.0)
	check(ok, "Debe concluir transición en pantalla fin del Lunes")
	await process_frame
	await screenshot("08_fin_lunes")

	# 13. Verificar overflow en todas las entradas de lunes.json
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
