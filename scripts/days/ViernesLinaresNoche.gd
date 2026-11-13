class_name ViernesLinaresNoche
extends DayLevel
## VIERNES NOCHE · Corredor Cultural de Calle Linares — "La Cita Clandestina".
##
## Escenario peatonal panorámico de 2400 px:
## - Calzada de adoquines coloniales desgastados sin tráfico vehicular.
## - 16 casonas históricas, tiendas de artesanías, cafés y talleres.
## - 4 murales de Street Art Paceño contemporáneo.
## - Encuentro secreto con El Choco para duplicar la Llave Maestra.
## - Compras tácticas en la ferretería tradicional de Don Hilarión.

const LINARES_PROP := "res://assets/sprites/props/linares/%s.png"
const MURAL_PROP := "res://assets/sprites/props/murals/%s.png"

var linares_props: Array[Node2D] = []
var murals: Array[Node2D] = []
var choco_door: Node2D
var ferreteria_counter: Node2D
var yatiri_stall: Node2D
var cafe_table: Node2D

var canopy: UmbrellaCanopy
var night_modulate: CanvasModulate

var choco_contacted := false
var key_duplicated := false
var supplies_bought := false
var _intro_triggered := false


func level_process(_delta: float) -> void:
	if not _intro_triggered:
		_intro_triggered = true
		get_tree().create_timer(0.4).timeout.connect(func():
			if not is_busy():
				say("intro_linares")
		)
	
	# Salida del nivel al completar ambos objetivos
	if key_duplicated and supplies_bought and not finished and is_instance_valid(player):
		if player.position.x >= 2340.0 or (player.position.x <= 40.0 and player.position.y > 220):
			finished = true
			player.can_move = false
			hud.toast("Regresando a San Pedro...", UIKit.GOLD)
			get_tree().create_timer(1.0).timeout.connect(func(): stage_completed.emit())


func _init() -> void:
	world_width = 2400
	world_height = 480
	stage_title = "VIERNES  ·  CALLE LINARES  ·  20:30"
	dialogue_file = "res://data/dialogues/viernes_linares.json"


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
				# Base de las fachadas norte / acera alta
				atlas = Vector2i(3, 0) if rng.randf() < 0.8 else Vector2i(4, 0)
			elif y == 6:
				# Bordillo superior de piedra labrada
				atlas = Vector2i(0, 1)
			elif y >= 7 and y <= 10:
				# Calzada empedrada central peatonal (variación de adoquines desgastados)
				var r := rng.randf()
				if r < 0.45:
					atlas = Vector2i(1, 1)
				elif r < 0.85:
					atlas = Vector2i(2, 1)
				else:
					atlas = Vector2i(4, 1)
			elif y == 11:
				# Bordillo inferior de la acera sur
				atlas = Vector2i(0, 1)
			else:
				# Acera sur
				atlas = Vector2i(3, 0) if rng.randf() < 0.75 else Vector2i(4, 0)
			
			floor_layer.set_cell(Vector2i(x, y), 0, atlas)


func build_level() -> void:
	# Samuel entra caminando desde la esquina baja (Sagárnaga / San Francisco)
	player.position = Vector2(80, 260)
	
	# Iluminación ambiental nocturna azul andino profundo
	night_modulate = CanvasModulate.new()
	night_modulate.name = "NocheModulate"
	night_modulate.color = Color(0.14, 0.16, 0.26, 1.0)
	add_child(night_modulate)
	
	_build_north_facades()
	_build_south_facades()
	_build_murals()
	_build_street_furniture()
	_setup_npcs()
	_setup_pedestrians()
	_setup_interactions()
	
	# Canopia aérea suspendida con 72 luces LED multicolores sobre el jugador (z_index = 12)
	canopy = UmbrellaCanopy.new()
	canopy.name = "UmbrellaCanopy"
	add_child(canopy)


func _build_north_facades() -> void:
	# 1. Casona Sagárnaga Colonial (Sector 1)
	add_prop("res://scenes/props/CasonaSagarnaga.tscn", Vector2(120, 192), "CasonaSagarnaga")
	
	# 2. Artesanías Illimani (Sector 1)
	add_custom_facade("artesanias_illimani", 360, 192, 160)
	
	# 3. Galería Artesanal / Tejidos Aymara (Sector 1 - 2)
	add_prop("res://scenes/props/GaleriaArtesanal.tscn", Vector2(620, 192), "GaleriaArtesanal")
	
	# 4. Café de Especialidad "Typica del Mundo" (Sector 2)
	add_custom_facade("cafe_typica_mundo", 870, 192, 144)
	
	# 5. Casona de Vecindad Republicana (Sector 2)
	add_custom_facade("casona_balcon_tallado", 1120, 192, 128)
	
	# 6. Joyería & Platería "Chakana 925" (Sector 2)
	add_custom_facade("joyeria_chakana", 1360, 192, 128)
	
	# 7. Taller de Máscaras "La Diablada" (Sector 3)
	add_custom_facade("taller_mascaras", 1600, 192, 128)
	
	# 8. Casona Colonial de Adobe (Sector 3)
	add_prop("res://scenes/props/CasaBeige.tscn", Vector2(1840, 192), "CasaBeigeNorte")
	
	# 9. Portón Colonial Secreto (Zaguán de El Choco) (Sector 3)
	choco_door = add_custom_facade("porton_choco_secreto", 2060, 192, 112)
	
	# 10. Muro final y remate norte
	add_prop("res://scenes/props/CasaRoja.tscn", Vector2(2260, 192), "CasaRojaNorte")


func _build_south_facades() -> void:
	# 1. Luthería Andina "El Cóndor" (Sector 1)
	add_custom_facade("lutheria_condor", 140, 372, 128, true)
	
	# 2. Hostal Mochilero "El Zaguán" (Sector 1)
	add_prop("res://scenes/props/ComercioColonial.tscn", Vector2(380, 372), "HostalZaguan")
	
	# 3. Galería y Artesanías del Sur (Sector 2)
	add_prop("res://scenes/props/CasonaSagarnaga.tscn", Vector2(640, 372), "CasonaSur")
	
	# 4. Casona Señorial con Aleros (Sector 2)
	add_custom_facade("casona_balcon_tallado", 900, 372, 128, true)
	
	# 5. Cafetería & Pastelería Andina (Sector 2)
	add_prop("res://scenes/props/BoticaSanPedro.tscn", Vector2(1150, 372), "PasteleriaAndina")
	
	# 6. Chiflería "Doña Benita & Kallawayas" (Sector 3)
	yatiri_stall = add_custom_facade("chifleria_benita", 1400, 372, 128, true)
	
	# 7. Talabartería "El Arriero" (Sector 3)
	add_prop("res://scenes/props/ComercioColonial.tscn", Vector2(1650, 372), "Talabarteria")
	
	# 8. Ferretería Tradicional "La Tuerca de Oro" (Sector 3)
	ferreteria_counter = add_custom_facade("ferreteria_tuerca_oro", 1920, 372, 128, true)
	
	# 9. Callejón Oscuro / Casona Final Sur (Sector 3)
	add_prop("res://scenes/props/CasaBeige.tscn", Vector2(2180, 372), "CasonaFinalSur")


func _build_murals() -> void:
	# Mural 1: El Cóndor y la Chakana (Sector 1 - Casona Sagárnaga)
	add_mural("mural_condor_chakana", Vector2(210, 130))
	
	# Mural 2: La Cholita Galáctica (Sector 2 - Casona Vecindad)
	add_mural("mural_cholita_galactica", Vector2(1200, 130))
	
	# Mural 3: La Máscara del Diablo Neón (Sector 2 - Casona Sur)
	add_mural("mural_diablada_neon", Vector2(970, 320))
	
	# Mural 4: El Guardián Illimani (Sector 3 - Callejón Final)
	add_mural("mural_illimani", Vector2(2310, 130))


func _build_street_furniture() -> void:
	# Faroles coloniales cada 200 px
	for x in [160, 420, 720, 1020, 1320, 1620, 1920, 2220]:
		add_city_prop("farol", Vector2(x, 200), Vector2(4, 4))
		add_city_prop("farol", Vector2(x + 80, 350), Vector2(4, 4))
	
	# Bancas coloniales para descansar
	for x in [280, 760, 1260, 1780]:
		add_bench(Vector2(x, 350))
	
	# Mesitas exteriores del café Typica
	cafe_table = add_city_prop("tienda_mesa", Vector2(940, 226), Vector2(16, 8))
	add_city_prop("tienda_mesa", Vector2(975, 226), Vector2(16, 8))
	
	# Puestos de artesanías, aguayos y macetas coloniales
	add_city_prop("aguayo_venta", Vector2(460, 226), Vector2.ZERO)
	add_city_prop("aguayo_venta", Vector2(1500, 355), Vector2.ZERO)
	add_city_prop("maceta", Vector2(510, 206), Vector2(12, 6))
	add_city_prop("maceta", Vector2(810, 206), Vector2(12, 6))
	add_city_prop("maceta", Vector2(1310, 206), Vector2(12, 6))
	add_city_prop("cajas_fruta", Vector2(1730, 210), Vector2(24, 6))


func _setup_npcs() -> void:
	# 1. Doña Remedios (Tejedora Illimani en su banquito)
	var remedios = add_street_npc("remedios", "Doña Remedios", "cholita", Vector2(310, 215))
	remedios.set_facing(CharacterNPC.Facing.DOWN)
	
	# 2. Don Eloy (Lutier afinando charango en la puerta de El Cóndor)
	var eloy = add_street_npc("eloy", "Don Eloy (Lutier)", "abuelito_palomas", Vector2(110, 345))
	eloy.set_facing(CharacterNPC.Facing.DOWN)
	
	# 3. Matea (Barista de Especialidad en la terraza del Café)
	var matea = add_scene_npc("res://scenes/entities/NPCBarista.tscn", Vector2(835, 225))
	
	# 4. Don Saturnino (Maestro Mascarero)
	var mascarero = add_scene_npc("res://scenes/entities/NPCMascarero.tscn", Vector2(1560, 215))
	
	# 5. Doña Tomasa (Casera del Api Caliente)
	var tomasa = add_scene_npc("res://scenes/entities/NPCCaseraApi.tscn", Vector2(1730, 345))
	
	# 6. Yatiri Don Carlos (Sabio Andino en la Chiflería)
	var yatiri = add_street_npc("yatiri_carlos", "Yatiri Don Carlos", "yatiri", Vector2(1350, 345))
	yatiri.set_facing(CharacterNPC.Facing.DOWN)
	
	# 7. Sébastien (Fotógrafo Francés con trípode)
	var sebastien = add_scene_npc("res://scenes/entities/NPCTuristaFotografo.tscn", Vector2(560, 270))
	
	# 8. Turistas mochileros (Gareth y Emma paseando)
	var mochilero = add_scene_npc("res://scenes/entities/NPCTuristaMochilero.tscn", Vector2(700, 280))
	
	# 9. Takashi (Turista japonés explorando tiendas)
	var viajero = add_scene_npc("res://scenes/entities/NPCTuristaViajero.tscn", Vector2(1480, 270))


func _setup_pedestrians() -> void:
	# Peatones paseando tranquilamente por la calle empedrada
	setup_walkers([250.0, 280.0, 310.0], 8, 5)


func _setup_interactions() -> void:
	# Registro de interacciones principales (E)
	if choco_door:
		register(choco_door, "Golpear portón colonial secreto", _on_choco_door_interacted, func(): return not key_duplicated, 42.0)
	
	if ferreteria_counter:
		register(ferreteria_counter, "Hablar con Don Hilarión (Ferretería)", _on_ferreteria_interacted, func(): return true, 42.0)
	
	if yatiri_stall:
		register(yatiri_stall, "Consultar la suerte con el Yatiri", _on_yatiri_interacted, func(): return true, 38.0)
	
	if cafe_table:
		register(cafe_table, "Tomar Café Yungueño de Especialidad", _on_cafe_interacted, func(): return true, 36.0)

	# Registro de inspección de murales andinos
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
	sparks.color = Color(1.0, 0.9, 0.3, 1.0) # Chispas doradas de torno
	sparks.position = Vector2(0, -16)
	choco_door.add_child(sparks)
	
	# Sonido metálico de corte
	audio.play("clink")
	get_tree().create_timer(1.4).timeout.connect(func():
		if is_instance_valid(sparks):
			sparks.queue_free()
	)


func _on_choco_duplication_complete() -> void:
	key_duplicated = true
	
	# Cobro del saldo acordado (30 Bs.) con regla anti-softlock
	if GameManager.money_bs >= 30:
		GameManager.spend_money(30)
	else:
		GameManager.money_bs = 0 # El Choco lo fía por solidaridad barrial
	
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


func _on_yatiri_interacted() -> void:
	say("yatiri_calle_linares")


func _on_cafe_interacted() -> void:
	say("matea_barista")


func add_custom_facade(sprite_name: String, center_x: float, base_y: float, width_px: int, is_south := false) -> Node2D:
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
	sprite.z_index = 0 # Dibujado en la pared de fondo
	world.add_child(sprite)
	murals.append(sprite)
	return sprite
