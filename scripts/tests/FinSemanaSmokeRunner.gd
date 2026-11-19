extends Node

var game: Node
var gm: Node
var failures := 0
var capture := false


func _ready() -> void:
	capture = "--capture" in OS.get_cmdline_user_args()
	get_tree().create_timer(180.0).timeout.connect(func():
		push_error("FinSemanaSmoke agotó el tiempo de ejecución")
		get_tree().quit(3))
	_run.call_deferred()


func check(ok: bool, message: String) -> void:
	print("  %s · %s" % ["ok" if ok else "FALLO", message])
	if not ok:
		failures += 1
		push_error(message)


func wait_level(expected: String) -> bool:
	for i in 400:
		if is_instance_valid(game.level) and game.level.name == expected:
			await get_tree().process_frame
			return true
		if game.stage == game.Stage.DAY_TRANSITION:
			for child in game.ui.get_children():
				if child is DayTransition:
					child.close()
		await get_tree().create_timer(0.02).timeout
	check(false, "Carga del tramo " + expected)
	return false


func finish_dialogue() -> void:
	for i in 120:
		if not is_instance_valid(game.level):
			return
		var box: DialogueBox = game.level.get("dialogue")
		if not is_instance_valid(box) or not box.active:
			return
		box.advance()
		box.advance()
		await get_tree().process_frame


func act_on(node: Node2D) -> void:
	for entry in game.level.interactables:
		if entry["node"] == node:
			check(not entry["enabled"].is_valid() or entry["enabled"].call(), "Interacción habilitada con " + node.name)
			entry["action"].call()
			await get_tree().process_frame
			return
	check(false, "Interacción registrada con " + node.name)


func screenshot(filename: String) -> void:
	if not capture:
		return
	DirAccess.make_dir_recursive_absolute("res://export/fin_semana")
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://export/fin_semana/%s.png" % filename)


func _run() -> void:
	gm = get_tree().root.get_node("GameManager")
	game = load("res://scenes/core/Main.tscn").instantiate()
	get_tree().root.add_child(game)
	await get_tree().process_frame
	game.audio.enabled = false
	await _saturday()
	await _sunday()
	game.queue_free()
	await get_tree().process_frame
	print("FIN DE SEMANA: %d fallos" % failures)
	get_tree().quit(1 if failures else 0)


func _saturday() -> void:
	game.start_day_from_menu(gm.Day.SABADO)
	if not await wait_level("SabadoPatio"):
		return
	check(gm.has_item("has_master_key") and gm.has_item("has_wire_cutters"), "El menú prepara las herramientas del sábado")
	check(not gm.has_item("has_fraud_folder") and not gm.has_item("has_deeds_box"), "El golpe empieza con ambos botines pendientes")
	await finish_dialogue()
	await screenshot("01_patio")
	await act_on(game.level.exit_marker)
	await finish_dialogue()
	if not await wait_level("SabadoDespacho"):
		return
	await finish_dialogue()
	await act_on(game.level.exit_marker)
	check(not game.level.finished, "El despacho bloquea la salida sin carpeta ni combinación")
	await finish_dialogue()
	await act_on(game.level.office_door)
	await act_on(game.level.folder_pickup)
	await finish_dialogue()
	check(gm.has_item("has_fraud_folder"), "Recoger la carpeta entrega las pruebas")
	game.level.retry_requested.emit()
	if not await wait_level("SabadoDespacho"):
		return
	await finish_dialogue()
	check(not gm.has_item("has_fraud_folder"), "Reintentar restaura el checkpoint al entrar al despacho")
	await act_on(game.level.office_door)
	await act_on(game.level.folder_pickup)
	await finish_dialogue()
	await act_on(game.level.exit_marker)
	check(not game.level.finished, "La carpeta sola exige volver por la combinación")
	await finish_dialogue()
	await act_on(game.level.note_pickup)
	await finish_dialogue()
	var code: Array = gm.vault_code.duplicate()
	await screenshot("02_despacho")
	await act_on(game.level.exit_marker)
	await finish_dialogue()
	if not await wait_level("SabadoGalpon"):
		return
	await finish_dialogue()
	check(gm.has_item("has_fraud_folder") and gm.has_note(gm.VAULT_NOTE_ID) and gm.vault_code == code, "Carpeta y clave se conservan al entrar al galpón")
	await act_on(game.level.exit_marker)
	check(not game.level.finished, "La pasarela bloquea la extracción sin escrituras")
	await finish_dialogue()
	gm.set_count("decoy_charges", 0)
	gm.set_item("has_deeds_box", true)
	game.level.retry_requested.emit()
	if not await wait_level("SabadoGalpon"):
		return
	await finish_dialogue()
	check(gm.has_item("has_fraud_folder") and not gm.has_item("has_deeds_box") and gm.item_count("decoy_charges") == 2,
		"Reintentar el galpón conserva la carpeta y restaura botín y consumibles del tramo")
	await act_on(game.level.vault_door)
	var dial: SafeDial
	for child in game.level.ui.get_children():
		if child is SafeDial:
			dial = child
	check(dial != null, "La llave abre el minijuego de la bóveda")
	if dial == null:
		return
	for i in 4:
		dial.set_digit(i, code[i])
	check(dial.confirm(), "La combinación del despacho abre la bóveda")
	await get_tree().create_timer(1.8).timeout
	check(game.level.vault_door.is_open, "La puerta blindada queda físicamente abierta")
	await act_on(game.level.deeds_pickup)
	await finish_dialogue()
	check(gm.has_plan(&"botin"), "Ambos botines completan el plan")
	game.level.retry_requested.emit()
	if not await wait_level("SabadoGalpon"):
		return
	await finish_dialogue()
	check(game.level.vault_door.is_open and not gm.has_item("has_deeds_box"), "El checkpoint de la bóveda conserva la apertura y restaura sus recogibles")
	await act_on(game.level.deeds_pickup)
	await finish_dialogue()
	await screenshot("03_galpon")
	await act_on(game.level.exit_marker)
	await finish_dialogue()
	check(await wait_level("DomingoPorton"), "La extracción conduce al portón del domingo")
	check(gm.has_item("has_fraud_folder") and gm.has_item("has_deeds_box"), "La transición al domingo conserva ambos documentos")


func _sunday() -> void:
	for ending_index in 2:
		game.start_day_from_menu(gm.Day.DOMINGO)
		if not await wait_level("DomingoPorton"):
			return
		await finish_dialogue()
		check(game.level.choice_menu != null and game.level.choice_menu._buttons.size() == 2, "El portón ofrece exactamente dos finales")
		await screenshot("04_porton")
		game.level.choice_menu._pick(ending_index)
		await finish_dialogue()
		if ending_index == 0:
			if not await wait_level("DomingoFinalA"):
				return
			await screenshot("05_final_a")
			await finish_dialogue()
		else:
			if not await wait_level("DomingoFuga"):
				return
			await screenshot("06_fuga")
			# El recorrido de conducción se cubre en DomingoFugaSmoke.
			game.level._complete()
			if not await wait_level("DomingoFinalB"):
				return
			await screenshot("07_radio")
			for i in 20:
				if game.stage == game.Stage.CREDITS:
					break
				await finish_dialogue()
				if is_instance_valid(game.level) and not game.level._busy:
					var event := InputEventAction.new()
					event.action = "interact"
					event.pressed = true
					game.level._unhandled_input(event)
				await get_tree().create_timer(0.4).timeout
		await get_tree().create_timer(0.8).timeout
		check(game.stage == game.Stage.CREDITS, "La rama %s termina en créditos" % ["A" if ending_index == 0 else "B"])
		var expected: int = gm.Ending.A_PONER_LA_CARA if ending_index == 0 else gm.Ending.B_CONTRARUTA
		check(gm.ending == expected, "El final elegido se conserva hasta los créditos")
		var credits: Control = game.ui.get_node_or_null("CreditsFullScreen")
		check(is_instance_valid(credits) and is_instance_valid(game.credits_roll_node), "Los créditos completos se abren automáticamente tras el final")
		await screenshot("08_creditos_%d" % ending_index)
		if is_instance_valid(credits):
			for child in credits.get_children():
				if child is Button and child.text == "VOLVER AL MENÚ":
					child.pressed.emit()
					break
			await get_tree().process_frame
			check(game.stage == game.Stage.TITLE, "Salir de los créditos del final vuelve al menú principal")
			check(not is_instance_valid(game.credits_roll_node), "El desplazamiento de los créditos se limpia al salir")
