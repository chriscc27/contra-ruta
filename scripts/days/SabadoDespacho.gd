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
	add_night_prop("escritorio_valdivia", Vector2(512, 208), Vector2(90, 18))
	add_night_prop("silla", Vector2(512, 176), Vector2(16, 10))
	add_night_prop("cuadro_valdivia", Vector2(512, 94), Vector2.ZERO)
	for x in [112, 160, 208]:
		add_night_prop("archivador", Vector2(x, 176), Vector2(28, 12))
	add_night_prop("sillon", Vector2(624, 352), Vector2(44, 14))
	add_night_prop("planta", Vector2(688, 176), Vector2(18, 8))
	add_lamp(Vector2(512, 224), 150, Color("ffd98a"), 1.0, "despacho")
	add_lamp(Vector2(144, 544), 100, Color("b6c6b4"), 0.6, "pasillo")
	add_guard("guardia_despacho", [Vector2(144, 496), Vector2(624, 496), Vector2(624, 592), Vector2(144, 592)], [1.5, 2.0, 2.5, 1.0])
	folder_pickup = add_pickup("carpeta_roja", Vector2(480, 252), "Tomar la Carpeta Roja", _take_folder)
	note_pickup = add_pickup("nota_clave", Vector2(560, 252), "Leer la combinación semanal", _read_note)
	exit_marker = add_exit(Vector2(688, 560), "Pasar al galpón", [
		["has_fraud_folder", "la Carpeta Roja"],
		["note:" + str(GameManager.VAULT_NOTE_ID), "la combinación de la bóveda"],
	], _leave_office)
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
