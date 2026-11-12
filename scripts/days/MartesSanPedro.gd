extends MartesBase
## MARTES · Mañana en San Pedro. Tutorial callejero: hablar con Torrico, aprender el
## voceo (X) y subir 6 pasajeros reales a la 131 (30 Bs.). Luego subir rumbo al Obelisco.
##
## Identidad del lugar: plaza colonial (Plaza Sucre) con fuente, monumento y jardines;
## acera norte con el Penal, la iglesia, salteñería, casas con balcón y el Mercado Rodríguez.

const GOAL := 6

enum Step { TALK_TORRICO, VOICE, BOARD }
var step: Step = Step.TALK_TORRICO
var cebras: Array[NPCCebraVial] = []


func _init() -> void:
	world_width = 1600
	stage_title = "MARTES  ·  SAN PEDRO  ·  07:10"
	dialogue_file = "res://data/dialogues/martes.json"


func crossing_columns() -> Array[int]:
	return [10, 33]


func plaza_tile(x: int, y: int, rng: RandomNumberGenerator) -> Vector2i:
	# Jardines simétricos alrededor de la fuente (centro x≈800) con caminos de adoquín.
	var path := x == 24 or x == 25 or y == 15
	if y >= 14 and ((x >= 17 and x <= 32) or (x >= 36 and x <= 42)) and not path:
		return Vector2i(0, 0) if rng.randf() < 0.65 else Vector2i(1, 0)
	return Vector2i(1, 1) if rng.randf() < 0.55 else Vector2i(2, 1)


func build_level() -> void:
	# --- Acera norte: fachadas continuas, sin huecos ---
	add_prop("res://scenes/props/PenalSanPedro.tscn", Vector2(128, 192))
	add_prop("res://scenes/props/ComercioColonial.tscn", Vector2(384, 192))
	add_prop("res://scenes/props/IglesiaSanPedro.tscn", Vector2(672, 192))
	add_facade("salteneria", 928)
	add_facade("casa_balcon", 1120)
	add_facade("mercado_rodriguez", 1376)
	add_facade("abarrotes", 1600)
	for x in [96, 464, 816, 1216, 1520]:
		add_prop("res://scenes/props/Poste.tscn", Vector2(x, 226))
	for x in [272, 592, 1040]:
		add_city_prop("farol", Vector2(x, 228), Vector2(4, 4))
	add_prop("res://scenes/props/Basurero.tscn", Vector2(560, 226))
	add_city_prop("cajas_fruta", Vector2(1300, 232), Vector2(26, 6))
	add_city_prop("cajas_fruta", Vector2(1334, 236), Vector2(26, 6))
	add_city_prop("aguayo_venta", Vector2(1430, 240), Vector2.ZERO)
	var casera := add_street_npc("casera_mercado", "Casera del mercado", "cholita", Vector2(1462, 238))
	casera.set_facing(CharacterNPC.Facing.DOWN)
	register(casera, "Hablar con la casera", func(): say([{"speaker": "CASERA DEL MERCADO", "text": "¡Papa, haba, ajicito, caserito! El Rodríguez abre desde las seis, aquí no se duerme."}]))

	# --- Pasos de cebra con sus educadoras viales ---
	for col in crossing_columns():
		var cw := add_crosswalk(col)
		var z := add_scene_npc("res://scenes/entities/NPCCebraVial.tscn", Vector2(cw.position.x + 44, SOUTH_WALK_Y + 4)) as NPCCebraVial
		z.wander_radius = 14.0
		z.calm_amount = 0.0
		z.crosswalk = cw
		cebras.append(z)
		register(z, "Pedir paso a la Cebra", func():
			z.call_for_crossing()
			audio.play("whistle"))

	# --- Acera sur: parada de la 131 ---
	add_city_prop("senal_parada", Vector2(392, 404), Vector2(4, 4))
	for x in [208, 1008, 1376]:
		add_city_prop("farol", Vector2(x, 412), Vector2(4, 4))
	add_prop("res://scenes/props/Basurero.tscn", Vector2(736, 412))
	add_city_prop("telefono", Vector2(1104, 412), Vector2(18, 6))

	# --- Plaza Sucre: fuente, monumento, jardines, bancas y puestos ---
	add_city_prop("fuente", Vector2(800, 536), Vector2(120, 22))
	add_city_prop("monumento", Vector2(1248, 520), Vector2(52, 14))
	for at in [Vector2(640, 472), Vector2(960, 472), Vector2(640, 572), Vector2(960, 572), Vector2(1408, 472)]:
		add_bench(at)
	for at in [Vector2(560, 560), Vector2(1056, 560), Vector2(1344, 568), Vector2(48, 552)]:
		add_prop("res://scenes/props/Arbol.tscn", at)
	for at in [Vector2(704, 456), Vector2(896, 456), Vector2(1168, 456)]:
		add_city_prop("jardinera_flores", at, Vector2(56, 10))
	add_city_prop("puesto_frutas", Vector2(1504, 472), Vector2(52, 8))
	add_city_prop("carrito_helados", Vector2(512, 488), Vector2(36, 6))
	add_city_prop("puesto_periodicos", Vector2(96, 464), Vector2(40, 8))
	add_prop("res://scenes/props/PuestoApi.tscn", Vector2(240, 480))
	var api := add_street_npc("api", "Vendedora de api", "vendedora", Vector2(240, 492))
	api.set_facing(CharacterNPC.Facing.DOWN)
	register(api, "Hablar con la vendedora de api", func(): say([{"speaker": "VENDEDORA DE API", "text": "¡Api con pastel, caserito! Hoy no hay fiado, que el banco no me fía a mí tampoco."}]))
	var abuelo := add_scene_npc("res://scenes/entities/NPCAbuelitoPalomas.tscn", Vector2(728, 520))
	register(abuelo, "Hablar con el abuelito", func(): say("sp_abuelo"))
	# Más vida en los bordes de la plaza: venta en aguayo, cajones de fruta, macetas y faroles
	add_city_prop("aguayo_venta", Vector2(352, 552), Vector2.ZERO)
	var papera := add_street_npc("papera_sp", "Vendedora", "cholita", Vector2(392, 548))
	papera.set_facing(CharacterNPC.Facing.DOWN)
	register(papera, "Hablar con la vendedora", func(): say([{"speaker": "VENDEDORA", "text": "¡Papa, haba, choclo! Para el almuerzo de don Torrico, llévese, caserito."}]))
	add_bench(Vector2(176, 568))
	for at in [Vector2(1456, 560), Vector2(1490, 564)]:
		add_city_prop("cajas_fruta", at, Vector2(26, 6))
	for at in [Vector2(592, 440), Vector2(1008, 440), Vector2(1136, 568), Vector2(304, 440)]:
		add_city_prop("maceta", at, Vector2(18, 6))
	for at in [Vector2(560, 448), Vector2(1040, 448), Vector2(144, 560)]:
		add_city_prop("farol", at, Vector2(4, 4))
	var heladero := add_street_npc("heladero", "Heladero", "joven_chompa", Vector2(540, 492))
	heladero.set_facing(CharacterNPC.Facing.DOWN)
	register(heladero, "Hablar con el heladero", func(): say([{"speaker": "HELADERO", "text": "¿Helado a estas horas, joven? En San Pedro hasta con frío se vende. Canela o frutilla."}]))

	# --- La 131 y tráfico continuo (el carril de la acera rebasa a la 131) ---
	setup_bus(560.0)
	add_traffic_lane(LANE_EAST_Y, 1, ["minibus_verde", "minibus_celeste", "taxi_blanco", "auto_rojo", "auto_gris", "micro_azul", "minibus_rojo", "taxi_radio", "auto_beige"], Vector2(1.1, 2.0))
	add_traffic_lane(LANE_WEST_Y, -1, ["taxi_blanco", "auto_beige", "minibus_verde", "micro_rojo", "auto_verde", "taxi_radio", "minibus_celeste"], Vector2(1.2, 2.2))
	setup_walkers([NORTH_WALK_Y + 4.0, SOUTH_WALK_Y + 28.0, SOUTH_WALK_Y + 42.0] as Array[float], 12, 8)

	# Pasajeros esperando en la parada (acera sur, alrededor de la 131)
	passenger_spots.assign([Vector2(470, 404), Vector2(520, 414), Vector2(600, 406), Vector2(660, 414), Vector2(700, 402),
		Vector2(430, 412), Vector2(560, 418), Vector2(640, 400)])
	for i in 4:
		spawn_passenger(passenger_spots[i], false)
	max_waiting = 6
	spawn_interval = 2.4

	register(torrico, "Hablar con Don Torrico", _talk_torrico)
	register(bus, func(): return "Subir a la 131" if step == Step.BOARD else "La 131 (todavía no)", _try_board, Callable(), 46.0)
	player.position = Vector2(360, SOUTH_WALK_Y + 14)
	player.face(Vector2.RIGHT)
	_update_objective()
	say("sp_intro")


func _talk_torrico() -> void:
	match step:
		Step.TALK_TORRICO:
			say("sp_torrico", func():
				step = Step.VOICE
				_update_objective())
		Step.VOICE:
			say("sp_torrico_espera")
		Step.BOARD:
			_try_board()


func _try_board() -> void:
	if step != Step.BOARD:
		hud.toast("Torrico todavía necesita pasajeros.", UIKit.MUTED)
		return
	say("sp_subir", func():
		audio.play("bus")
		complete_stage())


func on_passenger_boarded() -> void:
	if step == Step.VOICE and boarded >= GOAL:
		step = Step.BOARD
		torrico.say("¡Eso es, voceador!", 2.0)
		say("sp_cuota", _update_objective)
	_update_objective()


func on_voiced(called: int) -> void:
	if step == Step.TALK_TORRICO:
		hud.toast("Primero habla con Don Torrico.", UIKit.MUTED)
	elif step == Step.VOICE and called == 0 and not near_bus(player.position, BUS_CALL_RADIUS):
		hud.toast("Muy lejos de la 131: nadie te hace caso.", UIKit.MUTED)


func _update_objective() -> void:
	match step:
		Step.TALK_TORRICO:
			set_objective("Habla con Don Torrico junto a la 131.")
		Step.VOICE:
			set_objective("Vocea (X / Espacio) cerca de la 131: sube pasajeros %d/%d." % [mini(boarded, GOAL), GOAL])
		Step.BOARD:
			set_objective("Sube a la 131 (E en la puerta) para ir al Obelisco.")


func level_process(delta: float) -> void:
	if step == Step.TALK_TORRICO:
		# Antes del tutorial nadie sube: los pasajeros esperan.
		cover_time = maxf(0.0, cover_time - delta)
		voice_cooldown = maxf(0.0, voice_cooldown - delta)
		if _voice_bubble_time > 0.0:
			_voice_bubble_time -= delta
			if _voice_bubble_time <= 0.0:
				route_bubble.hide()
	else:
		tick_martes(delta)
	hud.set_status("E · hablar / sentarse   X · vocear   Shift · correr   Esc · libreta   " + cover_status())


func on_secondary_action() -> bool:
	if step == Step.TALK_TORRICO:
		if voice_cooldown > 0.0:
			return false
		voice_cooldown = VOICE_COOLDOWN
		_voice_bubble_time = 1.6
		route_bubble.text = "¡Centro, Obelisco...!"
		route_bubble.show()
		audio.play("voice")
		VoceoWave.emit_at(world, player.position)
		on_voiced(0)
		return true
	return super.on_secondary_action()
