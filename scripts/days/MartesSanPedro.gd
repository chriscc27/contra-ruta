extends MartesBase
## MARTES · G. Gonzales, con las fachadas al norte y Plaza Sucre al sur.
## El eje del barrio está girado y comprimido para la vista 3/4 del juego.

const GOAL := 14
const GROUND_SCRIPT := preload("res://scripts/levels/SanPedroGround.gd")

enum Step { TALK_TORRICO, VOICE, BOARD }
var step: Step = Step.TALK_TORRICO
var cebras: Array[NPCCebraVial] = []
var torrico_guide: TorricoGuide
var _cutscene_active := false
var _intro_tween: Tween
var _boarding := false


func _init() -> void:
	world_width = GROUND_SCRIPT.WIDTH
	world_height = GROUND_SCRIPT.HEIGHT
	stage_title = "MARTES  ·  SAN PEDRO  ·  07:10"
	dialogue_file = "res://data/dialogues/martes.json"


func crossing_columns() -> Array[int]:
	return [12, 38]


func _build_floor() -> void:
	super._build_floor()
	var vertical_cols := [8, 9, 10, 41, 42, 43]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(stage_title) + 99
	var rows := world_height / TILE
	for y in rows:
		for x in vertical_cols:
			var tile := Vector2i(0, 2) if rng.randf() < 0.88 else Vector2i(1, 2)
			floor_layer.set_cell(Vector2i(x, y), 0, tile)


func _build_backdrop() -> void:
	# El cielo cubre detrás de las fachadas, dejando libres los dos corredores de las calles verticales
	for span in [Rect2(0, 0, 256, 192), Rect2(352, 0, 960, 192), Rect2(1408, 0, world_width - 1408, 192)]:
		var sky := Polygon2D.new()
		sky.name = "CieloSanPedro_%d" % int(span.position.x)
		sky.polygon = PackedVector2Array([
			span.position,
			Vector2(span.end.x, span.position.y),
			span.end,
			Vector2(span.position.x, span.end.y)
		])
		sky.color = Color("aab7b5")
		add_child(sky)


func _build_borders() -> void:
	var borders := StaticBody2D.new()
	borders.name = "Bordes"
	add_child(borders)

	# 1. Bloque izquierdo (x=0..256): Comercio colonial frente al penal
	_wall(borders, Vector2(128, 180), Vector2(256, 32))

	# 2. Bloque central (x=352..1312): Hotel, Colegio Gran Bretaña, Atrio Iglesia San Pedro
	_wall(borders, Vector2(832, 180), Vector2(960, 32))

	# 3. Bloque derecho (x=1408..world_width): Casona esquina Gonzales
	var right_w: float = float(world_width) - 1408.0
	_wall(borders, Vector2(1408.0 + right_w / 2.0, 180), Vector2(right_w, 32))

	# 4. Paredes de Calle Nicolás Acosta (x=256..352)
	_wall(borders, Vector2(252, 96), Vector2(8, 192))
	_wall(borders, Vector2(356, 96), Vector2(8, 192))
	_wall(borders, Vector2(304, 10), Vector2(96, 20))

	# 5. Paredes de Calle Colombia (x=1312..1408, por donde baja Samuel)
	_wall(borders, Vector2(1308, 96), Vector2(8, 192))
	_wall(borders, Vector2(1412, 96), Vector2(8, 192))
	_wall(borders, Vector2(1360, 10), Vector2(96, 20))

	# 6. Muros perimetrales del mapa
	_wall(borders, Vector2(world_width / 2.0, world_height + 16.0), Vector2(world_width, 32))
	_wall(borders, Vector2(-16.0, world_height / 2.0), Vector2(32, world_height))
	_wall(borders, Vector2(world_width + 16.0, world_height / 2.0), Vector2(32, world_height))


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
	for x in [96, 368, 976, 1424, 1680]:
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
		var z_south := add_scene_npc("res://scenes/entities/NPCCebraVial.tscn", Vector2(cw.position.x + 44, SOUTH_WALK_Y + 4)) as NPCCebraVial
		z_south.wander_radius = 14.0
		z_south.calm_amount = 0.0
		z_south.crosswalk = cw
		cebras.append(z_south)
		register(z_south, "Pedir paso a la Cebra", func():
			z_south.call_for_crossing()
			audio.play("whistle"))

		# Cebra en acera norte para cruzar de vuelta
		var north_x := cw.position.x + 44
		var z_north := add_scene_npc("res://scenes/entities/NPCCebraVial.tscn", Vector2(north_x, NORTH_WALK_Y + 4)) as NPCCebraVial
		z_north.wander_radius = 14.0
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
	var puesto_api_sp := add_prop("res://scenes/props/PuestoApi.tscn", Vector2(384, 560))
	var api := add_street_npc("api", "Vendedora de api", "vendedora", Vector2(384, 584))
	api.set_facing(CharacterNPC.Facing.DOWN)
	var buy_api_sp := func():
		if GameManager.money_bs >= 4:
			GameManager.add_money(-4)
			GameManager.add_energy(50.0)
			audio.play("coin")
			hud.toast("¡Api caliente con pastel! (+50 Energía)", UIKit.GREEN)
			say([{"speaker": "VENDEDORA DE API", "text": "¡Bien calientito el api morado con pastel con queso! Te va a dar fuerzas para toda la jornada, casero."}])
		else:
			hud.toast("Cuesta 4 Bs. el api con pastel.", UIKit.MUTED)
			say([{"speaker": "VENDEDORA DE API", "text": "¡Api con pastel, caserito! Hoy no hay fiado, que el banco no me fía a mí tampoco."}])
	register(api, "Comprar api caliente con pastel (4 Bs.)", buy_api_sp, Callable(), 48.0)
	register(puesto_api_sp, "Comprar api caliente con pastel (4 Bs.)", buy_api_sp, Callable(), 48.0)
	var abuelo := add_scene_npc("res://scenes/entities/NPCAbuelitoPalomas.tscn", Vector2(944, 608))
	register(abuelo, "Hablar con el abuelito", func(): say("sp_abuelo"))
	add_city_prop("aguayo_venta", Vector2(1624, 608), Vector2.ZERO)
	var papera := add_street_npc("papera_sp", "Vendedora", "cholita", Vector2(1664, 616))
	papera.set_facing(CharacterNPC.Facing.DOWN)
	register(papera, "Hablar con la vendedora", func(): say([{"speaker": "VENDEDORA", "text": "¡Papa, haba, choclo! Para el almuerzo de don Torrico, llévese, caserito."}]))
	var carrito_helados_sp := add_city_prop("carrito_helados", Vector2(1200, 608), Vector2(36, 30))
	var heladero := add_street_npc("heladero", "Heladero", "joven_chompa", Vector2(1256, 612))
	heladero.set_facing(CharacterNPC.Facing.DOWN)
	var buy_helado_sp := func():
		if GameManager.money_bs >= 2:
			GameManager.add_money(-2)
			GameManager.add_energy(25.0)
			audio.play("coin")
			hud.toast("Helado de canela artesanal (+25 Energía)", UIKit.GREEN)
			say([{"speaker": "HELADERO", "text": "Aquí tienes tu helado de canela batido a mano. Refrescante para seguir caminando."}])
		else:
			hud.toast("Cuesta 2 Bs. el helado.", UIKit.MUTED)
			say([{"speaker": "HELADERO", "text": "¿Helado a estas horas, joven? En San Pedro hasta con frío se vende. Canela o frutilla."}])
	register(heladero, "Comprar helado de canela (2 Bs.)", buy_helado_sp, Callable(), 48.0)
	register(carrito_helados_sp, "Comprar helado de canela (2 Bs.)", buy_helado_sp, Callable(), 48.0)
	add_city_prop("puesto_frutas", Vector2(1568, 584), Vector2(52, 8))
	var casera := add_street_npc("casera_mercado", "Casera del barrio", "cholita", Vector2(1568, 616))
	casera.set_facing(CharacterNPC.Facing.DOWN)
	register(casera, "Hablar con la casera", func(): say([{"speaker": "CASERA DEL BARRIO", "text": "¡Papa, haba, ajicito, caserito! Recién traído del Rodríguez. Aquí se madruga."}]))
	for at in [Vector2(1536, 584), Vector2(1600, 584)]:
		add_city_prop("cajas_fruta", at, Vector2(26, 6))

	setup_bus(560.0)
	# Carril superior (LANE_EAST_Y = 300): hacia la izquierda
	add_traffic_lane(LANE_EAST_Y, -1, ["taxi_blanco", "auto_beige", "minibus_verde", "micro_rojo", "auto_verde", "taxi_radio", "minibus_celeste"], Vector2(1.2, 2.2))
	# Carril inferior (LANE_WEST_Y = 344): hacia la derecha
	add_traffic_lane(LANE_WEST_Y, 1, ["minibus_verde", "minibus_celeste", "taxi_blanco", "auto_rojo", "auto_gris", "micro_azul", "minibus_rojo", "taxi_radio", "auto_beige"], Vector2(1.1, 2.0))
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

	torrico_guide = TorricoGuide.new()
	ui.add_child(torrico_guide)

	var is_auto: bool = DisplayServer.get_name() == "headless" or "--capture" in OS.get_cmdline_args() or "--capture" in OS.get_cmdline_user_args()
	if is_auto:
		player.position = Vector2(1140, NORTH_WALK_Y)
		player.face(Vector2.LEFT)
		_cutscene_active = false
		_update_objective()
		say("sp_intro")
	else:
		player.position = Vector2(1360, 48)
		player.face(Vector2.DOWN)
		player.can_move = false
		_cutscene_active = true
		_update_objective()
		call_deferred("_start_intro_cutscene")


func _start_intro_cutscene() -> void:
	if not _cutscene_active or not is_instance_valid(player):
		return
	player.can_move = false
	player.scripted_moving = true
	player.face(Vector2.DOWN)

	_intro_tween = create_tween()
	# Tramo 1: bajar por Calle Colombia (x=1360, y=48 -> y=228)
	var t1: float = (228.0 - 48.0) / 96.0
	_intro_tween.tween_property(player, "position", Vector2(1360, 228), t1).set_trans(Tween.TRANS_LINEAR)

	# Tramo 2: girar a la izquierda y caminar por la acera hasta el atrio de San Pedro (donde apunta la flecha)
	_intro_tween.tween_callback(func():
		if is_instance_valid(player):
			player.face(Vector2.LEFT)
	)
	var t2: float = (1360.0 - 1140.0) / 96.0
	_intro_tween.tween_property(player, "position", Vector2(1140, 228), t2).set_trans(Tween.TRANS_LINEAR)

	# Fin de la caminata: quedarse parado frente a la iglesia y lanzar diálogo de intro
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
	if is_instance_valid(player):
		player.position = Vector2(1140, 228)
		player.scripted_moving = false
		player.face(Vector2.LEFT)
	say("sp_intro")


func setup_bus(x: float) -> void:
	var at := Vector2(x, add_bus_bay(x - 96.0, x + 96.0))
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
	bus.position = at
	world.add_child(bus)
	# Minibús mirando a la derecha: puerta corrediza de pasajeros hacia la acera sur
	bus_door = at + Vector2(16, 20)
	# Llega frenando desde la izquierda hacia la derecha con las ruedas girando
	bus.position.x = -140.0
	var arrival := create_tween()
	arrival.tween_property(bus, "position:x", at.x, 1.1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	arrival.parallel().tween_method(func(t: float): s.frame = int(t * 14.0) % 2, 0.0, 1.0, 1.1)
	torrico = add_street_npc("torrico", "Don Torrico", "torrico", at + Vector2(-64, 24))
	torrico.set_facing(CharacterNPC.Facing.DOWN)
	route_bubble = SpeechBubble.new()
	route_bubble.text = "¡Centro, Obelisco, Pérez!"
	route_bubble.position = Vector2(0, -50)
	route_bubble.hide()
	player.add_child(route_bubble)
	audio.play("bus")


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
				_update_objective()
				show_tutorial("Mecánica · Voceo", "Párate cerca de la puerta de la 131 y pulsa [X] o [Espacio] para llamar pasajeros."))
		Step.VOICE:
			say("sp_torrico_espera")
		Step.BOARD:
			_try_board()


func _try_board() -> void:
	if _boarding or step != Step.BOARD:
		if not _boarding:
			hud.toast("Torrico todavía necesita pasajeros.", UIKit.MUTED)
		return
	_boarding = true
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
	if is_instance_valid(torrico_guide):
		var target := torrico.position if is_instance_valid(torrico) else Vector2(496, 428)
		torrico_guide.update_guide(delta, step == Step.TALK_TORRICO and not _cutscene_active, target)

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


func _unhandled_input(event: InputEvent) -> void:
	if _cutscene_active:
		if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.pressed):
			get_viewport().set_input_as_handled()
			_skip_intro_cutscene()
			return
	super._unhandled_input(event)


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
			draw_rect(Rect2(x - 2, 42, 4, 202), Color("4b6359"))
			draw_rect(Rect2(x - 2, 42, 1, 202), Color("9caaa0"))
			draw_rect(Rect2(x - 12, 48, 24, 3), Color("4c5150"))
			for dx in [-10, 0, 10]:
				draw_rect(Rect2(x + dx, 43, 3, 6), Color("979b90"))
		for strand in 4:
			var points := PackedVector2Array()
			for x in range(0, GROUND_SCRIPT.WIDTH + 1, 16):
				var t := fposmod(float(x - 352), 1072.0) / 1072.0
				# Los cables cuelgan más altos (y=46..72) para no tapar el letrero de la U.E. Gran Bretaña
				points.append(Vector2(x, 46 + strand * 3 + roundf(sin(t * PI) * (14 + strand * 2))))
			draw_polyline(points, Color("414746"), 1.0)


class TorricoGuide extends Control:
	var alpha := 0.0
	var pulse := 0.0
	var guide_pos := Vector2.ZERO
	var guide_angle := 0.0
	var label: Label
	var label_bg: ColorRect

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 2
		visible = false

		label_bg = ColorRect.new()
		label_bg.color = Color(0.06, 0.08, 0.11, 0.88)
		label_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(label_bg)

		label = Label.new()
		label.text = "Don Torrico · 131"
		label.add_theme_font_size_override("font_size", 12)
		label.add_theme_color_override("font_color", Color("dfba78"))
		label.add_theme_color_override("font_outline_color", Color("1a140e"))
		label.add_theme_constant_override("outline_size", 2)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(label)

	func update_guide(delta: float, active: bool, target: Vector2) -> void:
		pulse += delta
		if not active:
			alpha = move_toward(alpha, 0.0, delta * 5.0)
			modulate.a = alpha
			visible = alpha > 0.002
			queue_redraw()
			return

		var cam := get_viewport().get_camera_2d()
		if cam == null:
			alpha = move_toward(alpha, 0.0, delta * 5.0)
			modulate.a = alpha
			visible = alpha > 0.002
			queue_redraw()
			return

		var cam_center := cam.get_screen_center_position()
		var screen_target := (target - cam_center) + Vector2(320.0, 180.0)

		# ¿Está dentro de la pantalla y ya lo está viendo el jugador?
		var on_screen := (screen_target.x >= 45.0 and screen_target.x <= 595.0 and screen_target.y >= 65.0 and screen_target.y <= 315.0) or (target.distance_to(cam_center) < 220.0)
		if on_screen:
			# Ya está a la vista: desvanecer suavemente hasta desaparecer
			alpha = move_toward(alpha, 0.0, delta * 4.0)
		else:
			# Fuera de vista: guía sutil para orientar al jugador
			alpha = move_toward(alpha, 1.0, delta * 2.5)

		modulate.a = alpha
		visible = alpha > 0.002
		if not visible:
			queue_redraw()
			return

		var center := Vector2(320.0, 180.0)
		var dir := (screen_target - center).normalized()
		if dir.length_squared() < 0.001:
			dir = Vector2.LEFT

		# Clampear en los bordes de la pantalla (zona segura de gameplay)
		var dx: float = 274.0 / absf(dir.x) if absf(dir.x) > 0.001 else 9999.0
		var dy: float = 114.0 / absf(dir.y) if absf(dir.y) > 0.001 else 9999.0
		var dist: float = minf(dx, dy)

		var bounce := sin(pulse * 4.0) * 2.0
		guide_pos = center + dir * (dist + bounce)
		guide_angle = dir.angle()

		var l_size := Vector2(100, 16)
		var l_pos := guide_pos + Vector2(-l_size.x * 0.5, 10.0)
		if guide_pos.y > 270.0:
			l_pos.y = guide_pos.y - 24.0
		l_pos.x = clampf(l_pos.x, 12.0, 640.0 - l_size.x - 12.0)
		label_bg.position = l_pos + Vector2(-2, 0)
		label_bg.size = l_size + Vector2(4, 0)
		label.position = l_pos + Vector2(2, 0)
		label.size = l_size
		queue_redraw()

	func _draw() -> void:
		if alpha <= 0.002:
			return
		draw_set_transform(guide_pos, guide_angle, Vector2.ONE)

		var col_arrow := Color(0.96, 0.82, 0.44, 0.88)
		var col_border := Color(0.12, 0.09, 0.06, 0.95)
		var col_shadow := Color(0.0, 0.0, 0.0, 0.35)

		var shadow_poly: PackedVector2Array = [
			Vector2(8, 1), Vector2(-6, -6), Vector2(-3, 1), Vector2(-6, 8)
		]
		draw_colored_polygon(shadow_poly, col_shadow)

		var border_poly: PackedVector2Array = [
			Vector2(9, 0), Vector2(-7, -7), Vector2(-3.5, 0), Vector2(-7, 7)
		]
		draw_colored_polygon(border_poly, col_border)

		var arrow_poly: PackedVector2Array = [
			Vector2(7, 0), Vector2(-5, -5), Vector2(-2, 0), Vector2(-5, 5)
		]
		draw_colored_polygon(arrow_poly, col_arrow)
