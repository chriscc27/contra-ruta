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

var canopy: UmbrellaCanopy
var night_modulate: CanvasModulate

var choco_contacted := false
var key_duplicated := false
var supplies_bought := false
var _intro_triggered := false
var _lamp_time := 0.0


func _init() -> void:
	world_width = 2400
	world_height = 360 # Altura exacta del viewport: sin vacío inferior ni zonas muertas
	stage_title = "VIERNES  ·  CALLE LINARES  ·  20:30"
	dialogue_file = "res://data/dialogues/viernes_linares.json"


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


func level_process(delta: float) -> void:
	# Parpadeo y pulso orgánico de faroles coloniales (atmósfera de bombilla incandescente)
	_lamp_time += delta
	for i in lamp_lights.size():
		var l := lamp_lights[i]
		if is_instance_valid(l):
			l.energy = 1.25 + sin(_lamp_time * 3.7 + i * 1.3) * 0.08 + sin(_lamp_time * 8.9 + i * 2.1) * 0.04
	
	if not _intro_triggered:
		_intro_triggered = true
		get_tree().create_timer(0.4).timeout.connect(func():
			if not is_busy():
				say("intro_linares")
		)
	
	# Salida del nivel al completar ambos objetivos
	if key_duplicated and supplies_bought and not finished and is_instance_valid(player):
		if player.position.x >= 2340.0 or (player.position.x <= 40.0 and player.position.y > 215):
			finished = true
			player.can_move = false
			hud.toast("Regresando a San Pedro...", UIKit.GOLD)
			get_tree().create_timer(1.0).timeout.connect(func(): stage_completed.emit())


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
	npc_remedios = add_street_npc("remedios", "Doña Remedios", "cholita", Vector2(464, 218))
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

	# 9. Grupo Folklórico Andino "Los Masis" (5 músicos: zampoña, quena, charango, guitarra, bombo)
	var fg: Node2D = FOLK_GROUP_SCRIPT.new()
	fg.name = "GrupoFolklorico"
	fg.position = Vector2(1040, 220)
	fg.set("level_ref", self)
	world.add_child(fg)
	folk_group = fg


func _setup_pedestrians() -> void:
	# Peatones paseando por las aceras y calzada peatonal
	setup_walkers([218.0, 260.0, 308.0], 7, 4)


func _setup_interactions() -> void:
	# 1. Portón secreto de El Choco
	if choco_door:
		register(choco_door, "Golpear portón colonial secreto", _on_choco_door_interacted, func(): return not key_duplicated, 42.0)
	
	# 2. Ferretería de Don Hilarión
	if ferreteria_counter:
		register(ferreteria_counter, "Comprar en Ferretería La Tuerca de Oro", _on_ferreteria_interacted, func(): return true, 42.0)
	
	# 3. Doña Remedios (Tejidos)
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


# --- Manejadores de interacción enriquecidos -------------------------------------

func _on_choco_door_interacted() -> void:
	say("puerta_choco_secreta", func():
		_play_cutting_sparks_effect()
		say("choco_taller_duplicado", _on_choco_duplication_complete)
	)


func _play_cutting_sparks_effect() -> void:
	if not choco_door:
		return
	
	var sparks := CPUParticles2D.new()
	sparks.name = "ChispasCerrajería"
	sparks.emitting = true
	sparks.one_shot = true
	sparks.explosiveness = 0.8
	sparks.lifetime = 1.2
	sparks.amount = 35
	sparks.direction = Vector2(-0.8, -1.0).normalized()
	sparks.spread = 45.0
	sparks.gravity = Vector2(0, 320)
	sparks.initial_velocity_min = 120.0
	sparks.initial_velocity_max = 240.0
	sparks.color = Color(1.0, 0.9, 0.3, 1.0)
	sparks.position = Vector2(0, -16)
	choco_door.add_child(sparks)
	
	audio.play("clink")
	get_tree().create_timer(1.4).timeout.connect(func():
		if is_instance_valid(sparks):
			sparks.queue_free()
	)


func _on_choco_duplication_complete() -> void:
	key_duplicated = true
	
	if GameManager.money_bs >= 30:
		GameManager.spend_money(30)
	else:
		GameManager.money_bs = 0
	
	GameManager.set_item("has_master_key", true)
	GameManager.set_item("has_lockpicks", true)
	GameManager.complete_plan(&"llave_maestra")
	GameManager.add_note(&"llave_pura_pura", "El Choco duplicó la Llave Maestra física de Pura Pura y entregó estuche de ganzúas.", "plan", "El Choco")
	
	audio.play("clink")
	hud.toast("¡Conseguiste la Llave Maestra y las Ganzúas!", UIKit.GOLD)


func _on_ferreteria_interacted() -> void:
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
		world.process_mode = Node.PROCESS_MODE_INHERIT
		if is_instance_valid(player):
			player.can_move = true
		supplies_bought = true
		audio.play("clink")
		hud.toast("Herramientas guardadas en la chamarra.", UIKit.GOLD)
		_check_level_completion()
	)


func _check_level_completion() -> void:
	if key_duplicated and supplies_bought:
		hud.toast("¡Misión cumplida! Sal por el extremo para descansar.", UIKit.GOLD_BRIGHT)


func _on_remedios_interacted() -> void:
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
				if GameManager.money_bs >= 10:
					GameManager.spend_money(10)
					GameManager.set_item("has_alpaca_scarf", true)
					audio.play("clink")
					hud.toast("Compraste una chalina de alpaca legítima.", UIKit.GOLD)
				else:
					say([{"speaker": "DOÑA REMEDIOS", "text": "Para cuando cobres tu sueldo, hijo. Pero llévate mi bendición."}])
		)
	)


func _on_eloy_interacted() -> void:
	audio.play("clink")
	say("eloy_lutier")


func _on_matea_interacted() -> void:
	say("matea_barista", func():
		choose("¿Qué pides en Typica Café?", [
			"Pedir un Submarino Paceño caliente (chocolate con leche) (5 Bs.)",
			"Preguntar sobre el ambiente nocturno y la policía",
			"Seguir camino"
		], func(choice: int):
			if choice == 0:
				if GameManager.money_bs >= 5:
					GameManager.spend_money(5)
					audio.play("clink")
					hud.toast("El chocolate derretido en leche caliente te quita el frío paceño.", UIKit.GOLD)
				else:
					say([{"speaker": "MATEA (BARISTA)", "text": "Andas corto de monedas, Samuel. Para la próxima te invito un café de la casa."}])
			elif choice == 1:
				say("matea_turistas")
		)
	)


func _on_saturnino_interacted() -> void:
	say("saturnino_mascaras", func():
		say("saturnino_mascara_detalle")
	)


func _on_yatiri_interacted() -> void:
	say("yatiri_calle_linares")


func _on_sebastien_interacted() -> void:
	say("sebastien_fotografo", func():
		choose("¿Qué le respondes al turista?", [
			"Posar bajo la canopia de sombrillas",
			"Dejarlo trabajar y seguir de largo"
		], func(choice: int):
			if choice == 0:
				var flash := ColorRect.new()
				flash.color = Color(1.0, 1.0, 1.0, 0.85)
				flash.size = Vector2(640, 360)
				ui.add_child(flash)
				audio.play("blip")
				var tw := flash.create_tween()
				tw.tween_property(flash, "color:a", 0.0, 0.4).finished.connect(func(): flash.queue_free())
				say("sebastien_foto_posar")
		)
	)


func _on_mochilero_interacted() -> void:
	say("gareth_mochilero")


func _on_viajero_interacted() -> void:
	say("takashi_viajero")


func _on_folk_group_interacted() -> void:
	say("folk_los_masis", func():
		choose("¿Qué deseas hacer frente a Los Masis?", [
			"Dejar 2 Bs. de propina en el estuche del charango",
			"Preguntar sobre los instrumentos andinos",
			"Agradecer la cueca y seguir caminando"
		], func(choice: int):
			if choice == 0:
				if GameManager.money_bs >= 2:
					GameManager.spend_money(2)
					audio.play("clink")
					hud.toast("Dejaste 2 Bs. en el estuche. Los músicos te regalan un floreo de charango.", UIKit.GOLD)
					say([
						{"speaker": "LOS MASIS (MÚSICA ANDINA)", "text": "¡Dios se lo pague, hermano! Que la Pachamama y la música guíen tus pasos en esta noche paceña."}
					])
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
