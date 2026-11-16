extends SabadoBase
## La carpeta y la combinación se conservan al avanzar al galpón.

var office_door: NightDoor
var folder_pickup: Node2D
var note_pickup: Node2D
var exit_marker: Node2D
var vent_exit: Node2D
var office_shroud: Node2D
var lamp_despacho: PointLight2D
var lamp_estar: PointLight2D
var door_light: PointLight2D
var security_camera: Node2D


func _init() -> void:
	interior = true
	fog_enabled = false
	stage_title = "SÁBADO  ·  DESPACHO DE VALDIVIA  ·  03:05"
	dialogue_file = "res://data/dialogues/sabado.json"
	music_track = "res://assets/audio/music/Sombras en Linares.mp3"


func map_rows() -> PackedStringArray:
	var rows := PackedStringArray()
	for y in 20:
		var row := ""
		for x in 24:
			var cell := "p" if y < 12 else "g"
			if y < 3 or y == 19 or x == 0 or x == 23:
				cell = "O"
			elif y == 12:
				cell = "p" if (x == 10 or x == 11) else "O"
			elif y == 13:
				cell = "g" if (x == 10 or x == 11) else "O"
			elif y == 17 and x == 2:
				cell = "@"
			row += cell
		rows.append(row)
	return rows


func build_level() -> void:
	# Puerta de entrada al despacho privado en el muro divisorio (y = 448)
	office_door = add_door(Vector2(352, 448), "puerta_interior", "puerta_interior_abierta", Vector2(64, 14))
	office_door.opened.connect(_reveal_office)
	register(office_door, "Abrir el despacho", func(): office_door.open(), func(): return not office_door.is_open, 46)

	# Luz cálida que baña el umbral de la puerta al abrirse
	door_light = add_lamp(Vector2(352, 432), 140, Color("ffd98a"), 0.95, "puerta_despacho")
	door_light.energy = 0.0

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

	# Iluminación de oficina y cámara de vigilancia (empiezan apagadas/ocultas por el shroud)
	lamp_despacho = add_lamp(Vector2(496, 224), 160, Color("ffd98a"), 0.95, "despacho")
	lamp_estar = add_lamp(Vector2(200, 240), 100, Color("e8d8be"), 0.5, "despacho_estar")
	lamp_despacho.energy = 0.0
	lamp_estar.energy = 0.0
	security_camera = add_security_camera(Vector2(496, 104), "despacho", Vector2.DOWN, 55.0, 175.0, 4.6)
	security_camera.powered = false
	security_camera.modulate.a = 0.0

	# Velo de oscuridad total sobre el despacho (detrás del muro, hasta abrir la puerta)
	office_shroud = OfficeShroud.new()
	world.add_child(office_shroud)

	# --- Pasillo exterior ---
	# Salida del conducto de ventilación por donde ingresó Samuel desde el patio
	vent_exit = VentExitProp.new()
	vent_exit.position = Vector2(34, 544)
	world.add_child(vent_exit)
	register(vent_exit, "Examinar conducto de ventilación", _inspect_vent, Callable(), 42.0)

	# Mobiliario del pasillo de administración (archivadores metálicos, fusibles y cajas de expedientes)
	add_night_prop("caja_fusibles", Vector2(100, 480), Vector2(24, 12))
	add_night_prop("cajas_madera", Vector2(140, 560), Vector2(40, 16))
	add_night_prop("archivador", Vector2(208, 484), Vector2(28, 12))
	add_night_prop("archivador", Vector2(248, 484), Vector2(28, 12))
	add_night_prop("cajas_madera", Vector2(530, 484), Vector2(40, 16))
	add_night_prop("archivador", Vector2(640, 484), Vector2(28, 12))

	# Lámpara del pasillo colocada lejos del punto de aparición para mantener a Samuel en sombras
	add_lamp(Vector2(400, 520), 110, Color("b6c6b4"), 0.6, "pasillo")

	# Dos guardias coordinados patrullando el pasillo exterior
	add_guard("guardia_despacho_uno", [Vector2(240, 496), Vector2(430, 496), Vector2(430, 576), Vector2(240, 576)], [2.0, 2.0, 1.5, 2.0])
	add_guard("guardia_despacho_dos", [Vector2(470, 496), Vector2(650, 496), Vector2(650, 576), Vector2(470, 576)], [2.0, 2.5, 2.0, 1.5])

	folder_pickup = add_pickup("carpeta_roja", Vector2(464, 252), "Tomar la Carpeta Roja", _take_folder)
	note_pickup = add_pickup("nota_clave", Vector2(536, 252), "Leer la combinación semanal", _read_note)

	# Salida hacia el galpón por conducto de ventilación al final del pasillo
	exit_marker = add_exit(Vector2(698, 544), "Entrar por el conducto de ventilación al galpón", [
		["has_fraud_folder", "la Carpeta Roja"],
		["note:" + str(GameManager.VAULT_NOTE_ID), "la combinación de la bóveda"],
	], _leave_office, 44.0, "vent")

	_update_objective()
	if is_instance_valid(player):
		player.say("Cámara y guardias. Con cuidado.", 3.5)
	hud.toast("Esquiva el cono de la cámara y revisa el escritorio", UIKit.GOLD_BRIGHT)


func _reveal_office() -> void:
	if is_instance_valid(office_shroud):
		office_shroud.visible = false
	if is_instance_valid(door_light):
		door_light.energy = 0.95
	var tw := create_tween().set_parallel(true)
	if lamp_despacho != null:
		tw.tween_property(lamp_despacho, "energy", 0.95, 0.4)
	if lamp_estar != null:
		tw.tween_property(lamp_estar, "energy", 0.50, 0.4)
	if security_camera != null:
		tw.tween_property(security_camera, "modulate:a", 1.0, 0.4)
	tw.chain().tween_callback(func():
		if is_instance_valid(security_camera):
			security_camera.powered = true
	)


func _inspect_vent() -> void:
	say([{"speaker": "SAMUEL", "text": "El ducto por donde me colé desde el patio. La reja quedó forzada; no puedo volver atrás con las manos vacías."}])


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
		set_objective("Entra al despacho y recoge la Carpeta Roja del escritorio.", folder_pickup, "Carpeta Roja")
	elif not GameManager.has_note(GameManager.VAULT_NOTE_ID):
		set_objective("Lee la nota con la combinación semanal de la bóveda.", note_pickup, "Nota de la Bóveda")
	else:
		set_objective("Lleva la carpeta y la combinación al galpón. El conducto de ventilación está al fondo del pasillo.", exit_marker, "Conducto al Galpón")


func _leave_office() -> void:
	say("despacho_salida", complete_stage)


## Shroud que cubre el despacho de Valdivia hasta que se abra la puerta interior
class OfficeShroud extends Node2D:
	func _ready() -> void:
		material = NightFX.unshaded()
		z_index = 6

	func _draw() -> void:
		# Oscuridad impenetrable cubriendo el despacho ejecutivo (filas 0 a 11, y: 0 a 384)
		draw_rect(Rect2(0, 0, 768, 384), Color(0.012, 0.015, 0.020, 1.0))
		# Sombra profunda en la junta con el muro divisorio del pasillo
		draw_line(Vector2(0, 384), Vector2(768, 384), Color(0.005, 0.007, 0.010, 1.0), 2.0)


## Salida del conducto de ventilación en la pared del pasillo
class VentExitProp extends Node2D:
	var sprite: Sprite2D
	var t := 0.0

	func _ready() -> void:
		sprite = Sprite2D.new()
		sprite.texture = NightFX.load_texture("res://assets/sprites/props/purapura/conducto_ventilacion_mural.png")
		sprite.centered = true
		add_child(sprite)

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		# Corriente sutil de aire frío desde el exterior
		var wisp := 0.25 + 0.18 * sin(t * 3.0)
		draw_line(Vector2(-6, -6), Vector2(6, -4), Color(0.65, 0.75, 0.85, wisp * 0.4), 1.0)
