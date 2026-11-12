extends Node2D
## Plantilla común de las tres paradas. Conserva los tiles y props de la muestra.

const NPC_SCRIPT := preload("res://scripts/entities/CharacterNPC.gd")
const CONE_SCRIPT := preload("res://scripts/components/VisionCone.gd")
const STOP_NAMES := ["SAN PEDRO", "OBELISCO", "PÉREZ VELASCO"]
const WORLD_WIDTH := 1344
var stop_index := 0
var npcs: Array[CharacterNPC] = []
var guard: CharacterNPC
var cone: VisionCone
var zebras: Array[CharacterNPC] = []
var zebra_cones: Array[VisionCone] = []
var bus: Node2D
var patrol_time := 0.0
var radio_time := 0.0
var crossing_penalized := false
var bus_door := Vector2(352, 365)
var player: Player

func _ready() -> void:
	$UI.queue_free()
	_extend_street()
	player = $Mundo/Player
	player.position = Vector2(400, 380)
	player.get_node("Camera2D").position = Vector2(0, -64)
	var costume := ShaderMaterial.new()
	costume.shader = load("res://assets/shaders/voceador.gdshader")
	player.sprite.material = costume
	if not get_parent() or get_parent().name != "Main":
		var stop_id := 0
		if name == "SanPedro":
			stop_id = 0
		elif name == "Obelisco":
			stop_id = 1
		elif name in ["PerezVelasco", "SanFrancisco"]:
			stop_id = 2
		configure(stop_id)

func configure(index: int) -> void:
	stop_index = index
	bus = $Mundo/Minibus
	bus.position = Vector2(352, 336)
	bus.position.x = -96
	var arrival := create_tween()
	arrival.tween_property(bus, "position:x", 352.0, 0.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	add_npc("torrico", "Don Torrico", "torrico", Vector2(432, 364))
	add_npc("api", "Vendedora de api", "vendedora", Vector2(172, 500))
	var passenger_positions := [Vector2(490, 248), Vector2(560, 240), Vector2(480, 412), Vector2(280, 520), Vector2(832, 240), Vector2(880, 360)]
	for n in 4 + index:
		var npc := add_npc("pasajero_%d" % n, "Pasajero", "pasajero" if n % 2 == 0 else "vendedora", passenger_positions[n])
		npc.modulate = [Color("ffffff"), Color("dfd2c4"), Color("c4d1da")][n % 3]
	add_npc("transeunte_este", "Transeúnte", "pasajero", Vector2(1120, 370))
	if index >= 1:
		guard = add_npc("guardia", "Guardia municipal", "guardia", Vector2(608, 250))
		guard.set_facing(CharacterNPC.Facing.DOWN)
		guard.set_moving(true)
		cone = CONE_SCRIPT.new()
		cone.show_behind_parent = true
		guard.add_child(cone)
	if index == 2:
		for n in 4:
			var suspect := add_npc("sospechoso_%d" % n, "Hombre de gorra", "choco", Vector2(530 + n * 88, 404))
			suspect.cup = n in [1, 2]
			suspect.gold_tooth = n in [2, 3]
			suspect.queue_redraw()
		for n in 2:
			var zebra := add_npc("cebra_%d" % n, "Cebra", "cebra", Vector2(584 + n * 48, 280 + n * 50))
			zebra.set_facing(CharacterNPC.Facing.SIDE, n == 0)
			zebra.set_moving(true)
			zebras.append(zebra)
			var crossing_cone := CONE_SCRIPT.new()
			crossing_cone.direction = Vector2.LEFT if n == 0 else Vector2.RIGHT
			crossing_cone.reach = 145.0
			crossing_cone.half_angle = 0.9
			crossing_cone.show_behind_parent = true
			zebra.add_child(crossing_cone)
			zebra_cones.append(crossing_cone)
	
	if index == 0:
		_setup_san_pedro()
	elif index == 2:
		_setup_san_francisco_perez()
	else:
		if $Mundo.has_node("CasaBeige"):
			$Mundo/CasaBeige.modulate = [Color.WHITE, Color("c4c7c8"), Color("d4bdaa")][index]
		if index == 1:
			var monument: Node2D = load("res://scenes/props/Obelisco.tscn").instantiate()
			monument.position = Vector2(720, 224)
			$Mundo.add_child(monument)
			_add_prop("CineObelisco", "res://scenes/props/CineObelisco.tscn", Vector2(1120, 192))
		var district := Label.new()
		district.text = STOP_NAMES[index]
		district.position = Vector2(203, 173)
		district.add_theme_font_size_override("font_size", 16)
		district.add_theme_color_override("font_color", Color("e2cfa6"))
		district.add_theme_color_override("font_outline_color", Color("3a3029"))
		district.add_theme_constant_override("outline_size", 3)
		add_child(district)
	
	var route := Label.new()
	route.text = "131   SAN PEDRO · OBELISCO · PÉREZ"
	route.position = Vector2(-62, -49)
	route.add_theme_font_size_override("font_size", 7)
	route.add_theme_color_override("font_color", Color("ecd6a3"))
	bus.add_child(route)

func _extend_street() -> void:
	# La plantilla mide 30 columnas. Se prolonga el patrón del pavimento
	# sin modificar la escena de perspectiva usada por las otras pruebas.
	var floor: TileMapLayer = $Suelo
	for y in 18:
		for x in range(30, WORLD_WIDTH / 32):
			# Prolongar pavimento sin copiar el paso peatonal de las columnas 18–19.
			var source := Vector2i(22 + (x - 30) % 8, y)
			var target := Vector2i(x, y)
			var source_id := floor.get_cell_source_id(source)
			if source_id >= 0:
				floor.set_cell(target, source_id, floor.get_cell_atlas_coords(source), floor.get_cell_alternative_tile(source))
	player = $Mundo/Player
	player.get_node("Camera2D").limit_right = WORLD_WIDTH
	$Bordes/Derecha.position.x = WORLD_WIDTH + 16
	$Bordes/Arriba.position.x = WORLD_WIDTH / 2.0
	$Bordes/Abajo.position.x = WORLD_WIDTH / 2.0
	$Bordes/Arriba.shape.size.x = WORLD_WIDTH
	$Bordes/Abajo.shape.size.x = WORLD_WIDTH

func _add_prop(node_name: String, scene_path: String, at: Vector2) -> void:
	var prop: Node2D = load(scene_path).instantiate()
	prop.name = node_name
	prop.position = at
	$Mundo.add_child(prop)

func _setup_san_pedro() -> void:
	# Quitar los edificios genéricos de la acera norte para colocar los hitos reales de San Pedro
	for node_name in ["CasaRoja", "CasaBeige", "Quiosco", "Arbol1", "Jardinera1"]:
		if $Mundo.has_node(node_name):
			var node := $Mundo.get_node(node_name)
			$Mundo.remove_child(node)
			node.queue_free()

	# 1. Penal de San Pedro (arriba a la izquierda, con letrero SAN PEDRO y PENAL DE SAN PEDRO)
	var penal: Node2D = load("res://scenes/props/PenalSanPedro.tscn").instantiate()
	penal.position = Vector2(128, 192)
	$Mundo.add_child(penal)

	# 2. Comercios coloniales paceños (Pensión San Pedro, Fotocopias y Llamadas)
	var comercio: Node2D = load("res://scenes/props/ComercioColonial.tscn").instantiate()
	comercio.position = Vector2(384, 192)
	$Mundo.add_child(comercio)

	# 3. Iglesia de San Pedro (campanario con campanas y cúpula, arco colonial y portada barroco mestiza)
	var iglesia: Node2D = load("res://scenes/props/IglesiaSanPedro.tscn").instantiate()
	iglesia.position = Vector2(672, 192)
	$Mundo.add_child(iglesia)
	_add_prop("BoticaSanPedro", "res://scenes/props/BoticaSanPedro.tscn", Vector2(1120, 192))

	# 4. Don de las Palomas de San Pedro en la plaza inferior
	if ResourceLoader.exists("res://scenes/entities/NPCAbuelitoPalomas.tscn"):
		var abuelo: Node2D = load("res://scenes/entities/NPCAbuelitoPalomas.tscn").instantiate()
		abuelo.position = Vector2(448, 470)
		$Mundo.add_child(abuelo)

func _setup_san_francisco_perez() -> void:
	# Quitar los edificios genéricos de la acera norte
	for node_name in ["CasaRoja", "CasaBeige", "Quiosco", "Arbol1", "Jardinera1"]:
		if $Mundo.has_node(node_name):
			var node := $Mundo.get_node(node_name)
			$Mundo.remove_child(node)
			node.queue_free()

	# 1. Puestos de la Pérez Velasco (quiosco paceño, toldos y abarrotes populares)
	var puestos: Node2D = load("res://scenes/props/PuestosPerez.tscn").instantiate()
	puestos.position = Vector2(128, 192)
	$Mundo.add_child(puestos)

	# 2. Basílica Menor de San Francisco (piedra labrada andina, portada barroco mestiza y campanario)
	var basilica: Node2D = load("res://scenes/props/BasilicaSanFrancisco.tscn").instantiate()
	basilica.position = Vector2(416, 192)
	$Mundo.add_child(basilica)

	# 3. Casona Sagárnaga (tienda de artesanías tradicionales, balcones con aguayos andinos)
	var casona: Node2D = load("res://scenes/props/CasonaSagarnaga.tscn").instantiate()
	casona.position = Vector2(704, 192)
	$Mundo.add_child(casona)

	# 4. Puestos adicionales de calle en la Pérez Velasco
	var stall: Node2D = load("res://scenes/props/PuestoApi.tscn").instantiate()
	stall.position = Vector2(850, 224)
	$Mundo.add_child(stall)
	_add_prop("GaleriaArtesanal", "res://scenes/props/GaleriaArtesanal.tscn", Vector2(1120, 192))

	# 5. Yatiri tradicional de San Francisco / Sagárnaga en la plaza
	if ResourceLoader.exists("res://scenes/entities/NPCYatiri.tscn"):
		var yatiri: Node2D = load("res://scenes/entities/NPCYatiri.tscn").instantiate()
		yatiri.position = Vector2(210, 510)
		$Mundo.add_child(yatiri)

func add_npc(id: String, title: String, asset: String, at: Vector2) -> CharacterNPC:
	var npc := NPC_SCRIPT.new()
	npc.character_id = id
	npc.display_name = title
	var sheet_path := "res://assets/sprites/characters/%s_32x48.png" % asset
	npc.texture_path = sheet_path if ResourceLoader.exists(sheet_path) else "res://assets/sprites/characters/%s_idle.png" % asset
	npc.facing = CharacterNPC.Facing.DOWN
	npc.position = at
	$Mundo.add_child(npc)
	npcs.append(npc)
	return npc

func nearest() -> CharacterNPC:
	var result: CharacterNPC
	var distance := 48.0
	for npc in npcs:
		npc.indicator.hide()
		if not npc.visible:
			continue
		var candidate := player.position.distance_to(npc.position)
		if candidate < distance:
			distance = candidate
			result = npc
	if result:
		result.indicator.show()
	return result

func tick(delta: float, cover: bool) -> void:
	patrol_time += delta
	if guard:
		guard.position.y = 260.0 + sin(patrol_time * 0.45) * 28.0
		var exposed := cone.sees(player) and not cover
		cone.alerted = exposed
		cone.queue_redraw()
		if exposed:
			GameManager.add_suspicion(delta * 25.0)
		else:
			GameManager.add_suspicion(-delta * 5.0)
		# Oír la radio exige permanecer a su espalda durante tres segundos.
		var behind := player.position.y < guard.position.y and player.position.distance_to(guard.position) < 48.0
		radio_time = radio_time + delta if behind else 0.0
		if radio_time >= 3.0:
			GameManager.collect_clue(&"radio_131")
	if stop_index == 2:
		for n in zebras.size():
			zebras[n].position.y = 296.0 + sin(patrol_time * 0.7 + n * PI) * 40.0
		var on_road := player.position.y > 255 and player.position.y < 352
		var on_crossing := player.position.x >= 576 and player.position.x <= 640
		if on_road and not on_crossing and not crossing_penalized:
			# Solo las cebras cercanas ven la infracción.
			for crossing_cone in zebra_cones:
				if crossing_cone.sees(player):
					GameManager.add_suspicion(30.0)
					crossing_penalized = true
					break
		if not on_road:
			crossing_penalized = false
