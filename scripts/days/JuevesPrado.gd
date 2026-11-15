extends DayLevel
## JUEVES · Tarde en El Prado Paceño (Av. 16 de Julio) — "El Sobrino de la Cafetería".
## Mapa más extenso del juego (3200x960 · 100x30 tiles · >3.3x mayor que Martes/Miércoles):
## - Acera Norte con edificios reales de La Paz (Edif. Alameda, Multicentro, Discolandia +
##   Edif. 16 de Julio, Brosso, Cine Monje Campero, Pizzas Pelis, Galería El Prado,
##   Cafetería Doña Julia, Valdivia S.A., Banco BISA, Bits & Ice, Burger Queen,
##   Hotel Plaza, Basílica María Auxiliadora).
## - Calzada Norte: 3 carriles de subida (hacia Obelisco, dir = -1).
## - Paseo Peatonal Central (La Alameda): jardineras republicanas de piedra y forjado verde,
##   árboles frondosos, faroles de 5 globos, bancas clásicas, fuentes y bandadas de palomas.
## - Calzada Sur: 3 carriles de bajada (hacia Plaza del Estudiante, dir = +1).
## - Acera Sur con plazoletas comerciales y fachadas emblemáticas.
## - Interior explorable de la Cafetería de Doña Julia (480x288 px en coordenadas de sub-escenario).

enum Phase { EXPLORE, SHIFT, CONTADOR, CLOSE }

const PRADO_TILESET := preload("res://assets/tilesets/prado.tres")
const TRAY_HUD_SCRIPT := preload("res://scripts/ui/TrayHUD.gd")
const ORDER_BUBBLE_SCRIPT := preload("res://scripts/ui/OrderBubble.gd")
const COFFEE_MINIGAME_SCRIPT := preload("res://scripts/ui/CoffeeMinigame.gd")
const ESCOLTA_PENALTY := 12.0
const JAYWALK_PENALTY := 10.0

## Coordenadas Y del perfil transversal (30 filas × 32 px = 960 px)
const PRADO_NORTH_WALK_Y := 236.0
const PRADO_N_ROAD_TOP := 288.0
const PRADO_N_ROAD_BOT := 416.0
const N_LANE_FAST := 316.0
const N_LANE_MID := 352.0
const N_LANE_SLOW := 388.0

const PRADO_PASEO_NORTH_Y := 480.0
const PRADO_PASEO_SOUTH_Y := 580.0

const PRADO_S_ROAD_TOP := 640.0
const PRADO_S_ROAD_BOT := 768.0
const S_LANE_FAST := 668.0
const S_LANE_MID := 704.0
const S_LANE_SLOW := 744.0

const PRADO_SOUTH_WALK_Y := 885.0

## Coordenadas del interior de la tienda (sub-área aislada)
const SHOP_ORIGIN := Vector2(1600, -400)
const SHOP_DOOR_INSIDE := Vector2(1640, -135)
const SHOP_DOOR_OUTSIDE := Vector2(1930, 235)
const SHOP_COUNTER_DELIVERY := Vector2(1880, -225)
const SHOP_COUNTER_CUSTOMER := Vector2(1880, -165)

const CROSS_STREETS := [
	{
		"name": "Cruce Oeste",
		"col": 17,
		"tiles": 5,
		"x": 624.0,
		"half_w": 80.0,
		"offset": 2.0,
	},
	{
		"name": "Cruce Central",
		"col": 47,
		"tiles": 6,
		"x": 1600.0,
		"half_w": 96.0,
		"offset": 0.0,
	},
	{
		"name": "Cruce Este",
		"col": 78,
		"tiles": 5,
		"x": 2576.0,
		"half_w": 80.0,
		"offset": 4.5,
	},
]

const SHOP_CUSTOMERS := [
	{
		"id": "oficinista_b3",
		"name": "Don Gonzalo",
		"title": "Oficinista de Valdivia",
		"sheet": "oficinista",
		"line": "¡Buenas tardes! Una de carne bien picante y un café negro, por favor.",
		"order": ["saltena_carne", "cafe_negro"],
		"pay": 14,
	},
	{
		"id": "cajera_bisa",
		"name": "Mariana",
		"title": "Cajera de la Zona Comercial",
		"sheet": "senora",
		"line": "Una llauchita caliente recién salida y una porción de queque, por favor.",
		"order": ["llaucha", "queque"],
		"pay": 12,
	},
	{
		"id": "estudiante_umsa",
		"name": "Carlos",
		"title": "Estudiante UMSA",
		"sheet": "estudiante",
		"line": "Hola, hermano. Dos de pollo al paso por favor, que llego tarde al Monoblock.",
		"order": ["saltena_pollo", "saltena_pollo"],
		"pay": 14,
	},
	{
		"id": "profesora_prado",
		"name": "Sra. Beatriz",
		"title": "Profesora de Secundaria",
		"sheet": "cholita",
		"line": "Buenas tardes, joven. Una salteñita de carne y una llaucha para llevar.",
		"order": ["saltena_carne", "llaucha"],
		"pay": 12,
	},
	{
		"id": "bancario_bisa",
		"name": "Don Raúl",
		"title": "Funcionario Bancario",
		"sheet": "oficinista",
		"line": "Hola muchacho, un cafecito negro bien pasado y una salteña de carne, por favor.",
		"order": ["cafe_negro", "saltena_carne"],
		"pay": 14,
	},
	{
		"id": "contador_mendez",
		"name": "Lic. Méndez",
		"title": "Contador de Valdivia",
		"sheet": "contador",
		"line": "Buenas tardes, Doña Julia. Mi café negro bien caliente y mi porción de queque casero.",
		"order": ["cafe_negro", "queque"],
		"pay": 16,
	},
]

var phase: Phase = Phase.EXPLORE
var is_inside_shop := false

var julia: StreetNPC
var escolta_lobby: StreetNPC
var escolta_visit: StreetNPC
var contador: StreetNPC
var portero: StreetNPC
var florista: StreetNPC
var lustrabotas: CharacterBody2D
var varita: StreetNPC
var intersections: Array[SemaforoIntersection] = []

var shop_room: Node2D
var tray_hud: Control
var counter_ui: CounterOrderUI
var _key_card: Panel

var active_customer: StreetNPC
var active_bubble: Node2D
var active_order: Dictionary = {}
var exact_drinks_count := 0
var current_customer_idx := 0
var pending_cash := 0
var accumulated_cash := 0
var cash_dish_prop: Node2D
var cash_register_label: Label

var _bench_heard := false
var _escolta_cooldown := 0.0
var _jaywalk_cooldown := 0.0
var _shift_started := false

var ambient_vendors: Array[Dictionary] = []
var ambient_shout_timer := 3.5
var transit_stops: Array[Dictionary] = []


func _init() -> void:
	world_width = 3200
	world_height = 960
	stage_title = "JUEVES  ·  EL PRADO (AV. 16 DE JULIO)  ·  15:30"
	dialogue_file = "res://data/dialogues/jueves.json"


func crossing_columns() -> Array[int]:
	return [17, 47, 78]


func _cross_info(col: int) -> Dictionary:
	for cs in CROSS_STREETS:
		var c0: int = cs["col"]
		var n: int = cs["tiles"]
		if col >= c0 and col < c0 + n:
			return {"in_cross": true, "cc": col - c0, "cs": cs}
	return {"in_cross": false, "cc": -1, "cs": {}}


func _build_floor() -> void:
	floor_layer = TileMapLayer.new()
	floor_layer.name = "Suelo"
	floor_layer.tile_set = PRADO_TILESET
	add_child(floor_layer)
	var cols := world_width / TILE
	var rows := world_height / TILE
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("el_prado_16_julio")

	for x in range(cols):
		var c_info := _cross_info(x)
		var in_cross: bool = c_info["in_cross"]
		var cc: int = c_info["cc"]
		var cs: Dictionary = c_info.get("cs", {})

		for y in range(rows):
			var atlas: Vector2i
			if in_cross:
				var tiles_count: int = int(cs.get("tiles", 5))
				if y <= 8:
					atlas = Vector2i(4, 0)
				elif y >= 9 and y <= 12:
					if cc == 0:
						atlas = Vector2i(6, 1)
					elif cc == tiles_count - 1:
						atlas = Vector2i(7, 2)
					else:
						atlas = Vector2i(5, 1)
				elif y == 13:
					atlas = Vector2i(4, 0)
				elif y >= 14 and y <= 18:
					atlas = Vector2i(0, 0) if (x + y) % 2 == 0 else Vector2i(1, 0)
				elif y == 19:
					atlas = Vector2i(4, 0)
				elif y >= 20 and y <= 23:
					if cc == 0:
						atlas = Vector2i(6, 1)
					elif cc == tiles_count - 1:
						atlas = Vector2i(7, 2)
					else:
						atlas = Vector2i(5, 1)
				elif y == 24:
					atlas = Vector2i(4, 0)
				else:
					atlas = Vector2i(2, 0) if rng.randf() < 0.75 else Vector2i(3, 0)
			else:
				if y <= 7:
					atlas = Vector2i(2, 0) if rng.randf() < 0.8 else Vector2i(3, 0)
				elif y == 8:
					atlas = Vector2i(0, 1)
				elif y >= 9 and y <= 12:
					var is_stop := false
					for c_item in CROSS_STREETS:
						if x == int(c_item["col"]) + int(c_item["tiles"]):
							is_stop = true
							break
					if is_stop:
						atlas = Vector2i(5, 2)
					elif y == 10 or y == 11:
						atlas = Vector2i(4, 1)
					else:
						atlas = Vector2i(6, 0) if rng.randf() < 0.04 else Vector2i(5, 0)
				elif y == 13:
					atlas = Vector2i(1, 1)
				elif y >= 14 and y <= 18:
					atlas = Vector2i(0, 0) if (x + y) % 2 == 0 else Vector2i(1, 0)
				elif y == 19:
					atlas = Vector2i(0, 1)
				elif y >= 20 and y <= 23:
					var is_stop := false
					for c_item in CROSS_STREETS:
						if x == int(c_item["col"]) - 1:
							is_stop = true
							break
					if is_stop:
						atlas = Vector2i(4, 2)
					elif y == 21 or y == 22:
						atlas = Vector2i(4, 1)
					else:
						atlas = Vector2i(6, 0) if rng.randf() < 0.04 else Vector2i(5, 0)
				elif y == 24:
					atlas = Vector2i(1, 1)
				else:
					atlas = Vector2i(2, 0) if rng.randf() < 0.8 else Vector2i(3, 0)

			floor_layer.set_cell(Vector2i(x, y), 0, atlas)


func add_city_prop(sprite_name: String, at: Vector2, collision_size := Vector2.ZERO) -> Node2D:
	var path := CITY_PROPS % sprite_name
	var tex: Texture2D = load(path)
	if tex == null:
		push_warning("Falta sprite de ciudad: %s" % path)
		return Node2D.new()
	var p: Prop = PROP_SCRIPT.new()
	p.texture = tex
	p.position = at
	p.solid = collision_size != Vector2.ZERO
	p.collision_size = collision_size
	world.add_child(p)
	return p


func add_facade(sprite_name: String, center_x: float) -> Node2D:
	var path := CITY_PROPS % sprite_name
	var tex: Texture2D = load(path)
	if tex == null:
		push_warning("Falta fachada de El Prado: %s" % path)
		return Node2D.new()
	var p: Prop = PROP_SCRIPT.new()
	p.texture = tex
	p.position = Vector2(center_x, 192)
	p.solid = true
	p.collision_size = Vector2(tex.get_width(), 30)
	world.add_child(p)
	return p


class StoppedTransit extends StaticBody2D:
	var move_direction := Vector2.RIGHT
	var solid: bool = true:
		set(val):
			solid = val
			if is_instance_valid(col_shape):
				col_shape.disabled = not val
	var col_shape: CollisionShape2D
	var sprite: Sprite2D
	var blink: Node2D


func add_stopped_transit(vehicle_sprite: String, at: Vector2, route_text: String) -> StoppedTransit:
	var path := "res://assets/sprites/vehicles/v2/%s.png" % vehicle_sprite
	var tex: Texture2D = load(path)
	if tex == null:
		push_warning("Falta sprite de transporte detenido: %s" % path)
		return null

	var st := StoppedTransit.new()
	st.name = "StoppedTransit_" + vehicle_sprite
	st.position = at
	st.collision_layer = 1
	st.collision_mask = 0
	st.move_direction = Vector2.RIGHT
	st.set_meta("vehicle_variant", vehicle_sprite)
	st.add_to_group("traffic")
	st.add_to_group("traffic_obstacle")

	var w := tex.get_width() / 2.0
	var h := float(tex.get_height())
	st.set_meta("half_length", w * 0.5)

	var spr := Sprite2D.new()
	spr.name = "Sprite2D"
	spr.texture = tex
	spr.hframes = 2
	spr.frame = 0
	spr.offset = Vector2(0, -h * 0.5 + 1.0)
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	st.add_child(spr)
	st.sprite = spr

	var col := CollisionShape2D.new()
	col.name = "CollisionShape2D"
	var shape := RectangleShape2D.new()
	shape.size = Vector2(w - 8.0, 16.0)
	col.shape = shape
	col.position = Vector2(0, -9.0)
	st.add_child(col)
	st.col_shape = col

	# Letrero de ruta en el parabrisas
	var lbl := Label.new()
	lbl.name = "RouteLabel"
	lbl.text = route_text
	lbl.position = Vector2(-w * 0.5 + 6.0, -h + 2.0)
	lbl.add_theme_font_size_override("font_size", 8)
	lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.2, 1.0))
	lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	lbl.add_theme_constant_override("shadow_offset_x", 1)
	lbl.add_theme_constant_override("shadow_offset_y", 1)
	st.add_child(lbl)

	# Luces intermitentes de parada (hazard blinkers)
	var blink := Node2D.new()
	blink.name = "HazardBlinkers"
	st.add_child(blink)
	st.blink = blink

	var timer := Timer.new()
	timer.wait_time = 0.5
	timer.autostart = true
	timer.timeout.connect(func(): if is_instance_valid(blink): blink.visible = not blink.visible)
	st.add_child(timer)

	var lamp_front := ColorRect.new()
	lamp_front.color = Color(1.0, 0.65, 0.0, 0.95)
	lamp_front.size = Vector2(4, 4)
	lamp_front.position = Vector2(w * 0.5 - 6.0, -14.0)
	blink.add_child(lamp_front)

	var lamp_rear := ColorRect.new()
	lamp_rear.color = Color(1.0, 0.65, 0.0, 0.95)
	lamp_rear.size = Vector2(4, 4)
	lamp_rear.position = Vector2(-w * 0.5 + 2.0, -14.0)
	blink.add_child(lamp_rear)

	world.add_child(st)
	return st


func build_level() -> void:
	camera.position = Vector2(0, -10)
	if is_instance_valid(player):
		player.position = Vector2(24, PRADO_SOUTH_WALK_Y)
		player.face(Vector2.RIGHT)
		camera.reset_smoothing()
		call_deferred("_start_intro_walk")

	# --- 1. ACERA NORTE CONTINUA (3200 px con 3 bocacalles reales) ---
	add_facade("edif_alameda", 128)                # 0..256 (Edificio Alameda 1967)
	add_facade("edif_multicentro", 400)            # 256..544 (Torre Cristal Turquesa)
	# Cruce 1: Calle Loayza (544..704 = 160 px)
	add_city_prop("bocacalle_loayza", Vector2(624, 192), Vector2.ZERO)
	add_facade("edif_16julio_discolandia", 816)    # 704..928 (224 px)
	add_facade("heladeria_brosso", 1024)           # 928..1120 (192 px)
	add_facade("cine_monje", 1216)                 # 1120..1312 (192 px)
	add_facade("pizzeria_pelis", 1408)             # 1312..1504 (192 px)
	# Cruce 2: Calle Bueno (1504..1696 = 192 px)
	add_city_prop("bocacalle_bueno", Vector2(1600, 192), Vector2.ZERO)
	# BLOQUE 3 NORTE: 800 px exactos entre Bueno y Reyes Ortiz (1696..2496)
	add_facade("galeria_prado_128", 1760)          # 1696..1824 (128 px, Galería El Prado + BAÑOS ->)
	add_facade("tienda_julia_facade", 1896)        # 1824..1968 (144 px, Cafetería Doña Julia)
	add_facade("edif_valdivia_208", 2072)          # 1968..2176 (208 px, Inversiones Valdivia S.A. + CARGA)
	add_facade("heladeria_bits_and_ice_160", 2256) # 2176..2336 (160 px, Bits & Ice)
	add_facade("fastfood_burger_queen_160", 2416)  # 2336..2496 (160 px, Burger Queen)
	# Cruce 3: Calle Reyes Ortiz (2496..2656 = 160 px)
	add_city_prop("bocacalle_reyes", Vector2(2576, 192), Vector2.ZERO)
	add_facade("hotel_plaza", 2784)                # 2656..2912 (Hotel Plaza con Pizza Cono en PB)
	add_facade("basilica_maria_aux", 3056)         # 2912..3200 (Basílica María Auxiliadora 1945)

	# Puerta exterior de la tienda de Doña Julia
	var door_out := Node2D.new()
	door_out.name = "PuertaTiendaExterior"
	door_out.position = SHOP_DOOR_OUTSIDE
	world.add_child(door_out)
	register(door_out, "Entrar a la Cafetería de Doña Julia", enter_shop, func(): return not is_inside_shop, 48.0)

	# Vendedor NPC de Pizza Cono integrado en la planta baja del Hotel Plaza (x = 2724, y = 202)
	var pizzero_cono := add_street_npc("vendedor_pizzacono", "Pizzero de Pizza Cono", "pizzero", Vector2(2724, 202))
	pizzero_cono.set_facing(CharacterNPC.Facing.DOWN)
	pizzero_cono.collision_layer = 1
	register(pizzero_cono, "Comprar Pizza Cono de Puerquito (5 Bs.)", func():
		if GameManager.money_bs >= 5:
			GameManager.add_money(-5)
			GameManager.add_suspicion(-8.0)
			GameManager.add_energy(45.0)
			hud.toast("Pizza Cono caliente (+45 Energía, -8 Sospecha)", UIKit.GREEN)
			say("ju_pizzacono")
		else:
			hud.toast("Cuesta 5 Bs. el pizza cono.", UIKit.MUTED),
		Callable(), 52.0)

	# --- 2. ACERA SUR CONTINUA (3200 px con Balaustrada Republicana y Faroles) ---
	for bx in range(64, 3200, 128):
		add_city_prop("balaustrada_sur", Vector2(bx, 940), Vector2.ZERO)

	# Muro perimetral sur para no salir del mapa
	var walls_sur := StaticBody2D.new()
	walls_sur.name = "ParedBalaustradaSur"
	world.add_child(walls_sur)
	_add_wall_shape(walls_sur, Vector2(1600, 952), Vector2(3200, 24))

	# Faroles coloniales en la acera sur
	for x in [248, 520, 780, 1180, 1480, 1780, 2180, 2480, 2780, 3080]:
		add_prop("res://scenes/props/Poste.tscn", Vector2(x, 820))

	# Bancas de descanso en la Acera Sur
	for bx in [660, 1020, 1600, 2220, 2600]:
		add_bench(Vector2(bx, 890))

	# --- 3. CALZADA NORTE Y CALZADA SUR ---
	var north_lanes: Array[float] = [N_LANE_FAST, N_LANE_MID, N_LANE_SLOW]
	var south_lanes: Array[float] = [S_LANE_FAST, S_LANE_MID, S_LANE_SLOW]
	_add_traffic_system(north_lanes, south_lanes)

	# --- 4. CRUCES TRANSVERSALES VIVOS ---
	_build_intersections()

	# --- 5. LOCALES DE BLOQUE 3 NORTE ---
	# Cajas de archivo en la rampa de carga de Valdivia
	var cajas := add_city_prop("cajas_archivo", Vector2(2130, 212), Vector2(36, 12))
	cajas.name = "CajasArchivo"
	register(cajas, "Inspeccionar cajas de carga", func():
		note(&"valdivia_rampa", "Cajas mal estibadas junto a la rampa de carga de Valdivia (útil para distraer).", "prado", "Reconocimiento")
		say("ju_valdivia_rampa"),
		Callable(), 54.0)

	var bano_anchor := Node2D.new()
	bano_anchor.name = "PasajeBanos"
	bano_anchor.position = Vector2(1760, 210)
	world.add_child(bano_anchor)
	register(bano_anchor, "Inspeccionar pasaje a baños", func():
		note(&"galeria_bano", "La Galería El Prado junto al cruce tiene pasaje directo al baño trasero.", "prado", "Reconocimiento")
		say("ju_galeria_bano"),
		Callable(), 44.0)

	escolta_lobby = add_street_npc("escolta_lobby", "Escolta de Valdivia", "escolta", Vector2(2030, 218))
	escolta_lobby.hold(0.0, StreetNPC.ROW_DETAIL, 3.0)
	escolta_lobby.set_facing(CharacterNPC.Facing.DOWN)
	escolta_lobby.cone = VisionCone.new()
	escolta_lobby.cone.reach = 36.0
	escolta_lobby.cone.half_angle = 0.65
	escolta_lobby.cone.direction = Vector2.DOWN
	escolta_lobby.cone.tint = Color(0.86, 0.35, 0.25, 0.20)
	escolta_lobby.cone.show_behind_parent = true
	escolta_lobby.add_child(escolta_lobby.cone)
	register(escolta_lobby, "Hablar con el escolta", func(): say("ju_escolta_hablar"))

	# Bits and Ice (160 px, centro 2256)
	var bits_anchor := Node2D.new()
	bits_anchor.name = "BitsAndIceAnchor"
	bits_anchor.position = Vector2(2256, 212)
	world.add_child(bits_anchor)
	register(bits_anchor, "Comprar Paleta Bits & Ice (3 Bs.)", func():
		if GameManager.money_bs >= 3:
			GameManager.add_money(-3)
			GameManager.add_suspicion(-6.0)
			GameManager.add_energy(30.0)
			hud.toast("Paleta refrescante (+30 Energía, -6 Sospecha)", UIKit.GREEN)
			say("ju_bits_and_ice")
		else:
			hud.toast("Cuesta 3 Bs. la paleta de helado.", UIKit.MUTED),
		Callable(), 46.0)

	# Burger Queen (160 px, centro 2416)
	var queen_anchor := Node2D.new()
	queen_anchor.name = "BurgerQueenAnchor"
	queen_anchor.position = Vector2(2416, 212)
	world.add_child(queen_anchor)
	register(queen_anchor, "Comprar Combo Queen Doble (6 Bs.)", func():
		if GameManager.money_bs >= 6:
			GameManager.add_money(-6)
			GameManager.add_suspicion(-9.0)
			GameManager.add_energy(55.0)
			hud.toast("Combo Queen a la parrilla (+55 Energía, -9 Sospecha)", UIKit.GREEN)
			say("ju_burger_queen")
		else:
			hud.toast("Cuesta 6 Bs. el combo de hamburguesa.", UIKit.MUTED),
		Callable(), 46.0)

	# --- 6. PASEO PEATONAL CENTRAL ("LA ALAMEDA") ---
	# Monumentos, Fuentes, Jardineras Republicanas y Árboles Frondosos
	add_city_prop("obelisco_grande", Vector2(128, 544), Vector2(72, 16))
	add_city_prop("fuente", Vector2(880, 544), Vector2(104, 16))
	add_city_prop("monumento_colon", Vector2(1248, 544), Vector2(68, 16))
	add_city_prop("monumento", Vector2(2160, 544), Vector2(54, 12))
	add_city_prop("fuente", Vector2(2848, 544), Vector2(104, 16))

	for jx in [260, 430, 740, 1040, 1380, 1720, 2020, 2300, 2680, 3020]:
		add_city_prop("jardinera_alameda_rejas", Vector2(jx, 544), Vector2(120, 16))

	for ax in [180, 350, 520, 840, 1140, 1340, 1500, 1860, 2180, 2460, 2760, 3080]:
		add_city_prop("arbol_prado_frondoso", Vector2(ax, 520), Vector2(16, 8))

	for px in [210, 480, 800, 1136, 1660, 2096, 2600, 2944]:
		add_city_prop("palmera_prado", Vector2(px, 526), Vector2(16, 8))
	for px in [340, 960, 1312, 1940, 2224, 2760, 3100]:
		add_city_prop("pino_prado", Vector2(px, 530), Vector2(18, 8))

	for fx in [200, 460, 710, 1060, 1410, 1676, 1948, 2256, 2580, 2890, 3140]:
		add_city_prop("farol_prado_5globos", Vector2(fx, 456), Vector2(8, 4))
		add_city_prop("farol_prado_5globos", Vector2(fx, 596), Vector2(8, 4))

	# Bancas interactivas
	for bx in [320, 740, 1080, 1380, 1716, 2040, 2320, 2700, 3020]:
		var b := add_bench(Vector2(bx, 484 if (bx / 100) % 2 == 0 else 574))
		b.texture = load("res://assets/sprites/props/city/banca_alameda.png")
		b.collision_size = Vector2(40, 8)

	# Bandadas de palomas urbanas
	var pigeon_coords := [
		Vector2(840, 520), Vector2(860, 535), Vector2(890, 515), Vector2(910, 530),
		Vector2(930, 522), Vector2(950, 535), Vector2(1180, 525), Vector2(1220, 530),
		Vector2(1260, 520), Vector2(1440, 528), Vector2(1470, 532), Vector2(1760, 520),
		Vector2(1880, 530), Vector2(2120, 525), Vector2(2640, 530), Vector2(2860, 522)
	]
	for p_pos in pigeon_coords:
		var paloma := PalomaPrado.new()
		paloma.position = p_pos
		paloma.player_ref = player
		world.add_child(paloma)

	# --- 7. COMERCIO Y PERSONAJES DEL PRADO ---
	var disco := add_street_npc("discolandia_npc", "Encargado Discolandia", "oficinista", Vector2(790, 226))
	disco.set_facing(CharacterNPC.Facing.DOWN)
	register(disco, "Mirar vinilos en Discolandia", func(): say("ju_discolandia"))

	var brosso_npc := add_street_npc("brosso_npc", "Heladero Brosso", "heladero", Vector2(1024, 224))
	brosso_npc.set_facing(CharacterNPC.Facing.DOWN)
	register(brosso_npc, "Comprar Copa Brosso (5 Bs.)", func():
		if GameManager.money_bs >= 5:
			GameManager.add_money(-5)
			GameManager.add_suspicion(-8.0)
			GameManager.add_energy(45.0)
			hud.toast("Copa helada Brosso (+45 Energía, -8 Sospecha)", UIKit.GREEN)
			say("ju_heladeria_brosso")
		else:
			hud.toast("Cuesta 5 Bs. la copa de helado.", UIKit.MUTED),
		Callable(), 46.0)

	portero = add_street_npc("portero_monje", "Portero del Cine", "portero_cine", Vector2(1216, 224))
	portero.set_facing(CharacterNPC.Facing.DOWN)
	register(portero, "Hablar con el portero del cine", func():
		note(&"cine_horario", "A las 17:15 en punto baja el contador de Valdivia hacia El Prado.", "prado", "Portero del cine")
		say("ju_cine_monje"))

	var pizzero := add_street_npc("pizzero_pelis", "Pizzero Pelis", "pizzero", Vector2(1408, 224))
	pizzero.set_facing(CharacterNPC.Facing.DOWN)
	register(pizzero, "Comprar Porción de Pizza (4 Bs.)", func():
		if GameManager.money_bs >= 4:
			GameManager.add_money(-4)
			GameManager.add_suspicion(-7.0)
			GameManager.add_energy(40.0)
			hud.toast("Porción de pizza crocante (+40 Energía, -7 Sospecha)", UIKit.GREEN)
			say("ju_pizzas_pelis")
		else:
			hud.toast("Cuesta 4 Bs. la porción.", UIKit.MUTED),
		Callable(), 46.0)

	var cambista := add_street_npc("cambista", "Cambista del Prado", "cambista", Vector2(2190, 236))
	cambista.set_facing(CharacterNPC.Facing.DOWN)
	register(cambista, "Comprar dólares o escuchar rumores", func():
		note(&"cambista_rumor", "Los ejecutivos de Valdivia mueven maletines en vagoneta blindada con escolta armada.", "prado", "Cambista")
		say("ju_cambista"))
	cambista.set_facing(CharacterNPC.Facing.DOWN)
	register(cambista, "Comprar dólares o escuchar rumores", func():
		note(&"cambista_rumor", "Los ejecutivos de Valdivia mueven maletines en vagoneta blindada con escolta armada.", "prado", "Cambista")
		say("ju_cambista"))

	var abuelo := add_street_npc("abuelo_palomas", "Abuelito del Prado", "abuelito_palomas", Vector2(1280, 480))
	abuelo.set_facing(CharacterNPC.Facing.DOWN)
	register(abuelo, "Alimentar palomas con el abuelito", func():
		GameManager.add_suspicion(-5.0)
		hud.toast("Alimentas a las palomas (-5 sospecha).", UIKit.GREEN)
		say("ju_abuelo_palomas"))

	florista = add_street_npc("florista", "Florista del Prado", "vendedora", Vector2(2080, 486))
	register(florista, "Hablar con la florista", func():
		note(&"florista_cafe", "El contador de Valdivia no perdona su café negro y queque casero a las cinco.", "prado", "Florista")
		say("ju_florista"))

	lustrabotas = add_scene_npc("res://scenes/entities/NPCLustrabotas.tscn", Vector2(1230, 474))
	register(lustrabotas, "Lustrar calzados (2 Bs.)", func():
		if GameManager.money_bs >= 2:
			GameManager.add_money(-2)
			GameManager.add_suspicion(-8.0)
			note(&"lustrabotas_bolsillo", "Lustrabotas vio al contador tocarse el bolsillo derecho con llaves.", "prado", "Lustrabotas")
			hud.toast("Zapatos relucientes (-8 sospecha).", UIKit.GREEN)
			say("ju_lustrabotas")
		else:
			hud.toast("Cuesta 2 Bs. la lustrada.", UIKit.MUTED)
	, Callable(), 52.0)

	var yatiri := add_street_npc("yatiri", "Yatiri del Prado", "yatiri", Vector2(1460, 520))
	register(yatiri, "Pedir lectura de coca (3 Bs.)", func():
		if GameManager.money_bs >= 3:
			GameManager.add_money(-3)
			note(&"yatiri_profecia", "Yatiri profetiza que una llave dorada abrirá las puertas del galpón de Pura Pura.", "prado", "Yatiri")
			say("ju_yatiri")
		else:
			hud.toast("La consulta de coca cuesta 3 Bs.", UIKit.MUTED)
	, Callable(), 52.0)

	varita = add_street_npc("varita", "Varita de Tránsito", "policia_transito", Vector2(1560, 430))
	register(varita, "Hablar con el Varita de Tránsito", func(): say("ju_varita"))

	# --- ACERA SUR: PARADAS DE TRANSPORTE PÚBLICO Y VENDEDORES AMBULANTES ---

	# PARADA 1: OBELISCO / SOPOCACHI (X = 360)
	add_city_prop("senal_parada", Vector2(360, 775), Vector2.ZERO)
	var bus_p1 := add_stopped_transit("minibus_verde", Vector2(320, 744), "SOPOCACHI · MONOBLOCK")
	var est_sopo := add_street_npc("estudiante_sopocachi", "Estudiante en Parada", "estudiante", Vector2(360, 830))
	register(est_sopo, "Hablar en la parada de Sopocachi", func(): say("ju_parada_sopocachi"), Callable(), 55.0)
	var senora_p1 := add_street_npc("senora_parada1", "Señora de Pollera", "senora", Vector2(385, 832))
	register(senora_p1, "Hablar con señora en la parada", func(): say("ju_senora_parada1"), Callable(), 55.0)
	var joven_p1 := add_street_npc("joven_parada1", "Joven con Chompa", "joven_chompa", Vector2(410, 830))
	register(joven_p1, "Hablar con joven en la parada", func(): say("ju_joven_parada1"), Callable(), 55.0)

	transit_stops.append({
		"id": "parada_sopocachi",
		"vehicle": bus_p1,
		"bay_pos": Vector2(320, 744),
		"door_pos": Vector2(335, 760),
		"route_text": "SOPOCACHI · MONOBLOCK",
		"variants": ["minibus_verde", "minibus_celeste", "minibus_131"],
		"spots": [Vector2(360, 830), Vector2(385, 832), Vector2(410, 830)],
		"queue": [est_sopo, senora_p1, joven_p1],
		"sheet_pool": ["estudiante", "senora", "joven_chompa"],
		"dialogue_keys": ["ju_parada_sopocachi", "ju_senora_parada1", "ju_joven_parada1"],
		"timer": 8.0,
		"boarded_count": 0,
		"is_transitioning": false
	})

	# VENDEDOR 1: Carrito de Helados Artesanales (X = 540)
	var carrito_helados := add_city_prop("carrito_helados", Vector2(525, 860), Vector2(44, 34))
	var heladero_amb := add_street_npc("heladero_amb", "Heladero Artesanal", "heladero", Vector2(550, 855))
	heladero_amb.walk_speed = 22.0
	heladero_amb.start_route([Vector2(550, 855), Vector2(572, 855)], [3.5, 4.0])
	var buy_helado := func():
		if GameManager.money_bs >= 2:
			GameManager.add_money(-2)
			GameManager.add_suspicion(-4.0)
			GameManager.add_energy(25.0)
			hud.toast("Helado de canela refrescante (+25 Energía, -4 Sospecha)", UIKit.GREEN)
			say("ju_heladero_ambulante")
		else:
			hud.toast("Cuesta 2 Bs. el helado.", UIKit.MUTED)
	register(heladero_amb, "Comprar helado de canela (2 Bs.)", buy_helado, Callable(), 55.0)
	register(carrito_helados, "Comprar helado de canela (2 Bs.)", buy_helado, Callable(), 55.0)
	ambient_vendors.append({
		"npc": heladero_amb,
		"shouts": ["¡Helados de canela a 2 Bs!", "¡Bien fresquitos casero!", "¡De canela batida al hielo!"]
	})

	# VENDEDOR 2: Casera de Api y Pastel Caliente (X = 820)
	var aguayo_venta := add_city_prop("aguayo_venta", Vector2(800, 875), Vector2.ZERO)
	var casera_api_amb := add_street_npc("casera_api_amb", "Casera del Api", "casera_api", Vector2(825, 855))
	casera_api_amb.walk_speed = 18.0
	casera_api_amb.start_route([Vector2(825, 855), Vector2(842, 855)], [4.5, 4.0])
	var buy_api := func():
		if GameManager.money_bs >= 3:
			GameManager.add_money(-3)
			GameManager.add_suspicion(-5.0)
			GameManager.add_energy(40.0)
			hud.toast("Api morado caliente con pastel inflado (+40 Energía, -5 Sospecha)", UIKit.GREEN)
			say("ju_casera_api")
		else:
			hud.toast("Cuesta 3 Bs. el api con pastel.", UIKit.MUTED)
	register(casera_api_amb, "Comprar pastel con api caliente (3 Bs.)", buy_api, Callable(), 55.0)
	register(aguayo_venta, "Comprar pastel con api caliente (3 Bs.)", buy_api, Callable(), 55.0)
	ambient_vendors.append({
		"npc": casera_api_amb,
		"shouts": ["¡Api moradito bien caliente!", "¡Pastel inflado con queso!", "¡Api para el frío caserito!"]
	})

	# PARADA 2: MIRAFLORES / DÍAZ ROMERO / ESTADIO (X = 1180)
	add_city_prop("senal_parada", Vector2(1180, 775), Vector2.ZERO)
	var trufi_p2 := add_stopped_transit("taxi_radio", Vector2(1140, 744), "TRUFI · MIRAFLORES")
	var cobrador_m := add_street_npc("cobrador_miraflores", "Chofer de Trufi", "cobrador", Vector2(1115, 820))
	cobrador_m.walk_speed = 22.0
	cobrador_m.start_route([Vector2(1115, 820), Vector2(1135, 820)], [3.0, 3.5])
	register(cobrador_m, "Hablar con el chofer de trufi", func(): say("ju_trufi_miraflores"), Callable(), 55.0)
	var ofi_p2 := add_street_npc("oficinista_parada2", "Oficinista", "oficinista", Vector2(1185, 830))
	register(ofi_p2, "Hablar con oficinista en espera", func(): say("ju_oficinista_parada2"), Callable(), 55.0)
	var turi_p2 := add_street_npc("turista_parada2", "Turista", "turista_mochilero", Vector2(1210, 832))
	register(turi_p2, "Hablar con turista en la parada", func(): say("ju_turista_parada2"), Callable(), 55.0)

	transit_stops.append({
		"id": "parada_miraflores",
		"vehicle": trufi_p2,
		"bay_pos": Vector2(1140, 744),
		"door_pos": Vector2(1150, 760),
		"route_text": "TRUFI · MIRAFLORES",
		"variants": ["taxi_radio", "taxi_blanco"],
		"spots": [Vector2(1185, 830), Vector2(1210, 832), Vector2(1235, 830)],
		"queue": [ofi_p2, turi_p2],
		"sheet_pool": ["oficinista", "turista_mochilero", "pasajero"],
		"dialogue_keys": ["ju_oficinista_parada2", "ju_turista_parada2"],
		"timer": 14.0,
		"boarded_count": 0,
		"is_transitioning": false
	})
	ambient_vendors.append({
		"npc": cobrador_m,
		"shouts": ["¡Miraflores directo!", "¡Díaz Romero y Estadio!", "¡Entra uno adelante casero!"]
	})

	# VENDEDOR 3: Anticuchera tradicional (X = 1360)
	var anticuchera := add_street_npc("anticuchera", "Anticuchera", "anticuchera", Vector2(1360, 860))
	register(anticuchera, "Comprar anticucho al paso (4 Bs.)", func():
		if GameManager.money_bs >= 4:
			GameManager.add_money(-4)
			GameManager.add_suspicion(-6.0)
			GameManager.add_energy(45.0)
			hud.toast("Anticucho con papa y maní (+45 Energía, -6 Sospecha)", UIKit.GREEN)
			say("ju_anticuchera")
		else:
			hud.toast("Cuesta 4 Bs. el anticucho.", UIKit.MUTED),
		Callable(), 55.0)
	ambient_vendors.append({
		"npc": anticuchera,
		"shouts": ["¡Anticuchos al carbón!", "¡Con papita y llajua de maní!", "¡Bien calientitos los anticuchos!"]
	})

	# VENDEDOR 4: Casera de Maní y Pasankallas (X = 1450)
	var casera_mani := add_street_npc("casera_mani_amb", "Casera del Maní Tostado", "vendedora", Vector2(1450, 855))
	register(casera_mani, "Comprar maní tostado (2 Bs.)", func():
		if GameManager.money_bs >= 2:
			GameManager.add_money(-2)
			GameManager.add_suspicion(-3.0)
			GameManager.add_energy(25.0)
			hud.toast("Maní tostadito a la leña (+25 Energía, -3 Sospecha)", UIKit.GREEN)
			say("ju_mani_tostado")
		else:
			hud.toast("Cuesta 2 Bs. la bolsita de maní.", UIKit.MUTED),
		Callable(), 55.0)
	ambient_vendors.append({
		"npc": casera_mani,
		"shouts": ["¡Maní tostado a la leña!", "¡Pasankalla dulce de Copacabana!", "¡A dos pesitos la bolsita!"]
	})

	# VOCEADOR DE MINIBÚS (X = 1580)
	var voceador := add_street_npc("voceador", "Voceador de Minibús", "obrero", Vector2(1580, 850))
	voceador.walk_speed = 34.0
	voceador.start_route([Vector2(1565, 850), Vector2(1600, 850)], [2.5, 2.5])
	register(voceador, "Preguntar rutas de minibús", func(): say("ju_voceador"), Callable(), 55.0)
	ambient_vendors.append({
		"npc": voceador,
		"shouts": ["¡Pérez! ¡San Pedro directo!", "¡Sube, sube, al fondo hay campo!", "¡Ceja directo maestro!"]
	})

	# VENDEDOR 5: Puesto de Periódicos y Golosinas (X = 1720)
	var puesto_periodicos := add_city_prop("puesto_periodicos", Vector2(1705, 860), Vector2(40, 20))
	var canillita := add_street_npc("canillita_amb", "Canillita de Periódicos", "joven_chompa", Vector2(1730, 855))
	canillita.walk_speed = 26.0
	canillita.start_route([Vector2(1730, 855), Vector2(1755, 855)], [3.0, 3.5])
	var buy_diario := func():
		if GameManager.money_bs >= 3:
			GameManager.add_money(-3)
			hud.toast("Compras El Diario con las noticias de la tarde.", UIKit.INK)
			say("ju_canillita")
		else:
			hud.toast("Cuesta 3 Bs. El Diario.", UIKit.MUTED)
	register(canillita, "Comprar El Diario (3 Bs.)", buy_diario, Callable(), 55.0)
	register(puesto_periodicos, "Comprar El Diario (3 Bs.)", buy_diario, Callable(), 55.0)
	ambient_vendors.append({
		"npc": canillita,
		"shouts": ["¡El Diario, La Razón, Presencia!", "¡Noticias de la tarde!", "¡Edición vespertina!"]
	})

	# PARADA 3: GRAN PARADA ZONA SUR · OBRAJES / CALACOTO (X = 2050)
	add_city_prop("senal_parada", Vector2(2050, 775), Vector2.ZERO)
	var bus_p3 := add_stopped_transit("minibus_celeste", Vector2(2010, 744), "CALACOTO · SAN MIGUEL")
	var ofi_sur := add_street_npc("oficinista_sur", "Oficinista en Fila", "oficinista", Vector2(2055, 830))
	register(ofi_sur, "Hablar en la fila de Calacoto", func(): say("ju_parada_calacoto"), Callable(), 55.0)
	var cholita_p3 := add_street_npc("cholita_sur", "Cholita Elegante", "cholita", Vector2(2080, 832))
	register(cholita_p3, "Hablar con cholita en la fila", func(): say("ju_cholita_sur"), Callable(), 55.0)
	var pasajero_p3 := add_street_npc("pasajero_sur", "Pasajero", "pasajero", Vector2(2105, 828))
	register(pasajero_p3, "Hablar con pasajero en la fila", func(): say("ju_pasajero_sur"), Callable(), 55.0)
	var est_p3 := add_street_npc("estudiante_sur", "Estudiante", "estudiante", Vector2(2130, 830))
	register(est_p3, "Hablar con estudiante en la fila", func(): say("ju_estudiante_sur"), Callable(), 55.0)

	transit_stops.append({
		"id": "parada_calacoto",
		"vehicle": bus_p3,
		"bay_pos": Vector2(2010, 744),
		"door_pos": Vector2(2025, 760),
		"route_text": "CALACOTO · SAN MIGUEL",
		"variants": ["minibus_celeste", "minibus_rojo", "minibus_131"],
		"spots": [Vector2(2055, 830), Vector2(2080, 832), Vector2(2105, 828), Vector2(2130, 830)],
		"queue": [ofi_sur, cholita_p3, pasajero_p3, est_p3],
		"sheet_pool": ["oficinista", "cholita", "pasajero", "estudiante"],
		"dialogue_keys": ["ju_parada_calacoto", "ju_cholita_sur", "ju_pasajero_sur", "ju_estudiante_sur"],
		"timer": 10.0,
		"boarded_count": 0,
		"is_transitioning": false
	})

	# VENDEDOR 6: Carrito de Salchipapas al Paso (X = 2320)
	var carrito_salchipapas := add_city_prop("carrito_salchipapas", Vector2(2305, 860), Vector2(48, 34))
	var salchipapero := add_street_npc("cocinero_salchipapa", "Cocinero Ambulante", "obrero", Vector2(2335, 855))
	salchipapero.walk_speed = 22.0
	salchipapero.start_route([Vector2(2335, 855), Vector2(2355, 855)], [4.0, 3.5])
	var buy_salchipapa := func():
		if GameManager.money_bs >= 5:
			GameManager.add_money(-5)
			GameManager.add_suspicion(-7.0)
			GameManager.add_energy(50.0)
			hud.toast("Salchipapa caliente y bien servida (+50 Energía, -7 Sospecha)", UIKit.GREEN)
			say("ju_salchipapas")
		else:
			hud.toast("Cuesta 5 Bs. la salchipapa.", UIKit.MUTED)
	register(salchipapero, "Comprar salchipapas al paso (5 Bs.)", buy_salchipapa, Callable(), 55.0)
	register(carrito_salchipapas, "Comprar salchipapas al paso (5 Bs.)", buy_salchipapa, Callable(), 55.0)
	ambient_vendors.append({
		"npc": salchipapero,
		"shouts": ["¡Salchipapas calientes al paso!", "¡Salchicha dorada a 5 Bs!", "¡Salen bien servidas con llajua!"]
	})

	# PARADA 4: FINAL PRADO · MONOBLOCK / UMSA (X = 2820)
	add_city_prop("senal_parada", Vector2(2820, 775), Vector2.ZERO)
	var bus_p4 := add_stopped_transit("minibus_rojo", Vector2(2780, 744), "PLAZA ESTUDIANTE")
	var est_u := add_street_npc("estudiante_umsa", "Estudiante de la UMSA", "estudiante", Vector2(2825, 830))
	register(est_u, "Hablar con universitario", func(): say("ju_parada_estudiante"), Callable(), 55.0)
	var joven_u := add_street_npc("joven_umsa", "Universitario", "joven_chompa", Vector2(2850, 832))
	register(joven_u, "Hablar con universitario en la parada", func(): say("ju_joven_umsa"), Callable(), 55.0)

	transit_stops.append({
		"id": "parada_estudiante",
		"vehicle": bus_p4,
		"bay_pos": Vector2(2780, 744),
		"door_pos": Vector2(2795, 760),
		"route_text": "PLAZA ESTUDIANTE",
		"variants": ["minibus_rojo", "minibus_verde", "minibus_celeste"],
		"spots": [Vector2(2825, 830), Vector2(2850, 832), Vector2(2875, 830)],
		"queue": [est_u, joven_u],
		"sheet_pool": ["estudiante", "joven_chompa", "pasajero"],
		"dialogue_keys": ["ju_parada_estudiante", "ju_joven_umsa"],
		"timer": 16.0,
		"boarded_count": 0,
		"is_transitioning": false
	})

	# VENDEDOR 7: Vendedora de Flores de María Auxiliadora (X = 2960)
	var puesto_flores := add_city_prop("puesto_flores", Vector2(2940, 860), Vector2(50, 20))
	var flor_sur := add_street_npc("florista_sur", "Florista de María Auxiliadora", "senora", Vector2(2970, 855))
	flor_sur.walk_speed = 20.0
	flor_sur.start_route([Vector2(2970, 855), Vector2(2990, 855)], [4.0, 4.0])
	var buy_flores := func():
		if GameManager.money_bs >= 5:
			GameManager.add_money(-5)
			GameManager.add_suspicion(-8.0)
			hud.toast("Ramo de claveles frescos para la basílica (-8 sospecha).", UIKit.GREEN)
			say("ju_flores_sur")
		else:
			hud.toast("Cuesta 5 Bs. el ramo.", UIKit.MUTED)
	register(flor_sur, "Comprar flores para la basílica (5 Bs.)", buy_flores, Callable(), 55.0)
	register(puesto_flores, "Comprar flores para la basílica (5 Bs.)", buy_flores, Callable(), 55.0)
	ambient_vendors.append({
		"npc": flor_sur,
		"shouts": ["¡Rosas y claveles para la virgencita!", "¡Flores frescas de los Yungas!", "¡Llévele un ramito a la Virgen!"]
	})

	# Transeúntes paseando por las aceras y La Alameda
	setup_walkers([PRADO_NORTH_WALK_Y, PRADO_PASEO_NORTH_Y, PRADO_PASEO_SOUTH_Y, PRADO_SOUTH_WALK_Y], 32, 24)

	# --- 8. SUB-ESCENARIO INTERIOR: TIENDA & CAFETERÍA DOÑA JULIA ---
	_build_shop_interior()

	# HUD de Bandeja de Servicio
	tray_hud = TRAY_HUD_SCRIPT.new()
	ui.add_child(tray_hud)
	tray_hud.visible = false
	tray_hud.items_changed.connect(_update_tray_visibility)
	if dialogue:
		dialogue.visibility_changed.connect(_update_tray_visibility)

	# CounterOrderUI como respaldo compatible
	counter_ui = CounterOrderUI.new()
	ui.add_child(counter_ui)
	counter_ui.hide()

	# Objetivo inicial
	_update_objective()


var _intro_walk_tween: Tween

func _start_intro_walk() -> void:
	if not is_instance_valid(player):
		return
	if is_instance_valid(_intro_walk_tween) and _intro_walk_tween.is_running():
		_intro_walk_tween.kill()
	# Si el jugador ya fue teletransportado o movido (tests o checkpoints), lanzar diálogo directo
	if player.position.x > 300.0 or absf(player.position.y - PRADO_SOUTH_WALK_Y) > 50.0:
		say("ju_intro")
		return
	player.can_move = false
	player.scripted_moving = true
	player.face(Vector2.RIGHT)
	_intro_walk_tween = create_tween()
	_intro_walk_tween.tween_property(player, "position:x", 140.0, 1.25).set_trans(Tween.TRANS_LINEAR)
	_intro_walk_tween.tween_callback(func():
		if is_instance_valid(player):
			player.scripted_moving = false
			player.face(Vector2.UP)
			_update_objective()
			say("ju_intro")
	)


func _build_shop_interior() -> void:
	shop_room = Node2D.new()
	shop_room.name = "TiendaJulia"
	shop_room.z_index = -10
	shop_room.z_as_relative = false
	add_child(shop_room)

	# Fondo del interior (paredes, zócalo, ventanas, menú pizarra, fotos, piso parquet)
	var tex: Texture2D = load("res://assets/sprites/environments/tienda_julia_interior.png")
	if tex:
		var spr := Sprite2D.new()
		spr.name = "FondoInterior"
		spr.texture = tex
		spr.centered = false
		spr.position = SHOP_ORIGIN
		shop_room.add_child(spr)

	# Paredes y colisiones invisibles del local
	var walls := StaticBody2D.new()
	walls.name = "ParedesInterior"
	world.add_child(walls)

	# 1. Pared Norte SÓLIDA: Cubre desde el techo (-400) hasta la base del zócalo de madera (-296)
	_add_wall_shape(walls, Vector2(1840, -348), Vector2(480, 104))
	# 2. Pared Oeste: Borde izquierdo del local
	_add_wall_shape(walls, Vector2(1606, -256), Vector2(16, 288))
	# 3. Pared Este: Borde derecho del local
	_add_wall_shape(walls, Vector2(2074, -256), Vector2(16, 288))
	# 4. Pared Sur: Borde inferior del local
	_add_wall_shape(walls, Vector2(1612, -108), Vector2(24, 24))  # Izquierda puerta
	_add_wall_shape(walls, Vector2(1870, -108), Vector2(410, 24)) # Derecha puerta

	# Puerta de salida a El Prado
	var door_in := Node2D.new()
	door_in.name = "PuertaTiendaInterior"
	door_in.position = SHOP_DOOR_INSIDE
	world.add_child(door_in)
	register(door_in, "Salir a El Prado", exit_shop, func(): return is_inside_shop, 44.0)

	# PROPS DEL LOCAL (con Y-Sort en world):
	# 1. Mostrador principal (madera caoba con tapa de mármol, caja y platillo)
	var mostrador := add_city_prop("tienda_mostrador", Vector2(1890, -180), Vector2(240, 16))
	mostrador.name = "MostradorMadera"
	register(mostrador, "Abrir turno en el mostrador", _start_shift, func(): return is_inside_shop and phase == Phase.EXPLORE, 48.0)

	# 2. Vitrina térmica de empanadas (apoyada en la pared trasera)
	var vitrina := add_city_prop("tienda_vitrina", Vector2(1810, -276), Vector2(50, 16))
	vitrina.name = "EstacionEmpanadas"
	register(vitrina, "Tomar Salteña o Llaucha de la vitrina", _open_pastry_selection, func(): return is_inside_shop and (phase == Phase.SHIFT or phase == Phase.CONTADOR), 42.0)

	# 3. Cafetera de cobre / caldera (apoyada en la pared trasera)
	var cafetera := add_city_prop("tienda_cafetera", Vector2(1880, -276), Vector2(36, 16))
	cafetera.name = "EstacionCafetera"
	register(cafetera, "Servir Café caliente en la cafetera", _open_coffee_minigame, func(): return is_inside_shop and (phase == Phase.SHIFT or phase == Phase.CONTADOR), 42.0)

	# 4. Campana de Queque Casero Tradicional (apoyada en la mesada trasera)
	var queque_prop := add_city_prop("tienda_queque", Vector2(1950, -276), Vector2(30, 16))
	queque_prop.name = "EstacionQueque"
	register(queque_prop, "Servir Porción de Queque Casero", _pick_up_queque, func(): return is_inside_shop and (phase == Phase.SHIFT or phase == Phase.CONTADOR), 42.0)

	# 5. Banquetas de bar en el mostrador (asientos altos funcionales)
	# Base del pie de la banqueta con colisión estrecha (10x6) para permitir acercarse y levantarse con total fluidez.
	# Solo interactuable desde el frente (lado clientes), impidiendo que se active desde la cocina tras el mostrador.
	var stool_xs := [1784.0, 1836.0, 1888.0, 1940.0]
	for i in range(stool_xs.size()):
		var sx: float = stool_xs[i]
		var stool := add_city_prop("tienda_banqueta", Vector2(sx, -172), Vector2(10, 6))
		stool.name = "Banqueta%d" % (i + 1)
		register(stool, "Sentarse en la banqueta del mostrador", _sit_on_stool.bind(stool), func(): return not player.sitting and is_inside_shop and is_instance_valid(player) and player.global_position.y > stool.global_position.y - 2.0, 26.0)

	# 6. Mesas de café y sillas Thonet para clientes en el salón (asientos funcionales)
	# Distribución ajustada según indicaciones:
	# Mesa 1: bajo la ventana izquierda
	# Mesa 2: sector superior centro-derecha
	# Mesa 3: sector central inferior, despejando el acceso
	var table_positions := [
		Vector2(1645, -230),
		Vector2(1725, -230),
		Vector2(1685, -175)
	]
	for i in range(table_positions.size()):
		var t_pos: Vector2 = table_positions[i]
		var mesa := add_city_prop("tienda_mesa", t_pos, Vector2(28, 14))
		mesa.name = "MesaCafe%d" % (i + 1)
		register(mesa, "Sentarse a la mesa de café", _sit_at_table_center.bind(mesa), func(): return not player.sitting and is_inside_shop, 32.0)

		# Silla Izquierda (Thonet)
		var silla_l := add_city_prop("tienda_silla", t_pos + Vector2(-20, 0), Vector2(14, 12))
		silla_l.name = "SillaMesa%d_L" % (i + 1)
		register(silla_l, "Sentarse a la mesa de café", _sit_at_table_chair.bind(silla_l, true), func(): return not player.sitting and is_inside_shop, 28.0)

		# Silla Derecha (Thonet)
		var silla_r := add_city_prop("tienda_silla", t_pos + Vector2(20, 0), Vector2(14, 12))
		silla_r.name = "SillaMesa%d_R" % (i + 1)
		register(silla_r, "Sentarse a la mesa de café", _sit_at_table_chair.bind(silla_r, false), func(): return not player.sitting and is_inside_shop, 28.0)

	# 7. Punto de entrega en el mostrador
	var delivery := Node2D.new()
	delivery.name = "PuntoEntrega"
	delivery.position = SHOP_COUNTER_DELIVERY
	world.add_child(delivery)
	register(delivery, func(): return _get_delivery_prompt_text(), _deliver_to_customer, func(): return is_inside_shop and active_customer != null, 65.0)

	# 8. Platillo de Monedas / Caja Registradora para cobrar
	var caja := Node2D.new()
	caja.name = "CajaRegistradora"
	caja.position = Vector2(1975, -210)
	world.add_child(caja)
	cash_dish_prop = caja
	register(caja, func(): return "Cobrar platillo de monedas (+%d Bs.) [E]" % pending_cash if pending_cash > 0 else "Caja Registradora", _collect_cash, func(): return is_inside_shop and pending_cash > 0, 55.0)

	# Display digital dinámico en el visor de la caja registradora
	# Posición del visor en tienda_mostrador: X local = 215..241 (centro ~228), Y local = 2..7 (centro ~4).
	# Posición en world: mostrador está en Vector2(1890, -180), sprite de 260x54 tiene origen en Vector2(1890 - 130, -180 - 54) = Vector2(1760, -234).
	# Por tanto, el visor queda en X = 1760 + 215 = 1975, Y = -234 + 1 = -233.
	cash_register_label = Label.new()
	cash_register_label.name = "CashRegisterDisplay"
	cash_register_label.position = Vector2(1975, -233)
	cash_register_label.size = Vector2(27, 8)
	cash_register_label.text = "0.00"
	cash_register_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	cash_register_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cash_register_label.z_index = 20
	var reg_font := load("res://assets/fonts/m5x7/m5x7.ttf") as Font
	if reg_font:
		cash_register_label.add_theme_font_override("font", reg_font)
		cash_register_label.add_theme_font_size_override("font_size", 10)
	cash_register_label.add_theme_color_override("font_color", Color(0.35, 1.0, 0.45, 0.95))
	cash_register_label.add_theme_constant_override("line_spacing", 0)
	world.add_child(cash_register_label)

	# Doña Julia supervisando cerca de la trastienda
	julia = add_street_npc("julia", "Doña Julia", "julia", Vector2(2025, -254))
	julia.set_facing(CharacterNPC.Facing.DOWN)
	register(julia, func(): return "Hablar con Doña Julia (Tutorial/Turno)" if phase == Phase.EXPLORE else ("Doña Julia (en la cocina)" if phase == Phase.SHIFT else "Cerrar el día con Doña Julia"), _talk_julia, func(): return is_inside_shop, 50.0)


func _add_wall_shape(body: StaticBody2D, at: Vector2, size: Vector2) -> void:
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	shape.position = at
	body.add_child(shape)


func _sit_at_table_chair(chair: Node2D, is_left: bool = false) -> void:
	if player.sitting:
		return
	audio.play("ceramic")
	player.z_index = 1
	var facing_dir: Player.Facing = Player.Facing.SIDE
	var flip: bool = not is_left # Si es silla izquierda, mira hacia la derecha (flip=false); si es derecha, mira hacia la izquierda (flip=true)
	player.sit_at(chair.global_position + Vector2(0, 0), facing_dir, flip)
	hud.toast("Te sientas en la silla de café. Muévete para levantarte.", UIKit.GOLD)


func _sit_at_table_center(mesa: Node2D) -> void:
	if player.sitting:
		return
	audio.play("ceramic")
	player.sit_at(mesa.global_position + Vector2(0, -6), Player.Facing.DOWN, false)
	hud.toast("Te acomodas a la mesa de café. Muévete para levantarte.", UIKit.GOLD)


func _sit_on_stool(stool: Node2D) -> void:
	if player.sitting or not is_instance_valid(player) or player.global_position.y <= stool.global_position.y - 2.0:
		return
	audio.play("ceramic")
	player.z_index = 1
	player.sit_at(stool.global_position + Vector2(0, -15), Player.Facing.DOWN, false)
	hud.toast("Te acomodas en la banqueta de la barra. Muévete para levantarte.", UIKit.GOLD)


func enter_shop() -> void:
	if is_inside_shop:
		return
	is_inside_shop = true
	player.position = SHOP_DOOR_INSIDE + Vector2(0, -10)
	player.face(Vector2.UP)
	camera.limit_left = 1590
	camera.limit_top = -410
	camera.limit_right = 2090
	camera.limit_bottom = -110
	camera.reset_smoothing()
	_update_tray_visibility()
	audio.play("bell_counter")
	hud.toast("Entras a la Cafetería de Doña Julia.", UIKit.GOLD)


func exit_shop() -> void:
	if not is_inside_shop:
		return
	if phase == Phase.SHIFT:
		hud.toast("¡Estás en pleno turno de clientes! No dejes el mostrador solo.", UIKit.MUTED)
		return
	is_inside_shop = false
	player.position = SHOP_DOOR_OUTSIDE + Vector2(0, 10)
	player.face(Vector2.DOWN)
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = world_width
	camera.limit_bottom = world_height
	camera.reset_smoothing()
	_update_tray_visibility()
	audio.play("bell_counter")
	hud.toast("Sales a El Prado.", UIKit.MUTED)


func has_active_orders() -> bool:
	return phase == Phase.SHIFT or phase == Phase.CONTADOR or active_customer != null or not active_order.is_empty()


func should_show_tray() -> bool:
	if not is_instance_valid(tray_hud):
		return false
	if not is_inside_shop:
		return false
	if paused or _choice_open:
		return false
	if dialogue != null and (dialogue.active or dialogue.visible):
		return false
	if tray_hud.items.size() > 0:
		return true
	return has_active_orders()


func _update_tray_visibility() -> void:
	if not is_instance_valid(tray_hud):
		return
	tray_hud.visible = should_show_tray()


func on_dialogue_started() -> void:
	super.on_dialogue_started()
	_update_tray_visibility()


func on_dialogue_finished() -> void:
	super.on_dialogue_finished()
	_update_tray_visibility()


func on_choice_opened() -> void:
	super.on_choice_opened()
	_update_tray_visibility()


func on_choice_closed() -> void:
	super.on_choice_closed()
	_update_tray_visibility()


func _talk_julia() -> void:
	if phase == Phase.EXPLORE:
		choose("¿Qué quieres hacer con Doña Julia?", [
			"Repasar el tutorial de atención al cliente",
			"Abrir turno de tarde en la cafetería",
			"Seguir reconociendo El Prado",
		] as Array[String], func(choice: int):
			if choice == 0:
				say("ju_julia_tutorial", func():
					_start_shift()
				)
			elif choice == 1:
				_start_shift())
	elif phase == Phase.CLOSE:
		say("ju_cierre", complete_stage)


func get_item_display_name(item_id: String) -> String:
	match item_id:
		"saltena_carne": return "Salteña de Carne"
		"saltena_pollo": return "Salteña de Pollo"
		"llaucha": return "Llaucha de Queso"
		"cafe_negro": return "Café Negro"
		"cafe_negro_tibio": return "Café Tibio"
		"cafe_negro_quemado": return "Café Quemado"
		"cafe_leche": return "Café con Leche"
		"diario": return "Periódico"
		"queque": return "Queque Casero"
		_: return item_id.replace("_", " ").capitalize()


func _format_order_list(items: Array) -> String:
	var names: Array[String] = []
	for it in items:
		names.append(get_item_display_name(str(it)))
	return " + ".join(names)


func _get_delivery_prompt_text() -> String:
	if active_order.is_empty() or active_customer == null:
		return "Mostrador de entrega"
	var req: Array = active_order.get("order", [])
	var missing: Array[String] = []
	for it in req:
		if not tray_hud.has_item(it):
			missing.append(get_item_display_name(str(it)))
	if missing.is_empty():
		return "Servir pedido a %s [E]" % active_order.get("name", "cliente")
	else:
		return "Falta en bandeja: %s (para %s)" % [" + ".join(missing), active_order.get("name", "cliente")]


func _start_shift() -> void:
	if _shift_started:
		return
	_shift_started = true
	if not is_inside_shop:
		enter_shop()
	player.position = Vector2(1880, -254)
	player.face(Vector2.DOWN)
	phase = Phase.SHIFT
	_update_objective()
	_update_tray_visibility()
	hud.set_title("JUEVES  ·  EL PRADO  ·  16:30 (TURNO EN LA CAFETERÍA)")
	current_customer_idx = 0
	_spawn_shop_customer(0)


func _spawn_shop_customer(idx: int) -> void:
	if idx >= SHOP_CUSTOMERS.size():
		_on_shift_complete()
		return

	current_customer_idx = idx
	active_order = SHOP_CUSTOMERS[idx]
	audio.play("bell_counter")

	# Si es el contador Méndez, cambia de fase
	if active_order["id"] == "contador_mendez":
		phase = Phase.CONTADOR
		_update_objective()
		hud.set_title("JUEVES  ·  EL PRADO  ·  17:14")

	active_customer = add_street_npc(active_order["id"], active_order["name"], active_order["sheet"], SHOP_DOOR_INSIDE)
	active_customer.walk_speed = 95.0
	active_customer.collision_layer = 0
	active_customer.collision_mask = 0
	active_customer.go_to(SHOP_COUNTER_CUSTOMER, 95.0)
	_update_tray_visibility()
	var cust := active_customer
	cust.arrived.connect(func(_pos):
		if not is_instance_valid(cust):
			return
		cust.set_facing(CharacterNPC.Facing.UP)
		if is_instance_valid(active_bubble):
			active_bubble.queue_free()
		active_bubble = ORDER_BUBBLE_SCRIPT.new()
		active_bubble.position = cust.position + Vector2(0, -56)
		shop_room.add_child(active_bubble)
		var ord: Array[String] = []
		ord.assign(active_order["order"])
		active_bubble.set_items(ord)
		_update_objective()
		hud.toast("%s: «%s»" % [active_order["name"], active_order["line"]], UIKit.GOLD)
		register(cust, func(): return _get_delivery_prompt_text(), _deliver_to_customer, func(): return is_inside_shop and active_customer != null and (phase == Phase.SHIFT or phase == Phase.CONTADOR), 75.0)
		if active_order["id"] == "contador_mendez":
			say("ju_contador_llega"),
	CONNECT_ONE_SHOT)


func _open_pastry_selection() -> void:
	choose("¿Qué empanada sacas de la vitrina?", [
		"Salteña de Carne Picante (7 Bs.)",
		"Salteña de Pollo Dulce (7 Bs.)",
		"Llaucha de Queso Caliente (5 Bs.)",
	] as Array[String], func(choice: int):
		var item := "saltena_carne" if choice == 0 else ("saltena_pollo" if choice == 1 else "llaucha")
		if tray_hud.add_item(item):
			audio.play("ceramic")
			hud.toast("Tomas una %s en la bandeja." % item.replace("_", " "), UIKit.GREEN)
		else:
			hud.toast("Bandeja llena (máximo 3 ítems). [Q] para descartar.", UIKit.MUTED))


var _active_coffee_minigame: Node = null


func _open_coffee_minigame() -> void:
	if is_instance_valid(_active_coffee_minigame):
		return
	begin_cutscene()
	var mg = COFFEE_MINIGAME_SCRIPT.new()
	_active_coffee_minigame = mg
	ui.add_child(mg)
	mg.completed.connect(func(quality: String):
		_active_coffee_minigame = null
		end_cutscene()
		if quality == "cancelado":
			return
		var item := "cafe_negro"
		if quality == "tibio":
			item = "cafe_negro_tibio"
		elif quality == "quemado":
			item = "cafe_negro_quemado"

		if tray_hud.add_item(item):
			audio.play("coffee_pour")
			if quality == "perfecto":
				exact_drinks_count += 1
				hud.toast("¡Café humeante y perfecto servido en la bandeja!", UIKit.GREEN)
			elif quality == "tibio":
				hud.toast("Café tibio / apresurado servido. El cliente podría rechazarlo si no está óptimo.", UIKit.GOLD)
			else:
				hud.toast("¡Café desbordado y quemado! Deséchalo con [Q] o se quejarán.", UIKit.RED)
		else:
			hud.toast("Bandeja llena. [Q] para descartar.", UIKit.MUTED)
	)


func _pick_up_queque() -> void:
	if tray_hud.add_item("queque"):
		audio.play("wood_tap")
		hud.toast("Sirves una porción de queque casero en un platillo.", UIKit.GREEN)
	else:
		hud.toast("Bandeja llena. [Q] para descartar.", UIKit.MUTED)


func _pick_up_paper() -> void:
	_pick_up_queque()


func _deliver_to_customer() -> void:
	if active_customer == null or active_order.is_empty():
		hud.toast("No hay ningún cliente esperando en el mostrador.", UIKit.MUTED)
		return

	# Comprobar si Samuel lleva los ítems necesarios en la bandeja
	var req: Array = active_order["order"]
	var missing: Array[String] = []
	for it in req:
		# Si pide cafe_negro, se acepta cafe_negro (óptimo), pero si lleva tibio o quemado se activará rechazo
		var has_exact: bool = tray_hud.has_item(it)
		var has_bad_coffee: bool = (it == "cafe_negro" and (tray_hud.has_item("cafe_negro_tibio") or tray_hud.has_item("cafe_negro_quemado")))
		if not has_exact and not has_bad_coffee:
			missing.append(it.replace("_", " "))

	if not missing.is_empty():
		hud.toast("Te falta en la bandeja: %s para %s." % [", ".join(missing), active_order["name"]], UIKit.MUTED)
		return

	# MECÁNICA DE TEMPERATURA / CALIDAD DE CAFÉ:
	# Si el pedido requería café y Samuel lleva café tibio o quemado (y NO el café perfecto)
	if req.has("cafe_negro") and not tray_hud.has_item("cafe_negro"):
		if tray_hud.has_item("cafe_negro_tibio"):
			audio.play("scratch")
			if active_order["id"] == "contador_mendez":
				say("ju_contador_rechazo")
			else:
				say("ju_cliente_rechazo_frio")
			hud.toast("¡Cliente rechazó el café tibio! Descártalo con [Q] y sirve uno óptimo en la franja verde.", UIKit.RED)
			return
		elif tray_hud.has_item("cafe_negro_quemado"):
			audio.play("scratch")
			say("ju_cliente_rechazo_quemado")
			hud.toast("¡Cliente rechazó el café quemado! Descártalo con [Q] y vuelve a verter.", UIKit.RED)
			return

	# Despacho exitoso
	for it in req:
		tray_hud.remove_item(it)

	audio.play("ceramic")
	audio.play("ting")
	if is_instance_valid(active_bubble):
		if active_bubble.has_method("show_served_feedback"):
			active_bubble.show_served_feedback()
		else:
			active_bubble.queue_free()
		active_bubble = null

	var earned: int = int(active_order["pay"])
	pending_cash += earned
	accumulated_cash += earned
	_update_cash_register_display(true)
	hud.toast("¡Pedido entregado! %s pagó %d Bs. en el platillo." % [active_order["name"], earned], UIKit.GREEN)

	var cust := active_customer
	active_customer = null
	_update_objective()

	# ANIMACIÓN DE PAGO VISUAL:
	# 1. Moneda brillante flotante animada que salta desde el cliente hacia el platillo/caja
	var coin_spr := Sprite2D.new()
	coin_spr.texture = load("res://assets/sprites/items/monedas_bs.png")
	coin_spr.position = cust.position + Vector2(0, -32)
	coin_spr.z_index = 25
	world.add_child(coin_spr)

	# 2. Etiqueta "+14 Bs." de feedback flotante dorado estilo arcade
	var pay_lbl := Label.new()
	pay_lbl.text = "+%d Bs." % earned
	pay_lbl.position = cust.position + Vector2(-16, -52)
	pay_lbl.z_index = 26
	var pixel_font := load("res://assets/fonts/m5x7/m5x7.ttf") as Font
	if pixel_font:
		pay_lbl.add_theme_font_override("font", pixel_font)
		pay_lbl.add_theme_font_size_override("font_size", 16)
	pay_lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.25))
	world.add_child(pay_lbl)

	# Trayectoria parabólica de la moneda hacia el mostrador / platillo
	var target_cash_pos := SHOP_COUNTER_DELIVERY + Vector2(25, 12)
	var tw_coin := create_tween()
	tw_coin.set_parallel(true)
	tw_coin.tween_property(coin_spr, "position:x", target_cash_pos.x, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw_coin.tween_property(coin_spr, "position:y", target_cash_pos.y, 0.42).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw_coin.tween_property(coin_spr, "modulate:a", 0.0, 0.18).set_delay(0.38)
	tw_coin.set_parallel(false)
	tw_coin.tween_callback(coin_spr.queue_free)

	var tw_lbl := create_tween()
	tw_lbl.set_parallel(true)
	tw_lbl.tween_property(pay_lbl, "position:y", pay_lbl.position.y - 18.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw_lbl.tween_property(pay_lbl, "modulate:a", 0.0, 0.3).set_delay(0.35)
	tw_lbl.set_parallel(false)
	tw_lbl.tween_callback(pay_lbl.queue_free)

	# 3. Gesto de asentimiento / reverencia del cliente
	var cust_anim := create_tween()
	cust_anim.tween_property(cust, "position:y", cust.position.y - 3.0, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	cust_anim.tween_property(cust, "position:y", cust.position.y, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

	if active_order["id"] == "contador_mendez":
		_on_contador_served(cust)
	else:
		cust.go_to(SHOP_DOOR_INSIDE, 95.0)
		cust.arrived.connect(func(_pos):
			audio.play("bell_counter")
			cust.queue_free()
			get_tree().create_timer(1.2, false).timeout.connect(func():
				_spawn_shop_customer(current_customer_idx + 1)
			)
		)


func _collect_cash() -> void:
	if pending_cash <= 0:
		return
	GameManager.add_money(pending_cash)
	audio.play("ting")
	hud.toast("Cobraste +%d Bs. en la caja registradora." % pending_cash, UIKit.GOLD_BRIGHT)
	pending_cash = 0
	_update_cash_register_display(false)


func _update_cash_register_display(pulse := false) -> void:
	if not is_instance_valid(cash_register_label):
		return
	cash_register_label.text = "%.2f" % float(accumulated_cash)
	if pulse:
		# Pequeño destello fosforescente y micro-escala estilo display digital activo
		var tw := create_tween()
		cash_register_label.modulate = Color(1.8, 2.0, 1.2, 1.0)
		tw.tween_property(cash_register_label, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _on_contador_served(cust: StreetNPC) -> void:
	audio.play("clink")
	GameManager.inventory["saw_contador_key"] = true
	_show_key_discovery_card()
	note(&"llavero_contador", "Lic. Méndez lleva el llavero dorado con llave maestra en el bolsillo derecho del saco.", "plan", "Observado en la cafetería")
	note(&"rutina_contador", "Viernes 17:00 en punto pasa por su café en El Prado antes de subir al depósito de Pura Pura.", "plan", "Lic. Méndez")
	GameManager.complete_plan(&"dato_contador")

	say("ju_contador_exacto", func():
		cust.go_to(SHOP_DOOR_INSIDE, 90.0)
		cust.arrived.connect(func(_pos):
			audio.play("bell_counter")
			cust.queue_free()
			_on_shift_complete()
		)
	)


func _on_shift_complete() -> void:
	phase = Phase.CLOSE
	_update_objective()
	_collect_cash()
	_update_tray_visibility()
	hud.set_title("JUEVES  ·  EL PRADO  ·  17:30 (CIERRE)")
	hud.toast("Turno concluido exitosamente en la Cafetería.", UIKit.GOLD_BRIGHT)
	say("ju_cierre", complete_stage)


## Método simulador para tests automatizados (JuevesSmokeRunner)
func _serve_shop_customer(simulate_exact := true) -> void:
	if active_order.is_empty():
		return
	var req: Array = active_order["order"]
	for it in req:
		tray_hud.add_item(it)
	_deliver_to_customer()
	_collect_cash()


func _unhandled_input(event: InputEvent) -> void:
	super._unhandled_input(event)
	if is_inside_shop and event is InputEventKey and event.pressed and event.keycode == KEY_Q:
		if tray_hud and tray_hud.items.size() > 0:
			var dropped: String = tray_hud.pop_item()
			_update_tray_visibility()
			hud.toast("Descartas %s de la bandeja." % dropped.replace("_", " "), UIKit.MUTED)


func _show_key_discovery_card() -> void:
	if is_instance_valid(_key_card):
		_key_card.queue_free()
	_key_card = Panel.new()
	_key_card.position = Vector2(10, 58)
	_key_card.size = Vector2(268, 56)
	_key_card.add_theme_stylebox_override("panel", UIKit.panel_style(Color(0.09, 0.08, 0.06, 0.96), UIKit.GOLD_BRIGHT, 2))
	ui.add_child(_key_card)
	var ico := TextureRect.new()
	ico.texture = load("res://assets/sprites/items/llavero_dorado.png")
	ico.position = Vector2(10, 12)
	ico.size = Vector2(32, 32)
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_key_card.add_child(ico)
	UIKit.label(_key_card, "LLAVERO MEMORIZADO", Vector2(50, 8), Vector2(210, 20), 16, UIKit.GOLD_BRIGHT)
	UIKit.label(_key_card, "Bolsillo derecho · Viernes 17:00", Vector2(50, 28), Vector2(210, 20), 16, UIKit.INK)


func _update_objective() -> void:
	match phase:
		Phase.EXPLORE:
			set_objective("Cruza El Prado hacia la Cafetería de Doña Julia en la acera norte [E]")
			if not is_inside_shop:
				set_guide(SHOP_DOOR_OUTSIDE, "Cafetería Doña Julia")
			else:
				clear_guide()
		Phase.SHIFT:
			if not active_order.is_empty():
				var order_text := _format_order_list(active_order.get("order", []))
				var cust_name: String = active_order.get("name", "Cliente")
				set_objective("Pedido de %s: %s. Prepáralo [E] y sírvelo en mostrador [E]" % [cust_name, order_text])
			else:
				set_objective("Atiende a los clientes en la cafetería con [E]")
			clear_guide()
		Phase.CONTADOR:
			if not active_order.is_empty():
				var order_text := _format_order_list(active_order.get("order", []))
				set_objective("Pedido de Lic. Méndez: %s. Sírvelo en el mostrador [E] y vigila su llavero" % order_text)
			else:
				set_objective("Sirve al Lic. Méndez y observa su rutina y llavero sin levantar sospechas")
			if is_instance_valid(contador):
				set_guide(contador, "Lic. Méndez")
			else:
				clear_guide()
		Phase.CLOSE:
			set_objective("Plan listo para mañana viernes 17:00 en El Prado")
			clear_guide()


func _add_traffic_system(north_lanes: Array[float], south_lanes: Array[float]) -> void:
	# Calzada Norte: 3 carriles de subida (-1, hacia Obelisco)
	# Variedad rica con alta frecuencia de minibuses paceños (líneas 131, verde, celeste, rojo),
	# autos particulares (rojo, gris, verde, beige), vagonetas, taxis de radio y PumaKatari.
	add_traffic_lane(north_lanes[0], -1, ["auto_rojo", "auto_gris", "auto_verde", "taxi_radio", "taxi_blanco", "vagoneta_plata", "minibus_131"], Vector2(3.0, 5.0), N_LANE_MID)
	add_traffic_lane(north_lanes[1], -1, ["minibus_verde", "minibus_celeste", "minibus_131", "minibus_rojo", "auto_beige", "taxi_blanco", "minibus_celeste"], Vector2(2.4, 4.2), N_LANE_FAST)
	add_traffic_lane(north_lanes[2], -1, ["minibus_131", "minibus_celeste", "minibus_rojo", "minibus_verde", "pumakatari", "micro_azul"], Vector2(3.0, 5.2), N_LANE_MID)

	# Calzada Sur: 3 carriles de bajada (+1, hacia Plaza del Estudiante)
	# Carril 0 (Rápido, superior): Tráfico continuo fluido (autos particulares, taxis, vagonetas, minibuses)
	add_traffic_lane(south_lanes[0], 1, ["auto_verde", "auto_rojo", "auto_gris", "vagoneta_valdivia", "vagoneta_plata", "taxi_radio", "taxi_blanco", "minibus_131", "minibus_verde"], Vector2(2.8, 4.4), S_LANE_MID)
	# Carril 1 (Medio): Gran flota paceña (minibuses variados con alta frecuencia, micros tradicionales Ford y PumaKatari)
	add_traffic_lane(south_lanes[1], 1, ["minibus_celeste", "minibus_verde", "minibus_131", "minibus_rojo", "minibus_celeste", "micro_rojo", "micro_azul", "pumakatari", "taxi_blanco", "auto_beige", "minibus_131"], Vector2(2.2, 3.6), S_LANE_FAST)
	# Carril 2 (Lento / south_lanes[2] = S_LANE_SLOW): ¡CARRIL EXCLUSIVO DE PARADAS!
	# No se añade add_traffic_lane continuo aquí para evitar que el tráfico pasante choque y forme trancaderas
	# detrás de los vehículos detenidos. Este carril es de uso exclusivo para las bahías de parada
	# (Sopocachi, Miraflores, Calacoto, Plaza Estudiante), las llegadas frenando y las salidas de abordaje.


## Sobrescribe la respuesta al impacto de vehículos: Samuel tropieza en el sitio y retrocede
## suavemente hacia la vereda más cercana, sin salir disparado ni teletransportarse a otra calle.
func _on_vehicle_hit(_vehicle: TrafficVehicle) -> void:
	if finished or not is_instance_valid(player) or is_busy():
		return
	var py := player.position.y
	var safe_y: float
	if py < 448.0:
		safe_y = PRADO_NORTH_WALK_Y if py < 352.0 else 456.0
	else:
		safe_y = 600.0 if py < 704.0 else PRADO_SOUTH_WALK_Y

	player.stumble(0.7)
	var push := create_tween()
	var target_y := clampf(safe_y, py - 20.0, py + 20.0)
	push.tween_property(player, "position:y", target_y, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	audio.play("horn")
	hud.toast("¡Cuidado con los minibuses! Cruza por el paso de cebra o espera el semáforo.", UIKit.RED)
	on_reckless_crossing()


func is_on_road(point: Vector2) -> bool:
	return (point.y > PRADO_N_ROAD_TOP and point.y < PRADO_N_ROAD_BOT) or (point.y > PRADO_S_ROAD_TOP and point.y < PRADO_S_ROAD_BOT)


func _build_intersections() -> void:
	for info in CROSS_STREETS:
		var inter := SemaforoIntersection.create_intersection(info["x"], info["name"], info["offset"], info["half_w"], world, self, audio)
		world.add_child(inter)
		intersections.append(inter)


func level_process(delta: float) -> void:
	_update_tray_visibility()
	_escolta_cooldown = maxf(_escolta_cooldown - delta, 0.0)
	_jaywalk_cooldown = maxf(_jaywalk_cooldown - delta, 0.0)

	# Alerta visual del escolta en la acera norte (solo cuando Samuel está afuera)
	if not is_inside_shop and phase == Phase.EXPLORE and is_instance_valid(escolta_lobby) and escolta_lobby.cone:
		var saw := escolta_lobby.cone.sees(player)
		escolta_lobby.cone.alerted = saw
		if saw and _escolta_cooldown <= 0.0:
			_escolta_cooldown = 3.5
			GameManager.add_suspicion(ESCOLTA_PENALTY)
			audio.play("whistle")
			hud.toast("Zona privada de Valdivia (+%d sospecha)." % int(ESCOLTA_PENALTY), UIKit.RED)
			say("ju_escolta_alerta")

	# Voceo ambiental periódico de los vendedores de la acera sur
	ambient_shout_timer -= delta
	if ambient_shout_timer <= 0.0:
		ambient_shout_timer = randf_range(4.0, 7.5)
		if not is_inside_shop and not is_busy() and not ambient_vendors.is_empty():
			var entry: Dictionary = ambient_vendors.pick_random()
			var npc: StreetNPC = entry.get("npc")
			var shouts: Array = entry.get("shouts", [])
			if is_instance_valid(npc) and npc.visible and not shouts.is_empty():
				if dialogue == null or not dialogue.active:
					npc.say(shouts.pick_random(), 2.8)

	# Sistema de abordaje y circulación en las 4 paradas de transporte
	_process_transit_stops(delta)


func _process_transit_stops(delta: float) -> void:
	if is_inside_shop:
		return
	for stop in transit_stops:
		stop["timer"] -= delta
		if stop["timer"] <= 0.0:
			stop["timer"] = randf_range(11.0, 16.0)
			_trigger_passenger_board(stop)


func _trigger_passenger_board(stop: Dictionary) -> void:
	if stop.get("is_transitioning", false):
		return
	if is_busy() or (dialogue != null and dialogue.active):
		stop["timer"] = 3.0
		return
	var queue: Array = stop.get("queue", [])
	if queue.is_empty():
		return
	var p: StreetNPC = queue[0] as StreetNPC
	if not is_instance_valid(p) or not p.visible:
		queue.remove_at(0)
		return
	# Si el jugador está muy cerca del pasajero, no lo subimos de golpe para no cortar la interacción
	if is_instance_valid(player) and player.global_position.distance_to(p.global_position) < 48.0:
		stop["timer"] = 3.5
		return

	# El pasajero se despide o avisa que sube
	var phrases: Array[String] = [
		"¡Permiso, subo!",
		"¡Entra uno más!",
		"¡Al fin llegó!",
		"¡Hasta la esquina maestro!",
		"¡Cobrador, al fondo hay campo!"
	]
	p.say(phrases.pick_random(), 1.8)

	queue.remove_at(0)
	interactables = interactables.filter(func(entry: Dictionary): return entry.get("node") != p)
	p.collision_layer = 0
	p.collision_mask = 0

	var door_pos: Vector2 = stop["door_pos"]
	p.go_to(door_pos, 42.0)

	# Esperar a que llegue cerca de la puerta
	var check_timer := get_tree().create_timer(1.2)
	check_timer.timeout.connect(func():
		if not is_instance_valid(p):
			return
		# Rebote leve de amortiguadores del vehículo
		var veh = stop.get("vehicle")
		if is_instance_valid(veh):
			var v_pos: Vector2 = veh.position
			var bounce := create_tween()
			bounce.tween_property(veh, "position:y", v_pos.y - 2.0, 0.08)
			bounce.tween_property(veh, "position:y", v_pos.y, 0.08)
		p.hide()
		p.queue_free()

		# Avanzar el resto de la fila hacia adelante
		var spots: Array = stop["spots"]
		for i in range(queue.size()):
			var next_p: StreetNPC = queue[i] as StreetNPC
			if is_instance_valid(next_p) and next_p.visible and i < spots.size():
				next_p.go_to(spots[i], 32.0)

		# Contar abordajes
		stop["boarded_count"] = int(stop.get("boarded_count", 0)) + 1
		if stop["boarded_count"] >= 2:
			_cycle_transit_vehicle(stop)

		# Reponer la cola con un nuevo peatón tras unos segundos
		var spawn_delay := randf_range(5.0, 8.0)
		get_tree().create_timer(spawn_delay).timeout.connect(func():
			_spawn_stop_commuter(stop)
		)
	)


func _cycle_transit_vehicle(stop: Dictionary) -> void:
	stop["is_transitioning"] = true
	stop["boarded_count"] = 0
	var old_veh = stop.get("vehicle")
	var bay_pos: Vector2 = stop["bay_pos"]
	var variant: String = "minibus_verde"
	if is_instance_valid(old_veh):
		variant = old_veh.get_meta("vehicle_variant", stop.get("variants", ["minibus_verde"])[0])
		old_veh.queue_free()
		stop["vehicle"] = null

	# Instanciar un vehículo de tráfico real autónomo que se incorpora y recorre toda la avenida sin desaparecer
	audio.play("horn")
	var tv := add_vehicle(variant, bay_pos.y, bay_pos.x, 1, S_LANE_FAST)
	if is_instance_valid(tv):
		tv.current_speed = 36.0
		# Animación suave de incorporación desde el carril exclusivo al carril medio
		var merge := create_tween()
		merge.tween_property(tv, "position:y", S_LANE_MID, 1.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# El siguiente transporte llega tras una pausa razonable (5.0s) por el carril exclusivo de paradas
	get_tree().create_timer(5.0).timeout.connect(func():
		if is_inside_shop or not is_instance_valid(world):
			stop["is_transitioning"] = false
			return
		var variants: Array = stop.get("variants", ["minibus_verde"])
		var chosen_var: String = variants.pick_random()
		var start_x := bay_pos.x - 260.0
		var new_v := add_stopped_transit(chosen_var, Vector2(start_x, bay_pos.y), stop["route_text"])
		if new_v:
			new_v.solid = false
			new_v.remove_from_group("traffic_obstacle")
			var arr_tw := create_tween()
			arr_tw.tween_property(new_v, "position:x", bay_pos.x, 3.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			arr_tw.tween_callback(func():
				if is_instance_valid(new_v):
					new_v.solid = true
					new_v.add_to_group("traffic_obstacle")
					stop["vehicle"] = new_v
				stop["is_transitioning"] = false
			)
		else:
			stop["is_transitioning"] = false
	)


func _spawn_stop_commuter(stop: Dictionary) -> void:
	if is_inside_shop or not is_instance_valid(world):
		return
	var queue: Array = stop.get("queue", [])
	var spots: Array = stop.get("spots", [])
	if queue.size() >= spots.size():
		return
	var idx := queue.size()
	var target_spot: Vector2 = spots[idx]
	var spawn_pos := target_spot + Vector2(45.0, 0.0)

	var pool: Array = stop.get("sheet_pool", ["pasajero"])
	var sheet: String = pool.pick_random()
	var title := "Pasajero en Parada"
	if sheet == "estudiante":
		title = "Estudiante en Parada"
	elif sheet == "senora":
		title = "Señora en Parada"
	elif sheet == "oficinista":
		title = "Oficinista en Fila"
	elif sheet == "cholita":
		title = "Cholita en Fila"

	var new_p := add_street_npc("commuter_%d" % randi(), title, sheet, spawn_pos)
	new_p.set_facing(CharacterNPC.Facing.SIDE, true)
	new_p.go_to(target_spot, 32.0)

	var d_keys: Array = stop.get("dialogue_keys", ["ju_parada_calacoto"])
	var d_key: String = d_keys.pick_random()
	register(new_p, "Hablar con %s" % title.to_lower(), func(): say(d_key), Callable(), 55.0)
	queue.append(new_p)

