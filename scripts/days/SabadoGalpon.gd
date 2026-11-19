extends SabadoBase
## Galpón de vigilancia, bóveda cerrada y pasarela de extracción.

signal checkpoint_requested

var vault_door: NightDoor
var deeds_pickup: Node2D
var dog: GuardDog
var exit_marker: Node2D
var vent_entry: Node2D


func _init() -> void:
	interior = true
	fog_enabled = false
	stage_title = "SÁBADO  ·  GALPÓN Y BÓVEDA  ·  05:40"
	dialogue_file = "res://data/dialogues/sabado.json"
	music_track = "res://assets/audio/music/Sombras en Linares.mp3"


func map_rows() -> PackedStringArray:
	var rows := PackedStringArray()
	for y in 24:
		var row := ""
		for x in 32:
			var cell := "g"
			if y < 3 or y == 23 or x == 0 or x == 31:
				cell = "C"
			elif x >= 21 and y <= 8:
				cell = "m"
				if x == 21 or y == 8:
					cell = "D" if y == 8 and (x == 25 or x == 26) else "V"
			elif y == 19 and x == 2:
				cell = "@"
			elif y == 12 or y == 18:
				cell = "y"
			row += cell
		rows.append(row)
	return rows


func build_level() -> void:
	# --- Bóveda de seguridad (abarrotada de cajas fuertes, casilleros, expedientes y bultos) ---
	# Posiciones ajustadas estrictamente dentro del muro (x: 704..992, y: 96..256)
	add_night_prop("casilleros_boveda", Vector2(756, 168), Vector2(84, 14))
	add_night_prop("casilleros_boveda", Vector2(856, 168), Vector2(84, 14))
	add_night_prop("caja_fuerte_chica", Vector2(940, 136), Vector2(24, 12))
	add_night_prop("caja_fuerte_chica", Vector2(970, 136), Vector2(24, 12))
	add_night_prop("pallet_bultos", Vector2(740, 204), Vector2(56, 14))
	add_night_prop("estante_cajas", Vector2(952, 224), Vector2(54, 14))
	add_night_prop("cajas_madera", Vector2(750, 246), Vector2(54, 14))
	deeds_pickup = add_pickup("caja_escrituras", Vector2(832, 195), "Recoger las escrituras y pagarés", _take_deeds)

	vault_door = add_door(Vector2(832, 288), "puerta_boveda", "puerta_boveda_abierta", Vector2(64, 24))
	if GameManager.has_plan(&"boveda_abierta"):
		vault_door.open()
		player.position = Vector2(832, 336)
	register(vault_door, "Abrir la bóveda con la llave maestra", _open_vault, func(): return not vault_door.is_open, 48)

	# --- Galpón principal y vigilancia ---
	# Conducto mural por donde ingresó Samuel desde las oficinas de Valdivia
	vent_entry = add_vent_wall_prop(Vector2(34, 608), "Examinar conducto de ventilación", "El ducto por donde salí de las oficinas de Valdivia. No hay vuelta atrás; tengo que llegar a la bóveda.")

	for at in [Vector2(240, 384), Vector2(480, 560), Vector2(656, 456)]:
		add_night_prop("estante_cajas", at, Vector2(60, 18))
	for at in [Vector2(368, 304), Vector2(176, 576), Vector2(704, 656)]:
		add_night_prop("cajas_madera", at, Vector2(58, 18))
	add_night_prop("pallet_bultos", Vector2(540, 420), Vector2(60, 16))
	add_night_prop("mesa_guardia", Vector2(384, 192), Vector2(58, 14))
	add_night_prop("caseta_guardia", Vector2(144, 272), Vector2(54, 20))

	add_lamp(Vector2(384, 224), 130, Color("b3cbbb"), 0.65, "galpon")
	add_lamp(Vector2(832, 180), 130, Color("ffe4aa"), 0.85, "boveda")
	add_streetlamp(Vector2(920, 656), "galpon")
	add_fuse_box(Vector2(80, 336), "galpon")

	# Cámara de vigilancia industrial anclada al muro norte (se desactiva saboteando los fusibles)
	add_security_camera(Vector2(480, 96), "galpon", Vector2.DOWN, 55.0, 160.0, 4.6)

	# Seis guardias en patrullas coordinadas de alta dificultad
	add_guard("guardia_galpon_uno", [Vector2(280, 400), Vector2(680, 400), Vector2(680, 530), Vector2(280, 530)], [2.0, 2.5, 1.5, 2.0])
	add_guard("guardia_galpon_dos", [Vector2(540, 520), Vector2(900, 520), Vector2(900, 680), Vector2(540, 680)], [2.0, 2.0, 2.5, 1.5])
	add_guard("guardia_galpon_boveda", [Vector2(680, 320), Vector2(860, 320), Vector2(860, 420), Vector2(680, 420)], [2.5, 2.0, 2.0, 2.0])
	add_guard("guardia_galpon_caseta", [Vector2(144, 340), Vector2(260, 340), Vector2(260, 450), Vector2(144, 450)], [2.0, 1.5, 2.0, 2.0])
	add_guard("guardia_galpon_norte", [Vector2(240, 260), Vector2(460, 260), Vector2(460, 340), Vector2(240, 340)], [2.2, 1.8, 2.0, 1.8])
	add_guard("guardia_galpon_salida", [Vector2(720, 580), Vector2(920, 580), Vector2(920, 680), Vector2(720, 680)], [2.0, 2.2, 1.6, 2.0])

	# Cuatro perros guardianes patrullando sectores clave
	dog = add_guard_dog(Vector2(832, 368))
	add_guard_dog(Vector2(464, 496))
	add_guard_dog(Vector2(260, 570))
	add_guard_dog(Vector2(650, 250))

	# Salida mediante el conducto de ventilación hacia el patio exterior
	exit_marker = add_exit(Vector2(960, 704), "Escapar por el conducto de ventilación hacia el patio exterior", [
		["has_fraud_folder", "la Carpeta Roja"],
		["has_deeds_box", "la caja de escrituras y pagarés"],
		["note:" + str(GameManager.VAULT_NOTE_ID), "la combinación de la bóveda"],
	], _leave_depot, 48.0, "vent")

	_update_objective()
	if is_instance_valid(player):
		player.say("El galpón. La bóveda está al fondo.", 3.5)
	hud.toast("El perro escucha todo. Con [Q] dale carne", UIKit.GREEN)
	hud.toast("Abre la bóveda con la llave y la combinación", UIKit.GOLD_BRIGHT)


func _open_vault() -> void:
	var requirements := [["has_master_key", "la llave maestra de El Choco"],
		["note:" + str(GameManager.VAULT_NOTE_ID), "la combinación del despacho"]]
	var missing := missing_requirements(requirements)
	if not missing.is_empty():
		remind_missing(missing)
		return
	audio.play("clink")
	open_safe_dial(GameManager.vault_code, func():
		vault_door.open("metal_door")
		GameManager.complete_plan(&"boveda_abierta")
		checkpoint_requested.emit()
		set_objective("Entra en la bóveda y recoge las escrituras y pagarés del barrio.", deeds_pickup, "Escrituras y Pagarés"))


func _take_deeds() -> void:
	GameManager.grant_deeds_box()
	audio.play("success")
	_update_objective()
	say("galpon_botin")


func _update_objective() -> void:
	if GameManager.has_item("has_deeds_box"):
		set_objective("Lleva ambos documentos al conducto de ventilación para escapar al patio exterior.", exit_marker, "Conducto de Escape")
	elif GameManager.has_plan(&"boveda_abierta"):
		set_objective("Entra en la bóveda y recoge las escrituras y pagarés del barrio.", deeds_pickup, "Escrituras y Pagarés")
	else:
		set_objective("Burlar al perro y a los guardias. Abre la bóveda con la llave y la combinación de la libreta.", vault_door, "Puerta de la Bóveda")


func _leave_depot() -> void:
	say("galpon_alarma", func():
		audio.play("alarm")
		complete_stage())
