extends DayLevel
## MIÉRCOLES · Mañana en la Pérez Velasco — "Cazar al Cerrajero".
## - Avenida de 2 carriles con tráfico vivo. Cruzar a ciegas: bocinazo, tropiezo, sospecha.
## - 2 Cebras: E → cartel de PARE 7 s y el tráfico frena antes del paso.
## - 4 testigos: 3 confirman rasgos reales, 1 suelta un rumor falso (caja blanca).
## - 4 hombres de gorra amarilla y negra con rutinas de 3 puestos; al detenerse muestran
##   su detalle (fila 3) y charlan (fila 7: El Choco destella su diente de oro).
## - El Choco huye si llegas corriendo (<75 px), si le preguntas directo o si le hablas
##   con un cono de Guardia/Policía encima: cruza la avenida y obliga a usar la Cebra.
## - Abordaje correcto: caminando, sin conos encima, con la seña del cajón tres.

const ALERT_RADIUS := 75.0
const CORNER_RADIUS := 50.0
const WRONG_SENA_PENALTY := 30.0
const WRONG_QUESTION_PENALTY := 10.0
const SPRINT_IN_CONE_RATE := 18.0

enum ChocoState { ROUTINE, FLEEING, NERVOUS, CORNERED, DONE }

var suspects: Array[StreetNPC] = []
var choco: StreetNPC
var choco_state: ChocoState = ChocoState.ROUTINE
var nervous_time := 0.0
var cornered_time := 0.0
var laugh_seen: Dictionary = {}
var watchers: Array[StreetNPC] = []
var cebras: Array[NPCCebraVial] = []
var testimonies := 0
var dismissed: Array[String] = []
var _clink_timer := 0.0
var _flee_hideout := Vector2.ZERO


func _init() -> void:
	world_width = 1600
	stage_title = "MIÉRCOLES  ·  PÉREZ VELASCO  ·  09:20"
	dialogue_file = "res://data/dialogues/miercoles.json"


func crossing_columns() -> Array[int]:
	return [11, 37]


func plaza_tile(x: int, y: int, rng: RandomNumberGenerator) -> Vector2i:
	if y >= 14 and x >= 20 and x <= 27:
		return Vector2i(0, 0) if rng.randf() < 0.7 else Vector2i(1, 0)
	if y >= 13 and x <= 9:
		return Vector2i(3, 1)
	return Vector2i(1, 1) if rng.randf() < 0.5 else Vector2i(2, 1)


func build_level() -> void:
	# Acera norte: comercio de la Pérez, Basílica de San Francisco, Sagárnaga
	add_prop("res://scenes/props/PuestosPerez.tscn", Vector2(128, 192))
	add_prop("res://scenes/props/BasilicaSanFrancisco.tscn", Vector2(416, 192))
	add_prop("res://scenes/props/CasonaSagarnaga.tscn", Vector2(704, 192))
	add_facade("galeria", 960)
	add_facade("celulares", 1168)
	add_facade("pension", 1344)
	add_facade("ferreteria", 1536)
	for x in [272, 560, 840, 1088, 1440]:
		add_prop("res://scenes/props/Poste.tscn", Vector2(x, 226))
	add_prop("res://scenes/props/Basurero.tscn", Vector2(816, 226))
	add_city_prop("cajas_fruta", Vector2(1250, 234), Vector2(26, 6))
	add_city_prop("maceta", Vector2(1300, 230), Vector2(18, 6))
	add_city_prop("maceta", Vector2(1390, 230), Vector2(18, 6))
	# Plaza sur: rejas, jardines, bancas y el comercio popular de la Pérez
	for i in 8:
		add_prop("res://scenes/props/Reja.tscn", Vector2(656 + i * 32, 448))
	for at in [Vector2(704, 512), Vector2(800, 512)]:
		add_prop("res://scenes/props/Jardinera.tscn", at)
	for at in [Vector2(448, 480), Vector2(1408, 568), Vector2(624, 568)]:
		add_bench(at)
	for at in [Vector2(48, 560), Vector2(880, 560), Vector2(1216, 560), Vector2(1568, 544)]:
		add_prop("res://scenes/props/Arbol.tscn", at)
	add_prop("res://scenes/props/PuestoApi.tscn", Vector2(128, 480))
	add_prop("res://scenes/props/Basurero.tscn", Vector2(592, 480))
	add_prop("res://scenes/props/Caja.tscn", Vector2(240, 480))
	for at in [Vector2(1010, 476), Vector2(1112, 476)]:
		add_city_prop("toldo_ropa", at, Vector2(88, 8))
	add_city_prop("puesto_frutas", Vector2(1520, 472), Vector2(52, 8))
	add_city_prop("carrito_salchipapas", Vector2(288, 560), Vector2(44, 6))
	add_city_prop("carrito_helados", Vector2(968, 556), Vector2(36, 6))
	add_city_prop("aguayo_venta", Vector2(1224, 524), Vector2.ZERO)
	add_city_prop("aguayo_venta", Vector2(540, 556), Vector2.ZERO)
	add_city_prop("cajas_fruta", Vector2(1262, 456), Vector2(26, 6))
	for x in [176, 720, 1104, 1488]:
		add_city_prop("farol", Vector2(x, 412), Vector2(4, 4))
	var ropera := add_street_npc("ropera", "Vendedora de ropa", "senora", Vector2(1060, 492))
	ropera.set_facing(CharacterNPC.Facing.DOWN)
	register(ropera, "Hablar con la vendedora de ropa", func(): say([{"speaker": "VENDEDORA DE ROPA", "text": "¡Chompas, poleras, buzos! A ver, joven, ¿qué talla? Para usted le hago precio."}]))
	var papera := add_street_npc("papera", "Vendedora de papa", "cholita", Vector2(1254, 520))
	papera.set_facing(CharacterNPC.Facing.DOWN)
	register(papera, "Hablar con la vendedora", func(): say([{"speaker": "VENDEDORA", "text": "¡Chuño, tunta, papa holandesa! Llévese, caserito, que hoy está baratito."}]))

	# Cebras en ambos pasos
	for col in crossing_columns():
		var cw := add_crosswalk(col)
		var z := add_scene_npc("res://scenes/entities/NPCCebraVial.tscn", Vector2(cw.position.x + 44, SOUTH_WALK_Y + 4)) as NPCCebraVial
		z.wander_radius = 14.0
		z.calm_amount = 3.0
		z.crosswalk = cw
		cebras.append(z)
		register(z, "Pedir paso a la Cebra (PARE 7 s)", func():
			z.call_for_crossing()
			audio.play("whistle")
			hud.toast("¡PARE! El tráfico frena 7 s.", UIKit.GREEN))

	# Testigos
	var saltenera := add_scene_npc("res://scenes/entities/NPCSaltenera.tscn", Vector2(176, 494))
	saltenera.set("speed", 0.0)
	register(saltenera, "Preguntar a la salteñera", func(): _testimony(saltenera, "mi_saltenera", &"t_saltenera", "Su morral suena a llaves cuando camina.", "Salteñera"))
	var yatiri := add_scene_npc("res://scenes/entities/NPCYatiri.tscn", Vector2(1376, 500))
	yatiri.set("speed", 0.0)
	register(yatiri, "Preguntar al yatiri", func(): _testimony(yatiri, "mi_yatiri", &"t_yatiri", "Tiene los dedos negros de aceite.", "Yatiri"))
	var cholita := add_scene_npc("res://scenes/entities/NPCCholita.tscn", Vector2(960, 238))
	cholita.set("speed", 0.0)
	register(cholita, "Preguntar a la cholita", func(): _testimony(cholita, "mi_cholita", &"t_cholita", "Le brilla un diente de oro cuando se ríe.", "Cholita"))
	var apurado := add_street_npc("transeunte", "Transeúnte apurado", "pasajero", Vector2(1100, 392))
	apurado.modulate = Color("e6dccf")
	apurado.walk_speed = 52.0
	apurado.stop_rows.assign([-1])
	apurado.start_route([Vector2(1500, 392), Vector2(1020, 400)] as Array[Vector2], [1.5, 1.5] as Array[float])
	register(apurado, "Preguntar al transeúnte", func(): _testimony(apurado, "mi_pasajero", &"t_rumor", "Lo vieron cargando una caja blanca de cartón.", "Transeúnte apurado", false))

	# Vigilancia honesta: Guardia Municipal (plaza sur) y Policía de Tránsito (acera norte)
	var guardia := add_street_npc("guardia", "Guardia Municipal", "guardia_municipal", Vector2(560, 392))
	guardia.walk_speed = 28.0
	guardia.stop_rows.assign([3, StreetNPC.ROW_TALK])
	guardia.start_route([Vector2(1000, 396), Vector2(540, 392)] as Array[Vector2], [3.5, 3.5] as Array[float])
	_add_cone(guardia, 124.0, 0.6)
	register(guardia, "Hablar con el guardia", func(): say("mi_guardia"))
	var policia := add_street_npc("policia", "Policía de Tránsito", "policia_transito", Vector2(1100, 236))
	policia.walk_speed = 24.0
	policia.stop_rows.assign([StreetNPC.ROW_TALK, 3])
	policia.start_route([Vector2(1380, 236), Vector2(1020, 232)] as Array[Vector2], [3.0, 3.0] as Array[float])
	_add_cone(policia, 112.0, 0.6)
	register(policia, "Hablar con el policía", func(): say("mi_policia"))
	for w in watchers:
		w.stop_started.connect(func(_i): w.look_at_point(Vector2(w.position.x + randf_range(-60, 60), 320)))

	# Los cuatro hombres de gorra amarilla y negra
	_add_suspect("sospechoso_bolsa", "sospechoso_bolsa", [Vector2(300, 440), Vector2(560, 404), Vector2(470, 540)], [4.0, 4.0, 4.0])
	_add_suspect("sospechoso_morral", "sospechoso_morral", [Vector2(200, 236), Vector2(640, 232), Vector2(900, 240)], [4.0, 4.0, 4.0])
	_add_suspect("sospechoso_caja", "sospechoso_caja",
		[Vector2(1060, 236), Vector2(1216, 236), Vector2(1216, 392), Vector2(1440, 424), Vector2(1300, 470), Vector2(1216, 392), Vector2(1216, 236)],
		[4.0, 0.0, 0.0, 4.0, 4.0, 0.0, 0.0])
	choco = _add_suspect("choco", "choco_real",
		[Vector2(200, 430), Vector2(384, 392), Vector2(384, 236), Vector2(720, 240), Vector2(384, 236), Vector2(384, 392), Vector2(780, 410)],
		[4.5, 0.0, 0.0, 4.5, 0.0, 0.0, 4.5])
	choco.walk_speed = 34.0
	choco.flee_speed = 118.0

	# Tráfico denso y continuo en ambos sentidos: sin la Cebra, cruzar es un riesgo.
	add_traffic_lane(LANE_EAST_Y, 1, ["minibus_verde", "minibus_celeste", "minibus_rojo", "micro_azul", "taxi_blanco", "auto_rojo", "pumakatari", "taxi_radio", "auto_gris"], Vector2(0.9, 1.7))
	add_traffic_lane(LANE_WEST_Y, -1, ["minibus_verde", "micro_rojo", "taxi_blanco", "auto_verde", "minibus_celeste", "vagoneta_plata", "auto_beige", "taxi_radio"], Vector2(0.9, 1.7))
	setup_walkers([NORTH_WALK_Y + 4.0, SOUTH_WALK_Y + 8.0, SOUTH_WALK_Y + 26.0] as Array[float], 14, 9)

	player.position = Vector2(64, SOUTH_WALK_Y + 18)
	player.face(Vector2.RIGHT)
	_update_objective()
	say("mi_intro")


func _add_cone(npc: StreetNPC, reach: float, half: float) -> void:
	npc.cone = VisionCone.new()
	npc.cone.reach = reach
	npc.cone.half_angle = half
	npc.cone.show_behind_parent = true
	npc.add_child(npc.cone)
	watchers.append(npc)


func _add_suspect(id: String, sheet: String, points: Array, waits: Array) -> StreetNPC:
	var s := add_street_npc(id, "Hombre de gorra", sheet, points[0])
	var route: Array[Vector2] = []
	route.assign(points)
	var w: Array[float] = []
	w.assign(waits)
	s.walk_speed = randf_range(30.0, 38.0)
	s.stop_rows.assign([StreetNPC.ROW_DETAIL, StreetNPC.ROW_TALK])
	s.start_route(route, w, 0)
	s.stop_started.connect(_on_suspect_stop.bind(s))
	suspects.append(s)
	register(s, "Abordar al hombre de gorra", _approach.bind(s), func(): return s.visible and not dismissed.has(s.character_id), 34.0)
	return s


## A media parada alterna la fila de detalle con la de charla (2 s cada una).
func _on_suspect_stop(_index: int, s: StreetNPC) -> void:
	s.row_override = StreetNPC.ROW_DETAIL
	get_tree().create_timer(2.0, false).timeout.connect(_suspect_talk.bind(s.get_instance_id()))


func _suspect_talk(id: int) -> void:
	var s := instance_from_id(id) as StreetNPC
	if s and s.is_inside_tree() and s.is_stopped_at_point():
		s.row_override = StreetNPC.ROW_TALK
		s.anim_time = 0.0


# --- Testigos ----------------------------------------------------------------------

func _testimony(npc: Node, key: String, id: StringName, text: String, source: String, reliable := true) -> void:
	if npc.has_method("interact_with_player"):
		npc.call("interact_with_player", player)
	if npc is StreetNPC:
		npc.hold(3.0)
		npc.look_at_point(player.position)
	say(key, func():
		if not GameManager.has_note(id):
			testimonies += 1
		note(id, text, "testimonio", source, reliable)
		_update_objective()
		if npc is StreetNPC:
			npc.resume_route())


# --- Abordaje ----------------------------------------------------------------------

func _approach(s: StreetNPC) -> void:
	var was_route := s.mode == StreetNPC.Mode.ROUTE and not s.is_stopped_at_point()
	if s == choco and choco_state in [ChocoState.FLEEING, ChocoState.NERVOUS]:
		if player.sprinting:
			_choco_flee()
		else:
			_corner_choco()
		return
	s.hold(0.0)
	s.look_at_point(player.position)
	choose("Hombre de gorra amarilla y negra", [
		"Observarlo con calma",
		"«Busco un duplicado sin factura, vengo del cajón tres del Obelisco.»",
		"«Disculpe... ¿usted es El Choco?»",
		"Nada, seguir de largo",
	] as Array[String], func(i: int): _on_approach_choice(s, i, was_route))


func _on_approach_choice(s: StreetNPC, choice: int, _was_route: bool) -> void:
	match choice:
		0:
			say([{"speaker": "SAMUEL · OBSERVACIÓN", "text": _observation(s)}], func(): _release(s))
		1:
			if s == choco:
				if _watched():
					say("mi_choco_vigilado", func(): _choco_flee())
				else:
					_close_deal()
			else:
				GameManager.add_suspicion(WRONG_SENA_PENALTY)
				audio.play("whistle")
				var key := "mi_falso_sena_" + s.character_id.get_slice("_", 1)
				say(key, func(): _dismiss(s))
		2:
			if s == choco:
				say("mi_choco_pregunta", func(): _choco_flee())
			else:
				GameManager.add_suspicion(WRONG_QUESTION_PENALTY)
				say("mi_falso_pregunta", func(): _release(s))
		_:
			_release(s)


func _observation(s: StreetNPC) -> String:
	var text := "Gorra amarilla y negra. "
	match s.character_id:
		"sospechoso_bolsa":
			text += "Bolsa de mercado a rayas, con cebollín. Manos limpias."
		"sospechoso_morral":
			text += "Morral azul nuevito; adentro, cuadernos. Manos limpias."
		"sospechoso_caja":
			text += "Carga una caja blanca de cartón con cinta. Manos limpias."
		"choco":
			text += "Morral gastado: algo metálico tintinea. Dedos negros de grasa."
	if laugh_seen.get(s.character_id, false):
		text += " Al reír: " + ("¡un diente de oro!" if s == choco else "dientes comunes.")
	else:
		text += " Aún no lo viste reír."
	return text


func _release(s: StreetNPC) -> void:
	if not is_instance_valid(s) or s == choco and choco_state in [ChocoState.FLEEING, ChocoState.DONE]:
		return
	if s == choco and choco_state == ChocoState.CORNERED:
		return
	s.resume_route()


func _dismiss(s: StreetNPC) -> void:
	dismissed.append(s.character_id)
	s.say("¡Qué gente!", 1.6)
	var edge := Vector2(-40.0 if s.position.x < world_width / 2.0 else world_width + 40.0, s.position.y if not is_on_road(s.position) else SOUTH_WALK_Y + 10.0)
	s.leave_to(edge, 70.0)
	hud.toast("Ese no era. Sospecha +%d" % int(WRONG_SENA_PENALTY), UIKit.RED)
	_update_objective()


## ¿Algún cono de guardia/policía apunta a Samuel o a El Choco?
func _watched() -> bool:
	for w in watchers:
		if w.cone.sees(player) or w.cone.sees(choco):
			return true
	return false


# --- El Choco: huida, nervios y acorralamiento --------------------------------------------

func _choco_flee() -> void:
	if choco_state == ChocoState.DONE:
		return
	choco_state = ChocoState.FLEEING
	choco.say("¡!", 1.2)
	audio.play("clink")
	var north := choco.position.y < (ROAD_TOP + ROAD_BOTTOM) / 2.0
	var right := choco.position.x > world_width / 2.0
	var cross_x := clampf(choco.position.x + (60.0 if right else -60.0), 120.0, world_width - 120.0)
	# Evita usar el paso de cebra: cruza a media calzada (por eso necesitas a la Cebra).
	for cw in crosswalks:
		if absf(cross_x - cw.position.x) < 60.0:
			cross_x = cw.position.x + (90.0 if cross_x >= cw.position.x else -90.0)
	var other_side_y := SOUTH_WALK_Y + 20.0 if north else NORTH_WALK_Y
	if north:
		_flee_hideout = Vector2(1500.0 if right else 96.0, 440.0)
	else:
		_flee_hideout = Vector2(1500.0 if right else 96.0, NORTH_WALK_Y)
	choco.flee_to(Vector2(cross_x, other_side_y))
	if not choco.arrived.is_connected(_on_choco_arrived):
		choco.arrived.connect(_on_choco_arrived)
	hud.toast("¡El Choco huye! Usa la Cebra para cruzar.", UIKit.RED)
	set_objective("¡Se escapa! Cruza con ayuda de la Cebra y córtale el paso caminando.")


func _on_choco_arrived(point: Vector2) -> void:
	if choco_state != ChocoState.FLEEING:
		return
	if point.distance_to(_flee_hideout) > 2.0:
		choco.flee_to(_flee_hideout)
		choco.current_speed = choco.flee_speed * 0.8
	else:
		choco_state = ChocoState.NERVOUS
		nervous_time = 10.0
		choco.hold(10.0, -1)
		choco.set_facing(CharacterNPC.Facing.DOWN)
		choco.say("¡!", 1.0)


func _corner_choco() -> void:
	choco_state = ChocoState.CORNERED
	cornered_time = 22.0
	choco.hold(22.0, -1)
	choco.look_at_point(player.position)
	say("mi_choco_acorralado", _update_objective)


func _tick_choco(delta: float) -> void:
	var d := choco.position.distance_to(player.position)
	match choco_state:
		ChocoState.ROUTINE:
			if player.sprinting and d < ALERT_RADIUS:
				_choco_flee()
		ChocoState.FLEEING:
			# Cruzando la avenida al otro lado: si le cortas el paso caminando, se rinde.
			var crossed := absf(choco.position.y - player.position.y) < 40.0 and not is_on_road(choco.position)
			if crossed and d < CORNER_RADIUS and not player.sprinting:
				_corner_choco()
		ChocoState.NERVOUS:
			nervous_time -= delta
			if d < CORNER_RADIUS and not player.sprinting:
				_corner_choco()
			elif player.sprinting and d < ALERT_RADIUS:
				_choco_flee()
			elif nervous_time <= 0.0:
				choco_state = ChocoState.ROUTINE
				choco.resume_route()
				_update_objective()
		ChocoState.CORNERED:
			cornered_time -= delta
			if player.sprinting and d < ALERT_RADIUS:
				_choco_flee()
			elif cornered_time <= 0.0:
				choco_state = ChocoState.ROUTINE
				choco.resume_route()
				_update_objective()
	# Tintineo metálico del morral cuando camina cerca
	if choco.is_moving and d < 110.0 and choco_state != ChocoState.DONE:
		_clink_timer -= delta
		if _clink_timer <= 0.0:
			_clink_timer = 1.1
			audio.play("clink")
			_float_text(choco.position + Vector2(10, -40), "tlin")


func _float_text(at: Vector2, text: String) -> void:
	var l := Label.new()
	l.text = text
	l.position = at
	l.add_theme_font_size_override("font_size", 16)
	l.add_theme_color_override("font_color", Color("d8dde6"))
	l.add_theme_color_override("font_outline_color", Color("1a1d24"))
	l.add_theme_constant_override("outline_size", 3)
	l.z_index = 10
	add_child(l)
	var tween := l.create_tween()
	tween.tween_property(l, "position:y", at.y - 12.0, 0.7)
	tween.parallel().tween_property(l, "modulate:a", 0.0, 0.7)
	tween.tween_callback(l.queue_free)


# --- Trato -------------------------------------------------------------------------

func _close_deal() -> void:
	choco_state = ChocoState.DONE
	choco.hold(0.0, StreetNPC.ROW_TALK)
	choco.look_at_point(player.position)
	say("mi_choco_trato", func():
		GameManager.inventory["has_mm_template"] = true
		hud.toast("Recibiste: plantilla milimetrada", UIKit.GREEN)
		audio.play("stamp")
		var advance := GameManager.spend_money(10)
		if advance:
			GameManager.inventory["choco_advance_paid"] = 10
			audio.play("coin")
		say("mi_choco_tarifa_adelanto" if advance else "mi_choco_tarifa_fiado", func():
			GameManager.complete_plan(&"trato_choco")
			note(&"choco_trato", "El Choco talla la llave con foto a escala (frente y dorso) sobre la plantilla. 40 Bs. el viernes.", "plan", "El Choco")
			say("mi_choco_cierre", func():
				choco.leave_to(Vector2(1180, 196), 40.0)
				complete_stage())))


# --- Bucle -------------------------------------------------------------------------

func level_process(delta: float) -> void:
	var in_cone := false
	for w in watchers:
		var sees := w.cone.sees(player)
		w.cone.alerted = sees and player.sprinting
		if sees:
			in_cone = true
	if in_cone and player.sprinting:
		GameManager.add_suspicion(SPRINT_IN_CONE_RATE * delta)
	else:
		GameManager.add_suspicion(-1.0 * delta)
	for s in suspects:
		if s.visible and s.row_override == StreetNPC.ROW_TALK and s.position.distance_to(player.position) < 150.0:
			if not laugh_seen.get(s.character_id, false):
				laugh_seen[s.character_id] = true
				if s == choco:
					hud.toast("¡Destello dorado en su sonrisa!", Color("f0c566"))
	_tick_choco(delta)
	var zone := "ZONA VIGILADA" if in_cone else "esquina tranquila"
	hud.set_status("E · hablar / abordar   Shift · correr   Esc · libreta        " + zone)


func on_reckless_crossing() -> void:
	GameManager.add_suspicion(14.0)
	for w in watchers:
		if w.cone.sees(player):
			w.say("¡Por la cebra, joven!", 1.6)
			GameManager.add_suspicion(8.0)
			break


func _update_objective() -> void:
	if choco_state == ChocoState.FLEEING:
		return
	if choco_state == ChocoState.CORNERED:
		set_objective("El Choco te escucha. Dile la seña... si nadie está mirando.")
		return
	if testimonies < 2:
		set_objective("Pregunta a la gente de la Pérez por El Choco (%d testimonios). Esc: libreta." % testimonies)
	else:
		set_objective("Compara a los de gorra con tu libreta. Abórdalo caminando y sin guardias.")


func caught_reason() -> String:
	return "Entre acusaciones y carreras, el guardia municipal te pidió acompañarlo. El Choco no se acercará a la Pérez hoy."
