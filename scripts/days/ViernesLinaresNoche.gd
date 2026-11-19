class_name ViernesLinaresNoche
extends DayLevel
## VIERNES NOCHE · Corredor Cultural de Calle Linares — "La Cita Clandestina".
##
## Escenario colonial 100% peatonal de 2400 x 360 px (ajustado a pantalla completa sin áreas muertas):
## - Acera norte continua (edificio al lado de edificio, 0 huecos, sin vista a la ladera).
## - Calzada estrecha empedrada colonial (calle peatonal íntima, sin paso vehicular).
## - Acera sur compacta y despejada con bolardos coloniales azul/amarillo.
## - Postes de luz (faroles coloniales) en AMBAS aceras con luz de verdad (PointLight2D cálidas).
## - Interacciones realistas: Samuel habla con los turistas como extraños (sin saber sus nombres de antemano).
## - Se eliminó la venta callejera de api (calle estrecha) y se concentró el comercio en locales y artesanías.
## - Encuentro con El Choco en el portón colonial secreto y compras en la Ferretería de Don Hilarión.

const LINARES_PROP := "res://assets/sprites/props/linares/%s.png"
const MURAL_PROP := "res://assets/sprites/props/murals/%s.png"
const LIGHT_TEX_128 := "res://assets/sprites/lights/light_radial_128.png"
const FOLK_GROUP_SCRIPT := preload("res://scripts/entities/FolkGroup.gd")

var linares_props: Array[Node2D] = []
var murals: Array[Node2D] = []
var bollards: Array[Node2D] = []
var street_lamps: Array[Node2D] = []
var lamp_lights: Array[PointLight2D] = []

var choco_door: Node2D
var ferreteria_counter: Node2D
var yatiri_stall: Node2D
var cafe_table: Node2D
var folk_group: Node2D

var npc_remedios: Node2D
var npc_eloy: Node2D
var npc_matea: Node2D
var npc_saturnino: Node2D
var npc_yatiri: Node2D
var npc_sebastien: Node2D
var npc_mochilero: Node2D
var npc_viajero: Node2D
var puesto_pastora: Node2D
var npc_pastora: Node2D

var canopy: UmbrellaCanopy
var night_modulate: CanvasModulate

var rain_particles: CPUParticles2D
var rain_splashes: CPUParticles2D
var rain_audio: AudioStreamPlayer
var duende: CharacterNPC
var _duende_spawned := false
var _duende_running := false
var _duende_peeking := false
var _duende_target_y := 188.0
var _randy_talked := false

var choco_contacted := false
var choco_code_known := false
var choco_order_placed := false
var key_duplicated := false
var supplies_bought := false
var _ferreteria_done := false
var _meat_bought := false
var _coffee_bought := false
var _exit_warned := false
var _choco_door_in_progress := false
var _ferreteria_open := false
var _intro_triggered := false
var _lamp_time := 0.0

var objective_beacon: Node2D
var compass_pill: Control
var compass_label: Label
var compass_arrow: Label
var compass_icon: Label
var explored_npcs: Dictionary = {}
var _patrol_triggered := false
var _speed_buff_timer := 0.0


func _init() -> void:
	world_width = 2400
	world_height = 360 # Altura exacta del viewport: sin vacío inferior ni zonas muertas
	stage_title = "VIERNES  ·  CALLE LINARES  ·  20:30"
	dialogue_file = "res://data/dialogues/viernes_linares.json"
	music_track = "res://assets/audio/music/Sombras en Linares.mp3"


## En Calle Linares la calle es un cañón colonial cerrado: no se ve la ladera lejana.
func _build_backdrop() -> void:
	var sky := ColorRect.new()
	sky.name = "CieloNocheLinares"
	sky.color = Color(0.05, 0.06, 0.10, 1.0)
	sky.size = Vector2(world_width, 192)
	sky.position = Vector2(0, 0)
	sky.z_index = -10
	add_child(sky)


func _build_floor() -> void:
	floor_layer = TileMapLayer.new()
	floor_layer.name = "Suelo"
	floor_layer.tile_set = TILESET
	add_child(floor_layer)
	
	var cols := world_width / TILE
	var rows := world_height / TILE
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(stage_title)
	
	for y in rows:
		for x in cols:
			var atlas := Vector2i(1, 1) # Adoquines base
			if y <= 5:
				# Base de las fachadas norte (Y=0..191)
				atlas = Vector2i(3, 0) if rng.randf() < 0.8 else Vector2i(4, 0)
			elif y == 6:
				# Acera norte: pasillo peatonal frente a tiendas (Y=192..223)
				atlas = Vector2i(3, 0) if rng.randf() < 0.75 else Vector2i(4, 0)
			elif y == 7:
				# Cordón de acera norte (piedra labrada)
				atlas = Vector2i(0, 1)
			elif y == 8:
				# Calzada empedrada central peatonal (adoquines coloniales desgastados)
				var r := rng.randf()
				if r < 0.45:
					atlas = Vector2i(1, 1)
				elif r < 0.85:
					atlas = Vector2i(2, 1)
				else:
					atlas = Vector2i(4, 1)
			elif y == 9:
				# Cordón de acera sur (piedra labrada con bolardos)
				atlas = Vector2i(0, 1)
			elif y == 10:
				# Acera sur estrecha (baldosas de paseo)
				atlas = Vector2i(3, 0) if rng.randf() < 0.75 else Vector2i(4, 0)
			else:
				# Borde sur final (límite inferior de la calle)
				atlas = Vector2i(4, 0)
			
			floor_layer.set_cell(Vector2i(x, y), 0, atlas)


func build_level() -> void:
	# Samuel entra caminando desde la esquina baja (Sagárnaga / San Francisco)
	player.position = Vector2(80, 225)
	
	# Iluminación ambiental nocturna azul andino profundo
	night_modulate = CanvasModulate.new()
	night_modulate.name = "NocheModulate"
	night_modulate.color = Color(0.14, 0.16, 0.26, 1.0)
	add_child(night_modulate)
	
	# Límite sur ajustado a la acera sur (sin área muerta vacía)
	add_blocker(Vector2(world_width / 2.0, 335.0), Vector2(world_width, 18.0))
	
	_build_north_facades()
	_build_south_sidewalk()
	_build_street_lamps()
	_build_murals()
	_setup_npcs()
	_setup_pedestrians()
	_setup_interactions()
	
	# Canopia aérea suspendida con 72 luces LED multicolores sobre el jugador (z_index = 12)
	canopy = UmbrellaCanopy.new()
	canopy.name = "UmbrellaCanopy"
	add_child(canopy)
	
	# Sistema de lluvia nocturna sobre Calle Linares
	_setup_rain()
	
	_setup_objective_beacon()
	_setup_compass_hud()
	_update_objective_hud()


func level_process(delta: float) -> void:
	# Parpadeo y pulso orgánico de faroles coloniales (atmósfera de bombilla incandescente)
	_lamp_time += delta
	for i in lamp_lights.size():
		var l := lamp_lights[i]
		if is_instance_valid(l):
			l.energy = 1.25 + sin(_lamp_time * 3.7 + i * 1.3) * 0.08 + sin(_lamp_time * 8.9 + i * 2.1) * 0.04
	
	# Animación de flotación de la baliza de objetivo y pulso lumínico
	if is_instance_valid(objective_beacon):
		var base_y := 178.0 if not supplies_bought else 230.0
		objective_beacon.position.y = base_y + sin(_lamp_time * 3.5) * 3.0
		var arrow_node := objective_beacon.get_node_or_null("Flecha") as Control
		if arrow_node:
			arrow_node.position.y = -8.0 + sin(_lamp_time * 6.0) * 2.5
		var beacon_light := objective_beacon.get_node_or_null("LuzBaliza") as PointLight2D
		if beacon_light:
			beacon_light.energy = 0.85 + sin(_lamp_time * 4.5) * 0.25
	
	# Brújula / indicador flotante en pantalla cuando el objetivo está fuera de la cámara
	if is_instance_valid(compass_pill) and is_instance_valid(objective_beacon) and is_instance_valid(player):
		var target_x := objective_beacon.position.x
		var cam_x := camera.position.x if is_instance_valid(camera) else player.position.x
		var diff := target_x - cam_x
		
		if absf(diff) > 220.0:
			# Fuera del encuadre: mostrar brújula en el borde correspondiente
			if diff > 0.0:
				compass_pill.position.x = 476.0
				if compass_arrow: compass_arrow.text = ">"
				if compass_arrow: compass_arrow.position.x = 126.0
				if compass_icon: compass_icon.position.x = 6.0
				if compass_label: compass_label.position.x = 24.0
			else:
				compass_pill.position.x = 14.0
				if compass_arrow: compass_arrow.text = "<"
				if compass_arrow: compass_arrow.position.x = 6.0
				if compass_icon: compass_icon.position.x = 124.0
				if compass_label: compass_label.position.x = 26.0
			compass_pill.modulate.a = move_toward(compass_pill.modulate.a, 1.0, delta * 3.5)
		else:
			# Dentro de la vista: ocultar brújula para destacar la baliza física en el mundo
			compass_pill.modulate.a = move_toward(compass_pill.modulate.a, 0.0, delta * 4.0)
	
	# Temporizador de buff de velocidad de café Geisha
	if _speed_buff_timer > 0.0:
		_speed_buff_timer -= delta
		if _speed_buff_timer <= 0.0 and is_instance_valid(player):
			player.speed = 110.0
	
	# Tensión nocturna: alerta de patrulla policial en mitad de la calle
	if not _patrol_triggered and is_instance_valid(player) and player.position.x >= 1150.0 and not is_busy():
		_patrol_triggered = true
		_trigger_patrol_alert()
	
	# Aparición misteriosa del Duende Randy corriendo verticalmente hacia la puerta de Artesanías Sagárnaga
	if not _duende_spawned and is_instance_valid(player) and player.position.x >= 85.0 and not is_busy():
		_trigger_duende_encounter()
	
	_process_duende(delta)
	
	if not _intro_triggered:
		_intro_triggered = true
		get_tree().create_timer(0.3).timeout.connect(func():
			if not is_busy():
				_play_intro_cutscene()
		)
	
	# Salida del nivel al completar ambos objetivos
	if key_duplicated and supplies_bought and not finished and is_instance_valid(player):
		if player.position.x >= 2340.0 or (player.position.x <= 40.0 and player.position.y > 215):
			finished = true
			player.can_move = false
			hud.toast("Regresando a San Pedro...", UIKit.GOLD)
			get_tree().create_timer(1.0).timeout.connect(func(): stage_completed.emit())
	elif (player.position.x >= 2340.0 or (player.position.x <= 40.0 and player.position.y > 215)):
		if not _exit_warned and not finished:
			_exit_warned = true
			if not choco_order_placed and not key_duplicated:
				hud.toast("¡Espera! Aún no contactaste a El Choco para encargar la Llave Maestra.", UIKit.GOLD)
			elif not supplies_bought:
				hud.toast("¡Espera! Aún te faltan preparativos en la calle mientras El Choco talla la llave.", UIKit.GOLD)
			elif not key_duplicated:
				hud.toast("¡Espera! Vuelve al portón de El Choco a recoger tu Llave Maestra.", UIKit.GOLD)
			get_tree().create_timer(4.0).timeout.connect(func(): _exit_warned = false)


## Construye una hilera continua 100% cerrada de fachadas coloniales de X=0 a X=2400 (sin huecos)
func _build_north_facades() -> void:
	# Secuencia contigua que suma exactamente 2400 px:
	# 1. Casona Sagárnaga Colonial (256 px): [0 .. 256]
	add_prop("res://scenes/props/CasonaSagarnaga.tscn", Vector2(128, 192), "CasonaSagarnaga")
	
	# 2. Luthería Andina "El Cóndor" (128 px): [256 .. 384] -> Don Eloy
	add_custom_facade("lutheria_condor", 320, 192, 128)
	
	# 3. Artesanías & Aguayos Illimani (160 px): [384 .. 544] -> Doña Remedios
	add_custom_facade("artesanias_illimani", 464, 192, 160)
	
	# 4. Chiflería "Doña Benita & Kallawayas" (128 px): [544 .. 672] -> Yatiri Don Carlos
	yatiri_stall = add_custom_facade("chifleria_benita", 608, 192, 128)
	
	# 5. Casona Republicana con Balcón Tallado (128 px): [672 .. 800]
	add_custom_facade("casona_balcon_tallado", 736, 192, 128)
	
	# 6. Café de Especialidad "Typica del Mundo" (144 px): [800 .. 944] -> Barista Matea
	add_custom_facade("cafe_typica_mundo", 872, 192, 144)
	
	# 7. Casona Señorial de Adobe Ocre (256 px): [944 .. 1200]
	add_prop("res://scenes/props/CasaBeige.tscn", Vector2(1072, 192), "CasaBeigeNorte")
	
	# 8. Joyería & Platería "Chakana 925" (128 px): [1200 .. 1328]
	add_custom_facade("joyeria_chakana", 1264, 192, 128)
	
	# 9. Taller de Máscaras "La Diablada" (128 px): [1328 .. 1456] -> Don Saturnino
	add_custom_facade("taller_mascaras", 1392, 192, 128)
	
	# 10. Comercio Colonial Tradicional (256 px): [1456 .. 1712]
	add_prop("res://scenes/props/ComercioColonial.tscn", Vector2(1584, 192), "ComercioColonialNorte")
	
	# 11. Ferretería Tradicional "La Tuerca de Oro" (128 px): [1712 .. 1840] -> Don Hilarión
	ferreteria_counter = add_custom_facade("ferreteria_tuerca_oro", 1776, 192, 128)
	
	# 12. Casona Colonial de Vecindad (128 px): [1840 .. 1968]
	add_custom_facade("casona_balcon_tallado", 1904, 192, 128)
	
	# 13. Portón Colonial Secreto (Zaguán de El Choco) (112 px): [1968 .. 2080] -> El Choco
	choco_door = add_custom_facade("porton_choco_secreto", 2024, 192, 112)
	
	# 14. Casona Republicana Tejas Rojas (256 px): [2080 .. 2336]
	add_prop("res://scenes/props/CasaRoja.tscn", Vector2(2208, 192), "CasaRojaNorte")
	
	# 15. Arco Colonial Final de Esquina (64 px): [2336 .. 2400]
	add_custom_facade("arco_colonial_final", 2368, 192, 64)
	
	# Mesitas exteriores del café Typica en la acera norte
	cafe_table = add_city_prop("tienda_mesa", Vector2(905, 218), Vector2(14, 6))
	var table_shadow := load("res://assets/sprites/lights/shadow_table_28x10.png") as Texture2D
	if table_shadow and is_instance_valid(cafe_table):
		var s := Sprite2D.new()
		s.name = "SombraMesa"
		s.texture = table_shadow
		s.position = Vector2(0, 0)
		s.z_index = -1
		cafe_table.add_child(s)
	
	# Iluminación cálida interior de tiendas que se derrama hacia la calle (escaparates coloniales)
	_build_shop_glows()
	
	# Sombras de aleros coloniales bajo las tejas (oclusión ambiental arquitectónica)
	_build_eaves_shadows()


## Acera Sur compacta, estrecha y despejada:
## Bolardos paceños azul/amarillo en el cordón y bancas coloniales
func _build_south_sidewalk() -> void:
	# 1. Bolardos coloniales azul y amarillo a lo largo del cordón sur (Y = 292)
	# Físicamente sólidos (StaticBody2D), con colisión en base (8x6), z_index = 0 y sombra de suelo
	var bolardo_tex := load(LINARES_PROP % "bolardo_colonial") as Texture2D
	var bolardo_shadow := load("res://assets/sprites/lights/shadow_bolardo_10x5.png") as Texture2D
	if bolardo_tex:
		for x in range(40, 2380, 44):
			var b := StaticBody2D.new()
			b.name = "BolardoColonial_%d" % x
			b.collision_layer = 1
			b.collision_mask = 0
			b.position = Vector2(x, 292)
			b.z_index = 0 # Y-sorted con Samuel y peatones (no flotan encima de Sam)
			
			# Sombra de contacto
			if bolardo_shadow:
				var s := Sprite2D.new()
				s.name = "Sombra"
				s.texture = bolardo_shadow
				s.position = Vector2(0, 0)
				s.z_index = -1
				b.add_child(s)
			
			# Sprite del bolardo (8x24 px, base apoyada en Y=0)
			var spr := Sprite2D.new()
			spr.name = "Sprite"
			spr.texture = bolardo_tex
			spr.position = Vector2(0, -12)
			b.add_child(spr)
			
			# Colisión sólida en la base (impide que Samuel y peatones lo atraviesen)
			var col := CollisionShape2D.new()
			col.name = "Colision"
			var box := RectangleShape2D.new()
			box.size = Vector2(8, 6)
			col.shape = box
			col.position = Vector2(0, -3)
			b.add_child(col)
			
			world.add_child(b)
			bollards.append(b)
	
	# 2. Bancas coloniales para descansar en la acera sur (Y = 314) con sombras
	var bench_shadow := load("res://assets/sprites/lights/shadow_bench_52x14.png") as Texture2D
	for x in [720, 1220, 1820]:
		var bn := add_bench(Vector2(x, 314))
		if bench_shadow and is_instance_valid(bn):
			var s := Sprite2D.new()
			s.name = "SombraBanca"
			s.texture = bench_shadow
			s.position = Vector2(0, 0)
			s.z_index = -1
			bn.add_child(s)
	
	# 3. Aguayos con tejidos extendidos en el piso
	add_city_prop("aguayo_venta", Vector2(430, 312), Vector2.ZERO)
	add_city_prop("aguayo_venta", Vector2(1080, 312), Vector2.ZERO)
	
	# 4. Macetas coloniales decorativas con sombras
	var pot_shadow := load("res://assets/sprites/lights/shadow_pot_18x7.png") as Texture2D
	for mx in [220, 880, 1650]:
		var pot := add_city_prop("maceta", Vector2(mx, 312), Vector2(10, 6))
		if pot_shadow and is_instance_valid(pot):
			var s := Sprite2D.new()
			s.name = "SombraMaceta"
			s.texture = pot_shadow
			s.position = Vector2(0, 0)
			s.z_index = -1
			pot.add_child(s)


## Postes de luz (faroles coloniales) en AMBAS aceras con luz de verdad (PointLight2D cálidas)
func _build_street_lamps() -> void:
	# Faroles en Acera Norte (Y = 202) intercalados entre las fachadas
	for x in [110, 310, 520, 710, 920, 1140, 1340, 1530, 1730, 1940, 2150, 2350]:
		add_street_lamp(Vector2(x, 202))
	
	# Faroles en Acera Sur (Y = 315) a lo largo de la calzada
	for x in [190, 410, 630, 830, 1030, 1230, 1430, 1630, 1830, 2030, 2250]:
		add_street_lamp(Vector2(x, 315))


## Instancia un farol colonial y le añade un nodo PointLight2D real con brillo cálido
func add_street_lamp(at: Vector2) -> Node2D:
	var lamp := add_city_prop("farol", at, Vector2(8, 6))
	street_lamps.append(lamp)
	
	# Sombra de contacto a la base del farol
	var lamp_shadow_tex := load("res://assets/sprites/lights/shadow_bolardo_10x5.png") as Texture2D
	if lamp_shadow_tex and is_instance_valid(lamp):
		var lamp_shadow := Sprite2D.new()
		lamp_shadow.name = "SombraFarol"
		lamp_shadow.texture = lamp_shadow_tex
		lamp_shadow.scale = Vector2(1.5, 1.4)
		lamp_shadow.position = Vector2(0, 0)
		lamp_shadow.z_index = -1
		lamp.add_child(lamp_shadow)
	
	var light_tex := load(LIGHT_TEX_128) as Texture2D
	if light_tex and is_instance_valid(lamp):
		# Luz principal dorada en la bombilla del farol (73 px arriba de la base)
		var p_light := PointLight2D.new()
		p_light.name = "LuzFarol"
		p_light.texture = light_tex
		p_light.texture_scale = 1.3
		p_light.color = Color(1.0, 0.88, 0.52, 1.0)
		p_light.energy = 1.25
		p_light.position = Vector2(0, -73)
		lamp.add_child(p_light)
		lamp_lights.append(p_light)
		
		# Halo cálido de adoquines en el suelo (reflejo de suelo colonial)
		var ground_light := PointLight2D.new()
		ground_light.name = "LuzSuelo"
		ground_light.texture = light_tex
		ground_light.texture_scale = 0.95
		ground_light.color = Color(1.0, 0.85, 0.44, 0.8)
		ground_light.energy = 0.75
		ground_light.position = Vector2(0, 2)
		lamp.add_child(ground_light)
	
	return lamp


## Iluminación ambiental cálida que emana de tiendas y talleres coloniales
func _build_shop_glows() -> void:
	var light_tex := load(LIGHT_TEX_128) as Texture2D
	if not light_tex:
		return
	
	var shops: Array[Dictionary] = [
		{ "x": 320,  "y": 186, "col": Color(1.0, 0.82, 0.45, 1.0), "scale": 1.30, "e": 0.88, "name": "GlowLutheria" },
		{ "x": 464,  "y": 186, "col": Color(1.0, 0.78, 0.52, 1.0), "scale": 1.40, "e": 0.98, "name": "GlowArtesanias" },
		{ "x": 608,  "y": 186, "col": Color(0.92, 0.70, 0.88, 1.0), "scale": 1.30, "e": 0.88, "name": "GlowChifleria" },
		{ "x": 872,  "y": 186, "col": Color(1.0, 0.84, 0.46, 1.0), "scale": 1.50, "e": 1.10, "name": "GlowTypica" },
		{ "x": 1264, "y": 186, "col": Color(0.88, 0.93, 1.0, 1.0),  "scale": 1.30, "e": 0.88, "name": "GlowChakana" },
		{ "x": 1392, "y": 186, "col": Color(1.0, 0.60, 0.35, 1.0), "scale": 1.40, "e": 0.98, "name": "GlowDiablada" },
		{ "x": 1580, "y": 270, "col": Color(1.0, 0.65, 0.30, 1.0), "scale": 1.25, "e": 0.85, "name": "GlowPastora" },
		{ "x": 1776, "y": 186, "col": Color(1.0, 0.86, 0.55, 1.0), "scale": 1.35, "e": 0.92, "name": "GlowFerreteria" },
		{ "x": 2024, "y": 186, "col": Color(0.45, 0.85, 0.75, 0.9), "scale": 1.20, "e": 0.80, "name": "GlowPortonChoco" }
	]
	
	for s in shops:
		var l := PointLight2D.new()
		l.name = s["name"]
		l.texture = light_tex
		l.texture_scale = s["scale"]
		l.color = s["col"]
		l.energy = s["e"]
		l.position = Vector2(s["x"], s["y"])
		world.add_child(l)


## Sombra ambiental bajo los aleros y tejas de las casonas coloniales
func _build_eaves_shadows() -> void:
	var eaves_tex := load("res://assets/sprites/lights/shadow_eaves_128x16.png") as Texture2D
	if not eaves_tex:
		return
	
	for x in range(0, 2400, 128):
		var spr := Sprite2D.new()
		spr.name = "SombraAlero_%d" % x
		spr.texture = eaves_tex
		spr.position = Vector2(x + 64, 22)
		spr.z_index = 0
		world.add_child(spr)



func _build_murals() -> void:
	# Mural 1: El Cóndor y la Chakana (Casona Sagárnaga)
	add_mural("mural_condor_chakana", Vector2(200, 130))
	
	# Mural 2: La Cholita Galáctica (Casona Ocre)
	add_mural("mural_cholita_galactica", Vector2(1040, 130))
	
	# Mural 3: La Máscara del Diablo Neón (Comercio Colonial)
	add_mural("mural_diablada_neon", Vector2(1620, 130))
	
	# Mural 4: El Guardián Illimani (Casona Roja)
	add_mural("mural_illimani", Vector2(2240, 130))


func _setup_npcs() -> void:
	# 1. Don Eloy (Lutier en Luthería El Cóndor)
	npc_eloy = add_street_npc("eloy", "Don Eloy (Lutier)", "abuelito_palomas", Vector2(320, 218))
	npc_eloy.set_facing(CharacterNPC.Facing.DOWN)
	
	# 2. Doña Remedios (Artesanías & Tejidos Illimani)
	npc_remedios = add_street_npc("remedios", "Doña Remedios", "cholita", Vector2(510, 218))
	npc_remedios.set_facing(CharacterNPC.Facing.DOWN)
	
	# 3. Turista extranjero con cámara (Sébastien)
	npc_sebastien = add_scene_npc("res://scenes/entities/NPCTuristaFotografo.tscn", Vector2(560, 226))
	
	# 4. Yatiri Don Carlos (Sabio Andino en la Chiflería)
	npc_yatiri = add_street_npc("yatiri_carlos", "Yatiri Don Carlos", "yatiri", Vector2(608, 218))
	npc_yatiri.set_facing(CharacterNPC.Facing.DOWN)
	
	# 5. Mochileros extranjeros descansando en la banca (Gareth y Emma)
	npc_mochilero = add_scene_npc("res://scenes/entities/NPCTuristaMochilero.tscn", Vector2(740, 310))
	
	# 6. Matea (Barista de Especialidad en Café Typica)
	npc_matea = add_scene_npc("res://scenes/entities/NPCBarista.tscn", Vector2(872, 218))
	
	# 7. Turista mirando la vitrina de platería (Takashi)
	npc_viajero = add_scene_npc("res://scenes/entities/NPCTuristaViajero.tscn", Vector2(1264, 222))
	
	# 8. Don Saturnino (Maestro Mascarero en Taller La Diablada)
	npc_saturnino = add_scene_npc("res://scenes/entities/NPCMascarero.tscn", Vector2(1392, 218))

	# 9. Doña Pastora (Anticuchera en puesto callejero X=1580)
	puesto_pastora = add_city_prop("carrito_salchipapas", Vector2(1580, 275), Vector2(44, 34))
	npc_pastora = add_street_npc("pastora", "Doña Pastora (Anticuchera)", "anticuchera", Vector2(1605, 255))
	if is_instance_valid(npc_pastora):
		npc_pastora.set_facing(CharacterNPC.Facing.DOWN)

	# 10. Grupo Folklórico Andino "Los Masis" (5 músicos: zampoña, quena, charango, guitarra, bombo)
	var fg: Node2D = FOLK_GROUP_SCRIPT.new()
	fg.name = "GrupoFolklorico"
	fg.position = Vector2(1040, 220)
	fg.set("level_ref", self)
	world.add_child(fg)
	folk_group = fg


func _setup_pedestrians() -> void:
	# Peatones paseando por las aceras y calzada peatonal
	setup_walkers([218.0, 310.0], 7, 4)


func _setup_interactions() -> void:
	# 1. Portón secreto de El Choco
	if choco_door:
		register(choco_door, "Tocar mirilla del portón secreto", _on_choco_door_interacted, func(): return not key_duplicated, 42.0)
	
	# 2. Ferretería de Don Hilarión
	if ferreteria_counter:
		register(ferreteria_counter, "Comprar en Ferretería La Tuerca de Oro", _on_ferreteria_interacted, func(): return true, 42.0)
	
	# 3. Doña Pastora (Anticuchos y recortes de carne para perro)
	if npc_pastora:
		register(npc_pastora, "Comprar donde Doña Pastora (Anticuchos y Carne)", _on_pastora_interacted, func(): return true, 42.0)
	elif puesto_pastora:
		register(puesto_pastora, "Comprar donde Doña Pastora (Anticuchos y Carne)", _on_pastora_interacted, func(): return true, 42.0)
	
	# 4. Doña Remedios (Tejidos)
	if npc_remedios:
		register(npc_remedios, "Hablar con Doña Remedios (Tejidos Illimani)", _on_remedios_interacted, func(): return true, 38.0)
	
	# 4. Don Eloy (Lutier)
	if npc_eloy:
		register(npc_eloy, "Hablar con Don Eloy (Lutier de Charangos)", _on_eloy_interacted, func(): return true, 38.0)
	
	# 5. Matea (Café Typica)
	if npc_matea:
		register(npc_matea, "Hablar con la barista (Typica Café)", _on_matea_interacted, func(): return true, 38.0)
	
	# 6. Don Saturnino (Mascarero)
	if npc_saturnino:
		register(npc_saturnino, "Hablar con Don Saturnino (Máscaras del Gran Poder)", _on_saturnino_interacted, func(): return true, 38.0)
	
	# 7. Yatiri Don Carlos
	if npc_yatiri:
		register(npc_yatiri, "Consultar la suerte con el Yatiri Don Carlos", _on_yatiri_interacted, func(): return true, 38.0)
	
	# 8. Turista con cámara fotográfica (interacción realista como desconocido)
	if npc_sebastien:
		register(npc_sebastien, "Hablar con turista con cámara", _on_sebastien_interacted, func(): return true, 38.0)
	
	# 9. Mochileros en la banca (interacción realista como desconocidos)
	if npc_mochilero:
		register(npc_mochilero, "Conversar con mochileros en la banca", _on_mochilero_interacted, func(): return true, 38.0)
	
	# 10. Turista mirando la vitrina (interacción realista como desconocido)
	if npc_viajero:
		register(npc_viajero, "Observar turista mirando la vitrina", _on_viajero_interacted, func(): return true, 38.0)
	
	# 11. Grupo Folklórico Andino "Los Masis"
	if folk_group:
		register(folk_group, "Escuchar al grupo folklórico 'Los Masis'", _on_folk_group_interacted, func(): return true, 44.0)
	
	# 12. Murales Andinos
	for m in murals:
		var m_name := m.name.to_lower()
		var inspect_key := ""
		if "condor" in m_name:
			inspect_key = "mural_condor_inspeccion"
		elif "cholita" in m_name:
			inspect_key = "mural_cholita_inspeccion"
		elif "diablada" in m_name:
			inspect_key = "mural_diablada_inspeccion"
		elif "illimani" in m_name:
			inspect_key = "mural_illimani_inspeccion"
		
		if not inspect_key.is_empty():
			register(m, "Apreciar mural andino", func(): say(inspect_key), Callable(), 48.0)


# --- Guías, balizas de objetivo e indicaciones del nivel ------------------------

# --- Guías, balizas de objetivo e indicaciones del nivel ------------------------

func _setup_objective_beacon() -> void:
	objective_beacon = Node2D.new()
	objective_beacon.name = "BalizaObjetivo"
	objective_beacon.z_index = 25 # Capa superior, siempre por encima de canopia (z=12) y fachadas
	
	# 1. Fondo oscuro con bordes dorados de alto contraste
	var bg := ColorRect.new()
	bg.name = "Fondo"
	bg.color = Color(0.06, 0.05, 0.10, 0.94)
	bg.position = Vector2(-72, -34)
	bg.size = Vector2(144, 26)
	objective_beacon.add_child(bg)
	
	# Borde superior brillante
	var border_top := ColorRect.new()
	border_top.color = Color(1.0, 0.88, 0.30, 1.0)
	border_top.position = Vector2(-72, -34)
	border_top.size = Vector2(144, 2)
	objective_beacon.add_child(border_top)
	
	# Borde inferior
	var border_bot := ColorRect.new()
	border_bot.color = Color(0.70, 0.55, 0.20, 0.85)
	border_bot.position = Vector2(-72, -9)
	border_bot.size = Vector2(144, 1)
	objective_beacon.add_child(border_bot)
	
	# Bordes laterales
	var border_l := ColorRect.new()
	border_l.color = Color(0.70, 0.55, 0.20, 0.85)
	border_l.position = Vector2(-72, -34)
	border_l.size = Vector2(1, 26)
	objective_beacon.add_child(border_l)
	
	var border_r := ColorRect.new()
	border_r.color = Color(0.70, 0.55, 0.20, 0.85)
	border_r.position = Vector2(71, -34)
	border_r.size = Vector2(1, 26)
	objective_beacon.add_child(border_r)
	
	# 2. Ícono temático a la izquierda (fuente nativa 16, nítida)
	var icon := Label.new()
	icon.name = "Icono"
	icon.text = "[!]"
	icon.add_theme_font_size_override("font_size", 16)
	icon.position = Vector2(-66, -34)
	icon.size = Vector2(18, 24)
	icon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	objective_beacon.add_child(icon)
	
	# 3. Texto del objetivo (fuente nativa 16 para m5x7, sin contorno que deforme píxeles)
	var lbl := Label.new()
	lbl.name = "Texto"
	lbl.text = "EL CHOCO"
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 16)
	lbl.add_theme_color_override("font_color", Color(1.0, 0.96, 0.75, 1.0))
	lbl.position = Vector2(-46, -34)
	lbl.size = Vector2(112, 24)
	objective_beacon.add_child(lbl)
	
	# 4. Flecha animada apuntando hacia abajo (fuente nativa 16)
	var arrow := Label.new()
	arrow.name = "Flecha"
	arrow.text = "v"
	arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	arrow.add_theme_font_size_override("font_size", 16)
	arrow.add_theme_color_override("font_color", Color(1.0, 0.88, 0.25, 1.0))
	arrow.position = Vector2(-10, -9)
	arrow.size = Vector2(20, 16)
	objective_beacon.add_child(arrow)
	
	# 5. Foco de luz cálida pulsante sobre la puerta
	var light_res := load(LIGHT_TEX_128) as Texture2D
	if light_res:
		var beacon_light := PointLight2D.new()
		beacon_light.name = "LuzBaliza"
		beacon_light.texture = light_res
		beacon_light.texture_scale = 0.85
		beacon_light.color = Color(1.0, 0.85, 0.35, 1.0)
		beacon_light.energy = 0.9
		beacon_light.position = Vector2(0, 10)
		objective_beacon.add_child(beacon_light)
	
	objective_beacon.position = Vector2(1392, 178)
	world.add_child(objective_beacon)


func _setup_compass_hud() -> void:
	compass_pill = Control.new()
	compass_pill.name = "BrujulaObjetivo"
	compass_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	compass_pill.size = Vector2(150, 26)
	compass_pill.position = Vector2(476, 56)
	compass_pill.modulate.a = 0.0
	
	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.05, 0.10, 0.92)
	bg.size = Vector2(150, 26)
	compass_pill.add_child(bg)
	
	var top_line := ColorRect.new()
	top_line.color = Color(1.0, 0.88, 0.30, 0.95)
	top_line.size = Vector2(150, 2)
	compass_pill.add_child(top_line)
	
	var bot_line := ColorRect.new()
	bot_line.color = Color(0.65, 0.50, 0.18, 0.70)
	bot_line.position = Vector2(0, 25)
	bot_line.size = Vector2(150, 1)
	compass_pill.add_child(bot_line)
	
	compass_icon = Label.new()
	compass_icon.text = "[?]"
	compass_icon.position = Vector2(6, 1)
	compass_icon.size = Vector2(18, 24)
	compass_icon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	compass_icon.add_theme_font_size_override("font_size", 16)
	compass_pill.add_child(compass_icon)
	
	compass_label = Label.new()
	compass_label.text = "DON SATURNINO"
	compass_label.position = Vector2(26, 1)
	compass_label.size = Vector2(98, 24)
	compass_label.add_theme_font_size_override("font_size", 16)
	compass_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.75, 1.0))
	compass_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	compass_pill.add_child(compass_label)
	
	compass_arrow = Label.new()
	compass_arrow.text = ">"
	compass_arrow.position = Vector2(126, 1)
	compass_arrow.size = Vector2(18, 24)
	compass_arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	compass_arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	compass_arrow.add_theme_font_size_override("font_size", 16)
	compass_arrow.add_theme_color_override("font_color", Color(1.0, 0.88, 0.25, 1.0))
	compass_pill.add_child(compass_arrow)
	
	ui.add_child(compass_pill)


func _record_npc_encounter(npc_key: String, display_name: String) -> void:
	if explored_npcs.has(npc_key):
		return
	explored_npcs[npc_key] = true
	GameManager.reduce_suspicion(3.0)
	audio.play("clink")
	var count := mini(explored_npcs.size(), 6)
	hud.toast("Conociste a %s (%d/6) · Te mimetizas con la noche (-3 Sospecha)" % [display_name, count], UIKit.GOLD_BRIGHT)
	if explored_npcs.size() == 3:
		hud.toast("¡Buen camuflaje social! Ya tienes datos de los vecinos y confianza.", UIKit.GOLD_BRIGHT)
	_update_objective_hud()


func _update_objective_hud() -> void:
	var ferreteria_ready := _are_supplies_ready()
	supplies_bought = ferreteria_ready
	if supplies_bought and not GameManager.has_plan(&"equipo_noche"):
		GameManager.complete_plan(&"equipo_noche")
	
	if not choco_code_known:
		hud.set_objective("OBJETIVO 1/3: Consigue la contraseña con Don Saturnino")
		hud.set_status("Taller de Máscaras · Don Saturnino conoce los toques clandestinos para El Choco")
		if is_instance_valid(objective_beacon):
			objective_beacon.position = Vector2(1392, 178)
			var lbl := objective_beacon.get_node_or_null("Texto") as Label
			if lbl: lbl.text = "DON SATURNINO"
			var icon := objective_beacon.get_node_or_null("Icono") as Label
			if icon: icon.text = "[?]"
		if is_instance_valid(compass_label):
			compass_label.text = "DON SATURNINO"
			if is_instance_valid(compass_icon): compass_icon.text = "[?]"
	elif not choco_order_placed and not key_duplicated:
		hud.set_objective("OBJETIVO 2/3: Ve al portón de El Choco y entrega las fotos de la llave")
		hud.set_status("Portón de El Choco · Usa los toques clandestinos en la mirilla")
		if is_instance_valid(objective_beacon):
			objective_beacon.position = Vector2(2024, 178)
			var lbl := objective_beacon.get_node_or_null("Texto") as Label
			if lbl: lbl.text = "EL CHOCO"
			var icon := objective_beacon.get_node_or_null("Icono") as Label
			if icon: icon.text = "[!]"
		if is_instance_valid(compass_label):
			compass_label.text = "EL CHOCO"
			if is_instance_valid(compass_icon): compass_icon.text = "[!]"
	elif not supplies_bought:
		hud.set_objective("OBJETIVO 2/3: Recoge el equipo en la Ferretería 'La Tuerca de Oro'")
		hud.set_status("Ferretería 'La Tuerca de Oro' · Don Hilarión: linterna táctica, alicate y pertrechos")
		if is_instance_valid(objective_beacon):
			objective_beacon.position = Vector2(1776, 178)
			var lbl := objective_beacon.get_node_or_null("Texto") as Label
			if lbl: lbl.text = "FERRETERÍA"
			var icon := objective_beacon.get_node_or_null("Icono") as Label
			if icon: icon.text = "[+]"
		if is_instance_valid(compass_label):
			compass_label.text = "FERRETERÍA"
			if is_instance_valid(compass_icon): compass_icon.text = "[+]"
	elif not key_duplicated:
		hud.set_objective("OBJETIVO 3/3: ¡Equipo listo! Vuelve donde El Choco por la Llave Maestra")
		hud.set_status("Portón de El Choco · El Choco ya terminó de calibrar la llave y ganzúas en el torno")
		if is_instance_valid(objective_beacon):
			objective_beacon.position = Vector2(2024, 178)
			var lbl := objective_beacon.get_node_or_null("Texto") as Label
			if lbl: lbl.text = "EL CHOCO"
			var icon := objective_beacon.get_node_or_null("Icono") as Label
			if icon: icon.text = "[!]"
		if is_instance_valid(compass_label):
			compass_label.text = "EL CHOCO"
			if is_instance_valid(compass_icon): compass_icon.text = "[!]"
	else:
		hud.set_objective("¡Misión cumplida! Sal de Calle Linares hacia San Francisco")
		hud.set_status("Todo listo para la noche del Sábado en Pura Pura · Dirígete a la salida")
		if is_instance_valid(objective_beacon):
			objective_beacon.position = Vector2(2340, 230)
			var lbl := objective_beacon.get_node_or_null("Texto") as Label
			if lbl: lbl.text = "SALIDA"
			var icon := objective_beacon.get_node_or_null("Icono") as Label
			if icon: icon.text = ">"
		if is_instance_valid(compass_label):
			compass_label.text = "SALIDA"
			if is_instance_valid(compass_icon): compass_icon.text = ">"

	if is_instance_valid(objective_beacon):
		var target_label := "Don Saturnino"
		if not choco_code_known:
			target_label = "Don Saturnino"
		elif not choco_order_placed and not key_duplicated:
			target_label = "El Choco"
		elif not supplies_bought:
			target_label = "Ferretería"
		elif not key_duplicated:
			target_label = "El Choco"
		else:
			target_label = "Salida a San Francisco"
		set_guide(objective_beacon.position, target_label)


func _play_intro_cutscene() -> void:
	begin_cutscene()
	player.can_move = false
	player.velocity = Vector2.ZERO
	_update_objective_hud()
	
	if is_instance_valid(camera):
		var tw := create_tween()
		tw.tween_property(camera, "offset:x", 650.0, 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_interval(0.4)
		tw.tween_property(camera, "offset:x", 0.0, 1.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.finished.connect(func():
			say("intro_linares", func():
				end_cutscene()
				_update_objective_hud()
				hud.toast("Consigue la contraseña con Don Saturnino en el taller de máscaras.", UIKit.GOLD_BRIGHT)
			)
		)
	else:
		say("intro_linares", func():
			end_cutscene()
			_update_objective_hud()
			hud.toast("Consigue la contraseña con Don Saturnino en el taller de máscaras.", UIKit.GOLD_BRIGHT)
		)


func _trigger_patrol_alert() -> void:
	audio.play("whistle")
	hud.toast("¡Atención! Guardia municipal patrullando la calle.", UIKit.RED)
	say("patrulla_alerta")


# --- Manejadores de interacción y cinemáticas enriquecidos -----------------------

func _on_choco_door_interacted() -> void:
	if key_duplicated or _choco_door_in_progress or is_in_cutscene():
		return

	if not choco_code_known:
		audio.play("door")
		say("choco_puerta_bloqueada", func():
			hud.toast("¡El Choco desconfía! Habla con Don Saturnino (máscaras) o Don Eloy (luthería) para la contraseña.", UIKit.GOLD_BRIGHT)
			_update_objective_hud()
		)
		return

	_choco_door_in_progress = true
	begin_cutscene()
	player.can_move = false
	player.velocity = Vector2.ZERO
	
	# Efectos de audio rítmicos de toques clandestinos: toc... toc... toc... pausa... toc
	audio.play("knock")
	get_tree().create_timer(0.28).timeout.connect(func(): audio.play("knock"))
	get_tree().create_timer(0.56).timeout.connect(func(): audio.play("knock"))
	get_tree().create_timer(1.05).timeout.connect(func(): audio.play("knock"))
	
	# Zoom in cinemático suave hacia el portón
	if is_instance_valid(camera):
		var tw_zoom := create_tween()
		tw_zoom.tween_property(camera, "zoom", Vector2(1.18, 1.18), 0.7).set_trans(Tween.TRANS_SINE)
	
	get_tree().create_timer(1.2).timeout.connect(func():
		audio.play("door")
		if choco_order_placed:
			if _are_supplies_ready():
				# Entrega de la llave tras completar las compras
				_play_cutting_sparks_effect()
				say("choco_entrega_llave", func():
					_on_choco_duplication_complete()
					_finish_choco_cutscene()
				)
			else:
				# Aún trabajando en el torno
				say("choco_aun_trabajando", func():
					hud.toast("El Choco sigue en el torno. Termina tus compras en la calle.", UIKit.GOLD_BRIGHT)
					_update_objective_hud()
					_finish_choco_cutscene()
				)
		else:
			# Primer contacto: entrega de fotos a través de la mirilla
			say("puerta_choco_secreta", func():
				if _are_supplies_ready():
					# Si ya tenía todo comprado de antemano
					_play_cutting_sparks_effect()
					say("choco_entrega_inmediata", func():
						_on_choco_duplication_complete()
						_finish_choco_cutscene()
					)
				else:
					# Flujo estándar: encarga la llave y manda a equiparse
					say("choco_encargo_espera", func():
						choco_order_placed = true
						GameManager.add_note(&"guia_compras_sabado", "EQUIPO PARA PURA PURA:\nFerretería 'La Tuerca de Oro': Don Hilarión tiene linterna táctica, alicate para fusibles y pertrechos.", "plan", "El Choco")
						hud.toast("¡Fotos entregadas! Recoge tu equipo en la ferretería mientras El Choco calibra la llave.", UIKit.GOLD_BRIGHT)
						_update_objective_hud()
						_finish_choco_cutscene()
					)
			)
	)


func _finish_choco_cutscene() -> void:
	if is_instance_valid(camera):
		var tw_out := create_tween()
		tw_out.tween_property(camera, "zoom", Vector2(1.0, 1.0), 0.7).set_trans(Tween.TRANS_SINE)
	end_cutscene()
	_choco_door_in_progress = false


func _are_supplies_ready() -> bool:
	var ferreteria_ready := GameManager.has_item("has_tactical_flashlight") and GameManager.has_item("has_wire_cutters")
	return ferreteria_ready


func _play_cutting_sparks_effect() -> void:
	if not choco_door:
		return
	
	var sparks := CPUParticles2D.new()
	sparks.name = "ChispasCerrajería"
	sparks.emitting = true
	sparks.one_shot = true
	sparks.explosiveness = 0.8
	sparks.lifetime = 1.2
	sparks.amount = 40
	sparks.direction = Vector2(-0.8, -1.0).normalized()
	sparks.spread = 45.0
	sparks.gravity = Vector2(0, 320)
	sparks.initial_velocity_min = 130.0
	sparks.initial_velocity_max = 260.0
	sparks.color = Color(1.0, 0.9, 0.3, 1.0)
	sparks.position = Vector2(0, -16)
	choco_door.add_child(sparks)
	
	audio.play("clink")
	get_tree().create_timer(1.4).timeout.connect(func():
		if is_instance_valid(sparks):
			sparks.queue_free()
	)


func _on_choco_duplication_complete() -> void:
	if key_duplicated:
		return
	if not GameManager.spend_money(GameManager.choco_balance()):
		hud.toast("Falta el saldo de la llave: %d Bs." % int(GameManager.choco_balance()), UIKit.RED)
		return
	key_duplicated = true
	choco_order_placed = true
	
	GameManager.set_item("has_master_key", true)
	GameManager.set_item("has_lockpicks", true)
	GameManager.complete_plan(&"llave_maestra")
	GameManager.add_note(&"llave_pura_pura", "El Choco duplicó la Llave Maestra física de Pura Pura y entregó estuche de ganzúas.", "plan", "El Choco")
	
	audio.play("clink")
	hud.toast("¡Llave Maestra y ganzúas en mano! Todo listo para Pura Pura.", UIKit.GOLD_BRIGHT)
	_update_objective_hud()


func _on_ferreteria_interacted() -> void:
	if _ferreteria_open or is_in_cutscene():
		return
	_ferreteria_open = true
	say("ferreteria_tuerca_oro", func():
		_open_ferreteria_shop()
	)


func _open_ferreteria_shop() -> void:
	if is_instance_valid(player):
		player.can_move = false
		player.velocity = Vector2.ZERO
	world.process_mode = Node.PROCESS_MODE_DISABLED
	
	var shop = FerreteriaShopUI.open(ui)
	shop.closed.connect(func():
		_ferreteria_open = false
		world.process_mode = Node.PROCESS_MODE_INHERIT
		if is_instance_valid(player):
			player.can_move = true
		_ferreteria_done = true
		hud.toast("Compras guardadas. Revisa tu equipo antes de salir.", UIKit.GOLD_BRIGHT)
		_check_preparations()
		_update_objective_hud()
	)


func _check_level_completion() -> void:
	_check_preparations()


func _check_preparations() -> void:
	var ferreteria_ready := _are_supplies_ready()
	if ferreteria_ready:
		supplies_bought = true
		GameManager.complete_plan(&"equipo_noche")
		if key_duplicated:
			hud.toast("¡Todo listo! Sal de Calle Linares hacia la Plaza San Francisco.", UIKit.GOLD_BRIGHT)
		else:
			hud.toast("¡Equipo listo! Vuelve al portón de El Choco a recoger la Llave Maestra.", UIKit.GOLD_BRIGHT)


func _buy_dog_meat() -> void:
	if _meat_bought:
		hud.toast("Ya compraste este suministro.", UIKit.MUTED)
		return
	if not GameManager.can_afford_optional(12) or not GameManager.spend_money(12):
		hud.toast("No alcanza sin gastar lo reservado para la llave y herramientas.", UIKit.RED)
		return
	GameManager.set_count("dog_meat_charges", GameManager.item_count("dog_meat_charges") + 1)
	_meat_bought = true
	audio.play("coin")
	hud.toast("¡Compraste recortes de carne y grasa para el perro guardián! (12 Bs.)", UIKit.GOLD_BRIGHT)
	_check_preparations()
	_update_objective_hud()


func _buy_coffee_thermos() -> void:
	if _coffee_bought:
		hud.toast("Ya compraste este suministro.", UIKit.MUTED)
		return
	if not GameManager.can_afford_optional(8) or not GameManager.spend_money(8):
		hud.toast("No alcanza sin gastar lo reservado para la llave y herramientas.", UIKit.RED)
		return
	GameManager.set_count("coffee_charges", 3)
	_coffee_bought = true
	audio.play("coffee_pour")
	hud.toast("¡Termo lleno con Café Geisha de los Yungas (3 dosis de energía [T])! (8 Bs.)", UIKit.GOLD_BRIGHT)
	_check_preparations()
	_update_objective_hud()


func _on_pastora_interacted() -> void:
	_record_npc_encounter("pastora", "Doña Pastora (Anticuchera)")
	say("pastora_anticuchera", func():
		choose("¿Qué le pides a Doña Pastora?", [
			"Comprar recortes de carne y grasa para perro guardián (12 Bs.)",
			"Comprar un anticucho al carbón con papita para cenar (+35 Energía) (5 Bs.)",
			"Preguntar cómo calmar a los perros bravos de la noche",
			"Agradecer y seguir camino"
		], func(choice: int):
			if choice == 0:
				_buy_dog_meat()
			elif choice == 1:
				if GameManager.can_afford_optional(5):
					GameManager.spend_money(5)
					audio.play("ceramic")
					GameManager.add_energy(35.0)
					GameManager.reduce_suspicion(5.0)
					hud.toast("¡Anticucho caliente con maní! Recuperas el aliento (+35 Energía, -5 Sospecha).", UIKit.GOLD)
				else:
					say([{"speaker": "DOÑA PASTORA", "text": "Andas cortito de plata, joven. Para la próxima te invito un anticuchito bien dorado."}])
			elif choice == 2:
				say("pastora_perros_consejo")
		)
	)


func _on_remedios_interacted() -> void:
	_record_npc_encounter("remedios", "Doña Remedios (Tejidos)")
	say("remedios_textiles", func():
		choose("¿Qué le dices a Doña Remedios?", [
			"Preguntar cómo tiñen los aguayos tradicionales",
			"Comprar una chalina de alpaca baby (10 Bs.)",
			"Agradecer la bendición y despedirse"
		], func(choice: int):
			if choice == 0:
				say([
					{"speaker": "DOÑA REMEDIOS", "text": "Usamos cochinilla para los rojos vivos, q'illu para los amarillos y tara para los verdes oscuros. Cada rombo cuenta la historia de nuestras comunidades en el altiplano."},
					{"speaker": "SAMUEL VILLCA", "text": "Es arte puro, casera. No hay máquina que iguale esto."}
				])
			elif choice == 1:
				if GameManager.can_afford_optional(10):
					GameManager.spend_money(10)
					GameManager.set_item("has_alpaca_scarf", true)
					audio.play("clink")
					hud.toast("Compraste una chalina de alpaca legítima.", UIKit.GOLD)
				else:
					say([{"speaker": "DOÑA REMEDIOS", "text": "Para cuando cobres tu sueldo, hijo. Pero llévate mi bendición."}])
		)
	)


func _on_eloy_interacted() -> void:
	_record_npc_encounter("eloy", "Don Eloy (Lutier)")
	choco_code_known = true
	hud.toast("¡Don Eloy te dio la contraseña de El Choco! (3 golpes y pausa).", UIKit.GOLD_BRIGHT)
	_update_objective_hud()
	say("eloy_lutier", func():
		choose("¿Qué conversas con Don Eloy?", [
			"Preguntar por la madera y el sonido de los charangos",
			"Agradecer la pista sobre El Choco y seguir"
		], func(choice: int):
			if choice == 0:
				say([
					{"speaker": "DON ELOY (LUTIER)", "text": "El secreto del buen charango es secar la madera de naranjillo bajo la sombra del Illimani. Si le da sol directo, la madera se agrieta; si le da el frío de la noche, se templa como campana."},
					{"speaker": "SAMUEL VILLCA", "text": "Usted es un verdadero maestro, Don Eloy."}
				])
		)
	)


func _on_matea_interacted() -> void:
	_record_npc_encounter("matea", "Matea (Barista Typica)")
	var thermos_label := "Llenar termo con Café de los Yungas para la vigilia del sábado (8 Bs.)"
	if GameManager.item_count("coffee_charges") > 0:
		thermos_label = "Rellenar termo con Café de los Yungas para la vigilia (8 Bs.)"
	say("matea_barista", func():
		choose("¿Qué pides en Typica Café?", [
			thermos_label,
			"Pedir Café Geisha Filtrado V60 (Energía y Paso Ágil) (6 Bs.)",
			"Pedir un Submarino Paceño caliente (chocolate con leche) (5 Bs.)",
			"Preguntar sobre el ambiente nocturno y la policía",
			"Seguir camino"
		], func(choice: int):
			if choice == 0:
				_buy_coffee_thermos()
				say("matea_termo_info")
			elif choice == 1:
				if GameManager.can_afford_optional(6):
					GameManager.spend_money(6)
					audio.play("coffee_pour")
					player.speed = 135.0 # Buff de velocidad temporal
					_speed_buff_timer = 45.0
					GameManager.add_energy(60.0)
					hud.toast("¡Café Geisha de Caranavi! Sientes energía andina (+Velocidad, +60 Energía).", UIKit.GOLD_BRIGHT)
				else:
					say([{"speaker": "MATEA (BARISTA)", "text": "Andas corto de monedas para el Geisha, Samuel. Para la próxima te invito un café."}])
			elif choice == 2:
				if GameManager.can_afford_optional(5):
					GameManager.spend_money(5)
					audio.play("ceramic")
					GameManager.reduce_suspicion(8.0)
					GameManager.add_energy(40.0)
					hud.toast("El chocolate derretido en leche caliente te reconforta (-8 Sospecha, +40 Energía).", UIKit.GOLD)
				else:
					say([{"speaker": "MATEA (BARISTA)", "text": "Te faltan moneditas para el submarino, Sam."}])
			elif choice == 3:
				say("matea_turistas")
		)
	)


func _on_saturnino_interacted() -> void:
	_record_npc_encounter("saturnino", "Don Saturnino (Mascarero)")
	choco_code_known = true
	hud.toast("¡Don Saturnino te dio la contraseña de El Choco! (3 golpes y pausa).", UIKit.GOLD_BRIGHT)
	_update_objective_hud()
	say("saturnino_mascaras", func():
		choose("¿Qué le preguntas a Don Saturnino?", [
			"Preguntar sobre las máscaras del Gran Poder",
			"Pedirle indicaciones para encontrar a El Choco",
			"Despedirse y seguir"
		], func(choice: int):
			if choice == 0:
				say("saturnino_mascara_detalle")
			elif choice == 1:
				hud.toast("Pista: Portón colonial con mirilla de fierro al fondo de la acera norte.", UIKit.GOLD)
				say([
					{"speaker": "DON SATURNINO", "text": "El Choco está en su taller casi al fondo de la acera norte. Su portón es de madera oscura con mirilla de fierro y un farol verdoso."},
					{"speaker": "DON SATURNINO", "text": "Dale tres toques secos y una pausa. Si tocas de otra forma no te va a abrir pensando que es la patrulla."}
				])
		)
	)


func _on_yatiri_interacted() -> void:
	_record_npc_encounter("yatiri", "Yatiri Don Carlos")
	say("yatiri_calle_linares", func():
		choose("¿Qué le pides al Yatiri Don Carlos?", [
			"Pedir lectura de coca para la misión de Pura Pura (3 Bs.)",
			"Consultar sobre los misterios y la protección de la calle",
			"Agradecer la bendición y continuar"
		], func(choice: int):
			if choice == 0:
				if GameManager.can_afford_optional(3):
					GameManager.spend_money(3)
					audio.play("wood_tap")
					say("yatiri_lectura_coca", func():
						GameManager.reduce_suspicion(10.0)
						audio.play("clink")
						hud.toast("Recibiste amuleto de copal y ruda (-10 Sospecha).", UIKit.GOLD)
					)
				else:
					say([{"speaker": "YATIRI DON CARLOS", "text": "Andas sin monedas, hijo. Pero llévate mi consejo: no enfrentes al perro guardián con las manos vacías."}])
			elif choice == 1:
				say([
					{"speaker": "YATIRI DON CARLOS", "text": "Estas casonas se construyeron sobre cementerios incas y minas de plata. El humo del incienso limpia el aire para que los turistas caminen en paz."},
					{"speaker": "SAMUEL VILLCA", "text": "La Paz siempre tiene una raíz más profunda de la que se ve a simple vista."}
				])
		)
	)


func _on_sebastien_interacted() -> void:
	_record_npc_encounter("sebastien", "Sébastien (Fotógrafo)")
	say("sebastien_fotografo", func():
		choose("¿Qué le respondes al fotógrafo francés?", [
			"Posar bajo la canopia de sombrillas de colores",
			"Dejarlo trabajar y seguir de largo"
		], func(choice: int):
			if choice == 0:
				var flash := ColorRect.new()
				flash.color = Color(1.0, 1.0, 1.0, 0.92)
				flash.size = Vector2(640, 360)
				ui.add_child(flash)
				audio.play("blip")
				var tw := flash.create_tween()
				tw.tween_property(flash, "color:a", 0.0, 0.35).finished.connect(flash.queue_free)
				
				# Camuflaje social entre turistas
				GameManager.reduce_suspicion(10.0)
				hud.toast("Te mimetizaste entre los turistas (Sospecha reducida).", UIKit.GOLD_BRIGHT)
				say("sebastien_foto_posar")
		)
	)


func _on_mochilero_interacted() -> void:
	_record_npc_encounter("mochileros", "Mochileros Gareth & Emma")
	say("gareth_mochilero")


func _on_viajero_interacted() -> void:
	_record_npc_encounter("takashi", "Takashi (Viajero)")
	say("takashi_viajero", func():
		choose("¿Qué le explicas a Takashi sobre el Ekeko?", [
			"Enseñarle la tradición de la ch'alla con cigarrito y alcohol",
			"Desearle buen viaje y continuar"
		], func(choice: int):
			if choice == 0:
				GameManager.reduce_suspicion(10.0)
				hud.toast("Takashi te agradece por compartir la tradición (Sospecha reducida).", UIKit.GOLD_BRIGHT)
				say([
					{"speaker": "SAMUEL VILLCA", "text": "Al Ekeko hay que ponerle un cigarrito encendido los viernes por la noche. Si fuma hasta el filtro, significa que te concede casa, coche y fortuna."},
					{"speaker": "TURISTA EN VITRINA", "text": "¡Arigatou gozaimasu, Samuel! Qué hermosa costumbre. Que tengas un próspero y bendecido viaje esta noche."}
				])
		)
	)


func _on_folk_group_interacted() -> void:
	_record_npc_encounter("folk", "Los Masis (Música Andina)")
	say("folk_los_masis", func():
		choose("¿Qué deseas hacer frente a Los Masis?", [
			"Dejar 2 Bs. de propina en el estuche del charango",
			"Preguntar sobre los instrumentos andinos y su confección",
			"Agradecer la cueca y seguir caminando"
		], func(choice: int):
			if choice == 0:
				if GameManager.can_afford_optional(2):
					GameManager.spend_money(2)
					audio.play("coin")
					
					# Cinemática: repiqueteo de charango y notas flotantes
					if is_instance_valid(folk_group):
						var fg = folk_group as FolkGroup
						if fg:
							for i in 6:
								get_tree().create_timer(i * 0.15).timeout.connect(func():
									if is_instance_valid(fg): fg._spawn_floating_note()
								)
					
					hud.toast("Dejaste 2 Bs. en el estuche. ¡Los Masis te dedican un repique de charango!", UIKit.GOLD_BRIGHT)
					say("folk_solo_agradecimiento")
				else:
					say([
						{"speaker": "LOS MASIS (MÚSICA ANDINA)", "text": "No te preocupes por las monedas, paisano. La música se comparte de corazón."}
					])
			elif choice == 1:
				say("folk_instrumentos_lore")
		)
	)


func add_custom_facade(sprite_name: String, center_x: float, base_y: float, width_px: int) -> Node2D:
	var prop: StaticBody2D = PROP_SCRIPT.new()
	prop.name = sprite_name.to_pascal_case()
	prop.snap_to_grid = false
	var tex_path := LINARES_PROP % sprite_name
	if not ResourceLoader.exists(tex_path):
		return null
	var tex: Texture2D = load(tex_path)
	prop.texture = tex
	prop.footprint_tiles = Vector2i(maxi(1, int(width_px / 32.0)), 2)
	prop.collision_size = Vector2(width_px, 24)
	prop.position = Vector2(center_x, base_y)
	world.add_child(prop)
	linares_props.append(prop)
	return prop


func add_mural(mural_name: String, at: Vector2) -> Node2D:
	var sprite := Sprite2D.new()
	sprite.name = mural_name.to_pascal_case()
	var tex_path := MURAL_PROP % mural_name
	if ResourceLoader.exists(tex_path):
		sprite.texture = load(tex_path)
	sprite.position = at
	sprite.z_index = 0
	world.add_child(sprite)
	murals.append(sprite)
	return sprite


# --- Sistema de Lluvia y Encuentro con el Duende -----------------------------

func _setup_rain() -> void:
	# Material sin sombreado para que la lluvia brille contra la noche paceña
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED

	# Textura de gota de lluvia alargada en pixel-art (2x8 px con inclinación diagonal)
	var drop_img := Image.create(2, 8, false, Image.FORMAT_RGBA8)
	drop_img.fill(Color(0, 0, 0, 0))
	drop_img.set_pixel(1, 0, Color(0.85, 0.92, 1.0, 0.35))
	drop_img.set_pixel(1, 1, Color(0.85, 0.92, 1.0, 0.55))
	drop_img.set_pixel(1, 2, Color(0.88, 0.95, 1.0, 0.75))
	drop_img.set_pixel(0, 3, Color(0.88, 0.95, 1.0, 0.85))
	drop_img.set_pixel(0, 4, Color(0.92, 0.97, 1.0, 0.90))
	drop_img.set_pixel(0, 5, Color(0.88, 0.95, 1.0, 0.75))
	drop_img.set_pixel(0, 6, Color(0.85, 0.92, 1.0, 0.50))
	var drop_tex := ImageTexture.create_from_image(drop_img)

	# 1. Gotas de lluvia cayendo en diagonal a lo largo de toda la calle (2400 px)
	rain_particles = CPUParticles2D.new()
	rain_particles.name = "LluviaLinares"
	rain_particles.material = mat
	rain_particles.texture = drop_tex
	rain_particles.position = Vector2(world_width / 2.0, -10.0)
	rain_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	rain_particles.emission_rect_extents = Vector2(world_width / 2.0 + 120.0, 10.0)
	rain_particles.amount = 380
	rain_particles.lifetime = 0.75
	rain_particles.preprocess = 2.0
	rain_particles.direction = Vector2(-0.25, 1.0)
	rain_particles.spread = 4.0
	rain_particles.gravity = Vector2(-35.0, 520.0)
	rain_particles.initial_velocity_min = 450.0
	rain_particles.initial_velocity_max = 580.0
	rain_particles.scale_amount_min = 1.0
	rain_particles.scale_amount_max = 1.8
	rain_particles.color = Color(0.78, 0.88, 1.0, 0.75)
	rain_particles.z_index = 15 # Capa superior por encima de canopia (12) y fachadas
	add_child(rain_particles)

	# Textura de salpicadura en cruz suave (3x3 px)
	var splash_img := Image.create(3, 3, false, Image.FORMAT_RGBA8)
	splash_img.fill(Color(0, 0, 0, 0))
	splash_img.set_pixel(1, 0, Color(0.85, 0.92, 1.0, 0.60))
	splash_img.set_pixel(0, 1, Color(0.85, 0.92, 1.0, 0.65))
	splash_img.set_pixel(1, 1, Color(1.0, 1.0, 1.0, 0.95))
	splash_img.set_pixel(2, 1, Color(0.85, 0.92, 1.0, 0.65))
	splash_img.set_pixel(1, 2, Color(0.85, 0.92, 1.0, 0.60))
	var splash_tex := ImageTexture.create_from_image(splash_img)

	# 2. Salpicaduras de gotas en los adoquines y acera
	rain_splashes = CPUParticles2D.new()
	rain_splashes.name = "SalpicadurasLluvia"
	rain_splashes.material = mat
	rain_splashes.texture = splash_tex
	rain_splashes.position = Vector2(world_width / 2.0, 275.0)
	rain_splashes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	rain_splashes.emission_rect_extents = Vector2(world_width / 2.0, 45.0)
	rain_splashes.amount = 120
	rain_splashes.lifetime = 0.22
	rain_splashes.preprocess = 2.0
	rain_splashes.direction = Vector2(0.0, -1.0)
	rain_splashes.spread = 60.0
	rain_splashes.gravity = Vector2(0.0, 320.0)
	rain_splashes.initial_velocity_min = 25.0
	rain_splashes.initial_velocity_max = 55.0
	rain_splashes.scale_amount_min = 1.0
	rain_splashes.scale_amount_max = 1.8
	rain_splashes.color = Color(0.85, 0.92, 1.0, 0.65)
	rain_splashes.z_index = 10
	add_child(rain_splashes)

	# 3. Audio ambiental de lluvia
	_setup_rain_audio()


func _generate_rain_audio_stream() -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 22050
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = 22050 * 2
	var total_samples := 22050 * 2
	var bytes := PackedByteArray()
	bytes.resize(total_samples * 2)
	var noise_state := 1337
	var lp := 0.0
	for i in total_samples:
		noise_state = (noise_state * 1103515245 + 12345) & 0x7fffffff
		var white := (float(noise_state % 2000) / 1000.0) - 1.0
		lp = lerpf(lp, white, 0.16)
		var drop := 0.0
		if (noise_state & 0xfff) < 8:
			drop = ((float((noise_state >> 12) % 1000) / 1000.0) - 0.5) * 0.4
		var sample := clampf((lp * 0.45 + drop) * 0.5, -1.0, 1.0)
		var val := clampi(int(sample * 32767.0), -32768, 32767)
		bytes.encode_s16(i * 2, val)
	wav.data = bytes
	return wav


func _setup_rain_audio() -> void:
	if not GameManager.audio_muted:
		var stream := _generate_rain_audio_stream()
		if stream:
			rain_audio = AudioStreamPlayer.new()
			rain_audio.name = "RainAudioPlayer"
			rain_audio.stream = stream
			rain_audio.volume_db = GameManager.get_sfx_db(-18.0)
			rain_audio.autoplay = true
			add_child(rain_audio)
			rain_audio.play()


func _trigger_duende_encounter() -> void:
	_duende_spawned = true
	_duende_running = true
	
	duende = CharacterNPC.new()
	duende.name = "DuendeRandy"
	duende.character_id = "duende_randy"
	duende.display_name = "Duende Randy"
	duende.texture_path = "res://assets/sprites/characters/duende_32x48.png"
	duende.walk_fps = 14.0
	duende.position = Vector2(126, 345)
	duende.z_index = 0
	world.add_child(duende)
	
	duende.set_facing(CharacterNPC.Facing.UP)
	duende.set_moving(true)
	
	if is_instance_valid(audio) and audio.has_method("play"):
		audio.play("water_splash", 0.35, -3.0)


func _process_duende(delta: float) -> void:
	if not _duende_running or not is_instance_valid(duende) or _duende_peeking:
		return
	
	var move_dist := 175.0 * delta
	if duende.position.y - move_dist <= _duende_target_y:
		duende.position = Vector2(126, _duende_target_y)
		_duende_running = false
		_duende_peeking = true
		duende.set_moving(false)
		duende.z_index = 1
		duende.row_override = 7
		duende.override_fps = 2.5
		
		# Material sin sombreado para que sus ojos y rostro pícaro brillen en la puerta oscura
		if is_instance_valid(duende.sprite):
			var mat := CanvasItemMaterial.new()
			mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
			duende.sprite.material = mat
		
		# Registrar interacción con Duende Randy en la entrada de la tienda
		register(duende, "Hablar con Duende Randy", _on_duende_randy_interacted, func(): return true, 42.0)
		
		if is_instance_valid(hud):
			hud.toast("¡Viste una figura escurrirse en la puerta de Artesanías Sagárnaga!", UIKit.GOLD_BRIGHT)
		if is_instance_valid(player) and player.has_method("say"):
			player.say("¿Qué demonios...? ¡¿Eso que corrió a la puerta era un duende?!", 3.0)
		
		if is_instance_valid(audio) and audio.has_method("play"):
			audio.play("water_splash", 0.4, -6.0)
	else:
		duende.position.y -= move_dist
		duende.set_facing(CharacterNPC.Facing.UP)


func _on_duende_randy_interacted() -> void:
	if not _randy_talked:
		_randy_talked = true
		_record_npc_encounter("duende_randy", "Duende Randy")
		say("duende_randy_dialogo", func():
			hud.toast("¡Duende Randy te dio su bendición traviesa para la noche!", UIKit.GOLD_BRIGHT)
			if is_instance_valid(audio) and audio.has_method("play"):
				audio.play("clink")
		)
	else:
		say("duende_randy_repetir")
