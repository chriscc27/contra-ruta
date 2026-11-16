extends MartesBase
## MARTES · Mediodía en el Obelisco. Núcleo del día:
## - Torrico para la 131 en zona roja: Reloj de Tolerancia (75 s, +8 s por pasajero).
## - Policía de Tránsito vigila la parada: merodear sin vocear sube la sospecha (22/s).
## - Rastreo de los 2 cobradores de Valdivia: barra de ESCUCHA (55–135 px), chequeo de
##   espalda cada 6–8 s (aviso "¡?" 1 s antes). Escondites: humo de la anticuchera,
##   vehículos que tapan la vista y la gente subiendo a la 131.
## - Torrico recuerda a El Choco → el Lustrabotas vende el dato (10 Bs.) y la seña.

const TOLERANCE_START := 75.0
const GROUND_SCRIPT := preload("res://scripts/levels/ObeliscoGround.gd")
const LOWER_ROAD_TOP := 512.0
const LOWER_ROAD_BOTTOM := 608.0
const TOLERANCE_PER_PASSENGER := 8.0
const TOLERANCE_MAX := 99.0
const POLICE_RATE := 22.0
const FRONT_RATE := 30.0
const BACK_RATE := 46.0
const TOO_CLOSE_RATE := 16.0
const LISTEN_MIN := 55.0
const LISTEN_MAX := 135.0
const LISTEN_RATE := 100.0 / 26.0
const SNIPPETS := [
	[25.0, "El 131 de Torrico... el domingo se remata igual."],
	[50.0, "Los pagarés originales no están en la oficina."],
	[75.0, "Todo está guardado en el depósito de Pura Pura."],
	[100.0, "Y la llave maestra solo la baja Méndez, el Contador, cada tarde al Prado."],
]

enum Step { LISTEN, TALK_TORRICO, FIND_LUSTRABOTAS, BOARD }
var step: Step = Step.LISTEN
var tolerance := TOLERANCE_START
var clock_running := false
var intel := 0.0
var snippet_index := 0
var police: StreetNPC
var cobradores: Array[StreetNPC] = []
var cebras: Array[NPCCebraVial] = []
var back_check_timer := 7.0
var back_warning := 0.0
var listen_ring: Node2D
var smoke: SmokeZone
var lustrabotas: CharacterBody2D
var paid_lustrabotas := false
var _seen_by := ""
var _close_warned := false
var passenger_bubble: SpeechBubble
var _passenger_complaint_timer := 3.5
var police_distracted := false
var _boarding := false
var police_distract_timer := 0.0
var police_distract_count := 0
var _cutscene_active := false
var _intro_tween: Tween
var steam_particles: CPUParticles2D
var _torrico_inspect_timer := 0.0


func _init() -> void:
	world_width = GROUND_SCRIPT.WIDTH
	world_height = GROUND_SCRIPT.HEIGHT
	stage_title = "MARTES  ·  OBELISCO  ·  11:40"
	dialogue_file = "res://data/dialogues/martes.json"
	music_track = "res://assets/audio/music/El Ritmo de la Hoyada.mp3"


func crossing_columns() -> Array[int]:
	return [19, 46]


func _build_floor() -> void:
	super._build_floor()
	for y in range(16, 19):
		for x in range(world_width / TILE):
			var tile := Vector2i(0, 2)
			if y == 17 and x % 2 == 0:
				tile = Vector2i(2, 2)
			for column in crossing_columns():
				if x == column or x == column + 1:
					tile = Vector2i(3, 2)
			floor_layer.set_cell(Vector2i(x, y), 0, tile)
	# Bahía de asfalto en la fila 19 para la parada de la 131 junto al bordillo sur
	for x in range(6, 17):
		floor_layer.set_cell(Vector2i(x, 19), 0, Vector2i(0, 2))

	# Pavimentar con textura de asfalto las dos calles transversales (Camacho cols 14..16 y cruce este cols 49..51)
	var vertical_cols := [14, 15, 16, 49, 50, 51]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(stage_title) + 99
	var rows := world_height / TILE
	for y in rows:
		for x in vertical_cols:
			var tile := Vector2i(0, 2) if rng.randf() < 0.88 else Vector2i(1, 2)
			floor_layer.set_cell(Vector2i(x, y), 0, tile)


func _build_backdrop() -> void:
	# El cielo cubre detrás de las fachadas, dejando libres los dos corredores de las calles verticales
	for span in [Rect2(0, 0, 448, 192), Rect2(544, 0, 1024, 192), Rect2(1664, 0, world_width - 1664, 192)]:
		var sky := Polygon2D.new()
		sky.name = "CieloObelisco_%d" % int(span.position.x)
		sky.polygon = PackedVector2Array([
			span.position,
			Vector2(span.end.x, span.position.y),
			span.end,
			Vector2(span.position.x, span.end.y)
		])
		sky.color = Color("aab7b5")
		add_child(sky)


func plaza_tile(x: int, y: int, rng: RandomNumberGenerator) -> Vector2i:
	if y >= 14 and x >= 20 and x <= 27:
		return Vector2i(0, 0) if rng.randf() < 0.7 else Vector2i(1, 0)
	if y >= 14 and x >= 40 and x <= 46:
		return Vector2i(0, 0) if rng.randf() < 0.7 else Vector2i(1, 0)
	# Plaza moderna del centro: losetas claras con franjas de adoquín.
	if y >= 13:
		return Vector2i(3, 1) if (x + y) % 6 != 0 else Vector2i(2, 1)
	return Vector2i(1, 1) if rng.randf() < 0.5 else Vector2i(2, 1)


func build_level() -> void:
	var ground := GROUND_SCRIPT.new()
	add_child(ground)
	move_child(ground, world.get_index())
	# Fachadas de las referencias, separadas por las bocacalles de la avenida.
	add_facade("comunicaciones_camacho", 224)
	add_facade("esquina_telecom_obelisco", 704)
	add_facade("torre_azul_obelisco", 960)
	add_facade("comercios_obelisco", 1120)
	add_facade("correos_obelisco", 1376)
	add_facade("ministerio_obelisco", 1792)
	for x in [64, 576, 1056, 1312, 1872]:
		add_city_prop("farol", Vector2(x, 240), Vector2(4, 4))
	add_city_prop("telefono", Vector2(1832, 236), Vector2(18, 6))
	add_city_prop("puesto_periodicos", Vector2(1420, 236), Vector2(40, 8))
	# Cambistas con su calculadora en la vereda
	for at in [Vector2(300, 240), Vector2(1808, 238)]:
		var cambista := add_street_npc("cambista_%d" % int(at.x), "Cambista", "cambista", at)
		cambista.hold(0.0, StreetNPC.ROW_TALK, 3.0)
		register(cambista, "Hablar con el cambista", func(): say([{"speaker": "CAMBISTA", "text": "¡Cambio, dólar, cambio! ¿Compra o vende, joven? Aquí el billete se cuenta delante de usted."}]))
	# Correos queda a la izquierda del cruce y el ministerio a su derecha.
	# El monumento remata la isla del extremo derecho, frente a esa esquina.
	add_city_prop("monumento_obelisco", Vector2(1792, 496), Vector2(80, 14))
	for at in [Vector2(1712, 488), Vector2(1872, 488)]:
		add_city_prop("jardinera_flores", at, Vector2(56, 10))
	for at in [Vector2(368, 488), Vector2(688, 488), Vector2(1328, 488), Vector2(1696, 688)]:
		add_bench(at)
	for at in [Vector2(128, 488), Vector2(256, 488), Vector2(384, 488),
		Vector2(768, 488), Vector2(896, 488), Vector2(1024, 488), Vector2(1152, 488), Vector2(1408, 488)]:
		add_city_prop("jardinera_paseo_obelisco", at, Vector2(88, 8))
	for x in [128, 288, 784, 928, 1056, 1440]:
		add_city_prop("arbusto_paseo_obelisco", Vector2(x, 488), Vector2(24, 8))
	for at in [Vector2(200, 704), Vector2(736, 704), Vector2(1456, 704), Vector2(1856, 704)]:
		add_city_prop("arbol_sucre", at, Vector2(10, 6))
	var puesto_api_ob := add_prop("res://scenes/props/PuestoApi.tscn", Vector2(1280, 420))
	var buy_api_ob := func():
		if GameManager.can_afford_optional(4):
			GameManager.add_money(-4)
			GameManager.add_energy(50.0)
			audio.play("coin")
			hud.toast("¡Api caliente con pastel! (+50 Energía)", UIKit.GREEN)
			say([{"speaker": "VENDEDORA DE API", "text": "¡Api moradito bien espeso con su pastel caliente! Para aguantar la altura del Obelisco, joven."}])
		else:
			hud.toast("Cuesta 4 Bs. el api con pastel.", UIKit.MUTED)
			say([{"speaker": "VENDEDORA DE API", "text": "¡Api con pastel, caserito! Pase nomás a servirse calientito."}])
	register(puesto_api_ob, "Comprar api caliente con pastel (4 Bs.)", buy_api_ob, Callable(), 48.0)
	add_prop("res://scenes/props/Basurero.tscn", Vector2(1072, 388))
	var carrito_salchi_ob := add_city_prop("carrito_salchipapas", Vector2(1520, 488), Vector2(44, 34))
	add_city_prop("puesto_periodicos", Vector2(1760, 420), Vector2(40, 8))
	add_bench(Vector2(260, 412))
	add_city_prop("jardinera_paseo_obelisco", Vector2(340, 412), Vector2(88, 8))
	for x in [176, 864, 1312, 1824]:
		add_city_prop("farol", Vector2(x, 412), Vector2(4, 4))
	for at in [Vector2(1376, 664), Vector2(1408, 664)]:
		add_prop("res://scenes/props/Caja.tscn", at)
	var salchi := add_street_npc("salchipapera", "Salchipapera", "senora", Vector2(1552, 468))
	salchi.set_facing(CharacterNPC.Facing.DOWN)
	var buy_salchi_ob := func():
		if GameManager.can_afford_optional(5):
			GameManager.add_money(-5)
			GameManager.add_energy(45.0)
			audio.play("coin")
			hud.toast("Salchipapa con papas fritas al paso (+45 Energía)", UIKit.GREEN)
			say([{"speaker": "SALCHIPAPERA", "text": "¡Salchipapa con harta mayonesa y llajua! Bien servida para que aguantes el trajín del centro."}])
		else:
			hud.toast("Cuesta 5 Bs. la salchipapa.", UIKit.MUTED)
			say([{"speaker": "SALCHIPAPERA", "text": "¡Salchipapa con harta mayonesa! Los de las oficinas bajan a las doce y se acaba todo."}])
	register(salchi, "Comprar salchipapa al paso (5 Bs.)", buy_salchi_ob, Callable(), 48.0)
	register(carrito_salchi_ob, "Comprar salchipapa al paso (5 Bs.)", buy_salchi_ob, Callable(), 48.0)

	# Mobiliario y vida en la acera sur (inferior):
	for x in [140, 560, 880, 1240, 1680]:
		add_city_prop("farol", Vector2(x, 656), Vector2(4, 4))
	for at in [Vector2(580, 692), Vector2(960, 692), Vector2(1360, 692)]:
		add_bench(at)
	add_city_prop("puesto_periodicos", Vector2(760, 668), Vector2(40, 8))
	add_city_prop("carrito_helados", Vector2(1100, 676), Vector2(36, 30))
	add_city_prop("telefono", Vector2(1040, 664), Vector2(18, 6))
	add_prop("res://scenes/props/Basurero.tscn", Vector2(568, 668))
	add_prop("res://scenes/props/Basurero.tscn", Vector2(1300, 668))
	for at in [Vector2(820, 692), Vector2(1520, 692)]:
		add_city_prop("jardinera_flores", at, Vector2(56, 10))

	# Zona roja (parada prohibida) pintada en el bordillo de la acera sur
	var red := RedZone.new()
	red.position = Vector2(180, 638)
	red.length = 260.0
	add_ground_overlay(red)
	add_city_prop("senal_parada", Vector2(434, 656), Vector2(4, 4))

	# Vagoneta negra de Valdivia estacionada frente a la parada: los cobradores
	# bajaron a buscar la 131 y la ven desde ahí (a la vista de Torrico).
	_add_parked_van(Vector2(832, 252))

	# Cada calzada tiene su paso y una pareja de cebras en las dos aceras.
	for col in crossing_columns():
		var cw := add_crosswalk(col)
		_add_crossing_cebra(cw, Vector2(cw.position.x - 44, 236))
		_add_crossing_cebra(cw, Vector2(cw.position.x - 44, 400))
		var lower := Crosswalk.new()
		lower.position = Vector2(cw.position.x, 560)
		lower.half_width = TILE
		lower.half_height = 54
		add_ground_overlay(lower)
		crosswalks.append(lower)
		_add_crossing_cebra(lower, Vector2(lower.position.x - 44, 496))
		_add_crossing_cebra(lower, Vector2(lower.position.x - 44, 636))

	# Anticuchera con su brasero y humo (escondite)
	var brasero := Brasero.new()
	brasero.position = Vector2(980, 404)
	world.add_child(brasero)
	smoke = SmokeZone.new()
	smoke.position = brasero.position + Vector2(0, -6)
	smoke.radius = Vector2(54, 30)
	world.add_child(smoke)
	var anticuchera := add_scene_npc("res://scenes/entities/NPCAnticuchera.tscn", Vector2(1012, 410))
	anticuchera.set("speed", 0.0)
	var buy_anticucho_ob := func():
		if GameManager.can_afford_optional(6):
			GameManager.add_money(-6)
			GameManager.add_energy(50.0)
			GameManager.add_suspicion(-10.0)
			audio.play("coin")
			hud.toast("Anticucho caliente al carbón (+50 Energía, -10 Sospecha)", UIKit.GREEN)
			say([{"speaker": "ANTICUCHERA", "text": "¡Aquí tiene casero! Con su papita y maní picante. Quédese aquí al calor del humo un ratito."}])
		else:
			hud.toast("Cuesta 6 Bs. el anticucho.", UIKit.MUTED)
			say("ob_anticuchera")
	register(anticuchera, "Comprar anticucho al carbón (6 Bs.)", buy_anticucho_ob, Callable(), 48.0)

	# Lustrabotas del Obelisco (Cajón Tres)
	# Atiende en la isla del monumento, con su cajón apartado de la calzada.
	lustrabotas = add_scene_npc("res://scenes/entities/NPCLustrabotas.tscn", Vector2(1888, 448))
	lustrabotas.set("speed", 0.0)
	lustrabotas.set("wander_radius", 0.0)
	lustrabotas.set("dialogue_lines", ["¿Lustre, jefe?", "¡Lustre, lustre!", "Pomada negra y café."] as Array[String])
	register(lustrabotas, "Hablar con el Lustrabotas", _talk_lustrabotas)

	# 131 en la zona roja de la calzada inferior (mirando a la derecha hacia San Francisco/Pérez)
	setup_bus(340.0)
	register(torrico, "Hablar con Don Torrico", _talk_torrico)
	register(bus, func(): return "Subir a la 131" if step == Step.BOARD else "La 131", _try_board, Callable(), 44.0)

	# Policía de Tránsito: ronda la acera sur vigilando la parada de la 131
	police = add_street_npc("policia", "Policía de Tránsito", "policia_transito", Vector2(100, 656))
	police.walk_speed = 26.0
	police.stop_rows.assign([StreetNPC.ROW_TALK, 3])
	police.start_route([Vector2(100, 656), Vector2(380, 656)] as Array[Vector2], [4.0, 3.0] as Array[float])
	police.cone = VisionCone.new()
	police.cone.reach = 110.0
	police.cone.half_angle = 0.62
	police.cone.show_behind_parent = true
	police.add_child(police.cone)
	police.stop_started.connect(func(_i): police.look_at_point(bus_door + Vector2(randf_range(-80, 80), 0)))
	register(police, "Hablar con el policía", _talk_police)

	# Cobradores de Valdivia: empiezan junto a su vagoneta (frente a Torrico) y hacen la ronda
	# de cobranza: vagoneta → cruce → paseo central → anticuchera → cruce → oficinas.
	var route: Array[Vector2] = [
		Vector2(720, 236), Vector2(640, 238), Vector2(640, 400), Vector2(700, 432),
		Vector2(930, 432), Vector2(1100, 432), Vector2(1504, 400), Vector2(1504, 238),
		Vector2(920, 236),
	]
	var waits: Array[float] = [5.0, 0.0, 0.0, 4.0, 4.0, 4.0, 0.0, 0.0, 3.0]
	for i in 2:
		var c := add_street_npc("cobrador_%d" % i, "Cobrador de Valdivia", "cobrador", route[0] + Vector2(i * 20 - 10, i * 6))
		c.walk_speed = 30.0
		c.stop_rows.assign([StreetNPC.ROW_TALK, -1])
		var shifted: Array[Vector2] = []
		for p in route:
			shifted.append(p + Vector2(i * 20 - 10, i * 8 - 4))
		c.start_route(shifted, waits)
		c.cone = VisionCone.new()
		c.cone.reach = 96.0
		c.cone.half_angle = 0.54
		c.cone.show_behind_parent = true
		c.cone.tint = Color(0.62, 0.42, 0.78, 0.16)
		c.add_child(c.cone)
		cobradores.append(c)
	for c in cobradores:
		for other in cobradores:
			if other != c:
				c.cone.extra_exclusions.append(other.get_rid())
	listen_ring = ListenRing.new()
	listen_ring.inner = LISTEN_MIN
	listen_ring.outer = LISTEN_MAX
	world.add_child(listen_ring)

	# Tráfico continuo del centro, con PumaKatari y micros que tapan la vista al pasar
	add_traffic_lane(LANE_EAST_Y, -1, ["pumakatari", "taxi_blanco", "taxi_radio", "auto_gris", "vagoneta_plata", "minibus_celeste", "micro_azul", "taxi_blanco", "auto_beige"], Vector2(1.1, 2.0))
	add_traffic_lane(LANE_WEST_Y, -1, ["taxi_blanco", "auto_rojo", "minibus_verde", "pumakatari", "vagoneta_plata", "taxi_radio", "micro_rojo"], Vector2(1.2, 2.2))
	add_traffic_lane(540.0, 1, ["minibus_verde", "taxi_radio", "micro_azul", "auto_gris", "pumakatari"], Vector2(1.2, 2.2))
	add_traffic_lane(576.0, 1, ["minibus_celeste", "taxi_blanco", "auto_rojo", "micro_rojo"], Vector2(1.3, 2.3))
	setup_walkers([236.0, 414.0, 664.0] as Array[float], 18, 12)

	# El minibús ya viene lleno con los 14 pasajeros desde San Pedro (14/14)
	boarded = MAX_SEATS
	max_waiting = 0
	passenger_spots.clear()

	player.position = bus_door + Vector2(-25, 8)
	player.face(Vector2.RIGHT)
	camera.position = Vector2(0, -32)
	camera.reset_smoothing()
	_update_objective()

	var is_headless := DisplayServer.get_name() == "headless"
	var is_skip_splash := "--skip-splash" in OS.get_cmdline_args() or "--skip-splash" in OS.get_cmdline_user_args()
	if is_headless or is_skip_splash:
		_finish_intro_cutscene()
	else:
		_cutscene_active = true
		player.can_move = false
		player.visible = false
		torrico.visible = false
		call_deferred("_start_intro_cutscene")


func _open_bus_hood() -> void:
	if not is_instance_valid(bus):
		return
	var s: Sprite2D = bus.get_node_or_null("Sprite2D")
	if is_instance_valid(s):
		s.texture = load("res://assets/sprites/vehicles/v2/minibus_131_open.png")
		s.frame = 0

	if not is_instance_valid(steam_particles):
		steam_particles = CPUParticles2D.new()
		steam_particles.name = "VaporRadiador"
		steam_particles.amount = 14
		steam_particles.lifetime = 1.3
		steam_particles.preprocess = 0.4
		steam_particles.explosiveness = 0.05
		steam_particles.randomness = 0.35
		steam_particles.direction = Vector2(0.25, -1.0).normalized()
		steam_particles.spread = 24.0
		steam_particles.gravity = Vector2(3, -16)
		steam_particles.initial_velocity_min = 10.0
		steam_particles.initial_velocity_max = 20.0
		steam_particles.scale_amount_min = 2.0
		steam_particles.scale_amount_max = 4.0
		var grad := Gradient.new()
		grad.set_color(0, Color(0.95, 0.95, 1.0, 0.60))
		grad.set_color(1, Color(0.95, 0.95, 1.0, 0.0))
		steam_particles.color_ramp = grad
		steam_particles.position = Vector2(58, -32)
		steam_particles.z_index = 2
		bus.add_child(steam_particles)


func _close_bus_hood() -> void:
	if is_instance_valid(steam_particles):
		steam_particles.emitting = false
		steam_particles.queue_free()
	if is_instance_valid(bus):
		var s: Sprite2D = bus.get_node_or_null("Sprite2D")
		if is_instance_valid(s):
			s.texture = load("res://assets/sprites/vehicles/v2/minibus_131.png")
			s.frame = 0


func _start_torrico_inspecting() -> void:
	if not is_instance_valid(torrico):
		return
	torrico.set_facing(CharacterNPC.Facing.SIDE, true)


func _start_intro_cutscene() -> void:
	if not _cutscene_active or not is_instance_valid(player) or not is_instance_valid(bus):
		_finish_intro_cutscene()
		return

	player.can_move = false
	player.visible = false
	if is_instance_valid(torrico):
		torrico.visible = false

	var bus_target_x := 340.0
	var bus_target_y := 626.0

	# Empezar con el sprite cerrado del minibús
	var s: Sprite2D = bus.get_node_or_null("Sprite2D")
	if is_instance_valid(s):
		s.texture = load("res://assets/sprites/vehicles/v2/minibus_131.png")
		s.frame = 0

	# 1. El minibús entra por su carril vehicular (Y=576) desde fuera de la pantalla
	bus.position = Vector2(-180.0, 576.0)

	camera.position = Vector2(0, -32)
	camera.reset_smoothing()

	_intro_tween = create_tween()

	# Tramo A: Avanza derecho por su carril de tráfico de la avenida hasta X=200 como un auto normal
	var dur1 := 1.7
	_intro_tween.tween_property(bus, "position:x", 200.0, dur1).set_trans(Tween.TRANS_LINEAR)
	if is_instance_valid(s):
		_intro_tween.parallel().tween_method(func(t: float): s.frame = int(t * 18.0) % 2, 0.0, 1.0, dur1)

	# Tramo B: Desacelera y se orilla suavemente hacia la parada (X: 200 -> 340, Y: 576 -> 626)
	var dur2 := 1.6
	_intro_tween.tween_property(bus, "position:x", bus_target_x, dur2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_intro_tween.parallel().tween_property(bus, "position:y", bus_target_y, dur2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if is_instance_valid(s):
		_intro_tween.parallel().tween_method(func(t: float): s.frame = int(pow(1.0 - t, 0.6) * 12.0) % 2, 0.0, 1.0, dur2)

	# 2. "La 131 frena, da un tirón con el radiador hirviendo y se apaga"
	_intro_tween.tween_callback(func():
		audio.play("bus")
		if is_instance_valid(s):
			s.frame = 0
	)
	_intro_tween.tween_property(bus, "position:y", bus_target_y - 2.0, 0.08)
	_intro_tween.tween_property(bus, "position:y", bus_target_y + 1.5, 0.08)
	_intro_tween.tween_property(bus, "position:y", bus_target_y, 0.08)
	_intro_tween.tween_interval(0.3)

	# 3. Apertura de capó: se levanta la tapa frontal del motor y sale vapor
	_intro_tween.tween_callback(func():
		_open_bus_hood()
		audio.play("clink")
	)
	_intro_tween.tween_interval(0.3)

	# 4. Don Torrico baja por la puerta del conductor y va al frente a revisar el motor
	_intro_tween.tween_callback(func():
		if is_instance_valid(torrico):
			torrico.visible = true
			torrico.position = Vector2(bus_target_x - 12.0, 642.0)
			torrico.set_facing(CharacterNPC.Facing.SIDE, false) # caminando a la derecha
	)
	var dur_walk := 0.65
	_intro_tween.tween_property(torrico, "position", Vector2(414.0, 640.0), dur_walk)
	_intro_tween.tween_callback(func():
		if is_instance_valid(torrico):
			torrico.set_facing(CharacterNPC.Facing.SIDE, true) # gira a la izquierda mirando al radiador
			_start_torrico_inspecting()
	)
	_intro_tween.tween_interval(0.25)

	# 5. Samuel sale por la puerta lateral deslizante del minibús hacia la acera
	_intro_tween.tween_callback(func():
		if is_instance_valid(player):
			player.visible = true
			player.position = bus_door + Vector2(-12, 4)
			player.face(Vector2.RIGHT)
	)
	_intro_tween.tween_property(player, "position", bus_door + Vector2(-25, 8), 0.28)
	_intro_tween.tween_interval(0.15)

	# 6. Termina la cinemática e inicia el diálogo explicativo con Don Torrico
	_intro_tween.tween_callback(func():
		_finish_intro_cutscene()
	)


func _skip_intro_cutscene() -> void:
	if not _cutscene_active:
		return
	if is_instance_valid(_intro_tween) and _intro_tween.is_valid():
		_intro_tween.kill()
	_finish_intro_cutscene()


func _finish_intro_cutscene() -> void:
	_cutscene_active = false
	if is_instance_valid(bus):
		bus.position = Vector2(340.0, 626.0)
		_open_bus_hood()
	if is_instance_valid(torrico):
		torrico.visible = true
		torrico.position = Vector2(414.0, 640.0)
		torrico.set_facing(CharacterNPC.Facing.SIDE, true)
		if is_instance_valid(torrico.sprite):
			torrico.sprite.rotation_degrees = 0.0
	if is_instance_valid(player):
		player.visible = true
		player.position = bus_door + Vector2(-25, 8)
		player.face(Vector2.RIGHT)
		player.can_move = false
		camera.position = Vector2(0, -32)
		camera.reset_smoothing()
	say("ob_intro", func(): clock_running = true)


func _unhandled_input(event: InputEvent) -> void:
	if _cutscene_active:
		if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.pressed):
			get_viewport().set_input_as_handled()
			_skip_intro_cutscene()
			return
	super._unhandled_input(event)


func setup_bus(x: float) -> void:
	var at := Vector2(x, 626.0)
	bus = StaticBody2D.new()
	bus.name = "Minibus131"
	var tex: Texture2D = load("res://assets/sprites/vehicles/v2/minibus_131.png")
	var half := tex.get_width() / 4.0
	bus.set_meta("half_length", half)
	var s := Sprite2D.new()
	s.name = "Sprite2D"
	s.texture = tex
	s.hframes = 2
	s.offset = Vector2(0, -tex.get_height() / 2.0 + 1.0)
	bus.add_child(s)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(half * 2.0 - 10.0, 10)
	shape.shape = rect
	shape.position = Vector2(0, -6)
	bus.add_child(shape)

	var is_headless := DisplayServer.get_name() == "headless"
	var is_skip_splash := "--skip-splash" in OS.get_cmdline_args() or "--skip-splash" in OS.get_cmdline_user_args()
	if is_headless or is_skip_splash:
		bus.position = at
	else:
		bus.position = Vector2(-180.0, 576.0)

	world.add_child(bus)
	bus_door = at + Vector2(16, 22)

	torrico = add_street_npc("torrico", "Don Torrico", "torrico", at + Vector2(74, 14))
	torrico.set_facing(CharacterNPC.Facing.SIDE, true)
	if not is_headless and not is_skip_splash:
		torrico.visible = false
	route_bubble = SpeechBubble.new()
	route_bubble.text = "¡Paciencia, vecinos, ya casi arranca!"
	route_bubble.position = Vector2(0, -50)
	route_bubble.hide()
	player.add_child(route_bubble)

	passenger_bubble = SpeechBubble.new()
	passenger_bubble.position = Vector2(0, -42)
	passenger_bubble.hide()
	bus.add_child(passenger_bubble)


func _add_crossing_cebra(crossing: Crosswalk, at: Vector2) -> void:
	var zebra := add_scene_npc("res://scenes/entities/NPCCebraVial.tscn", at) as NPCCebraVial
	zebra.speed = 0.0
	zebra.wander_radius = 0.0
	zebra.calm_amount = 4.0
	zebra.crosswalk = crossing
	cebras.append(zebra)
	register(zebra, "Pedir paso a la Cebra", func():
		zebra.call_for_crossing()
		audio.play("whistle"))


func spawn_passenger(spot: Vector2, from_edge := true) -> StreetNPC:
	var passenger := super.spawn_passenger(spot, false)
	if from_edge:
		passenger.position = Vector2(-24, 660)
		passenger.set_meta("waiting", false)
		passenger.set_meta("walking_in", true)
		passenger.go_to(spot)
	return passenger


func is_on_road(point: Vector2) -> bool:
	return super.is_on_road(point) or (point.y > LOWER_ROAD_TOP + 4 and point.y < LOWER_ROAD_BOTTOM - 2)


func _on_vehicle_hit(vehicle: TrafficVehicle) -> void:
	if vehicle.position.y < LOWER_ROAD_TOP:
		super._on_vehicle_hit(vehicle)
		return
	if finished or not is_instance_valid(player) or is_busy():
		return
	var safe_y := 496.0 if player.position.y < 560.0 else 644.0
	player.stumble(0.8)
	var push := create_tween()
	push.tween_property(player, "position:y", safe_y, 0.22)
	audio.play("horn")
	hud.toast("¡Cuidado! Pide paso a la Cebra.", UIKit.RED)
	if not on_any_crosswalk(player.position):
		on_reckless_crossing()


func _add_parked_van(at: Vector2) -> void:
	var van := StaticBody2D.new()
	van.position = at
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/sprites/vehicles/v2/vagoneta_valdivia_izq.png")
	sprite.hframes = 2
	sprite.offset = Vector2(0, -sprite.texture.get_height() / 2.0 + 1.0)
	van.add_child(sprite)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(110, 8)
	shape.shape = rect
	shape.position = Vector2(0, -4)
	van.add_child(shape)
	world.add_child(van)


# --- Interacciones ---------------------------------------------------------------

func _talk_torrico() -> void:
	if is_instance_valid(torrico) and is_instance_valid(torrico.sprite):
		torrico.sprite.rotation_degrees = 0.0
	match step:
		Step.LISTEN:
			say("ob_torrico_antes")
		Step.TALK_TORRICO:
			say("ob_torrico_choco", func():
				if GameManager.money_bs < 10:
					say("ob_torrico_presta", func():
						GameManager.add_money(10 - GameManager.money_bs)
						audio.play("coin")
						_after_torrico())
				else:
					_after_torrico())
		Step.FIND_LUSTRABOTAS:
			say("ob_torrico_espera_lustra")
		Step.BOARD:
			_try_board()


func _after_torrico() -> void:
	step = Step.FIND_LUSTRABOTAS
	_update_objective()


func _talk_lustrabotas() -> void:
	lustrabotas.call("interact_with_player", player)
	if step != Step.FIND_LUSTRABOTAS:
		if paid_lustrabotas:
			say("ob_lustrabotas_ya")
		else:
			say("ob_lustrabotas_saludo")
		return
	choose("Lustrabotas", ["Pagarle 10 Bs. por el dato de El Choco", "Ahora no"] as Array[String], func(i: int):
		if i != 0:
			return
		if not GameManager.spend_money(10):
			hud.toast("No te alcanza: pídele a Torrico.", UIKit.RED)
			return
		audio.play("coin")
		paid_lustrabotas = true
		say("ob_lustrabotas_dato", func():
			GameManager.grant_choco_profile()
			hud.toast("Libreta: contacto + seña de El Choco", UIKit.GREEN)
			audio.play("stamp")
			step = Step.BOARD
			_update_objective()))


func _try_board() -> void:
	if _boarding or step != Step.BOARD:
		if not _boarding:
			hud.toast("Todavía no: Torrico espera noticias.", UIKit.MUTED)
		return
	_boarding = true
	clock_running = false
	say("ob_subir", func():
		_close_bus_hood()
		if is_instance_valid(torrico):
			torrico.visible = false
		audio.play("clink")
		audio.play("bus")
		complete_stage())


func _talk_police() -> void:
	police.look_at_point(player.position)
	if police_distracted:
		say("ob_policia_distraido")
		return

	police_distract_count += 1
	var key := "ob_policia_pelea" if police_distract_count % 2 == 1 else "ob_policia_pelea_2"
	say(key, func():
		_distract_police())


func _distract_police() -> void:
	police_distracted = true
	police_distract_timer = 10.0
	police.hold(0.0)
	police.cone.reach = 0.0
	police.cone.alerted = false
	police.go_to(Vector2(-80, 656), 85.0)
	tolerance = minf(TOLERANCE_MAX, tolerance + 35.0)
	audio.play("whistle")
	hud.toast("¡Policía distraído! +35 s de tolerancia", UIKit.GREEN)


func _tick_police_distraction(delta: float) -> void:
	if not police_distracted:
		return
	police_distract_timer -= delta
	if police_distract_timer <= 0.0:
		police_distracted = false
		police.position.x = minf(police.position.x, -30.0)
		police.walk_speed = 28.0
		police.start_route([Vector2(100, 656), Vector2(380, 656)] as Array[Vector2], [4.0, 3.0] as Array[float])
		police.cone.reach = 110.0
		police.say("¡Falsa alarma! No había nada.", 2.4)
		hud.toast("El policía volvió a su puesto.", UIKit.MUTED)


func _tick_passenger_complaints(delta: float) -> void:
	if not clock_running or step != Step.LISTEN:
		if is_instance_valid(passenger_bubble) and passenger_bubble.visible:
			passenger_bubble.hide()
		return
	_passenger_complaint_timer -= delta
	if _passenger_complaint_timer <= 0.0:
		_passenger_complaint_timer = randf_range(4.0, 6.5)
		_show_passenger_complaint()


func _show_passenger_complaint() -> void:
	if not is_instance_valid(passenger_bubble):
		return
	var text: String
	if tolerance < 20.0:
		text = [
			"¡Esto ya es el colmo, bájennos a todos!",
			"¡Llamen al policía de tránsito pues!",
			"¡Devuélvanos los 3 pesos del pasaje!",
			"¡Señor chofer, voy a perder mi trabajo!"
		].pick_random()
	else:
		text = [
			"¡Apure maestrito, voy a llegar tarde!",
			"¡Siempre lo mismo con esta máquina!",
			"¡Tengo que marcar tarjeta en la oficina!",
			"¡Nos van a multar, don, muévase pues!",
			"¡Qué calor hace aquí adentro!",
			"¡Si no arranca me bajo y tomo otro micro!",
			"¡Chofer, la hora! ¡Tengo trámite en Correos!",
			"¡Meta chapa, maestrito, no se duerma!"
		].pick_random()
	passenger_bubble.text = text
	passenger_bubble.position = Vector2(randf_range(-36, 24), -40)
	passenger_bubble.show()
	get_tree().create_timer(2.4, false).timeout.connect(func():
		if is_instance_valid(passenger_bubble):
			passenger_bubble.hide()
	)


func _tick_torrico_inspection(delta: float) -> void:
	if not is_instance_valid(torrico) or step == Step.BOARD:
		return
	if is_instance_valid(dialogue) and dialogue.active:
		if is_instance_valid(torrico.sprite):
			torrico.sprite.rotation_degrees = 0.0
		return
	_torrico_inspect_timer += delta
	if _torrico_inspect_timer >= 3.2:
		_torrico_inspect_timer = 0.0
		if is_instance_valid(torrico.sprite):
			var tw := create_tween()
			tw.tween_property(torrico.sprite, "rotation_degrees", -7.0, 0.45).set_trans(Tween.TRANS_SINE)
			tw.tween_interval(1.2)
			tw.tween_property(torrico.sprite, "rotation_degrees", 0.0, 0.45).set_trans(Tween.TRANS_SINE)


func on_secondary_action() -> bool:
	if voice_cooldown > 0.0:
		return false
	voice_cooldown = VOICE_COOLDOWN
	_voice_bubble_time = 2.0
	audio.play("voice")
	if near_bus(player.position):
		cover_time = COVER_TIME
		tolerance = minf(TOLERANCE_MAX, tolerance + 2.0)
		route_bubble.text = [
			"¡Paciencia, vecinos, ya casi arranca!",
			"¡Un minutito, ya revisamos el capot!",
			"¡Tranquilos, no se bajen que ya salimos!"
		].pick_random()
		route_bubble.show()
		return true
	route_bubble.text = "¡Al Obelisco, Pérez!"
	route_bubble.show()
	return true


func on_passenger_boarded() -> void:
	if clock_running:
		tolerance = minf(TOLERANCE_MAX, tolerance + TOLERANCE_PER_PASSENGER)
		hud.toast("+%d s de tolerancia" % int(TOLERANCE_PER_PASSENGER), UIKit.GREEN)


func _update_objective() -> void:
	match step:
		Step.LISTEN:
			set_objective("Cruza a la acera norte y sigue a los cobradores. Si te falta tiempo, distrae al policía.")
			if not cobradores.is_empty():
				set_guide(cobradores[0], "Cobradores")
		Step.TALK_TORRICO:
			set_objective("Vuelve a la 131 y cuéntale a Don Torrico lo que escuchaste.")
			set_guide(torrico, "Don Torrico")
		Step.FIND_LUSTRABOTAS:
			set_objective("Busca al Lustrabotas: anda en la plaza, al pie del Obelisco.")
			set_guide(lustrabotas, "Lustrabotas")
		Step.BOARD:
			set_objective("Sube a la 131 antes de que los pasajeros pierdan la paciencia.")
			set_guide(bus, "Subir a la 131")


# --- Lógica por frame --------------------------------------------------------------

func level_process(delta: float) -> void:
	tick_martes(delta)
	_tick_clock(delta)
	_tick_police(delta)
	_tick_police_distraction(delta)
	_tick_passenger_complaints(delta)
	_tick_cobradores(delta)
	_tick_cobrador_crossings(delta)
	_tick_torrico_inspection(delta)
	var listening := step == Step.LISTEN
	listen_ring.visible = listening
	if listening:
		hud.set_meter("intel", "ESCUCHA", intel, 100.0, Color("8fb7d6"))
	elif hud.meters.has("intel"):
		hud.remove_meter("intel")
	var where := ""
	if smoke.covers(player.position):
		where = "   EN EL HUMO"
	hud.set_status("E · hablar   Espacio · calmar pasajeros   Shift · correr   Esc · libreta     " + cover_status() + where)


func _tick_clock(delta: float) -> void:
	if not clock_running:
		return
	tolerance = maxf(0.0, tolerance - delta)
	var color := Color("8fc27a") if tolerance > 25.0 else (Color("e0b85a") if tolerance > 10.0 else Color("d76a52"))
	hud.set_meter("tolerancia", "TOLERANCIA %02d" % int(ceil(tolerance)), tolerance, TOLERANCE_MAX, color)
	if tolerance <= 10.0 and int(tolerance * 2.0) % 4 == 0:
		torrico.say("¡No arranca! ¡Apúrate, hijo!", 1.0)
	if tolerance <= 0.0:
		fail("Los pasajeros se amotinaron y el policía obligó a Torrico a retirar la 131. Sin minibús, no hay fachada.")


func _hidden(point: Vector2) -> bool:
	return smoke.covers(point)


func _tick_police(delta: float) -> void:
	if police_distracted:
		return
	var seen := police.cone.sees(player) and not has_cover() and not _hidden(player.position)
	# Solo es sospechoso si merodea cerca de la parada sin trabajar.
	if seen and near_bus(player.position, COVER_RADIUS):
		GameManager.add_suspicion(POLICE_RATE * delta)
		police.cone.alerted = true
		if randf() < delta * 0.8:
			police.say("¿Y usted qué hace?", 1.6)
	else:
		police.cone.alerted = false
		GameManager.add_suspicion(-3.0 * delta)
		GameManager.add_suspicion(-3.0 * delta)


func _tick_cobradores(delta: float) -> void:
	var lead := cobradores[0]
	listen_ring.position = (cobradores[0].position + cobradores[1].position) / 2.0
	if step != Step.LISTEN:
		for c in cobradores:
			c.cone.alerted = false
		return
	# Chequeo de espalda cada 6–8 s, con aviso "¡?" un segundo antes.
	if back_warning > 0.0:
		back_warning -= delta
		if back_warning <= 0.0:
			for c in cobradores:
				c.check_back(2.5)
	elif lead.looking_back <= 0.0:
		back_check_timer -= delta
		if back_check_timer <= 0.0:
			back_check_timer = randf_range(6.0, 8.0)
			back_warning = 1.0
			for c in cobradores:
				c.say("¡?", 1.0)
	var hidden := _hidden(player.position)
	var seen := false
	var nearest := INF
	for c in cobradores:
		nearest = minf(nearest, c.position.distance_to(player.position))
		var looking := c.looking_back > 0.0
		var sees := c.cone.sees(player) and not hidden and not (looking and has_cover())
		c.cone.alerted = sees
		if sees:
			seen = true
			GameManager.add_suspicion((BACK_RATE if looking else FRONT_RATE) * delta)
	if seen and randf() < delta:
		cobradores[1].say("¿Y ese voceador?", 1.8)
	# Demasiado cerca: se dan cuenta aunque no miren
	if nearest < LISTEN_MIN and not hidden:
		GameManager.add_suspicion(TOO_CLOSE_RATE * delta)
		if not _close_warned:
			_close_warned = true
			cobradores[0].say("¿Y tú qué miras?", 1.6)
	elif nearest > LISTEN_MIN + 20.0:
		_close_warned = false
	var in_ring := nearest >= LISTEN_MIN and nearest <= LISTEN_MAX
	listen_ring.active = in_ring and not seen
	listen_ring.queue_redraw()
	if in_ring and not seen:
		intel = minf(100.0, intel + LISTEN_RATE * delta)
		_check_snippets()


func _check_snippets() -> void:
	while snippet_index < SNIPPETS.size() and intel >= SNIPPETS[snippet_index][0]:
		var speaker := cobradores[snippet_index % 2]
		speaker.say("...", 2.4)
		hud.subtitle("COBRADOR DE VALDIVIA (escuchas)", SNIPPETS[snippet_index][1])
		audio.play("blip")
		snippet_index += 1
	if intel >= 100.0 and step == Step.LISTEN:
		step = Step.TALK_TORRICO
		listen_ring.hide()
		say("ob_intel_completa", func():
			GameManager.grant_cobradores_intel()
			hud.toast("Libreta: Pura Pura y el Contador", UIKit.GREEN)
			audio.play("stamp")
			_update_objective())


func caught_reason() -> String:
	if step == Step.LISTEN:
		return "Los cobradores de Valdivia se dieron cuenta de que los seguías. Uno ya marcaba a la oficina."
	return "El policía de tránsito te vio rondando la parada sin trabajar y te pidió documentos."


## Los cobradores esperan en el bordillo hasta que la Cebra detenga el tráfico.
func _tick_cobrador_crossings(delta: float) -> void:
	for c in cobradores:
		if not is_instance_valid(c) or not c.visible:
			continue

		var cw := _find_nearest_crosswalk(c.position.x)

		# Si ya está sobre la calzada, sigue avanzando y mantiene la cebra activa
		if is_on_road(c.position):
			c.paused_for_crosswalk = false
			if cw != null and cw.covers(c.position):
				cw.activate(1.5)
			continue

		var wants_cross := false
		var at_curb := false
		var heading_south := false

		if c.position.y < ROAD_TOP and c.target.y > ROAD_BOTTOM:
			wants_cross = true
			heading_south = true
			if c.position.y >= ROAD_TOP - 18.0:
				at_curb = true
		elif c.position.y > ROAD_BOTTOM and c.target.y < ROAD_TOP:
			wants_cross = true
			heading_south = false
			if c.position.y <= ROAD_BOTTOM + 18.0:
				at_curb = true

		if not wants_cross:
			c.paused_for_crosswalk = false
			continue

		if at_curb:
			if cw != null and cw.is_active():
				c.paused_for_crosswalk = false
				c.set_meta("curb_wait", 0.0)
			else:
				c.paused_for_crosswalk = true
				if heading_south:
					c.position.y = minf(c.position.y, ROAD_TOP - 16.0)
					c.set_facing(CharacterNPC.Facing.DOWN)
				else:
					c.position.y = maxf(c.position.y, ROAD_BOTTOM + 16.0)
					c.set_facing(CharacterNPC.Facing.UP)
				var wait: float = c.get_meta("curb_wait", 0.0) + delta
				c.set_meta("curb_wait", wait)
				if wait >= 0.8:
					_request_cebra_cross(cw)
		else:
			c.paused_for_crosswalk = false


func _find_nearest_crosswalk(x: float) -> Crosswalk:
	var best: Crosswalk = null
	var best_d := 99999.0
	for cw in crosswalks:
		var d := absf(x - cw.position.x)
		if d < best_d:
			best_d = d
			best = cw
	return best


func _request_cebra_cross(cw: Crosswalk) -> void:
	if cw == null or cw.is_active():
		return
	for z in cebras:
		if z.crosswalk == cw:
			z.call_for_crossing()
			audio.play("whistle")
			hud.toast("¡La Cebra da paso!", UIKit.GREEN)
			break


# --- Dibujos auxiliares -------------------------------------------------------------

class RedZone extends Node2D:
	var length := 200.0

	func _draw() -> void:
		draw_rect(Rect2(0, -3, length, 3), Color("c8443a"))
		draw_rect(Rect2(0, -1, length, 1), Color("8e2a24"))
		for x in range(0, int(length), 24):
			draw_rect(Rect2(x + 4, 4, 12, 2), Color(0.85, 0.3, 0.25, 0.45))


class ListenRing extends Node2D:
	var inner := 55.0
	var outer := 135.0
	var active := false

	func _ready() -> void:
		z_index = -1

	func _draw() -> void:
		var color := Color(0.56, 0.86, 0.62, 0.5) if active else Color(0.62, 0.72, 0.86, 0.32)
		_dashed(outer, color)
		_dashed(inner, Color(0.9, 0.45, 0.4, 0.35))

	func _dashed(r: float, color: Color) -> void:
		var steps := 48
		for i in steps:
			if i % 2 == 1:
				continue
			var a0 := TAU * i / steps
			var a1 := TAU * (i + 1) / steps
			draw_line(Vector2(cos(a0) * r, sin(a0) * r * 0.55), Vector2(cos(a1) * r, sin(a1) * r * 0.55), color, 1.0)


class Brasero extends StaticBody2D:
	var _t := 0.0

	func _ready() -> void:
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(22, 8)
		shape.shape = rect
		shape.position = Vector2(0, -4)
		add_child(shape)

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		# Patas
		draw_rect(Rect2(-10, -6, 2, 6), Color("2a2622"))
		draw_rect(Rect2(8, -6, 2, 6), Color("2a2622"))
		# Cubeta de lata
		draw_rect(Rect2(-12, -14, 24, 8), Color("3e3a36"))
		draw_rect(Rect2(-12, -14, 24, 2), Color("6a645c"))
		# Brasas que titilan
		for i in 5:
			var glow := 0.6 + 0.4 * sin(_t * 7.0 + i * 1.7)
			draw_rect(Rect2(-10 + i * 4, -16, 3, 2), Color(1.0, 0.45 * glow + 0.2, 0.12, 1.0))
		# Palitos de anticucho
		for i in 3:
			draw_line(Vector2(-8 + i * 6, -17), Vector2(-2 + i * 6, -21), Color("b89060"), 1.0)
			draw_rect(Rect2(-6 + i * 6, -20, 3, 2), Color("7a3424"))



