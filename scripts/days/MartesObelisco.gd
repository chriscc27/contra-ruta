extends MartesBase
## MARTES · Mediodía en el Obelisco. Núcleo del día:
## - Torrico para la 131 en zona roja: Reloj de Tolerancia (75 s, +8 s por pasajero).
## - Policía de Tránsito vigila la parada: merodear sin vocear sube la sospecha (22/s).
## - Rastreo de los 2 cobradores de Valdivia: barra de ESCUCHA (55–135 px), chequeo de
##   espalda cada 6–8 s (aviso "¡?" 1 s antes). Escondites: humo de la anticuchera,
##   vehículos que tapan la vista y la gente subiendo a la 131.
## - Torrico recuerda a El Choco → el Lustrabotas vende el dato (10 Bs.) y la seña.

const TOLERANCE_START := 75.0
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
var back_check_timer := 7.0
var back_warning := 0.0
var listen_ring: Node2D
var smoke: SmokeZone
var lustrabotas: CharacterBody2D
var paid_lustrabotas := false
var _seen_by := ""
var _close_warned := false


func _init() -> void:
	world_width = 1600
	stage_title = "MARTES  ·  OBELISCO  ·  11:40"
	dialogue_file = "res://data/dialogues/martes.json"


func crossing_columns() -> Array[int]:
	return [19, 36]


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
	# --- Acera norte: el centro moderno de la 16 de Julio ---
	add_facade("edificio_oficinas", 128)
	add_facade("casa_cambio", 336)
	add_facade("banco", 544)
	add_facade("hotel", 768)
	add_prop("res://scenes/props/CineObelisco.tscn", Vector2(1024, 192))
	var torre := add_facade("edificio_oficinas", 1312)
	torre.modulate = Color("d8d2c8")
	add_facade("casa_cambio", 1520)
	for x in [64, 448, 912, 1184, 1424]:
		add_prop("res://scenes/props/Poste.tscn", Vector2(x, 226))
	add_city_prop("telefono", Vector2(240, 230), Vector2(18, 6))
	add_city_prop("puesto_periodicos", Vector2(640, 236), Vector2(40, 8))
	# Cambistas con su calculadora en la vereda
	for at in [Vector2(300, 240), Vector2(1392, 238)]:
		var cambista := add_street_npc("cambista_%d" % int(at.x), "Cambista", "cambista", at)
		cambista.hold(0.0, StreetNPC.ROW_TALK, 3.0)
		register(cambista, "Hablar con el cambista", func(): say([{"speaker": "CAMBISTA", "text": "¡Cambio, dólar, cambio! ¿Compra o vende, joven? Aquí el billete se cuenta delante de usted."}]))
	# --- Plaza sur: el Obelisco al centro, losetas, bancas y puestos del centro ---
	add_city_prop("obelisco_grande", Vector2(800, 568), Vector2(80, 14))
	for at in [Vector2(720, 572), Vector2(880, 572)]:
		add_city_prop("jardinera_flores", at, Vector2(56, 10))
	for at in [Vector2(640, 472), Vector2(1056, 456), Vector2(1472, 456), Vector2(1280, 568)]:
		add_bench(at)
	for at in [Vector2(1408, 552), Vector2(1568, 560), Vector2(64, 560), Vector2(560, 572)]:
		add_prop("res://scenes/props/Arbol.tscn", at)
	add_city_prop("jardinera_flores", Vector2(1376, 504), Vector2(56, 10))
	add_prop("res://scenes/props/PuestoApi.tscn", Vector2(1216, 420))
	add_prop("res://scenes/props/Basurero.tscn", Vector2(640, 416))
	add_city_prop("carrito_salchipapas", Vector2(480, 496), Vector2(44, 6))
	add_city_prop("puesto_periodicos", Vector2(1136, 472), Vector2(40, 8))
	add_city_prop("senal_parada", Vector2(432, 404), Vector2(4, 4))
	for x in [176, 864, 1328]:
		add_city_prop("farol", Vector2(x, 412), Vector2(4, 4))
	for at in [Vector2(160, 456), Vector2(192, 456)]:
		add_prop("res://scenes/props/Caja.tscn", at)
	var salchi := add_street_npc("salchipapera", "Salchipapera", "senora", Vector2(480, 508))
	salchi.set_facing(CharacterNPC.Facing.DOWN)
	register(salchi, "Hablar con la salchipapera", func(): say([{"speaker": "SALCHIPAPERA", "text": "¡Salchipapa con harta mayonesa! Los de las oficinas bajan a las doce y se acaba todo."}]))

	# Zona roja (parada prohibida) pintada en el bordillo sur
	var red := RedZone.new()
	red.position = Vector2(192, ROAD_BOTTOM + 30)
	red.length = 224.0
	add_ground_overlay(red)

	# Vagoneta negra de Valdivia estacionada frente a la parada: los cobradores
	# bajaron a buscar la 131 y la ven desde ahí (a la vista de Torrico).
	_add_parked_van(Vector2(580, 252))

	# Cebras en los dos pasos
	for col in crossing_columns():
		var cw := add_crosswalk(col)
		var z := add_scene_npc("res://scenes/entities/NPCCebraVial.tscn", Vector2(cw.position.x - 44, SOUTH_WALK_Y + 4)) as NPCCebraVial
		z.wander_radius = 16.0
		z.calm_amount = 4.0
		z.crosswalk = cw
		register(z, "Pedir paso a la Cebra", func():
			z.call_for_crossing()
			audio.play("whistle"))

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
	register(anticuchera, "Hablar con la anticuchera", func(): say("ob_anticuchera"))

	# Lustrabotas del Obelisco (Cajón Tres)
	# Camina buscando clientes alrededor del Obelisco, con su cajón.
	lustrabotas = add_scene_npc("res://scenes/entities/NPCLustrabotas.tscn", Vector2(700, 500))
	lustrabotas.set("speed", 26.0)
	lustrabotas.set("wander_radius", 64.0)
	lustrabotas.set("dialogue_lines", ["¿Lustre, jefe?", "¡Lustre, lustre!", "Pomada negra y café."] as Array[String])
	var cajon := Label.new()
	cajon.text = "3"
	cajon.position = Vector2(-20, -18)
	cajon.add_theme_font_size_override("font_size", 16)
	cajon.add_theme_color_override("font_color", Color("f0d9a0"))
	cajon.add_theme_color_override("font_outline_color", Color("2a1c12"))
	cajon.add_theme_constant_override("outline_size", 3)
	lustrabotas.add_child(cajon)
	register(lustrabotas, "Hablar con el Lustrabotas", _talk_lustrabotas)

	# 131 en la zona roja
	setup_bus(300.0)
	register(torrico, "Hablar con Don Torrico", _talk_torrico)
	register(bus, func(): return "Subir a la 131" if step == Step.BOARD else "La 131", _try_board, Callable(), 44.0)

	# Policía de Tránsito: ronda la acera de la parada mirando a la 131
	police = add_street_npc("policia", "Policía de Tránsito", "policia_transito", Vector2(500, 404))
	police.walk_speed = 26.0
	police.stop_rows.assign([StreetNPC.ROW_TALK, 3])
	police.start_route([Vector2(520, 404), Vector2(170, 410)] as Array[Vector2], [3.0, 3.0] as Array[float])
	police.cone = VisionCone.new()
	police.cone.reach = 110.0
	police.cone.half_angle = 0.62
	police.cone.show_behind_parent = true
	police.add_child(police.cone)
	police.stop_started.connect(func(_i): police.look_at_point(bus_door + Vector2(randf_range(-80, 80), 0)))
	register(police, "Hablar con el policía", func(): say("ob_policia"))

	# Cobradores de Valdivia: empiezan junto a su vagoneta (frente a Torrico) y hacen la ronda
	# de cobranza: vagoneta → cruzan → pie del Obelisco → anticuchera → diarios → cruzan → cine.
	var route: Array[Vector2] = [
		Vector2(500, 236), Vector2(640, 238), Vector2(640, 400), Vector2(700, 448),
		Vector2(930, 436), Vector2(1100, 444), Vector2(1184, 400), Vector2(1184, 238),
		Vector2(920, 236),
	]
	var waits: Array[float] = [5.0, 0.0, 0.0, 4.0, 4.0, 4.0, 0.0, 0.0, 3.0]
	for i in 2:
		var c := add_street_npc("cobrador_%d" % i, "Cobrador de Valdivia", "cobrador", route[0] + Vector2(i * 20 - 10, i * 6))
		c.walk_speed = 30.0
		c.stop_rows.assign([StreetNPC.ROW_TALK, 3])
		var shifted: Array[Vector2] = []
		for p in route:
			shifted.append(p + Vector2(i * 20 - 10, i * 8 - 4))
		c.start_route(shifted, waits)
		c.cone = VisionCone.new()
		c.cone.reach = 84.0
		c.cone.half_angle = 0.5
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
	add_traffic_lane(LANE_EAST_Y, 1, ["pumakatari", "taxi_blanco", "taxi_radio", "auto_gris", "vagoneta_plata", "minibus_celeste", "micro_azul", "taxi_blanco", "auto_beige"], Vector2(1.1, 2.0))
	add_traffic_lane(LANE_WEST_Y, -1, ["taxi_blanco", "auto_rojo", "minibus_verde", "pumakatari", "vagoneta_plata", "taxi_radio", "micro_rojo"], Vector2(1.2, 2.2))
	setup_walkers([NORTH_WALK_Y + 4.0, SOUTH_WALK_Y + 28.0, SOUTH_WALK_Y + 42.0] as Array[float], 12, 8)

	passenger_spots.assign([Vector2(220, 402), Vector2(262, 412), Vector2(330, 404), Vector2(382, 412), Vector2(430, 402), Vector2(180, 410), Vector2(470, 408)])
	for i in 3:
		spawn_passenger(passenger_spots[i], false)
	max_waiting = 5
	spawn_interval = 2.6

	player.position = bus_door + Vector2(-30, 8)
	player.face(Vector2.RIGHT)
	_update_objective()
	say("ob_intro", func(): clock_running = true)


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
	choose("Lustrabotas · Cajón Tres", ["Pagarle 10 Bs. por el dato de El Choco", "Ahora no"] as Array[String], func(i: int):
		if i != 0:
			return
		if not GameManager.spend_money(10):
			hud.toast("No te alcanza: pídele a Torrico.", UIKit.RED)
			return
		audio.play("coin")
		paid_lustrabotas = true
		say("ob_lustrabotas_dato", func():
			GameManager.grant_choco_profile()
			hud.toast("Libreta: rasgos de El Choco + seña", UIKit.GREEN)
			audio.play("stamp")
			step = Step.BOARD
			_update_objective()))


func _try_board() -> void:
	if step != Step.BOARD:
		hud.toast("Todavía no: Torrico espera noticias.", UIKit.MUTED)
		return
	clock_running = false
	say("ob_subir", func():
		audio.play("bus")
		complete_stage())


func on_passenger_boarded() -> void:
	if clock_running:
		tolerance = minf(TOLERANCE_MAX, tolerance + TOLERANCE_PER_PASSENGER)
		hud.toast("+%d s de tolerancia" % int(TOLERANCE_PER_PASSENGER), UIKit.GREEN)


func _update_objective() -> void:
	match step:
		Step.LISTEN:
			set_objective("Escucha a los cobradores a media distancia. Vocear en la 131 da más tiempo.")
		Step.TALK_TORRICO:
			set_objective("Vuelve a la 131 y cuéntale a Don Torrico lo que escuchaste.")
		Step.FIND_LUSTRABOTAS:
			set_objective("Busca al Lustrabotas del Cajón Tres: anda en la plaza, al pie del Obelisco.")
		Step.BOARD:
			set_objective("Sube a la 131 antes de que el tránsito pierda la paciencia.")


# --- Lógica por frame --------------------------------------------------------------

func level_process(delta: float) -> void:
	tick_martes(delta)
	_tick_clock(delta)
	_tick_police(delta)
	_tick_cobradores(delta)
	var listening := step == Step.LISTEN
	listen_ring.visible = listening
	if listening:
		hud.set_meter("intel", "ESCUCHA", intel, 100.0, Color("8fb7d6"))
	elif hud.meters.has("intel"):
		hud.remove_meter("intel")
	var where := ""
	if smoke.covers(player.position):
		where = "   EN EL HUMO"
	hud.set_status("E · hablar   X · vocear   Shift · correr   Esc · libreta     " + cover_status() + where)


func _tick_clock(delta: float) -> void:
	if not clock_running:
		return
	tolerance = maxf(0.0, tolerance - delta)
	var color := Color("8fc27a") if tolerance > 25.0 else (Color("e0b85a") if tolerance > 10.0 else Color("d76a52"))
	hud.set_meter("tolerancia", "TOLERANCIA %02d" % int(ceil(tolerance)), tolerance, TOLERANCE_MAX, color)
	if tolerance <= 10.0 and int(tolerance * 2.0) % 4 == 0:
		torrico.say("¡Apúrate, hijo!", 1.0)
	if tolerance <= 0.0:
		fail("El policía de tránsito obligó a Torrico a sacar la 131 de la zona roja. Sin minibús, no hay tapadera.")


func _hidden(point: Vector2) -> bool:
	return smoke.covers(point)


func _tick_police(delta: float) -> void:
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
				c.cone.reach = 140.0
				c.cone.half_angle = 0.7
	elif lead.looking_back <= 0.0:
		for c in cobradores:
			c.cone.reach = 84.0
			c.cone.half_angle = 0.5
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
