extends Node
## Recorrido de integración de Martes y Miércoles (semana del golpe v2).
## Uso: godot --headless --path . --script res://scripts/tests/SemanaSmoke.gd
## Con --capture (sin --headless) guarda capturas en res://export/semana/.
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
		DirAccess.make_dir_recursive_absolute("res://export/semana")
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_tree().root.get_texture().get_image().save_png("res://export/semana/" + filename + ".png")

func key(action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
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

func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout

func level() -> DayLevel:
	return game.level

func wait_stage(scene_name: String) -> void:
	var guard := 0
	while not (is_instance_valid(game.level) and game.level.name == scene_name and game.stage == game.Stage.DAY) and guard < 600:
		if game.stage == game.Stage.DAY_TRANSITION:
			for c in game.ui.get_children():
				if c is DayTransition:
					c.close()
		await get_tree().process_frame
		guard += 1
	await wait(1.4)

func npc_by_id(id: String) -> Node:
	for c in level().world.get_children():
		if c is CharacterNPC and c.character_id == id:
			return c
	return null

func interact_with(node: Node2D, offset := Vector2(0, 14)) -> void:
	level().player.position = node.position + offset
	await get_tree().physics_frame
	await get_tree().process_frame
	await key("interact")

func _run() -> void:
	gm = get_tree().root.get_node("GameManager")
	game = load("res://scenes/core/Main.tscn").instantiate()
	get_tree().root.add_child(game)
	await get_tree().process_frame
	game.audio.enabled = false
	for cue in ["clink", "coin", "horn", "stamp", "board"]:
		var sound: AudioStreamWAV = game.audio._make(cue)
		check(sound.data.size() > 0, "SFX nuevo: " + cue)
	check(game.stage == game.Stage.TITLE, "Abre en el título")
	check(game.ui.has_node("ChaptersButton"), "El título ofrece elegir día")

	# ---------------- MARTES · SAN PEDRO ----------------
	gm.new_game()
	game.start_day(gm.Day.MARTES)
	await get_tree().process_frame
	check(game.stage == game.Stage.DAY_TRANSITION, "Muestra el calendario antes del Martes")
	await screenshot("01_calendario_martes")
	await wait_stage("MartesSanPedro")
	var sp: DayLevel = level()
	check(sp.floor_layer.get_cell_source_id(Vector2i(45, 9)) >= 0, "San Pedro: suelo completo hasta 1600 px")
	# Ciudad viva: tráfico continuo en ambos carriles, peatones y bancas
	var lanes_seen := {}
	for v in get_tree().get_nodes_in_group("traffic"):
		lanes_seen[int(v.position.y)] = true
	check(lanes_seen.size() >= 2, "San Pedro: tráfico en ambos carriles desde el inicio")
	check(get_tree().get_nodes_in_group("traffic").size() >= 6, "San Pedro: calle llena de vehículos (%d)" % get_tree().get_nodes_in_group("traffic").size())
	check(sp.walkers.size() >= 6, "San Pedro: transeúntes caminando (%d)" % sp.walkers.size())
	check(sp.benches.size() >= 4, "San Pedro: bancas para sentarse")
	check(sp.bus.position.y > DayLevel.ROAD_BOTTOM, "La 131 está en la bahía, fuera de los carriles")
	for spot in sp.passenger_spots:
		check(absf(spot.x - sp.torrico.position.x) >= 40.0, "La espera de pasajeros deja espacio a Torrico")
	for lane_y in sp.walker_lanes:
		check(absf(lane_y - sp.torrico.position.y) >= 54.0, "Los peatones pasan separados de Torrico")
	check(sp.dialogue.active, "San Pedro abre con la intro")
	await finish_dialogue()
	await screenshot("02_san_pedro")
	# Sentarse en una banca y levantarse al moverse
	var bench: Node2D = sp.benches[0]
	sp.player.position = bench.position + Vector2(0, 14)
	await get_tree().process_frame
	sp._sit_on(bench)
	check(sp.player.sitting, "Samuel se sienta en la banca")
	await screenshot("02b_sentado")
	sp.player.stand_up()
	check(not sp.player.sitting, "Samuel se levanta")
	# Vocear antes de Torrico no sube a nadie
	await key("action_secondary")
	check(sp.boarded == 0, "Sin hablar con Torrico nadie sube")
	await interact_with(sp.torrico, Vector2(0, 16))
	check(sp.dialogue.active, "Torrico responde")
	await finish_dialogue()
	check(sp.step == sp.Step.VOICE, "Tras Torrico empieza el voceo")
	# Voceo junto a la puerta: los pasajeros cercanos caminan a la 131
	var money_before: float = gm.money_bs
	for i in 60:
		sp.player.position = sp.bus_door + Vector2(20, 12)
		sp.voice_cooldown = 0.0
		await key("action_secondary")
		await wait(1.1)
		if sp.boarded >= sp.GOAL:
			break
	await finish_dialogue()
	check(sp.boarded >= sp.GOAL, "Suben los %d pasajeros (%d)" % [sp.GOAL, sp.boarded])
	check(gm.money_bs - money_before >= sp.GOAL * MartesBase.SAMUEL_CUT, "Samuel recibe 50 centavos por pasajero (%0.2f)" % gm.money_bs)
	check(sp.step == sp.Step.BOARD, "Torrico da la cuota y pide subir")
	await screenshot("03_voceo")
	# El carril de la acera no queda trancado detrás de la 131: alguien la rebasa
	var overtook := false
	var invaded := 0
	for i in 120:
		for v in get_tree().get_nodes_in_group("traffic"):
			if v._overtaking:
				invaded += 1
			var in_lane: bool = absf(v.position.y - DayLevel.LANE_WEST_Y) < 4.0
			var passed: bool = (v.move_direction.x > 0.0 and v.position.x > sp.bus.position.x + 120.0) or (v.move_direction.x < 0.0 and v.position.x < sp.bus.position.x - 120.0)
			if in_lane and passed and v.position.x > 0.0 and v.position.x < sp.world_width:
				overtook = true
		if overtook:
			break
		await wait(0.25)
	check(overtook, "El tráfico pasa junto a la 131 sin trancarse en su carril")
	check(invaded == 0, "Ningún vehículo invade el carril contrario")
	await interact_with(sp.bus, Vector2(0, 30))
	await finish_dialogue()

	# ---------------- MARTES · OBELISCO ----------------
	await wait_stage("MartesObelisco")
	var ob: DayLevel = level()
	check(ob.dialogue.active, "Obelisco abre con la intro")
	await finish_dialogue()
	check(ob.clock_running, "Corre el reloj de tolerancia")
	var t0: float = ob.tolerance
	await wait(0.6)
	check(ob.tolerance < t0, "El reloj baja con el tiempo")
	# Calmar a los pasajeros recarga tolerancia
	ob.player.position = ob.bus_door + Vector2(60, 10)
	var before_tol: float = ob.tolerance
	for i in 4:
		ob.voice_cooldown = 0.0
		await key("action_secondary")
		await wait(1.3)
	check(ob.tolerance > before_tol - 5.0, "Calmar pasajeros recarga la tolerancia")
	# Distraer al policía hablando con él suma tolerancia
	ob.tolerance = 40.0
	var tol_before_distract: float = ob.tolerance
	ob._talk_police()
	await get_tree().process_frame
	await finish_dialogue()
	check(ob.tolerance >= tol_before_distract + 30.0 and ob.police_distracted, "Hablar con el policía lo distrae y suma tolerancia")
	ob.police_distracted = false
	ob.police.cone.reach = 110.0
	# Policía: merodear en su cono sin tapadera sube la sospecha
	gm.reset_suspicion()
	ob.cover_time = 0.0
	var police: StreetNPC = ob.police
	police.hold(5.0)
	# Despeja gente alrededor (la multitud tapa la vista: es cobertura válida)
	for n in ob.walkers + ob.passengers:
		n.position = Vector2(-900, -900)
	ob.walker_lanes.clear()
	ob.max_waiting = 0
	police.position = ob.bus_door + Vector2(110, 14)
	police.look_direction = Vector2.LEFT
	police.cone.direction = Vector2.LEFT
	ob.player.position = police.position + Vector2(-60, 0)
	for f in 3:
		await get_tree().physics_frame
	ob._tick_police(0.5)
	check(gm.suspicion > 0.0, "El policía nota a quien merodea sin vocear")
	gm.reset_suspicion()
	ob.cover_time = 4.0
	ob._tick_police(0.5)
	check(gm.suspicion == 0.0, "Vocear cerca de la 131 es tapadera")
	police.resume_route()
	ob.max_waiting = 5
	# Humo de la anticuchera
	check(ob.smoke.covers(ob.smoke.global_position + ob.smoke.area_offset), "El humo cubre su centro")
	# Despeja peatones de fondo (taparían la vista: es la cobertura entre la gente)
	for w in ob.walkers.duplicate():
		w.position = Vector2(-900, -900)
	ob.walker_lanes.clear()
	# Escucha a media distancia (sin ser visto)
	var lead: StreetNPC = ob.cobradores[0]
	ob.cobradores[0].position = Vector2(1000, 236)
	ob.cobradores[1].position = Vector2(1020, 240)
	for c in ob.cobradores:
		c.hold(30.0)
		c.look_direction = Vector2.RIGHT
		c.cone.direction = Vector2.RIGHT
	ob.back_check_timer = 99.0
	ob.player.position = lead.position + Vector2(-90, 10)
	await get_tree().physics_frame
	for i in 10:
		ob._tick_cobradores(0.5)
	check(ob.intel > 10.0, "La barra de escucha sube a media distancia (%0.1f)" % ob.intel)
	# Chequeo de espalda: el cono gira 180° y detecta
	gm.reset_suspicion()
	for c in ob.cobradores:
		c.check_back(2.5)
		c.cone.reach = 140.0
		c.cone.half_angle = 0.7
	await get_tree().physics_frame
	ob._tick_cobradores(0.2)
	check(gm.suspicion > 0.0, "Al mirar atrás, los cobradores te ven")
	gm.reset_suspicion()
	# Dentro del humo no te ven
	ob.player.position = ob.smoke.global_position + ob.smoke.area_offset
	for c in ob.cobradores:
		c.position = ob.player.position + Vector2(100, 0)
		c.check_back(2.5)
		c.look_direction = Vector2.LEFT
		c.cone.direction = Vector2.LEFT
	await get_tree().physics_frame
	ob._tick_cobradores(0.2)
	check(gm.suspicion == 0.0, "El humo del brasero oculta a Samuel")
	await screenshot("04_obelisco_escucha")
	# Completar escucha
	ob.intel = 99.9
	ob.player.position = lead.position + Vector2(-90, 10)
	for c in ob.cobradores:
		c.check_back(0.0)
		c.look_direction = Vector2.RIGHT
		c.cone.direction = Vector2.RIGHT
		c.cone.reach = 84.0
		c.cone.half_angle = 0.5
	await get_tree().physics_frame
	ob._tick_cobradores(0.5)
	await get_tree().process_frame
	await finish_dialogue()
	check(gm.has_note(&"pagares_pura_pura") and gm.has_plan(&"dato_contador"), "Libreta: Pura Pura y el Contador")
	check(ob.step == ob.Step.TALK_TORRICO, "Tras escuchar, volver con Torrico")
	for c in ob.cobradores:
		c.resume_route()
	# Torrico (con anti-bloqueo de dinero)
	gm.money_bs = 3
	await interact_with(ob.torrico, Vector2(0, 16))
	await finish_dialogue()
	await finish_dialogue()
	check(gm.money_bs >= 10, "Torrico completa lo que falta para el Lustrabotas")
	check(ob.step == ob.Step.FIND_LUSTRABOTAS, "Torrico manda al Lustrabotas")
	# Lustrabotas: pagar 10 Bs.
	await interact_with(ob.lustrabotas, Vector2(0, 14))
	var menu := _find_choice()
	check(menu != null, "El Lustrabotas ofrece pagar por el dato")
	if menu:
		menu.pick(0)
	await get_tree().process_frame
	await finish_dialogue()
	check(gm.has_note(&"choco_sena") and gm.has_note(&"choco_contacto"), "Libreta: contacto y seña de El Choco")
	check(ob.step == ob.Step.BOARD, "Volver a la 131")
	await screenshot("05_lustrabotas")
	# Fallo por tolerancia y reintento con checkpoint
	var notes_before: int = gm.notebook_entries.size()
	ob.tolerance = 0.01
	await wait(0.2)
	check(ob.caught_screen != null, "Sin tolerancia, la tapadera cae")
	await screenshot("06_tapadera")
	game._retry_stage()
	await wait(1.4)
	check(gm.notebook_entries.size() < notes_before and not gm.has_note(&"choco_sena"), "Reintentar restaura la libreta del inicio del tramo")
	check(level().name == "MartesObelisco", "Reintento en el mismo tramo")
	# Saltar al final del tramo
	await finish_dialogue()
	level().step = level().Step.BOARD
	gm.grant_choco_profile()
	gm.grant_cobradores_intel()
	await interact_with(level().bus, Vector2(0, 30))
	await finish_dialogue()

	# ---------------- MIÉRCOLES · PÉREZ VELASCO ----------------
	await wait_stage("MiercolesPerez")
	check(gm.current_day == gm.Day.MIERCOLES, "Avanza al Miércoles")
	var mi: DayLevel = level()
	await finish_dialogue()
	await screenshot("07_perez")
	check(mi.suspects.size() == 4, "Cuatro hombres de gorra")
	check(mi.cebras.size() >= 4 and mi.crosswalks.size() >= 2, "Cebras (ambos lados) y pasos de cebra (%d cebras, %d pasos)" % [mi.cebras.size(), mi.crosswalks.size()])
	# Testimonios: uno es falso y los caseros dan los rasgos verdaderos
	var apurado := npc_by_id("transeunte")
	await interact_with(apurado, Vector2(0, 14))
	await finish_dialogue()
	check(gm.has_note(&"t_rumor"), "El rumor falso queda anotado como testimonio")
	await interact_with(mi.yatiri_npc, Vector2(0, -14))
	await finish_dialogue()
	await interact_with(mi.cholita_npc, Vector2(0, -14))
	await finish_dialogue()
	check(gm.has_note(&"t_yatiri") and gm.has_note(&"t_cholita"), "Testimonios reales del Yatiri y la Cholita")
	check(gm.has_note(&"choco_diente") and gm.has_note(&"choco_manos"), "Libreta: rasgos descubiertos en San Francisco")
	# Cebra: el tráfico frena antes del paso
	var cw: Crosswalk = mi.crosswalks[1]
	var cebra: NPCCebraVial = null
	for c in mi.cebras:
		if c.crosswalk == cw:
			cebra = c
			break
	if cebra == null:
		cebra = mi.cebras[0]
	await interact_with(cebra, Vector2(0, 12))
	check(cebra.is_holding_traffic() and cw.is_active(), "La Cebra levanta el PARE")
	# Testigo determinista: el tráfico aleatorio puede no tener ningún auto llegando
	# a este cruce durante la ventana de cuatro segundos (especialmente sin pantalla).
	var witness := mi.add_vehicle("taxi_blanco", cw.position.y, cw.position.x + cw.half_width + 100.0, -1)
	witness.position.x = cw.position.x + cw.half_width + witness.half_length() + 8.0
	witness.current_speed = 0.0
	# Vehículos que todavía no pisaban el paso al levantar el PARE: ninguno debe cruzarlo.
	var approaching: Array = []
	for v in get_tree().get_nodes_in_group("traffic"):
		var dir: float = signf(v.move_direction.x)
		var front: float = v.global_position.x + dir * v.half_length()
		var gap: float = (cw.global_position.x - dir * cw.half_width - front) * dir
		if absf(v.global_position.y - cw.global_position.y) < cw.half_height and gap > 16.0:
			approaching.append(v)
	await wait(4.0)
	var crossed := 0
	var halted := 0
	for v in approaching:
		if not is_instance_valid(v):
			continue
		var dir: float = signf(v.move_direction.x)
		var front: float = v.global_position.x + dir * v.half_length()
		var gap: float = (cw.global_position.x - dir * cw.half_width - front) * dir
		if gap < -2.0:
			crossed += 1
		if v.halted_by_crosswalk:
			halted += 1
	check(crossed == 0, "Con PARE, nadie entra a la cebra (%d)" % crossed)
	check(halted >= 1, "Con PARE, el tráfico frena antes del paso (%d)" % halted)
	await screenshot("08_cebra_pare")
	# Sin PARE el tráfico sigue pasando (por eso hace falta la Cebra)
	await wait(10.0)
	check(get_tree().get_nodes_in_group("traffic").size() >= 6, "Pérez: el tráfico no se acaba nunca (%d)" % get_tree().get_nodes_in_group("traffic").size())
	# Cruce imprudente: bocinazo + tropiezo + sospecha
	gm.reset_suspicion()
	mi.player.position = Vector2(700, 300)
	mi._on_vehicle_hit(null)
	var hit_suspicion: float = gm.suspicion
	await wait(0.4)
	check(mi.player.position.y < DayLevel.ROAD_TOP or mi.player.position.y > DayLevel.ROAD_BOTTOM, "El casi atropello te devuelve a la acera")
	check(hit_suspicion >= 14.0 and mi.player.stumble_time > 0.0, "Cruzar a media calzada: tropiezo y sospecha (%0.1f)" % hit_suspicion)
	gm.reset_suspicion()
	# Seña al sospechoso equivocado: +30 y se va
	var bolsa := npc_by_id("sospechoso_bolsa")
	mi.player.sprinting = false
	await interact_with(bolsa, Vector2(0, 14))
	menu = _find_choice()
	check(menu != null, "Abordar abre opciones")
	if menu:
		menu.pick(1)
	await get_tree().process_frame
	await finish_dialogue()
	check(gm.suspicion >= 25.0, "Seña al equivocado: +30 de sospecha (%0.1f)" % gm.suspicion)
	check(mi.dismissed.has("sospechoso_bolsa"), "El falso se aleja molesto")
	gm.reset_suspicion()
	# Observación del auténtico
	var choco: StreetNPC = mi.choco
	choco.position = Vector2(250, 420)
	choco.hold(30.0)
	mi.laugh_seen["choco"] = true
	await interact_with(choco, Vector2(0, 14))
	menu = _find_choice()
	if menu:
		menu.pick(0)
	await get_tree().process_frame
	check(mi.dialogue.active and "diente de oro" in mi.dialogue.body.text, "Observar al real revela el diente de oro")
	await finish_dialogue()
	# Correr hacia él lo espanta y cruza la avenida
	mi.choco_state = mi.ChocoState.ROUTINE
	mi.player.position = choco.position + Vector2(-60, 6)
	mi.player.sprinting = true
	mi._tick_choco(0.1)
	check(mi.choco_state == mi.ChocoState.FLEEING, "Llegar corriendo hace huir a El Choco")
	mi.player.sprinting = false
	var start_y := choco.position.y
	await wait(2.0)
	check(absf(choco.position.y - start_y) > 60.0, "El Choco cruza la avenida (%0.0f → %0.0f)" % [start_y, choco.position.y])
	# Acorralarlo caminando del otro lado
	choco.position = mi._flee_hideout
	mi._on_choco_arrived(mi._flee_hideout)
	check(mi.choco_state == mi.ChocoState.NERVOUS, "Se queda nervioso en su escondite")
	mi.player.position = choco.position + Vector2(-30, 4)
	mi.player.sprinting = false
	mi._tick_choco(0.1)
	check(mi.choco_state == mi.ChocoState.CORNERED, "Caminando tranquilo lo acorralas")
	await finish_dialogue()
	await screenshot("09_acorralado")
	# Seña con alguien mirando: huye. Sin nadie mirando: trato.
	for w in mi.watchers:
		w.position = Vector2(-500, -500)
	await get_tree().physics_frame
	await get_tree().process_frame
	await interact_with(choco, Vector2(0, 14))
	await get_tree().process_frame
	menu = _find_choice()
	check(menu != null, "Opciones con El Choco acorralado")
	var money_before_deal: int = gm.money_bs
	if menu:
		menu.pick(1)
	await get_tree().process_frame
	await finish_dialogue()
	await finish_dialogue()
	await finish_dialogue()
	await screenshot("10_trato")
	check(gm.inventory["has_mm_template"], "Recibes la plantilla milimetrada")
	check(gm.has_plan(&"trato_choco"), "Trato con El Choco en el tablero")
	check(gm.money_bs == money_before_deal - 10 or money_before_deal < 10, "Adelanto de 10 Bs. si alcanza")
	# Fin del día → calendario del Jueves → continuará
	var guard := 0
	while game.stage != game.Stage.DAY_TRANSITION and guard < 300:
		await get_tree().process_frame
		guard += 1
	check(game.stage == game.Stage.DAY_TRANSITION and gm.current_day == gm.Day.JUEVES, "Calendario del Jueves")
	await screenshot("11_calendario_jueves")
	for c in game.ui.get_children():
		if c is DayTransition:
			c.close()
	await wait(1.0)
	check(game.stage == game.Stage.DAY and is_instance_valid(game.level) and game.level.name == "JuevesPrado", "Miércoles conecta directo con Jueves · El Prado")
	await screenshot("12_jueves_prado")

	# Entrada directa desde el menú de días
	game._show_title()
	game.start_day_from_menu(gm.Day.MIERCOLES)
	check(gm.has_note(&"choco_sena") and gm.money_bs == 4, "El menú carga 14 Bs. ganados menos 10 Bs. del dato")
	await wait_stage("MiercolesPerez")
	check(level() != null, "Miércoles se puede jugar directo")

	# Glifos de la fuente
	var font := game.ui.theme.default_font as FontFile
	for character in "ñáéíóúü¿¡«»·":
		check(font.has_char(character.unicode_at(0)), "Fuente incluye " + character)
	# Todos los textos caben en la caja de diálogo
	var box := DialogueBox.new()
	game.ui.add_child(box)
	for file in ["res://data/dialogues/martes.json", "res://data/dialogues/miercoles.json"]:
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(file))
		for k in data:
			for entry in data[k]:
				box.start([entry])
				await get_tree().process_frame
				check(box.body.get_content_height() <= box.body.size.y + 1, "Cabe %s: %s" % [k, entry.text.substr(0, 30)])
	box.queue_free()
	print("SEMANA (MARTES + MIÉRCOLES): %s" % ("OK" if failures == 0 else "%d fallos" % failures))
	get_tree().quit(1 if failures else 0)

func _find_choice() -> ChoiceMenu:
	for c in game.level.ui.get_children():
		if c is ChoiceMenu:
			return c
	return null
