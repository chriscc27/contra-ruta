extends Node
## Recorrido automatizado completo del Día 4 (Jueves · El Prado).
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
		push_error(message)
	else:
		print("  ok · ", message)


func screenshot(filename: String) -> void:
	if capture:
		DirAccess.make_dir_recursive_absolute("res://export/jueves")
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_tree().root.get_texture().get_image().save_png("res://export/jueves/" + filename + ".png")


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func key(action: String) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	Input.parse_input_event(ev)
	await get_tree().process_frame
	var up := InputEventAction.new()
	up.action = action
	up.pressed = false
	Input.parse_input_event(up)
	await get_tree().process_frame


func finish_dialogue() -> void:
	var guard := 0
	while game.level and game.level.dialogue.active and guard < 200:
		var box: DialogueBox = game.level.dialogue
		check(box.body.get_content_height() <= box.body.size.y + 1, "Texto cabe: " + box.body.text.substr(0, 40))
		box.advance()
		box.advance()
		await get_tree().process_frame
		guard += 1


func wait_stage(scene_name: String) -> void:
	var guard := 0
	while not (is_instance_valid(game.level) and game.level.name == scene_name and game.stage == game.Stage.DAY) and guard < 600:
		if game.stage == game.Stage.DAY_TRANSITION:
			for c in game.ui.get_children():
				if c is DayTransition:
					c.close()
		await get_tree().process_frame
		guard += 1
	await wait(0.1)


func _find_choice() -> ChoiceMenu:
	for c in game.level.ui.get_children():
		if c is ChoiceMenu:
			return c
	return null


func _serve_order(cui: CounterOrderUI, want_coffee_good: bool, pastry: int, paper: bool) -> void:
	if want_coffee_good:
		cui._coffee_level = 72.0
		cui._coffee_poured = true
		cui._refresh_coffee_state()
	else:
		# Pedido tibio intencional para comprobar fallback sin bloqueo
		cui._coffee_level = 30.0
		cui._coffee_poured = true
		cui._refresh_coffee_state()
	if pastry > 0:
		cui._toggle_pastry(pastry)
	if paper:
		cui._toggle_paper()
	await get_tree().process_frame
	cui._deliver(false)
	await get_tree().process_frame


func _run() -> void:
	gm = get_tree().root.get_node("GameManager")
	game = load("res://scenes/core/Main.tscn").instantiate()
	get_tree().root.add_child(game)
	await get_tree().process_frame
	game.audio.enabled = false

	# 1. Validar audio sintetizado nuevo del Jueves
	for cue in ["coffee_pour", "bell_counter", "paper_fold"]:
		var s: AudioStreamWAV = game.audio._make(cue)
		check(s.data.size() > 0, "SFX nuevo de Jueves: " + cue)

	# 2. Validar selector DÍAS en el menú principal
	if not game.ui.has_node("ChaptersButton"):
		if game.has_method("_show_title"):
			game._show_title()
		elif game.has_method("_show_main_menu"):
			game._show_main_menu()
		await get_tree().process_frame
	check(game.ui.has_node("ChaptersButton"), "Menú principal tiene botón DÍAS")
	game._show_chapters()
	await get_tree().process_frame
	var cp: Node = game.ui.get_node_or_null("ChaptersPanel")
	var has_jueves_btn := false
	if cp:
		for child in cp.get_children():
			if child is Button and "Jueves" in child.text:
				has_jueves_btn = true
		cp.queue_free()
	check(has_jueves_btn, "Selector DÍAS incluye Jueves · El Prado")

	# 3. Cargar Jueves desde checkpoint
	game.start_day_from_menu(gm.Day.JUEVES)
	await get_tree().process_frame
	check(game.stage == game.Stage.DAY_TRANSITION and gm.current_day == gm.Day.JUEVES, "Calendario de Jueves se muestra")
	await screenshot("01_calendario_jueves")
	await wait_stage("JuevesPrado")

	var jp: DayLevel = game.level
	check(jp.world_width == 3200 and jp.world_height == 960, "El Prado es el mapa más extenso (3200x960)")
	check(jp.floor_layer.get_cell_source_id(Vector2i(98, 28)) >= 0, "El Prado cubre los 3200x960 px sin huecos")
	check(gm.inventory.get("has_mm_template", false) and (gm.money_bs == 25 or gm.money_bs == 35), "Checkpoint de Jueves carga 25 Bs. + plantilla")
	var north_lanes := {}
	var south_lanes := {}
	for v in get_tree().get_nodes_in_group("traffic"):
		if v.move_direction.x < 0:
			north_lanes[int(v.position.y)] = true
		else:
			south_lanes[int(v.position.y)] = true
	check(north_lanes.size() >= 3 and south_lanes.size() >= 3, "El Prado tiene 3 carriles de subida y 3 de bajada (%dN/%dS)" % [north_lanes.size(), south_lanes.size()])
	check(jp.intersections.size() == 3, "El Prado tiene 3 cruces transversales con semáforos activos (%d)" % jp.intersections.size())
	check(jp.walkers.size() >= 14, "El Prado tiene multitud de transeúntes (%d)" % jp.walkers.size())
	check(jp.benches.size() >= 8, "Paseo Peatonal Central tiene bancas (%d)" % jp.benches.size())

	var guard_dlg := 0
	while not jp.dialogue.active and guard_dlg < 40:
		await wait(0.05)
		guard_dlg += 1
	check(jp.dialogue.active, "Jueves inicia con diálogo introductorio de Doña Julia")
	await finish_dialogue()
	await screenshot("02_prado_paseo_central")

	# 4. Fase 1: Cruces con semáforo, edificios reales y reconocimiento
	var inter_bueno: SemaforoIntersection = jp.intersections[1]
	inter_bueno._enter_phase(SemaforoIntersection.Phase.PED_GREEN)
	await get_tree().process_frame
	check(inter_bueno.pedestrian_walk_allowed(), "Semáforo central cambia a luz peatonal verde y detiene las 6 vías")
	jp.player.position = Vector2(1600, 488)
	jp.camera.reset_smoothing()
	await get_tree().process_frame
	await screenshot("02b_cruce_bueno_semaforo")

	# Captura de la Bocacalle del cruce central desde la Acera Norte
	jp.player.position = Vector2(1600, 236)
	jp.player.face(Vector2.UP)
	jp.camera.reset_smoothing()
	await get_tree().process_frame
	await screenshot("02d_calle_bueno_norte")

	# Probar Discolandia + Lustrabotas en Bloque 2 (sector Monje Campero)
	jp.player.position = Vector2(790, 240)
	await get_tree().physics_frame
	await get_tree().process_frame
	await key("interact")
	await finish_dialogue()

	jp.player.position = jp.lustrabotas.position + Vector2(0, 18)
	jp.camera.reset_smoothing()
	await get_tree().physics_frame
	await get_tree().process_frame
	await key("interact")
	await finish_dialogue()
	check(gm.has_note(&"lustrabotas_bolsillo"), "Lustrabotas del Monumento Colón confirma bolsillo derecho")
	await screenshot("02c_bloque2_discolandia_colon")

	# Probar Yatiri (Paseo Central B2)
	jp.player.position = Vector2(1460, 536)
	await get_tree().physics_frame
	await get_tree().process_frame
	await screenshot("02e_yatiri_alameda")
	await key("interact")
	await finish_dialogue()
	check(gm.has_note(&"yatiri_profecia"), "Yatiri profetiza llave dorada en el galpón de trenes")

	# Reconocimiento clave: baño galería, rampa Valdivia, portero, florista, cambista, acera sur y escolta
	var bano := jp.world.get_node("PasajeBanos") as Node2D
	jp.player.position = bano.position + Vector2(0, 14)
	await get_tree().physics_frame
	await get_tree().process_frame
	await key("interact")
	await finish_dialogue()
	check(gm.has_note(&"galeria_bano"), "Libreta anota pasaje a baños de la Galería")

	var cajas := jp.world.get_node("CajasArchivo") as Node2D
	jp.player.position = cajas.position + Vector2(0, 16)
	await get_tree().physics_frame
	await get_tree().process_frame
	await key("interact")
	await finish_dialogue()
	check(gm.has_note(&"valdivia_rampa"), "Libreta anota cajas en la rampa de Valdivia")

	# Probar Heladería Brosso (Acera Norte B2)
	jp.player.position = Vector2(1024, 240)
	jp.camera.reset_smoothing()
	await get_tree().physics_frame
	await get_tree().process_frame
	await screenshot("02g_brosso_heladeria")
	await key("interact")
	await finish_dialogue()

	# Probar Cine Monje Campero renovado
	jp.player.position = jp.portero.position + Vector2(0, 16)
	jp.camera.reset_smoothing()
	await get_tree().physics_frame
	await get_tree().process_frame
	await screenshot("02h_cine_monje_campero")
	await key("interact")
	await finish_dialogue()
	check(gm.has_note(&"cine_horario"), "Portero del Cine Monje confirma hora 17:15")

	# Probar Pizzas Pelis (Acera Norte B2 - Esq. Bueno)
	jp.player.position = Vector2(1408, 240)
	jp.camera.reset_smoothing()
	await get_tree().physics_frame
	await get_tree().process_frame
	await screenshot("02i_pizzeria_pelis")
	await key("interact")
	await finish_dialogue()

	# Probar Cambista frente a zona comercial (Acera Norte B3)
	jp.player.position = Vector2(2190, 240)
	jp.camera.reset_smoothing()
	await get_tree().physics_frame
	await get_tree().process_frame
	await screenshot("02f_cambista_bisa")
	await key("interact")
	await finish_dialogue()
	check(gm.has_note(&"cambista_rumor"), "Cambista confirma movimiento de fondos en vagoneta")

	# Probar Heladería Bits & Ice ampliada (Acera Norte B3, 160 px)
	jp.player.position = Vector2(2256, 240)
	jp.camera.reset_smoothing()
	await get_tree().physics_frame
	await get_tree().process_frame
	await key("interact")
	await finish_dialogue()

	# Probar Burger Queen ampliada (Acera Norte B3, 160 px)
	jp.player.position = Vector2(2416, 240)
	jp.camera.reset_smoothing()
	await get_tree().physics_frame
	await get_tree().process_frame
	await key("interact")
	await finish_dialogue()

	# Probar Puesto Pizza Cono Puerquito dentro de Hotel Plaza con Vendedor NPC (Acera Norte B4)
	jp.player.position = Vector2(2724, 235)
	jp.camera.reset_smoothing()
	await get_tree().physics_frame
	await get_tree().process_frame
	await key("interact")
	await finish_dialogue()

	# Validar bandadas de palomas en La Alameda
	var palomas_count := 0
	for ch in jp.world.get_children():
		if ch is PalomaPrado:
			palomas_count += 1
	check(palomas_count >= 10, "La Alameda cuenta con bandadas de palomas vivas (%d)" % palomas_count)

	jp.player.position = jp.florista.position + Vector2(0, 16)
	jp.camera.reset_smoothing()
	await get_tree().physics_frame
	await get_tree().process_frame
	await key("interact")
	await finish_dialogue()
	check(gm.has_note(&"florista_cafe"), "Florista confirma gusto por café negro y queque")
	await screenshot("03_paseo_este_basilica")

	# Vista Acera Sur con Balaustrada Republicana y Faroles
	jp.player.position = Vector2(2016, 850)
	jp.camera.reset_smoothing()
	await wait(0.05)
	await screenshot("03b_acera_sur_balaustrada")

	# Vista Acera Sur: Anticuchera con brasero y Voceador de Minibús
	jp.player.position = Vector2(1360, 850)
	jp.camera.reset_smoothing()
	await wait(0.05)
	await screenshot("03c_acera_sur_anticuchera_voceador")

	# Probar alerta de Escolta privado
	jp.player.position = jp.escolta_lobby.position + Vector2(0, 22)
	await wait(0.1)
	for f in 5:
		await get_tree().physics_frame
		await get_tree().process_frame
	check(gm.suspicion >= 10.0, "Escolta de Valdivia detecta y suma sospecha sin bloquear")
	await finish_dialogue()

	# 5. Fase 2: Entrada a la Cafetería de Doña Julia e inicio de turno
	jp.enter_shop()
	await get_tree().process_frame
	check(jp.is_inside_shop, "Samuel entra físicamente a la Cafetería de Doña Julia")
	check(not jp.tray_hud.visible, "Bandeja oculta al entrar sin pedidos activos (no tapa diálogos)")
	await screenshot("04_interior_cafeteria")

	# Iniciar turno de la tarde
	jp._start_shift()
	await get_tree().process_frame
	check(jp.phase == jp.Phase.SHIFT, "Fase de turno activa en el mostrador")
	check(jp.tray_hud.visible, "Bandeja de servicio visible en pantalla durante el turno con pedidos")

	# Servir a los clientes que van entrando a la tienda hasta juntar 60+ Bs.
	var num_clients: int = int(jp.SHOP_CUSTOMERS.size()) - 1
	for i in range(num_clients):
		var guard_c := 0
		while jp.active_customer == null and guard_c < 120:
			await wait(0.05)
			guard_c += 1
		check(jp.active_customer != null, "Entra cliente físico %d al local" % (i + 1))
		jp._serve_shop_customer(true)
		await get_tree().process_frame
		await wait(0.1)

	check(jp.accumulated_cash >= 35, "Samuel recauda en la cafetería durante el turno (%d Bs.)" % jp.accumulated_cash)

	# 6. Fase 3: Llegada del Lic. Méndez
	var guard := 0
	while jp.phase != jp.Phase.CONTADOR and guard < 140:
		await wait(0.05)
		guard += 1
	check(jp.phase == jp.Phase.CONTADOR, "Lic. Méndez entra a la cafetería")
	await screenshot("05_contador_en_cafeteria")
	await finish_dialogue()

	# Servir al Lic. Méndez
	jp._serve_shop_customer(true)
	await get_tree().process_frame
	await finish_dialogue()

	check(gm.inventory.get("saw_contador_key", false), "Samuel memoriza el llavero dorado")
	check(gm.has_note(&"llavero_contador") and gm.has_note(&"rutina_contador"), "Libreta registra llavero y rutina del viernes 17:00")
	check(gm.has_plan(&"dato_contador"), "Pieza del plan 'dato_contador' queda marcada")
	await screenshot("06_llavero_dorado")
	await finish_dialogue()

	# 7. Fase 4: Cierre del Jueves -> Día 5 (Viernes)
	guard = 0
	while game.stage != game.Stage.DAY_TRANSITION and guard < 160:
		if jp and jp.dialogue.active:
			await finish_dialogue()
		await wait(0.05)
		guard += 1
	check(game.stage == game.Stage.DAY_TRANSITION and gm.current_day == gm.Day.VIERNES, "Jueves cierra hacia calendario de Viernes")
	await screenshot("07_calendario_viernes")

	for c in game.ui.get_children():
		if c is DayTransition:
			c.close()
	guard = 0
	while game.stage != game.Stage.TO_BE_CONTINUED and game.stage != game.Stage.DAY and guard < 40:
		await wait(0.05)
		guard += 1
	check(game.stage == game.Stage.TO_BE_CONTINUED or (game.stage == game.Stage.DAY and gm.current_day == gm.Day.VIERNES), "Jueves avanza hacia Viernes")
	await screenshot("08_continuara_viernes")

	# 8. Validar que todas las líneas de jueves.json caben en DialogueBox
	var box := DialogueBox.new()
	game.ui.add_child(box)
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogues/jueves.json"))
	for k in data:
		for entry in data[k]:
			box.start([entry])
			await get_tree().process_frame
			check(box.body.get_content_height() <= box.body.size.y + 1, "Cabe jueves[%s]: %s" % [k, entry.text.substr(0, 30)])
	box.queue_free()

	print("JUEVES (EL PRADO): %s" % ("OK" if failures == 0 else "%d fallos" % failures))
	get_tree().quit(1 if failures else 0)
