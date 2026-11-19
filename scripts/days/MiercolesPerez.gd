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

const ALERT_RADIUS := 95.0
const CORNER_RADIUS := 55.0
const WRONG_SENA_PENALTY := 35.0
const WRONG_QUESTION_PENALTY := 20.0
const SPRINT_IN_CONE_RATE := 32.0
const LINGER_IN_CONE_RATE := 12.0

enum ChocoState { ROUTINE, FLEEING, NERVOUS, CORNERED, DONE }

var suspects: Array[StreetNPC] = []
var choco: StreetNPC
var choco_state: ChocoState = ChocoState.ROUTINE
var nervous_time := 0.0
var cornered_time := 0.0
var laugh_seen: Dictionary = {}
var watchers: Array[StreetNPC] = []
var cebras: Array[NPCCebraVial] = []
var saltenera_npc: CharacterBody2D
var yatiri_npc: CharacterBody2D
var cholita_npc: CharacterBody2D
var testimonies := 0
var dismissed: Array[String] = []
var _clink_timer := 0.0
var _flee_hideout := Vector2.ZERO
var _sagarnaga_timer := 1.0
var _sagarnaga_serial := 0
var sagarnaga_walkers: Array[StreetNPC] = []


func _init() -> void:
	world_width = 3072
	world_height = 640
	stage_title = "MIÉRCOLES  ·  PLAZA SAN FRANCISCO  ·  09:20"
	dialogue_file = "res://data/dialogues/miercoles.json"
	music_track = "res://assets/audio/music/El Ritmo de la Hoyada.mp3"


func crossing_columns() -> Array[int]:
	return [11, 33, 55, 78]


func plaza_tile(x: int, y: int, rng: RandomNumberGenerator) -> Vector2i:
	if y >= 17 and x >= 20 and x <= 45:
		return Vector2i(0, 0) if rng.randf() < 0.7 else Vector2i(1, 0)
	if y >= 16 and x <= 12:
		return Vector2i(3, 1)
	return Vector2i(1, 1) if rng.randf() < 0.5 else Vector2i(2, 1)


func _build_floor() -> void:
	super._build_floor()
	floor_layer.z_index = -5
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(stage_title) + 77
	var cols := world_width / TILE
	var crossings := crossing_columns()

	# 1. Pavimentar toda la gran explanada de San Francisco con losas de piedra (Sagárnaga col 31 hasta Mercado Lanza col 82)
	for y in range(0, 7):
		for x in range(31, 82):
			var tile := Vector2i(3, 0) if rng.randf() < 0.75 else Vector2i(4, 0)
			floor_layer.set_cell(Vector2i(x, y), 0, tile)

	# 2. Calzada Norte (filas 8, 9, 10 = Y 256..352): 3 carriles de bajada hacia la derecha (Pérez Velasco)
	for y in range(8, 11):
		for x in range(cols):
			var tile := Vector2i(0, 2)
			if y == 9 and x % 2 == 0:
				tile = Vector2i(2, 2)
			for c in crossings:
				if x == c or x == c + 1:
					tile = Vector2i(3, 2)
			floor_layer.set_cell(Vector2i(x, y), 0, tile)

	# 3. Camellón / Jardinera Central (fila 11 = Y 352..384): separador con pasto verde brillante y cruces de cebra
	for x in range(cols):
		var tile := Vector2i(0, 0) if rng.randf() < 0.7 else Vector2i(1, 0)
		for c in crossings:
			if x == c or x == c + 1:
				tile = Vector2i(3, 2)
		floor_layer.set_cell(Vector2i(x, 11), 0, tile)

	# 4. Calzada Sur (filas 12, 13, 14 = Y 384..480): 3 carriles de subida hacia la izquierda (Obelisco)
	for y in range(12, 15):
		for x in range(cols):
			var tile := Vector2i(0, 2)
			if y == 13 and x % 2 == 0:
				tile = Vector2i(2, 2)
			for c in crossings:
				if x == c or x == c + 1:
					tile = Vector2i(3, 2)
			floor_layer.set_cell(Vector2i(x, y), 0, tile)

	# 5. Bordillo sur (fila 15 = Y 480..512)
	for x in range(cols):
		var tile := Vector2i(0, 1)
		for c in crossings:
			if x == c or x == c + 1:
				tile = Vector2i(3, 2)
		floor_layer.set_cell(Vector2i(x, 15), 0, tile)

	# 6. Acera Sur y plaza de comida (filas 16, 17, 18, 19 = Y 512..640)
	for y in range(16, 20):
		for x in range(cols):
			floor_layer.set_cell(Vector2i(x, y), 0, plaza_tile(x, y, rng))


func _build_backdrop() -> void:
	var tex: Texture2D = load(CITY_PROPS % "fondo_san_francisco_sky")
	if tex == null:
		return
	var back := Sprite2D.new()
	back.name = "CieloSanFrancisco"
	back.texture = tex
	back.centered = false
	back.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	back.region_enabled = true
	back.region_rect = Rect2(0, 0, world_width, 320)
	back.position = Vector2(0, -224)
	back.z_index = -20
	add_child(back)


func _build_borders() -> void:
	var borders := StaticBody2D.new()
	borders.name = "Bordes"
	add_child(borders)
	
	# 1. Bloque comercial izquierdo: Retén, Pepsi, Casa Roja, Casa Antigua (x=0..992)
	_wall(borders, Vector2(496, 180.0 - 16.0), Vector2(992, 32))
	
	# 2. Calle Sagárnaga (bocacalle empedrada que sube, x=992..1152, libre y caminable en subida)
	# Pared lateral izquierda junto a Galería La República (Y=-140 a 180)
	_wall(borders, Vector2(988, 20), Vector2(16, 320))
	# Pared lateral derecha hacia la Catedral / Atrio (Y=-140 a 96)
	_wall(borders, Vector2(1156, -22), Vector2(16, 236))
	# Borde superior de Calle Sagárnaga en subida (Y=-136)
	_wall(borders, Vector2(1072, -136), Vector2(160, 24))
	
	# 3. Catedral, Convento Largo y Gran Explanada de Plaza San Francisco (x=1152..2600)
	# Caminable hondo hasta el atrio a Y=96
	_wall(borders, Vector2(1876, 96.0 - 16.0), Vector2(1448, 32))
	_wall(borders, Vector2(1152, 116), Vector2(8, 40))
	
	# 4. Mercado Lanza (x=2600..world_width=3072)
	_wall(borders, Vector2(2836, 180.0 - 16.0), Vector2(472, 32))
	_wall(borders, Vector2(2600, 138), Vector2(16, 84))
	
	# Muros perimetrales
	_wall(borders, Vector2(world_width / 2.0, world_height + 16.0), Vector2(world_width, 32))
	_wall(borders, Vector2(-16.0, world_height / 2.0), Vector2(32, world_height))
	_wall(borders, Vector2(world_width + 16.0, world_height / 2.0), Vector2(32, world_height))


func build_level() -> void:
	# ACERA NORTE Y ATRIO (Izquierda a Derecha en orden estricto de la realidad):
	# 1. Retén Policial verde con gabinete de identificación
	add_city_prop("reten_policial", Vector2(112, 192), Vector2(224, 24))

	# 2. Edificio comercial con el gran cartel circular de PEPSI en la azotea
	add_city_prop("edificio_pepsi", Vector2(336, 192), Vector2(224, 24))

	# 3. Casona colonial roja de 2 pisos con balcones
	add_city_prop("casa_roja_colonial", Vector2(560, 192), Vector2(224, 24))

	# 4. Galería La República (neoclásica unificada 320x336, esquina monumental hacia la Sagárnaga)
	add_city_prop("galeria_la_republica", Vector2(832, 192), Vector2(320, 24))

	# 5. Calle Sagárnaga: calzada empedrada en capa de suelo (z_index = -2, Samuel camina POR ENCIMA)
	var sagarnaga_ground := Sprite2D.new()
	sagarnaga_ground.name = "SagarnagaSuelo"
	sagarnaga_ground.texture = load(CITY_PROPS % "calle_sagarnaga_bocacalle_real")
	sagarnaga_ground.centered = false
	sagarnaga_ground.position = Vector2(992, -140)
	sagarnaga_ground.z_as_relative = false
	sagarnaga_ground.z_index = -2
	add_child(sagarnaga_ground)

	# Puestos de artesanos adosados en VERTICAL a lo largo de las aceras de la Sagárnaga
	# Con colisión sólida completa para que el jugador no pueda caminar debajo/detrás de las mantas
	var puesto_sagarnaga := add_city_prop("puesto_ambulante_sagarnaga", Vector2(1008, 110), Vector2(32, 54))
	var manta_sagarnaga := add_city_prop("manta_artesanias", Vector2(1140, 110), Vector2(24, 46))

	# Cholita que vende artesanías en la calle Sagárnaga (testigo clave de El Choco)
	cholita_npc = add_scene_npc("res://scenes/entities/NPCCholita.tscn", Vector2(1014, 150))
	cholita_npc.set("speed", 0.0)
	register(cholita_npc, "Preguntar a la cholita de artesanías", func(): _testimony(cholita_npc, "mi_cholita", &"t_cholita", "Le brilla un diente de oro cuando se ríe.", "Cholita de la Sagárnaga"))

	# Primer transeúnte ya bajando por la Sagárnaga hacia la avenida
	_spawn_sagarnaga_walker(-40.0)

	# 6. Monumental Basílica / Catedral de San Francisco (mucho más grande y con torre a la izquierda)
	add_city_prop("catedral_san_francisco_grande", Vector2(1442, 96), Vector2(580, 24))

	# 7. Edificio largo del Convento de San Francisco y Casa de la Cultura detrás (foto 5)
	add_city_prop("convento_san_francisco_largo", Vector2(1952, 96), Vector2(440, 24))

	# 7.b Edificio Moderno Muro Cortina de Vidrio ("Casa de Retiro") y Edificios Comerciales (a la misma altura de la catedral Y=96)
	add_city_prop("edificio_vidrio_san_francisco", Vector2(2276, 96), Vector2(208, 24))
	add_city_prop("edificios_comerciales_perez", Vector2(2490, 96), Vector2(220, 24))

	# 8. Gran Explanada de Plaza San Francisco (Atrio amplio, jardineras, faroles, gradas, palomas)
	for at in [Vector2(1320, 130), Vector2(1620, 130), Vector2(1880, 130), Vector2(2240, 130), Vector2(2480, 130)]:
		add_prop("res://scenes/props/Jardinera.tscn", at)
	for at in [Vector2(1260, 180), Vector2(1700, 180), Vector2(2080, 180), Vector2(2460, 180)]:
		add_city_prop("farol", at, Vector2(4, 4))
	add_bench(Vector2(1820, 130))
	add_bench(Vector2(2320, 130))
	add_prop("res://scenes/props/Basurero.tscn", Vector2(2020, 180))
	add_prop("res://scenes/props/Basurero.tscn", Vector2(2520, 180))

	# Personajes típicos de la Plaza San Francisco
	var abuelo := add_scene_npc("res://scenes/entities/NPCAbuelitoPalomas.tscn", Vector2(2380, 140))
	if abuelo != null and abuelo.has_method("set"):
		abuelo.set("speed", 0.0)
	var lustrabotas := add_scene_npc("res://scenes/entities/NPCLustrabotas.tscn", Vector2(1740, 175))
	if lustrabotas != null and lustrabotas.has_method("set"):
		lustrabotas.set("speed", 0.0)

	# 9. Gran Mercado Lanza (moderno de hormigón con rampa, pantalla LED gigante y letrero rojo)
	add_city_prop("mercado_lanza", Vector2(2820, 192), Vector2(440, 24))

	for x in [220, 440, 670, 980, 1160, 1720, 2180, 2600, 2980]:
		add_prop("res://scenes/props/Poste.tscn", Vector2(x, 226))

	# Camellón central: jardinera divisoria con arbustos topiarios, flores y faroles separando ambos sentidos
	var crossings := crossing_columns()
	for x in range(48, world_width - 48, 88):
		var near_cross := false
		for c in crossings:
			if absf(x - (c + 1) * TILE) < 64.0:
				near_cross = true
				break
		if not near_cross:
			add_city_prop("arbusto_paseo_obelisco", Vector2(x, 368), Vector2(24, 8))
			if (x / 88) % 4 == 0:
				add_city_prop("farol", Vector2(x + 36, 368), Vector2(4, 4))
			elif (x / 88) % 4 == 2:
				add_city_prop("jardinera_flores", Vector2(x + 40, 368), Vector2(56, 10))

	# ACERA SUR Y PLAZA: Quioscos de comida al paso y carritos ambulantes vivos y con diálogo
	# Ubicados holgadamente en la acera sur (filas 16-19, Y=512..640)
	var quiosco_azul_1 := add_city_prop("quiosco_comida_azul", Vector2(200, 536), Vector2(80, 60))
	quiosco_azul_1.set("breathing", true)
	register(quiosco_azul_1, "Comprar sándwich de chola (6 Bs.)", func(): say([
		{"speaker": "CASERA DEL QUIOSCO", "text": "¡Sándwiches de chola con escabeche y cuero crocante! Pase caserito, tome asiento en la banquetita."},
		{"speaker": "SAMUEL VILLCA", "text": "¿Mucho movimiento de la policía hoy por la Pérez?"},
		{"speaker": "CASERA DEL QUIOSCO", "text": "Los de Tránsito andan vigilando los pasos peatonales. Respete las cebras si no quiere que el guardia municipal le llame la atención."}
	], func():
		if GameManager.can_afford_optional(6) and GameManager.spend_money(6):
			GameManager.add_energy(55.0)
			GameManager.add_suspicion(-10.0)
			hud.toast("Sándwich de chola tradicional (+55 Energía, -10 Sospecha)", UIKit.GREEN)
			audio.play("coin")
	), Callable(), 48.0)

	var quiosco_abierto_1 := add_city_prop("quiosco_comida_abierto", Vector2(720, 536), Vector2(96, 64))
	quiosco_abierto_1.set("breathing", true)
	register(quiosco_abierto_1, "Pedir salchipapa completa (5 Bs.)", func(): say([
		{"speaker": "COCINERO", "text": "¡Salchipapas mixtas con todas las salsas! Llajwa picante, golf, tártara y mostaza. ¿Le preparo una porción económica a 5 pesitos?"},
		{"speaker": "SAMUEL VILLCA", "text": "Estoy tras un cerrajero con gorra amarilla y negra... ¿vino a comer por acá?"},
		{"speaker": "COCINERO", "text": "Vino apurado a pedirme un vaso de refresco. Cuando se rio con la casera del frente le brilló un diente de oro. Luego cruzó por la cebra hacia la plaza."}
	], func():
		if GameManager.can_afford_optional(5) and GameManager.spend_money(5):
			GameManager.add_energy(50.0)
			GameManager.add_suspicion(-12.0)
			hud.toast("Salchipapa completa (+50 Energía, -12 Sospecha)", UIKit.GREEN)
			audio.play("coin")
	), Callable(), 52.0)

	add_city_prop("puesto_periodicos", Vector2(900, 536), Vector2(28, 40))
	add_city_prop("telefono", Vector2(940, 536), Vector2(16, 30))

	var quiosco_azul_2 := add_city_prop("quiosco_comida_azul", Vector2(1420, 536), Vector2(80, 60))
	quiosco_azul_2.set("breathing", true)

	var puesto_api_perez := add_prop("res://scenes/props/PuestoApi.tscn", Vector2(1680, 536))
	puesto_api_perez.set("collision_size", Vector2(56, 40))
	var buy_api_perez := func():
		if GameManager.can_afford_optional(4) and GameManager.spend_money(4):
			GameManager.add_energy(50.0)
			GameManager.add_suspicion(-6.0)
			audio.play("coin")
			hud.toast("¡Api morado caliente con pastel! (+50 Energía, -6 Sospecha)", UIKit.GREEN)
		else:
			hud.toast("Cuesta 4 Bs. el api con pastel.", UIKit.MUTED)
	register(puesto_api_perez, "Comprar api caliente con pastel (4 Bs.)", buy_api_perez, Callable(), 48.0)
	add_city_prop("puesto_frutas", Vector2(1960, 536), Vector2(52, 40))

	var quiosco_abierto_2 := add_city_prop("quiosco_comida_abierto", Vector2(2180, 536), Vector2(96, 64))
	quiosco_abierto_2.set("breathing", true)
	register(quiosco_abierto_2, "Pedir salchipapa al paso (5 Bs.)", func(): say([
		{"speaker": "COCINERO", "text": "¡Plancha caliente! Salchichas doraditas y papas fritas al instante, caserito."},
		{"speaker": "SAMUEL VILLCA", "text": "Se ve contundente, maestro. ¿Mucho trabajo hoy?"},
		{"speaker": "COCINERO", "text": "Día de feria en la Pérez, joven. Todo el mundo pasa por aquí antes de tomar su micro."}
	], func():
		if GameManager.can_afford_optional(5) and GameManager.spend_money(5):
			GameManager.add_energy(50.0)
			GameManager.add_suspicion(-10.0)
			hud.toast("Salchipapa al paso (+50 Energía, -10 Sospecha)", UIKit.GREEN)
			audio.play("coin")
	), Callable(), 52.0)

	var quiosco_azul_3 := add_city_prop("quiosco_comida_azul", Vector2(2840, 536), Vector2(80, 60))
	quiosco_azul_3.set("breathing", true)
	add_city_prop("puesto_periodicos", Vector2(2980, 536), Vector2(28, 40))

	var empanadas_1 := add_city_prop("carrito_empanadas", Vector2(860, 600), Vector2(44, 28))
	empanadas_1.set("breathing", true)
	register(empanadas_1, "Comprar llaucha caliente (3 Bs.)", func(): say([
		{"speaker": "CASERA DE LLAUCHAS", "text": "¡Llauchas calientes, tucumanas y empanaditas de queso! Recién salidas del horno de lata, caserito. ¡Cuidado que el queso quema!"},
		{"speaker": "SAMUEL VILLCA", "text": "Huelen delicioso, casera. ¿Ha visto a un tipo con gorra amarilla y negra que anda rondando?"},
		{"speaker": "CASERA DE LLAUCHAS", "text": "Ah, sí, ese que se limpia las manos con aceite de cerraduras. Estaba parado por la parada de micros hace un momento, contando unas llaves."}
	], func():
		if GameManager.can_afford_optional(3) and GameManager.spend_money(3):
			GameManager.add_energy(35.0)
			GameManager.add_suspicion(-10.0)
			hud.toast("Llaucha caliente (+35 Energía, -10 Sospecha)", UIKit.GREEN)
			audio.play("coin")
	), Callable(), 48.0)

	var helados_1 := add_city_prop("carrito_helados", Vector2(1620, 600), Vector2(36, 28))
	helados_1.set("breathing", true)
	register(helados_1, "Comprar helado de canela (2 Bs.)", func(): say([
		{"speaker": "HELADERA", "text": "¡Heladitos de canela caseros a dos pesitos! Bien batiditos, con canela pura y un chorrito de limón. ¿Le sirvo uno en barquillo, joven?"},
		{"speaker": "SAMUEL VILLCA", "text": "Deme uno bien frío, casera. Y dígame... ¿no vio pasar a un hombre de gorra amarilla y negra con morral de cerrajero?"},
		{"speaker": "HELADERA", "text": "¡Cómo no! Ese cerrajero andaba por el atrio de la basílica hace un ratito. Se paró a mirar las puertas del convento y se fue hacia las jardineras."}
	], func():
		if GameManager.can_afford_optional(2) and GameManager.spend_money(2):
			GameManager.add_energy(25.0)
			GameManager.add_suspicion(-8.0)
			hud.toast("Helado de canela (+25 Energía, -8 Sospecha)", UIKit.GREEN)
			audio.play("coin")
	), Callable(), 48.0)

	var empanadas_2 := add_city_prop("carrito_empanadas", Vector2(2360, 600), Vector2(44, 28))
	empanadas_2.set("breathing", true)
	register(empanadas_2, "Comprar tucumana (3 Bs.)", func(): say([
		{"speaker": "CASERA DE TUCUMANAS", "text": "¡Tucumanas doradas con ají de maní y escabeche! Masa crocantita, casero."},
		{"speaker": "SAMUEL VILLCA", "text": "Gracias casera, buena masa."},
		{"speaker": "CASERA DE TUCUMANAS", "text": "Para servirle, joven. Cuidado con el tráfico que los micros bajan volando."}
	], func():
		if GameManager.can_afford_optional(3) and GameManager.spend_money(3):
			GameManager.add_energy(35.0)
			GameManager.add_suspicion(-8.0)
			hud.toast("Tucumana (+35 Energía, -8 Sospecha)", UIKit.GREEN)
			audio.play("coin")
	), Callable(), 48.0)

	for at in [Vector2(380, 590), Vector2(720, 590), Vector2(1260, 590), Vector2(1680, 590), Vector2(2120, 590), Vector2(2540, 590)]:
		add_bench(at)
	for at in [Vector2(80, 600), Vector2(900, 600), Vector2(1460, 600), Vector2(2020, 600), Vector2(2620, 600)]:
		add_prop("res://scenes/props/Arbol.tscn", at)
	for x in [160, 480, 1100, 1440, 1780, 2220, 2680]:
		add_city_prop("farol", Vector2(x, 516), Vector2(4, 4))

	add_prop("res://scenes/props/Basurero.tscn", Vector2(310, 520))
	add_prop("res://scenes/props/Basurero.tscn", Vector2(650, 520))
	add_prop("res://scenes/props/Basurero.tscn", Vector2(1250, 520))
	add_prop("res://scenes/props/Basurero.tscn", Vector2(1590, 520))
	add_prop("res://scenes/props/Basurero.tscn", Vector2(2360, 520))

	var ropera := add_street_npc("ropera", "Vendedora de ropa", "senora", Vector2(1320, 580))
	ropera.set_facing(CharacterNPC.Facing.DOWN)
	register(ropera, "Hablar con la vendedora de ropa", func(): say([{"speaker": "VENDEDORA DE ROPA", "text": "¡Chompas, poleras, buzos! A ver, joven, ¿qué talla? Para usted le hago precio."}]))
	var papera := add_street_npc("papera", "Vendedora de papa", "cholita", Vector2(1850, 600))
	papera.set_facing(CharacterNPC.Facing.DOWN)
	register(papera, "Hablar con la vendedora", func(): say([{"speaker": "VENDEDORA", "text": "¡Chuño, tunta, papa holandesa! Llévese, caserito, que hoy está baratito."}]))

	# Cebras en todos los pasos con espacio holgado (cubren calzada norte, camellón y calzada sur)
	for col in crossing_columns():
		var cw := add_crosswalk(col)
		cw.position.y = 368.0
		cw.half_height = 118.0
		# Cebra en acera sur
		var z_south := add_scene_npc("res://scenes/entities/NPCCebraVial.tscn", Vector2(cw.position.x + 36, 500)) as NPCCebraVial
		z_south.wander_radius = 8.0
		z_south.calm_amount = 3.0
		z_south.crosswalk = cw
		cebras.append(z_south)
		register(z_south, "Pedir paso a la Cebra (PARE 7 s)", func():
			z_south.call_for_crossing()
			audio.play("whistle")
			hud.toast("¡PARE! El tráfico frena 7 s.", UIKit.GREEN))

		# Cebra en acera norte para cruzar de vuelta
		var north_x := cw.position.x - 36 if (col == 55 or col == 78) else cw.position.x + 36
		var z_north := add_scene_npc("res://scenes/entities/NPCCebraVial.tscn", Vector2(north_x, NORTH_WALK_Y + 4)) as NPCCebraVial
		z_north.wander_radius = 8.0
		z_north.calm_amount = 3.0
		z_north.crosswalk = cw
		cebras.append(z_north)
		register(z_north, "Pedir paso a la Cebra (PARE 7 s)", func():
			z_north.call_for_crossing()
			audio.play("whistle")
			hud.toast("¡PARE! El tráfico frena 7 s.", UIKit.GREEN))

	# Testigos (Caseros de San Francisco) en posiciones amplias y exclusivas:
	# Salteñera en el paseo sur de comida
	saltenera_npc = add_scene_npc("res://scenes/entities/NPCSaltenera.tscn", Vector2(460, 560))
	saltenera_npc.set("speed", 0.0)
	register(saltenera_npc, "Preguntar a la salteñera", func(): _testimony(saltenera_npc, "mi_saltenera", &"t_saltenera", "Su morral suena a llaves cuando camina.", "Salteñera"))

	# Yatiri sentado en el gran Atrio de la Catedral de San Francisco con su aguayo y sahumerio (junto a la acera)
	yatiri_npc = add_scene_npc("res://scenes/entities/NPCYatiri.tscn", Vector2(1460, 195))
	yatiri_npc.set("speed", 0.0)
	register(yatiri_npc, "Preguntar al yatiri", func(): _testimony(yatiri_npc, "mi_yatiri", &"t_yatiri", "Tiene los dedos negros de aceite.", "Yatiri"))

	# Vecina paseando por la explanada de Plaza San Francisco
	var vecina_plaza := add_street_npc("vecina_plaza", "Vecina de la plaza", "cholita", Vector2(2140, 130))
	vecina_plaza.set_facing(CharacterNPC.Facing.DOWN)
	register(vecina_plaza, "Hablar con la vecina", func(): say([{"speaker": "VECINA", "text": "Tranquila la mañana en la San Francisco, joven. Tenga cuidado al cruzar la Pérez nomás."}]))

	var apurado := add_street_npc("transeunte", "Transeúnte apurado", "pasajero", Vector2(1500, 560))
	apurado.modulate = Color("e6dccf")
	apurado.walk_speed = 52.0
	apurado.stop_rows.assign([-1])
	apurado.start_route([Vector2(1950, 560), Vector2(1420, 560)] as Array[Vector2], [1.5, 1.5] as Array[float])
	register(apurado, "Preguntar al transeúnte", func(): _testimony(apurado, "mi_pasajero", &"t_rumor", "Lo vieron cargando una caja blanca de cartón.", "Transeúnte apurado", false))

	# Vigilancia honesta: Guardia Municipal y Policía de Tránsito
	var guardia := add_street_npc("guardia", "Guardia Municipal", "guardia_municipal", Vector2(720, 565))
	guardia.walk_speed = 28.0
	guardia.stop_rows.assign([3, StreetNPC.ROW_TALK])
	guardia.start_route([Vector2(850, 565), Vector2(680, 565)] as Array[Vector2], [3.5, 3.5] as Array[float])
	_add_cone(guardia, 124.0, 0.6)
	register(guardia, "Hablar con el guardia", func(): say("mi_guardia"))

	var policia := add_street_npc("policia", "Policía de Tránsito", "policia_transito", Vector2(980, 226))
	policia.walk_speed = 24.0
	policia.stop_rows.assign([StreetNPC.ROW_TALK, 3])
	policia.start_route([Vector2(1100, 226), Vector2(880, 226)] as Array[Vector2], [3.0, 3.0] as Array[float])
	_add_cone(policia, 112.0, 0.6)
	register(policia, "Hablar con el policía", func(): say("mi_policia"))
	for w in watchers:
		w.stop_started.connect(func(_i): w.look_at_point(Vector2(w.position.x + randf_range(-60, 60), 368)))

	# Los cuatro hombres de gorra amarilla y negra con cruces seguros
	_add_suspect("sospechoso_bolsa", "sospechoso_bolsa", [Vector2(200, 560), Vector2(400, 560), Vector2(660, 560)], [4.0, 4.0, 4.0])
	_add_suspect("sospechoso_morral", "sospechoso_morral", [Vector2(160, 226), Vector2(420, 226), Vector2(680, 226)], [4.0, 4.0, 4.0])
	_add_suspect("sospechoso_caja", "sospechoso_caja",
		[Vector2(1760, 560), Vector2(1760, 368), Vector2(1760, 210), Vector2(2100, 210), Vector2(1760, 210), Vector2(1760, 368)],
		[4.0, 0.0, 0.0, 4.0, 0.0, 0.0])
	choco = _add_suspect("choco", "choco_real",
		[Vector2(1056, 560), Vector2(1056, 368), Vector2(1056, 210), Vector2(1460, 150), Vector2(1056, 210), Vector2(1056, 368), Vector2(640, 560)],
		[4.5, 0.0, 0.0, 5.0, 0.0, 0.0, 4.5])
	choco.walk_speed = 34.0
	choco.flee_speed = 118.0

	# 6 carriles de tráfico continuo según la circulación vial (mano derecha):
	# Calzada Norte (3 carriles superiores: hacia la izquierda / subida al Obelisco, dir = -1):
	add_traffic_lane(280.0, -1, ["micro_rojo", "taxi_blanco", "pumakatari", "auto_beige", "minibus_celeste", "taxi_radio"], Vector2(1.1, 2.1))
	add_traffic_lane(312.0, -1, ["minibus_verde", "taxi_radio", "auto_gris", "micro_azul", "vagoneta_plata", "taxi_blanco"], Vector2(1.0, 1.9))
	add_traffic_lane(344.0, -1, ["pumakatari", "auto_rojo", "minibus_celeste", "taxi_blanco", "micro_rojo", "taxi_radio"], Vector2(1.2, 2.2))

	# Calzada Sur (3 carriles inferiores: hacia la derecha / bajada a Pérez Velasco, dir = 1):
	add_traffic_lane(408.0, 1, ["pumakatari", "taxi_blanco", "micro_azul", "auto_rojo", "minibus_verde", "taxi_radio", "auto_gris"], Vector2(1.1, 2.1))
	add_traffic_lane(440.0, 1, ["minibus_celeste", "taxi_blanco", "auto_beige", "micro_rojo", "vagoneta_plata", "pumakatari"], Vector2(1.0, 1.9))
	add_traffic_lane(472.0, 1, ["taxi_radio", "auto_rojo", "minibus_verde", "micro_azul", "taxi_blanco", "auto_gris"], Vector2(1.2, 2.2))

	# Gran afluencia de personas en la plaza y aceras (fotos 5 y 6)
	setup_walkers([NORTH_WALK_Y + 4.0, 565.0, 620.0] as Array[float], 26, 16)

	player.position = Vector2(80, 560)
	player.face(Vector2.RIGHT)
	camera.limit_top = -140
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
		if id == &"t_saltenera":
			GameManager.add_note(&"choco_morral", "Morral gastado: las herramientas le suenan al caminar.", "choco", "Salteñera")
		elif id == &"t_yatiri":
			GameManager.add_note(&"choco_manos", "Dedos manchados de aceite de cerraduras ajenas.", "choco", "Yatiri")
		elif id == &"t_cholita":
			GameManager.add_note(&"choco_diente", "Un diente de oro que brilla cuando se ríe.", "choco", "Cholita")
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
		"«Busco un duplicado sin factura, vengo de parte del lustrabotas del Obelisco.»",
		"«Disculpe... ¿usted es El Choco?»",
		"Nada, seguir de largo",
	] as Array[String], func(i: int): _on_approach_choice(s, i, was_route))


func _on_approach_choice(s: StreetNPC, choice: int, _was_route: bool) -> void:
	match choice:
		0:
			say([{"speaker": "SAMUEL · OBSERVACIÓN", "text": _observation(s)}], func(): _release(s))
		1:
			if testimonies < 3:
				say([{"speaker": "SAMUEL VILLCA", "text": "Todavía no hablé con los tres caseros para confirmar los rasgos de El Choco. Si le digo la seña a la persona equivocada, levantaré sospechas y va a escapar. Tengo que hablar con la salteñera, el yatiri y la cholita de la Sagárnaga."}], func(): _release(s))
				return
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
	var edge := Vector2(-40.0 if s.position.x < world_width / 2.0 else world_width + 40.0, s.position.y if not is_on_road(s.position) else 560.0)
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
	set_guide(choco, "¡El Choco se escapa!")
	choco.say("¡!", 1.2)
	audio.play("clink")
	var north := choco.position.y < 368.0
	var right := choco.position.x > world_width / 2.0
	var best_cw := _find_nearest_crosswalk(choco.position.x)
	var cross_x := best_cw.position.x if best_cw != null else 352.0
	var other_side_y := 560.0 if north else NORTH_WALK_Y
	if north:
		_flee_hideout = Vector2(2400.0 if right else 96.0, 560.0)
	else:
		_flee_hideout = Vector2(2400.0 if right else 96.0, NORTH_WALK_Y)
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
		nervous_time = 7.0
		choco.hold(7.0, -1)
		choco.set_facing(CharacterNPC.Facing.DOWN)
		choco.say("¡!", 1.0)


func _corner_choco() -> void:
	choco_state = ChocoState.CORNERED
	cornered_time = 16.0
	choco.hold(16.0, -1)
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
		GameManager.grant_choco_deal(10 if advance else 0)
		if advance:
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
		w.cone.alerted = sees
		if sees:
			in_cone = true
	if in_cone:
		if player.sprinting:
			GameManager.add_suspicion(SPRINT_IN_CONE_RATE * delta)
		else:
			GameManager.add_suspicion(LINGER_IN_CONE_RATE * delta)
	else:
		GameManager.add_suspicion(-1.5 * delta)
	for s in suspects:
		if s.visible and s.row_override == StreetNPC.ROW_TALK and s.position.distance_to(player.position) < 150.0:
			if not laugh_seen.get(s.character_id, false):
				laugh_seen[s.character_id] = true
				if s == choco:
					hud.toast("¡Destello dorado en su sonrisa!", Color("f0c566"))
	_tick_choco(delta)
	_tick_suspect_crossings(delta)
	_tick_sagarnaga_walkers(delta)
	var zone := "ZONA VIGILADA" if in_cone else "esquina tranquila"
	hud.set_status("E · hablar / abordar   Shift · correr   Esc · libreta        " + zone)


## Peatones que bajan por la pendiente empedrada de la Sagárnaga y doblan hacia la avenida o atrio.
func _tick_sagarnaga_walkers(delta: float) -> void:
	_sagarnaga_timer -= delta
	if _sagarnaga_timer <= 0.0:
		_sagarnaga_timer = randf_range(3.5, 6.0)
		if sagarnaga_walkers.size() < 4:
			_spawn_sagarnaga_walker(-80.0)


func _spawn_sagarnaga_walker(start_y := -80.0) -> void:
	_sagarnaga_serial += 1
	var sheet: String = WALKER_SHEETS.pick_random()
	var spawn_x: float = randf_range(1048.0, 1076.0)
	var corner_y: float = NORTH_WALK_Y - 14.0
	var w := add_street_npc("transeunte_sagarnaga_%d" % _sagarnaga_serial, "Transeúnte", sheet, Vector2(spawn_x, start_y))
	w.collision_layer = 4
	w.collision_mask = 0
	w.walk_speed = randf_range(30.0, 42.0)
	w.set_facing(CharacterNPC.Facing.DOWN)
	sagarnaga_walkers.append(w)

	# 1. Bajar por la pendiente empedrada
	w.go_to(Vector2(spawn_x, corner_y))
	w.arrived.connect(func(_p: Vector2):
		if not is_instance_valid(w):
			return
		# 2. Doblar en la esquina y caminar en horizontal a lo largo de la acera / atrio
		var go_right := randf() < 0.65
		var exit_x: float = world_width + 48.0 if go_right else -48.0
		w.go_to(Vector2(exit_x, corner_y))
		w.arrived.connect(func(_p2: Vector2):
			if is_instance_valid(w):
				sagarnaga_walkers.erase(w)
				w.queue_free()
		)
	)


## Los matones esperan en el bordillo hasta que la Cebra detenga el tráfico.
func _tick_suspect_crossings(delta: float) -> void:
	for s in suspects:
		if not is_instance_valid(s) or not s.visible:
			continue
		var cw := _find_nearest_crosswalk(s.position.x)

		# Si ya está sobre la calzada, debe seguir avanzando hasta el otro lado y mantener la cebra activa
		if is_on_road(s.position):
			s.paused_for_crosswalk = false
			if cw != null and cw.covers(s.position):
				cw.activate(1.5)
			continue

		var wants_cross := false
		var at_curb := false
		var heading_south := false

		var road_top := 256.0
		var road_bot := 480.0

		if s.position.y < road_top and s.target.y > road_bot:
			wants_cross = true
			heading_south = true
			if s.position.y >= road_top - 18.0:
				at_curb = true
		elif s.position.y > road_bot and s.target.y < road_top:
			wants_cross = true
			heading_south = false
			if s.position.y <= road_bot + 18.0:
				at_curb = true

		if not wants_cross:
			s.paused_for_crosswalk = false
			continue

		if at_curb:
			if cw != null and cw.is_active():
				s.paused_for_crosswalk = false
				s.set_meta("curb_wait", 0.0)
			else:
				s.paused_for_crosswalk = true
				if heading_south:
					s.position.y = minf(s.position.y, road_top - 16.0)
					s.set_facing(CharacterNPC.Facing.DOWN)
				else:
					s.position.y = maxf(s.position.y, road_bot + 16.0)
					s.set_facing(CharacterNPC.Facing.UP)
				var wait: float = s.get_meta("curb_wait", 0.0) + delta
				s.set_meta("curb_wait", wait)
				if wait >= 0.8:
					_request_cebra_cross(cw)
		else:
			s.paused_for_crosswalk = false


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
			hud.toast("¡La Cebra da paso a los peatones!", UIKit.GREEN)
			break


func is_on_road(point: Vector2) -> bool:
	var on_north := point.y > 256.0 + 4.0 and point.y < 352.0 - 4.0
	var on_south := point.y > 384.0 + 4.0 and point.y < 480.0 - 4.0
	return on_north or on_south


func _on_vehicle_hit(vehicle: TrafficVehicle) -> void:
	if finished or not is_instance_valid(player) or is_busy():
		return
	var on_cross := on_any_crosswalk(player.position)
	var safe_y := 236.0
	if player.position.y < 368.0:
		safe_y = 236.0 if player.position.y < 304.0 else 368.0
	else:
		safe_y = 368.0 if player.position.y < 432.0 else 500.0
	player.stumble(0.8)
	var push := create_tween()
	push.tween_property(player, "position:y", safe_y, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	audio.play("horn")
	hud.toast("¡Casi te atropellan! Pide paso a la Cebra.", UIKit.RED)
	if not on_cross:
		on_reckless_crossing()


func on_reckless_crossing() -> void:
	GameManager.add_suspicion(25.0)
	for w in watchers:
		if w.cone.sees(player):
			w.say("¡Por la cebra, joven!", 1.6)
			GameManager.add_suspicion(15.0)
			break


func _update_objective() -> void:
	if choco_state == ChocoState.FLEEING:
		set_guide(choco, "¡El Choco se escapa!")
		return
	if choco_state == ChocoState.CORNERED:
		set_objective("El Choco te escucha. Dile la seña... si nadie está mirando.")
		set_guide(choco, "El Choco")
		return
	if testimonies < 3:
		set_objective("Habla con los 3 caseros (salteñera, yatiri, cholita de la Sagárnaga) para reconocer a El Choco (%d/3 testimonios)." % testimonies)
		if not GameManager.has_note(&"t_saltenera") and is_instance_valid(saltenera_npc):
			set_guide(saltenera_npc, "Salteñera")
		elif not GameManager.has_note(&"t_yatiri") and is_instance_valid(yatiri_npc):
			set_guide(yatiri_npc, "Yatiri")
		elif not GameManager.has_note(&"t_cholita") and is_instance_valid(cholita_npc):
			set_guide(cholita_npc, "Cholita Sagárnaga")
		else:
			clear_guide()
	else:
		set_objective("Compara a los de gorra con las pistas de tu libreta. Abórdalo caminando y sin guardias.")
		if is_instance_valid(choco):
			set_guide(choco, "Hombre de gorra")


func caught_reason() -> String:
	return "Entre acusaciones y carreras, el guardia municipal te pidió acompañarlo. El Choco no se acercará a San Francisco hoy."
