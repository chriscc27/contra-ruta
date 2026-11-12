extends SabadoBase
## Galpón de vigilancia, bóveda cerrada y pasarela de extracción.

signal checkpoint_requested

var vault_door: NightDoor
var deeds_pickup: Node2D
var dog: GuardDog
var exit_marker: Node2D


func _init() -> void:
	interior = true
	fog_enabled = false
	stage_title = "SÁBADO  ·  GALPÓN Y BÓVEDA  ·  05:40"
	dialogue_file = "res://data/dialogues/sabado.json"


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
			elif y == 21 and x >= 25:
				cell = "n"
			elif y == 12 or y == 18:
				cell = "y"
			row += cell
		rows.append(row)
	return rows


func build_level() -> void:
	add_night_prop("casilleros_boveda", Vector2(816, 144), Vector2(90, 14))
	deeds_pickup = add_pickup("caja_escrituras", Vector2(832, 176), "Recoger las escrituras y pagarés", _take_deeds)
	vault_door = add_door(Vector2(832, 288), "puerta_boveda", "puerta_boveda_abierta", Vector2(64, 24))
	if GameManager.has_plan(&"boveda_abierta"):
		vault_door.open()
		player.position = Vector2(832, 336)
	register(vault_door, "Abrir la bóveda con la llave maestra", _open_vault, func(): return not vault_door.is_open, 48)
	for at in [Vector2(240, 384), Vector2(480, 560), Vector2(656, 456)]:
		add_night_prop("estante_cajas", at, Vector2(60, 18))
	for at in [Vector2(368, 304), Vector2(176, 576), Vector2(704, 656)]:
		add_night_prop("cajas_madera", at, Vector2(58, 18))
	add_night_prop("mesa_guardia", Vector2(384, 192), Vector2(58, 14))
	add_night_prop("caseta_guardia", Vector2(144, 272), Vector2(54, 20))
	add_lamp(Vector2(384, 224), 130, Color("b3cbbb"), 0.65, "galpon")
	add_lamp(Vector2(832, 176), 105, Color("ffe4aa"), 0.7, "boveda")
	add_streetlamp(Vector2(944, 656), "pasarela")
	add_fuse_box(Vector2(80, 336), "galpon")
	add_guard("guardia_galpon_uno", [Vector2(320, 400), Vector2(736, 400), Vector2(736, 592), Vector2(320, 592)], [2.0, 2.5, 1.5, 2.0])
	add_guard("guardia_galpon_dos", [Vector2(560, 496), Vector2(928, 496), Vector2(928, 688), Vector2(560, 688)], [2.0, 2.0, 2.5, 1.5])
	dog = add_guard_dog(Vector2(832, 368))
	add_alarm_wire(Vector2(416, 640), Vector2(512, 640))
	exit_marker = add_exit(Vector2(944, 704), "Salir por la pasarela", [
		["has_fraud_folder", "la Carpeta Roja"],
		["has_deeds_box", "la caja de escrituras y pagarés"],
		["note:" + str(GameManager.VAULT_NOTE_ID), "la combinación de la bóveda"],
	], _leave_depot)
	_update_objective()
	say("galpon_intro")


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
		set_objective("Entra en la bóveda y recoge las escrituras y pagarés del barrio."))


func _take_deeds() -> void:
	GameManager.grant_deeds_box()
	audio.play("success")
	_update_objective()
	say("galpon_botin")


func _update_objective() -> void:
	set_objective("Lleva ambos documentos a la pasarela del extremo derecho." if GameManager.has_item("has_deeds_box")
		else "Burlar al perro y a los guardias. Abre la bóveda con la llave y la combinación de la libreta.")


func _leave_depot() -> void:
	say("galpon_alarma", func():
		audio.play("alarm")
		complete_stage())
