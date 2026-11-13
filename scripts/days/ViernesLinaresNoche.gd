class_name ViernesLinaresNoche
extends DayLevel
## VIERNES NOCHE · Corredor Cultural de Calle Linares — "La Cita Clandestina".
##
## Escenario colonial peatonal de 2400 px:
## - Acera norte continua (edificio al lado de edificio, 0 huecos, sin vista a la ladera).
## - Calzada estrecha empedrada de un solo carril de auto (Y = 244..292).
## - Acera sur completamente despejada (bolardos coloniales azul/amarillo, faroles, sin edificios altos que tapen).
## - Taxi paceño ocasional que transita despacio, frena ante peatones y pide permiso con cortesía.
## - Interacción profunda con todos los NPCs (charlas, compras de api, café, chalina, fotos, suerte de coca).
## - Encuentro con El Choco en el portón colonial secreto y compras en la Ferretería de Don Hilarión.

const LINARES_PROP := "res://assets/sprites/props/linares/%s.png"
const MURAL_PROP := "res://assets/sprites/props/murals/%s.png"
const LINARES_TAXI_SCRIPT := preload("res://scripts/entities/LinaresTaxi.gd")

var linares_props: Array[Node2D] = []
var murals: Array[Node2D] = []
var bollards: Array[Node2D] = []
var choco_door: Node2D
var ferreteria_counter: Node2D
var yatiri_stall: Node2D
var cafe_table: Node2D
var puesto_api: Node2D

var npc_remedios: Node2D
var npc_eloy: Node2D
var npc_matea: Node2D
var npc_saturnino: Node2D
var npc_tomasa: Node2D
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

# Taxi paceño periódico
var active_taxi: CharacterBody2D = null
var taxi_spawn_timer := 14.0


func _init() -> void:
	world_width = 2400
	world_height = 480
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
				# Base de las fachadas norte
				atlas = Vector2i(3, 0) if rng.randf() < 0.8 else Vector2i(4, 0)
			elif y == 6:
				# Acera norte (pasillo de peatones frente a las tiendas)
				atlas = Vector2i(3, 0) if rng.randf() < 0.75 else Vector2i(4, 0)
			elif y == 7:
				# Cordón de acera norte (piedra labrada)
				atlas = Vector2i(0, 1)
			elif y == 8:
				# Calzada empedrada central estrecha (carril vehicular único, adoquines gastados)
				var r := rng.randf()
				if r < 0.45:
					atlas = Vector2i(1, 1)
				elif r < 0.85:
					atlas = Vector2i(2, 1)
				else:
					atlas = Vector2i(4, 1)
			elif y == 9:
				# Cordón de acera sur (piedra labrada)
				atlas = Vector2i(0, 1)
			elif y >= 10 and y <= 11:
				# Acera sur despejada (baldosas coloniales de paseo)
				atlas = Vector2i(3, 0) if rng.randf() < 0.75 else Vector2i(4, 0)
			else:
				# Límite sur inferior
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
	
	# Límite sur para mantener al jugador en el campo visual activo (sin salirse a oscuras)
	add_blocker(Vector2(world_width / 2.0, 356.0), Vector2(world_width, 24.0))
	
	_build_north_facades()
	_build_south_sidewalk()
	_build_murals()
	_setup_npcs()
	_setup_pedestrians()
	_setup_interactions()
	
	# Canopia aérea suspendida con 72 luces LED multicolores sobre el jugador (z_index = 12)
	canopy = UmbrellaCanopy.new()
	canopy.name = "UmbrellaCanopy"
	add_child(canopy)


func level_process(delta: float) -> void:
	if not _intro_triggered:
		_intro_triggered = true
		get_tree().create_timer(0.4).timeout.connect(func():
			if not is_busy():
				say("intro_linares")
		)
	
	# Spawner de taxi paceño ocasional
	_tick_taxi_spawn(delta)
	
	# Salida del nivel al completar ambos objetivos
	if key_duplicated and supplies_bought and not finished and is_instance_valid(player):
		if player.position.x >= 2340.0 or (player.position.x <= 40.0 and player.position.y > 215):
			finished = true
			player.can_move = false
			hud.toast("Regresando a San Pedro...", UIKit.GOLD)
			get_tree().create_timer(1.0).timeout.connect(func(): stage_completed.emit())


func _tick_taxi_spawn(delta: float) -> void:
	if is_instance_valid(active_taxi):
		return
	
	taxi_spawn_timer -= delta
	if taxi_spawn_timer <= 0.0:
		taxi_spawn_timer = randf_range(40.0, 60.0)
		_spawn_taxi()


func _spawn_taxi() -> void:
	var taxi = LINARES_TAXI_SCRIPT.new()
	taxi.position = Vector2(-70.0, 268.0) # Centro de la calzada de adoquín
	taxi.player_ref = player
	taxi.walkers_ref = walkers
	taxi.audio_ref = audio
	world.add_child(taxi)
	active_taxi = taxi
	taxi.exited_street.connect(func(): active_taxi = null)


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


## Acera Sur completamente despejada (sin edificios que tapen la vista):
## Bolardos paceños azul/amarillo, faroles coloniales, bancos y puesto bajo de api
func _build_south_sidewalk() -> void:
	# 1. Bolardos coloniales azul y amarillo a lo largo del cordón de la acera sur (Y = 296)
	var bolardo_tex := load(LINARES_PROP % "bolardo_colonial") as Texture2D
	if bolardo_tex:
		for x in range(40, 2380, 44):
			var b := Sprite2D.new()
			b.texture = bolardo_tex
			b.position = Vector2(x, 296)
			b.z_index = 2
			world.add_child(b)
			bollards.append(b)
	
	# 2. Faroles coloniales en la acera sur (Y = 338)
	for x in [160, 460, 780, 1080, 1380, 1680, 1980, 2280]:
		add_city_prop("farol", Vector2(x, 338), Vector2(4, 4))
	
	# 3. Bancas coloniales para descansar (Y = 332)
	for x in [720, 1220, 1820]:
		add_bench(Vector2(x, 332))
	
	# 4. Aguayos tradicionales extendidos con artesanías en el piso
	add_city_prop("aguayo_venta", Vector2(430, 330), Vector2.ZERO)
	add_city_prop("aguayo_venta", Vector2(1080, 330), Vector2.ZERO)
	
	# 5. Macetas coloniales decorativas
	add_city_prop("maceta", Vector2(220, 330), Vector2(10, 6))
	add_city_prop("maceta", Vector2(880, 330), Vector2(10, 6))
	add_city_prop("maceta", Vector2(1650, 330), Vector2(10, 6))
	
	# 6. Puesto callejero bajo de Api Caliente & Pastel de Doña Tomasa (Y = 328)
	puesto_api = add_custom_facade("puesto_api_bajo", 1520, 330, 48)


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
	
	# 3. Sébastien (Fotógrafo Francés con trípode bajo las sombrillas)
	npc_sebastien = add_scene_npc("res://scenes/entities/NPCTuristaFotografo.tscn", Vector2(560, 226))
	
	# 4. Yatiri Don Carlos (Sabio Andino en la Chiflería)
	npc_yatiri = add_street_npc("yatiri_carlos", "Yatiri Don Carlos", "yatiri", Vector2(608, 218))
	npc_yatiri.set_facing(CharacterNPC.Facing.DOWN)
	
	# 5. Turistas mochileros (Gareth y Emma descansando en la acera sur)
	npc_mochilero = add_scene_npc("res://scenes/entities/NPCTuristaMochilero.tscn", Vector2(740, 324))
	
	# 6. Matea (Barista de Especialidad en Café Typica)
	npc_matea = add_scene_npc("res://scenes/entities/NPCBarista.tscn", Vector2(872, 218))
	
	# 7. Takashi (Turista japonés en Joyería Chakana)
	npc_viajero = add_scene_npc("res://scenes/entities/NPCTuristaViajero.tscn", Vector2(1264, 222))
	
	# 8. Don Saturnino (Maestro Mascarero en Taller La Diablada)
	npc_saturnino = add_scene_npc("res://scenes/entities/NPCMascarero.tscn", Vector2(1392, 218))
	
	# 9. Doña Tomasa (Casera del Api Caliente en la acera sur)
	npc_tomasa = add_scene_npc("res://scenes/entities/NPCCaseraApi.tscn", Vector2(1520, 324))


func _setup_pedestrians() -> void:
	# Peatones paseando por las aceras (norte Y=222, sur Y=326)
	setup_walkers([222.0, 326.0], 8, 5)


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
		register(npc_matea, "Hablar con Matea (Typica Café)", _on_matea_interacted, func(): return true, 38.0)
	
	# 6. Don Saturnino (Mascarero)
	if npc_saturnino:
		register(npc_saturnino, "Hablar con Don Saturnino (Máscaras del Gran Poder)", _on_saturnino_interacted, func(): return true, 38.0)
	
	# 7. Doña Tomasa (Puesto de Api)
	if npc_tomasa:
		register(npc_tomasa, "Comprar Api Caliente con Doña Tomasa", _on_tomasa_interacted, func(): return true, 38.0)
	
	# 8. Yatiri Don Carlos
	if npc_yatiri:
		register(npc_yatiri, "Consultar la suerte con el Yatiri Don Carlos", _on_yatiri_interacted, func(): return true, 38.0)
	
	# 9. Sébastien (Fotógrafo Francés)
	if npc_sebastien:
		register(npc_sebastien, "Hablar con Sébastien (Fotógrafo)", _on_sebastien_interacted, func(): return true, 38.0)
	
	# 10. Gareth y Emma (Mochileros)
	if npc_mochilero:
		register(npc_mochilero, "Hablar con Gareth y Emma (Mochileros)", _on_mochilero_interacted, func(): return true, 38.0)
	
	# 11. Takashi (Turista)
	if npc_viajero:
		register(npc_viajero, "Hablar con Takashi (Turista)", _on_viajero_interacted, func(): return true, 38.0)
	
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


func _on_tomasa_interacted() -> void:
	say("tomasa_api", func():
		choose("¿Qué deseas hacer en el puesto de Api?", [
			"Comprar un Api Morado con su Pastel Inflado con queso (4 Bs.)",
			"Agradecer y seguir caminando"
		], func(choice: int):
			if choice == 0:
				if GameManager.money_bs >= 4:
					GameManager.spend_money(4)
					audio.play("clink")
					hud.toast("¡El api con canela y el pastel con queso derretido te devuelven el alma!", UIKit.GOLD)
				else:
					say([{"speaker": "DOÑA TOMASA", "text": "¡Ay papito, no te alcanza la platita! Tómate un sorbito de cortesía, pero abrígate bien."}])
		)
	)


func _on_yatiri_interacted() -> void:
	say("yatiri_calle_linares")


func _on_sebastien_interacted() -> void:
	say("sebastien_fotografo", func():
		choose("¿Qué le respondes al fotógrafo?", [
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
