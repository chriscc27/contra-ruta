extends MartesBase
## MARTES · G. Gonzales, con las fachadas al norte y Plaza Sucre al sur.
## El eje del barrio está girado y comprimido para la vista 3/4 del juego.

const GOAL := 14
const GROUND_SCRIPT := preload("res://scripts/levels/SanPedroGround.gd")

enum Step { TALK_TORRICO, VOICE, BOARD }
var step: Step = Step.TALK_TORRICO
var cebras: Array[NPCCebraVial] = []


func _init() -> void:
	world_width = GROUND_SCRIPT.WIDTH
	world_height = GROUND_SCRIPT.HEIGHT
	stage_title = "MARTES  ·  SAN PEDRO  ·  07:10"
	dialogue_file = "res://data/dialogues/martes.json"


func crossing_columns() -> Array[int]:
	return [12, 38]


func _build_backdrop() -> void:
	var sky := Polygon2D.new()
	sky.name = "CieloSanPedro"
	sky.polygon = PackedVector2Array([Vector2.ZERO, Vector2(world_width, 0),
		Vector2(world_width, 192), Vector2(0, 192)])
	sky.color = Color("aab7b5")
	add_child(sky)


func build_level() -> void:
	var ground := GROUND_SCRIPT.new()
	add_child(ground)
	move_child(ground, world.get_index())
	# Casas enfrente del penal. La iglesia cierra la manzana en la esquina derecha,
	# y una calle transversal la separa de la siguiente casona.
	add_prop("res://scenes/props/ComercioColonial.tscn", Vector2(128, 192))
	add_facade("hotel_gonzales", 496)
	add_facade("colegio_gran_bretana", 816)
	add_facade("atrio_san_pedro", 1152)
	add_facade("casona_esquina_gonzales", 1552)
	# El penal ocupa el bloque inferior izquierdo, al otro lado de G. Gonzales.
	add_city_prop("muro_penal_san_pedro", Vector2(128, world_height), Vector2(256, 192))
	add_child(OverheadWires.new())
	for x in [96, 352, 976, 1424, 1680]:
		add_city_prop("farol", Vector2(x, 238), Vector2(4, 4))
	add_prop("res://scenes/props/Basurero.tscn", Vector2(608, 236))
	for x in [416, 1264, 1632]:
		add_city_prop("maceta", Vector2(x, 240), Vector2(18, 6))
	# Casetas metálicas blancas, con nervios verdes y cubierta facetada.
	for at in [Vector2(1040, 239), Vector2(224, 440), Vector2(1000, 448), Vector2(1472, 448)]:
		add_city_prop("caseta_sucre", at, Vector2(30, 14))

	for col in crossing_columns():
		var cw := add_crosswalk(col)
		# Cebra en acera sur
		var south_x := cw.position.x - 44
		var z_south := add_scene_npc("res://scenes/entities/NPCCebraVial.tscn", Vector2(south_x, SOUTH_WALK_Y + 4)) as NPCCebraVial
		z_south.wander_radius = 0.0
		z_south.speed = 0.0
		z_south.calm_amount = 0.0
		z_south.crosswalk = cw
		cebras.append(z_south)
		register(z_south, "Pedir paso a la Cebra", func():
			z_south.call_for_crossing()
			audio.play("whistle"))

		# Cebra en acera norte para cruzar de vuelta
		var north_x := south_x
		var z_north := add_scene_npc("res://scenes/entities/NPCCebraVial.tscn", Vector2(north_x, NORTH_WALK_Y + 4)) as NPCCebraVial
		z_north.wander_radius = 0.0
		z_north.speed = 0.0
		z_north.calm_amount = 0.0
		z_north.crosswalk = cw
		cebras.append(z_north)
		register(z_north, "Pedir paso a la Cebra", func():
			z_north.call_for_crossing()
			audio.play("whistle"))

	# Parada despejada. Torrico tiene su espacio a la izquierda de la puerta.
	add_city_prop("senal_parada", Vector2(392, 404), Vector2(4, 4))
	for x in [208, 928, 1440]:
		add_city_prop("farol", Vector2(x, 414), Vector2(4, 4))
	add_prop("res://scenes/props/Basurero.tscn", Vector2(1232, 416))
	add_city_prop("telefono", Vector2(1424, 416), Vector2(18, 6))

	# El encuadre termina a media plaza, junto al sendero de la fuente.
	add_city_prop("fuente", Vector2(832, 608), Vector2(120, 22))
	for at in [Vector2(512, 608), Vector2(688, 608), Vector2(1008, 608), Vector2(1504, 608)]:
		add_bench(at)
	var trees := [
		Vector2(432, 544), Vector2(528, 550), Vector2(624, 544),
		Vector2(720, 544), Vector2(816, 544), Vector2(944, 544),
		Vector2(1040, 544), Vector2(1136, 550), Vector2(1264, 544),
		Vector2(592, 570), Vector2(760, 570), Vector2(1200, 568),
		Vector2(1488, 544), Vector2(1632, 544),
	]
	for i in trees.size():
		add_city_prop("arbol_sucre" if i % 3 else "arbol_sucre_alto", trees[i], Vector2(10, 6))
	# Rejas bajas que bordean el césped. Los accesos y los caminos quedan abiertos.
	for start_x in [416, 704, 1024]:
		var count := 3 if start_x == 416 else 4
		for i in count:
			add_city_prop("reja_sucre", Vector2(start_x + 32 + i * 64, 480), Vector2(64, 4))
	for at in [Vector2(656, 512), Vector2(992, 568), Vector2(1424, 528), Vector2(368, 616)]:
		add_city_prop("farol", at, Vector2(4, 4))
	for at in [Vector2(512, 480), Vector2(832, 480), Vector2(1152, 480)]:
		add_city_prop("jardinera_flores", at, Vector2(56, 10))

	# Comercio vecinal en los bordes y senderos, lejos de la espera de pasajeros.
	add_prop("res://scenes/props/PuestoApi.tscn", Vector2(384, 560))
	var api := add_street_npc("api", "Vendedora de api", "vendedora", Vector2(384, 584))
	api.set_facing(CharacterNPC.Facing.DOWN)
	register(api, "Hablar con la vendedora de api", func(): say([{"speaker": "VENDEDORA DE API", "text": "¡Api con pastel, caserito! Hoy no hay fiado, que el banco no me fía a mí tampoco."}]))
	var abuelo := add_scene_npc("res://scenes/entities/NPCAbuelitoPalomas.tscn", Vector2(944, 608))
	register(abuelo, "Hablar con el abuelito", func(): say("sp_abuelo"))
	add_city_prop("aguayo_venta", Vector2(1624, 608), Vector2.ZERO)
	var papera := add_street_npc("papera_sp", "Vendedora", "cholita", Vector2(1664, 616))
	papera.set_facing(CharacterNPC.Facing.DOWN)
	register(papera, "Hablar con la vendedora", func(): say([{"speaker": "VENDEDORA", "text": "¡Papa, haba, choclo! Para el almuerzo de don Torrico, llévese, caserito."}]))
	add_city_prop("carrito_helados", Vector2(1200, 608), Vector2(36, 6))
	var heladero := add_street_npc("heladero", "Heladero", "joven_chompa", Vector2(1256, 612))
	heladero.set_facing(CharacterNPC.Facing.DOWN)
	register(heladero, "Hablar con el heladero", func(): say([{"speaker": "HELADERO", "text": "¿Helado a estas horas, joven? En San Pedro hasta con frío se vende. Canela o frutilla."}]))
	add_city_prop("puesto_frutas", Vector2(1568, 584), Vector2(52, 8))
	var casera := add_street_npc("casera_mercado", "Casera del barrio", "cholita", Vector2(1568, 616))
	casera.set_facing(CharacterNPC.Facing.DOWN)
	register(casera, "Hablar con la casera", func(): say([{"speaker": "CASERA DEL BARRIO", "text": "¡Papa, haba, ajicito, caserito! Recién traído del Rodríguez. Aquí se madruga."}]))
	for at in [Vector2(1536, 584), Vector2(1600, 584)]:
		add_city_prop("cajas_fruta", at, Vector2(26, 6))

	setup_bus(560.0)
	add_traffic_lane(LANE_EAST_Y, 1, ["minibus_verde", "minibus_celeste", "taxi_blanco", "auto_rojo", "auto_gris", "micro_azul", "minibus_rojo", "taxi_radio", "auto_beige"], Vector2(1.1, 2.0))
	add_traffic_lane(LANE_WEST_Y, -1, ["taxi_blanco", "auto_beige", "minibus_verde", "micro_rojo", "auto_verde", "taxi_radio", "minibus_celeste"], Vector2(1.2, 2.2))
	# Los peatones circulan por delante de la parada, sin atravesar a Torrico.
	setup_walkers([NORTH_WALK_Y + 4.0, 462.0] as Array[float], 12, 8)
	# Separación horizontal de 48 px entre pasajeros, a más de 60 px de Torrico.
	passenger_spots.assign([Vector2(548, 426), Vector2(596, 426), Vector2(644, 426), Vector2(692, 426),
		Vector2(740, 426), Vector2(788, 426), Vector2(836, 426), Vector2(884, 426)])
	for i in 6:
		spawn_passenger(passenger_spots[i], false)
	max_waiting = 8
	spawn_interval = 1.8

	register(torrico, "Hablar con Don Torrico", _talk_torrico)
	register(bus, func(): return "Subir a la 131" if step == Step.BOARD else "La 131 (todavía no)", _try_board, Callable(), 46.0)
	player.position = Vector2(420, SOUTH_WALK_Y + 14)
	player.face(Vector2.RIGHT)
	_update_objective()
	say("sp_intro")


func _spawn_walker(start_x := -1.0) -> void:
	super._spawn_walker(start_x)
	var walker := walkers.back() as StreetNPC
	if walker.position.y > ROAD_BOTTOM:
		# La acera de la plaza empieza después del bloque del penal.
		walker.position.x = maxf(352.0, walker.position.x)
		walker.go_to(Vector2(maxf(352.0, walker.target.x), walker.target.y))


func spawn_passenger(spot: Vector2, from_edge := true) -> StreetNPC:
	var passenger := super.spawn_passenger(spot, false)
	if from_edge:
		# El sendero entre los jardines permite llegar sin atravesar árboles ni rejas.
		passenger.position = Vector2(672, world_height + 24)
		passenger.set_meta("waiting", false)
		passenger.set_meta("walking_in", true)
		passenger.set_meta("approach_points", [Vector2(spot.x, 456), spot])
		passenger.go_to(Vector2(672, 456))
	return passenger


func _on_passenger_arrived(point: Vector2, passenger: StreetNPC) -> void:
	var approach: Array = passenger.get_meta("approach_points", [])
	if not approach.is_empty() and not passenger.get_meta("boarding", false):
		passenger.go_to(approach.pop_front())
		return
	super._on_passenger_arrived(point, passenger)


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


class OverheadWires extends Node2D:
	func _draw() -> void:
		for x in [352, 1424]:
			draw_rect(Rect2(x - 2, 56, 4, 188), Color("4b6359"))
			draw_rect(Rect2(x - 2, 56, 1, 188), Color("9caaa0"))
			draw_rect(Rect2(x - 12, 64, 24, 3), Color("4c5150"))
			for dx in [-10, 0, 10]:
				draw_rect(Rect2(x + dx, 59, 3, 6), Color("979b90"))
		for strand in 5:
			var points := PackedVector2Array()
			for x in range(0, GROUND_SCRIPT.WIDTH + 1, 16):
				var t := fposmod(float(x - 352), 1072.0) / 1072.0
				points.append(Vector2(x, 64 + strand * 4 + roundf(sin(t * PI) * (18 + strand * 2))))
			draw_polyline(points, Color("414746"), 1.0)
