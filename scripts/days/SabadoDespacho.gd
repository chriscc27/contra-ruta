extends SabadoBase
## La carpeta y la combinación se conservan al avanzar al galpón.

var office_door: NightDoor
var folder_pickup: Node2D
var note_pickup: Node2D
var exit_marker: Node2D


func _init() -> void:
	interior = true
	fog_enabled = false
	stage_title = "SÁBADO  ·  DESPACHO DE VALDIVIA  ·  03:05"
	dialogue_file = "res://data/dialogues/sabado.json"


func map_rows() -> PackedStringArray:
	var rows := PackedStringArray()
	for y in 20:
		var row := ""
		for x in 24:
			var cell := "p" if y < 13 else "g"
			if y < 3 or y == 19 or x == 0 or x == 23:
				cell = "O"
			elif y == 13:
				cell = "D" if x == 10 or x == 11 else "O"
			elif y == 17 and x == 2:
				cell = "@"
			row += cell
		rows.append(row)
	return rows


func build_level() -> void:
	office_door = add_door(Vector2(352, 448), "puerta_interior", "puerta_interior_abierta", Vector2(64, 14))
	register(office_door, "Abrir el despacho", func(): office_door.open(), func(): return not office_door.is_open, 46)

	# --- Despacho ejecutivo de Valdivia (poblado con muebles de alta gama de los 80) ---
	add_night_prop("cuadro_valdivia", Vector2(496, 94), Vector2.ZERO)
	add_night_prop("estante_alto", Vector2(380, 160), Vector2(48, 14))
	add_night_prop("estante_alto", Vector2(612, 160), Vector2(48, 14))
	add_night_prop("caja_fuerte_chica", Vector2(672, 168), Vector2(24, 12))
	add_night_prop("escritorio_valdivia", Vector2(496, 216), Vector2(90, 18))
	add_night_prop("silla", Vector2(496, 184), Vector2(16, 10))
	add_night_prop("planta", Vector2(688, 224), Vector2(18, 8))

	# Sala de reuniones y archivo lateral
	for x in [112, 156, 200]:
		add_night_prop("archivador", Vector2(x, 168), Vector2(28, 12))
	add_night_prop("sillon", Vector2(220, 310), Vector2(44, 14))
	add_night_prop("silla", Vector2(270, 310), Vector2(16, 10))
	add_night_prop("planta", Vector2(112, 310), Vector2(18, 8))
	add_night_prop("sillon", Vector2(624, 340), Vector2(44, 14))

	# Iluminación de oficina y cámara de vigilancia
	add_lamp(Vector2(496, 224), 160, Color("ffd98a"), 0.95, "despacho")
	add_lamp(Vector2(200, 240), 100, Color("e8d8be"), 0.5, "despacho_estar")
	# Cámara de seguridad en la pared norte del despacho barriendo el escritorio
	add_security_camera(Vector2(496, 104), "despacho", Vector2.DOWN, 55.0, 175.0, 4.6)

	# --- Pasillo exterior ---
	# Cobertura en la salida del conducto de ventilación (esquina izquierda donde aparece Samuel)
	add_night_prop("cajas_madera", Vector2(136, 560), Vector2(40, 16))
	# Cajas junto a la trampilla al fondo del pasillo
	add_night_prop("cajas_madera", Vector2(650, 520), Vector2(40, 16))
	# Lámpara del pasillo colocada lejos del punto de aparición para mantener a Samuel en sombras
	add_lamp(Vector2(400, 520), 110, Color("b6c6b4"), 0.6, "pasillo")

	# Dos guardias coordinados patrullando el pasillo exterior
	add_guard("guardia_despacho_uno", [Vector2(240, 496), Vector2(430, 496), Vector2(430, 576), Vector2(240, 576)], [2.0, 2.0, 1.5, 2.0])
	add_guard("guardia_despacho_dos", [Vector2(470, 496), Vector2(650, 496), Vector2(650, 576), Vector2(470, 576)], [2.0, 2.5, 2.0, 1.5])

	# Cables de alarma en el pasillo (invisibles sin linterna)
	add_alarm_wire(Vector2(310, 480), Vector2(390, 480))
	add_alarm_wire(Vector2(530, 536), Vector2(610, 536))

	folder_pickup = add_pickup("carpeta_roja", Vector2(464, 252), "Tomar la Carpeta Roja", _take_folder)
	note_pickup = add_pickup("nota_clave", Vector2(536, 252), "Leer la combinación semanal", _read_note)

	# Salida hacia el galpón mediante trampilla industrial de piso
	exit_marker = add_exit(Vector2(688, 560), "Levantar la trampilla de servicio al galpón", [
		["has_fraud_folder", "la Carpeta Roja"],
		["note:" + str(GameManager.VAULT_NOTE_ID), "la combinación de la bóveda"],
	], _leave_office, 44.0, "trapdoor")

	_update_objective()
	say("despacho_intro")


func _take_folder() -> void:
	GameManager.grant_fraud_folder()
	audio.play("success")
	_update_objective()
	say("despacho_carpeta")


func _read_note() -> void:
	GameManager.grant_vault_note()
	_update_objective()
	say([{"speaker": "SAMUEL", "text": "Clave semanal: %s. La anoto en la libreta antes de moverme." % GameManager.vault_code_text()}])


func _update_objective() -> void:
	if not GameManager.has_item("has_fraud_folder"):
		set_objective("Entra al despacho y recoge la Carpeta Roja del escritorio.")
	elif not GameManager.has_note(GameManager.VAULT_NOTE_ID):
		set_objective("Lee la nota con la combinación semanal de la bóveda.")
	else:
		set_objective("Lleva la carpeta y la combinación al galpón. La salida está al fondo del pasillo.")


func _leave_office() -> void:
	say("despacho_salida", complete_stage)
