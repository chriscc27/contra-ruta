class_name DayLevel
extends Node2D
## Base de los escenarios jugables de la semana (Martes, Miércoles, ...).
##
## Monta en código una calle 3/4 frontal con tiles de 32 px (acera norte, avenida de
## 2 carriles, pasos de cebra y plaza sur), el jugador con cámara, el HUD semanal,
## diálogos JSON, la libreta (pausa), el registro de interacciones (E) y la pantalla
## de "tapadera descubierta". Cada día hereda y arma sus personajes y su lógica.
##
## Señales hacia Main: stage_completed (pasar al siguiente tramo/día), retry_requested,
## menu_requested.

signal stage_completed
signal retry_requested
signal menu_requested

const TILESET := preload("res://assets/tilesets/calle_base.tres")
const PLAYER_SCENE := preload("res://scenes/entities/Player.tscn")
const DIALOGUE_SCRIPT := preload("res://scripts/ui/DialogueBox.gd")
const AUDIO_SCRIPT := preload("res://scripts/core/GameAudio.gd")
const TILE := 32
## Filas de la calle (en tiles): 0-6 acera norte, 7 bordillo, 8-10 avenida, 11 acera sur, 12+ plaza.
const ROW_CURB := 7
const ROAD_TOP := 256.0
const ROAD_BOTTOM := 352.0
const LANE_EAST_Y := 300.0   ## Carril superior (línea de ruedas): hacia la derecha.
const LANE_WEST_Y := 344.0   ## Carril inferior (línea de ruedas): hacia la izquierda.
const CITY_PROPS := "res://assets/sprites/props/city/%s.png"
const PROP_SCRIPT := preload("res://scripts/entities/Prop.gd")
const OBJECTIVE_GUIDE_SCRIPT := preload("res://scripts/ui/ObjectiveGuide.gd")
const MUSIC_HOYADA := "res://assets/audio/music/El Ritmo de la Hoyada.mp3"
const MUSIC_LINARES := "res://assets/audio/music/Sombras en Linares.mp3"
const MUSIC_CONTRARUTA := "res://assets/audio/music/CONTRA-RUTA.mp3"
## Hojas de peatones que pasean por las aceras.
const WALKER_SHEETS := ["oficinista", "estudiante", "senora", "joven_chompa", "obrero", "pasajero", "cholita", "vendedora", "saltenera"]
const NORTH_WALK_Y := 232.0
const SOUTH_WALK_Y := 372.0

@export var world_width := 1600
@export var world_height := 576
@export var stage_title := ""
@export var dialogue_file := ""
@export var music_track := ""

var floor_layer: TileMapLayer
var world: Node2D
var player: Player
var camera: Camera2D
var ui_layer: CanvasLayer
var ui: Control
var hud: DayHUD
var dialogue: DialogueBox
var notebook: Notebook
var objective_guide: Control
var audio: Node
var data: Dictionary = {}
var crosswalks: Array[Crosswalk] = []
var interactables: Array[Dictionary] = []
var current_interactable: Dictionary = {}
var paused := false
var finished := false
var caught_screen: Control
var _dialogue_callback: Callable = Callable()
var _choice_open := false
var _busy_overlays := 0
## Carriles con tráfico continuo: {y, dir, kinds, gap: Vector2, alt_y, timer}.
var traffic_lanes: Array[Dictionary] = []
## Peatones que pasean de un extremo a otro.
var walkers: Array[StreetNPC] = []
var walker_max := 10
var walker_lanes: Array[float] = []
var _walker_timer := 0.0
var _walker_serial := 0
var benches: Array[Node2D] = []
var sitting_bench: Node2D


func _ready() -> void:
	if not dialogue_file.is_empty() and FileAccess.file_exists(dialogue_file):
		data = JSON.parse_string(FileAccess.get_file_as_string(dialogue_file))
	if audio == null:
		audio = AUDIO_SCRIPT.new()
		add_child(audio)
	_build_floor()
	_build_backdrop()
	world = Node2D.new()
	world.name = "Mundo"
	world.y_sort_enabled = true
	add_child(world)
	_build_borders()
	player = PLAYER_SCENE.instantiate()
	player.position = Vector2(120, SOUTH_WALK_Y + 10)
	# Choca con los vehículos (capa 2): no se los puede atravesar.
	player.collision_mask = 1 | 2
	world.add_child(player)
	camera = Camera2D.new()
	camera.position = Vector2(0, -72)
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = world_width
	camera.limit_bottom = world_height
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 7.0
	player.add_child(camera)
	_build_ui()
	if GameManager.trailer_mode:
		if is_instance_valid(ui_layer):
			ui_layer.hide()
	GameManager.caught.connect(_on_caught)
	build_level()
	camera.reset_smoothing()
	if not music_track.is_empty() and is_instance_valid(audio) and audio.has_method("play_music"):
		audio.play_music(music_track)


## Las subclases montan aquí props, NPCs, tráfico y estado inicial.
func build_level() -> void:
	pass


## Las subclases actualizan su lógica aquí (no corre durante diálogos ni pausa).
func level_process(_delta: float) -> void:
	pass


# --- Suelo y límites ------------------------------------------------------------

## Columnas (en tiles) donde se pinta un paso de cebra. Las subclases lo sobreescriben.
func crossing_columns() -> Array[int]:
	return []


func _build_floor() -> void:
	floor_layer = TileMapLayer.new()
	floor_layer.name = "Suelo"
	floor_layer.tile_set = TILESET
	add_child(floor_layer)
	var cols := world_width / TILE
	var rows := world_height / TILE
	var crossings := crossing_columns()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(stage_title)
	for y in rows:
		for x in cols:
			var atlas := Vector2i(3, 0)
			if y <= 6:
				atlas = Vector2i(3, 0) if (y < 6 or rng.randf() < 0.7) else Vector2i(4, 0)
			elif y == ROW_CURB:
				atlas = Vector2i(0, 1)
			elif y >= 8 and y <= 10:
				var is_cross := false
				for c in crossings:
					if x == c or x == c + 1:
						is_cross = true
				if is_cross:
					atlas = Vector2i(3, 2)
				elif y == 9:
					atlas = Vector2i(2, 2) if x % 2 == 0 else Vector2i(0, 2)
				else:
					atlas = Vector2i(1, 2) if rng.randf() < 0.06 else Vector2i(0, 2)
			elif y == 11:
				atlas = Vector2i(3, 0) if rng.randf() < 0.75 else Vector2i(4, 0)
			elif y == 12:
				atlas = Vector2i(4, 1) if _near_crossing(x, crossings) else Vector2i(2, 1)
			else:
				atlas = plaza_tile(x, y, rng)
			floor_layer.set_cell(Vector2i(x, y), 0, atlas)


## Ladera paceña (casitas de ladrillo e Illimani) detrás de los techos.
func _build_backdrop() -> void:
	var tex: Texture2D = load(CITY_PROPS % "fondo_ladera")
	if tex == null:
		return
	var back := Sprite2D.new()
	back.name = "Ladera"
	back.texture = tex
	back.centered = false
	back.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	back.region_enabled = true
	back.region_rect = Rect2(absi(hash(stage_title)) % 640, 0, world_width, 192)
	back.position = Vector2(0, 192 - tex.get_height())
	add_child(back)


func _near_crossing(x: int, crossings: Array[int]) -> bool:
	for c in crossings:
		if x >= c - 1 and x <= c + 2:
			return true
	return false


## Tile de la plaza sur (filas 13+). Las subclases pueden personalizarla.
func plaza_tile(_x: int, _y: int, rng: RandomNumberGenerator) -> Vector2i:
	return Vector2i(1, 1) if rng.randf() < 0.5 else Vector2i(2, 1)


func _build_borders() -> void:
	var borders := StaticBody2D.new()
	borders.name = "Bordes"
	add_child(borders)
	_wall(borders, Vector2(world_width / 2.0, 196.0 - 16.0), Vector2(world_width, 32))
	_wall(borders, Vector2(world_width / 2.0, world_height + 16.0), Vector2(world_width, 32))
	_wall(borders, Vector2(-16.0, world_height / 2.0), Vector2(32, world_height))
	_wall(borders, Vector2(world_width + 16.0, world_height / 2.0), Vector2(32, world_height))


func _wall(body: StaticBody2D, at: Vector2, size: Vector2) -> void:
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	shape.position = at
	body.add_child(shape)


## Pared invisible extra (por ejemplo, rejas de la plaza).
func add_blocker(at: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	_wall(body, at, size)
	add_child(body)


# --- Construcción de escena ------------------------------------------------------

func add_prop(scene_path: String, at: Vector2, node_name := "") -> Node2D:
	var prop: Node2D = load(scene_path).instantiate()
	if not node_name.is_empty():
		prop.name = node_name
	prop.position = at
	world.add_child(prop)
	return prop


func add_street_npc(id: String, title: String, sheet: String, at: Vector2) -> StreetNPC:
	var npc := StreetNPC.new()
	npc.character_id = id
	npc.display_name = title
	npc.texture_path = "res://assets/sprites/characters/%s_32x48.png" % sheet
	npc.position = at
	world.add_child(npc)
	return npc


## NPC ambiental con escena propia (Cebra, Anticuchera, Lustrabotas…). Se desactiva
## su interacción interna: el nivel decide qué pasa al pulsar E.
func add_scene_npc(scene_path: String, at: Vector2) -> CharacterBody2D:
	var npc: CharacterBody2D = load(scene_path).instantiate()
	npc.position = at
	world.add_child(npc)
	npc.set_process_unhandled_input(false)
	if "can_interact" in npc:
		npc.set("can_interact", false)
	return npc


## Prop de ciudad generado (assets/sprites/props/city). collision: base sólida en px
## (Vector2.ZERO = sin colisión, se puede atravesar).
func add_city_prop(sprite_name: String, at: Vector2, collision := Vector2(24, 8)) -> Node2D:
	var prop: StaticBody2D = PROP_SCRIPT.new()
	prop.name = sprite_name.to_pascal_case()
	prop.snap_to_grid = false
	var tex: Texture2D = load(CITY_PROPS % sprite_name)
	if sprite_name in ["quiosco_comida_abierto", "quiosco_comida_azul", "carrito_helados", "carrito_empanadas", "carrito_salchipapas"]:
		prop.set("hframes", 2)
	prop.texture = tex
	var frame_w: float = tex.get_width() / float(prop.get("hframes")) if prop.get("hframes") != null else tex.get_width()
	prop.footprint_tiles = Vector2i(maxi(1, int(frame_w / 32.0)), 2)
	if collision == Vector2.ZERO:
		prop.solid = false
	else:
		if sprite_name == "quiosco_comida_abierto":
			collision = Vector2(maxf(collision.x, 96.0), maxf(collision.y, 64.0))
		elif sprite_name == "quiosco_comida_azul":
			collision = Vector2(maxf(collision.x, 80.0), maxf(collision.y, 60.0))
		elif sprite_name in ["carrito_salchipapas", "carrito_helados", "carrito_empanadas"]:
			collision = Vector2(maxf(collision.x, 44.0), maxf(collision.y, 34.0))
		prop.collision_size = collision
	prop.position = at
	world.add_child(prop)
	return prop


## Fachada: ocupa su ancho completo sobre la acera norte (origen = centro de la base).
func add_facade(sprite_name: String, center_x: float) -> Node2D:
	var tex: Texture2D = load(CITY_PROPS % sprite_name)
	return add_city_prop(sprite_name, Vector2(center_x, 192), Vector2(tex.get_width(), 30))


## Banca donde Samuel puede sentarse (E).
func add_bench(at: Vector2) -> Node2D:
	var bench := add_prop("res://scenes/props/Banco.tscn", at)
	benches.append(bench)
	register(bench, "Sentarse en la banca", _sit_on.bind(bench), func(): return not player.sitting, 30.0)
	return bench


func _sit_on(bench: Node2D) -> void:
	sitting_bench = bench
	player.sit_at(bench.global_position + Vector2(randf_range(-8, 8), 1))
	hud.toast("Te sientas. Muévete para pararte.", UIKit.MUTED)
	on_sat_down()


## Gancho: Samuel se sentó en una banca.
func on_sat_down() -> void:
	pass


func add_vehicle(kind: String, lane_y: float, x: float, direction: int, alt_lane := NAN) -> TrafficVehicle:
	var v := TrafficVehicle.create(kind, direction)
	v.position = Vector2(x, lane_y)
	v.wrap_left_x = -200.0
	v.wrap_right_x = world_width + 200.0
	v.despawn_on_exit = true
	v.alt_lane_y = alt_lane
	world.add_child(v)
	v.hit_player.connect(_on_vehicle_hit)
	return v


## Tráfico continuo por carril. kinds: lista de tipos de TrafficVehicle.KINDS (se repiten
## para dar peso). gap: segundos entre vehículos (mín, máx). alt_y: carril para rebasar.
func add_traffic_lane(lane_y: float, direction: int, kinds: Array, gap := Vector2(1.6, 3.4), alt_y := NAN) -> void:
	var lane := {"y": lane_y, "dir": direction, "kinds": kinds, "gap": gap, "alt_y": alt_y, "timer": 0.0}
	traffic_lanes.append(lane)
	# Distribuir un número óptimo y espaciado de vehículos (4-5 por carril) sin saturar la CPU
	var slots := 5 if world_width > 1500.0 else 4
	var step := world_width / float(slots)
	for i in range(slots):
		var x := step * (float(i) + randf_range(0.2, 0.8))
		if x > 50.0 and x < world_width - 50.0:
			add_vehicle(kinds.pick_random(), lane_y, x if direction > 0 else (world_width - x), direction, alt_y)


func _tick_traffic(delta: float) -> void:
	var cam := get_viewport().get_camera_2d()
	var focus_x: float = cam.global_position.x if (GameManager.trailer_mode and is_instance_valid(cam)) else (player.position.x if is_instance_valid(player) else world_width * 0.5)
	for lane in traffic_lanes:
		lane["timer"] -= delta
		if lane["timer"] > 0.0:
			continue
		
		# Mantener densidad de vehículos por carril (mayor en modo tráiler para calles vivas)
		var max_lane_count: int = 9 if (GameManager.trailer_mode and world_width > 1500.0) else 5
		var lane_count := 0
		for v in TrafficVehicle.all_vehicles:
			if is_instance_valid(v) and absf(v.position.y - lane["y"]) < 14.0:
				lane_count += 1
		if lane_count >= max_lane_count:
			lane["timer"] = 0.8
			continue

		var spawn_x: float = -170.0 if lane["dir"] > 0 else world_width + 170.0
		if world_width > 1500.0:
			var cam_spawn := (focus_x - 460.0) if lane["dir"] > 0 else (focus_x + 460.0)
			if randf() < 0.65 and cam_spawn > 0.0 and cam_spawn < world_width:
				spawn_x = cam_spawn
			
		var free := true
		for v in TrafficVehicle.all_vehicles:
			if not is_instance_valid(v):
				continue
			if absf(v.position.y - lane["y"]) < 14.0 and absf(v.position.x - spawn_x) < 130.0:
				free = false
				break
		if free:
			add_vehicle(lane["kinds"].pick_random(), lane["y"], spawn_x, lane["dir"], lane["alt_y"])
			lane["timer"] = randf_range(lane["gap"].x, lane["gap"].y)
		else:
			lane["timer"] = 0.4


## Peatones de fondo: caminan de un extremo al otro por las aceras y la plaza.
func setup_walkers(lanes_y: Array[float], max_count := 10, prefill := 6) -> void:
	walker_lanes = lanes_y
	walker_max = 22 if (GameManager.trailer_mode and world_width > 1500.0) else max_count
	var cam := get_viewport().get_camera_2d()
	var focus_x: float = cam.global_position.x if (GameManager.trailer_mode and is_instance_valid(cam)) else (player.position.x if is_instance_valid(player) else world_width * 0.5)
	var fill_count: int = 14 if (GameManager.trailer_mode and world_width > 1500.0) else prefill
	for i in fill_count:
		var min_x := 80.0 if GameManager.trailer_mode else (maxf(80.0, focus_x - 500.0) if world_width > 1500.0 else 80.0)
		var max_x := (world_width - 80.0) if GameManager.trailer_mode else (minf(world_width - 80.0, focus_x + 500.0) if world_width > 1500.0 else (world_width - 80.0))
		_spawn_walker(randf_range(min_x, max_x))


func _spawn_walker(start_x := -1.0) -> void:
	_walker_serial += 1
	var sheet: String = WALKER_SHEETS[(_walker_serial * 7 + randi() % 3) % WALKER_SHEETS.size()]
	var y: float = walker_lanes.pick_random() + randf_range(-4.0, 4.0)
	var right := randf() < 0.5
	var x := start_x if start_x >= 0.0 else (-24.0 if right else world_width + 24.0)
	var w := add_street_npc("transeunte_fondo_%d" % _walker_serial, "Transeúnte", sheet, Vector2(x, y))
	# No choca con Samuel (capa 3) pero sí tapa la vista de los conos: cobertura entre la gente.
	w.collision_layer = 4
	w.collision_mask = 0
	w.walk_speed = randf_range(30.0, 46.0)
	w.set_meta("walker", true)
	w.go_to(Vector2(world_width + 40.0 if right else -40.0, y))
	w.arrived.connect(func(_p): if is_instance_valid(w) and w.get_meta("walker", false): _despawn_walker(w))
	walkers.append(w)


func _despawn_walker(w: StreetNPC) -> void:
	walkers.erase(w)
	w.queue_free()


func _tick_walkers(delta: float) -> void:
	if walker_lanes.is_empty():
		return
	_walker_timer -= delta
	if _walker_timer <= 0.0:
		_walker_timer = randf_range(0.9, 1.8) if GameManager.trailer_mode else randf_range(1.2, 2.6)
		if walkers.size() < walker_max:
			var cam := get_viewport().get_camera_2d()
			if GameManager.trailer_mode and is_instance_valid(cam) and randf() < 0.5:
				var min_x := maxf(80.0, cam.global_position.x - 380.0)
				var max_x := minf(world_width - 80.0, cam.global_position.x + 380.0)
				_spawn_walker(randf_range(min_x, max_x))
			else:
				_spawn_walker()
	# De vez en cuando alguien se detiene a mirar una vitrina
	for w in walkers:
		if is_instance_valid(w) and w.mode == StreetNPC.Mode.GOTO and randf() < delta * 0.05:
			w.set_meta("resume_to", w.target)
			w.hold(randf_range(1.0, 2.5))
			w.set_facing(CharacterNPC.Facing.UP if w.position.y < 260.0 else CharacterNPC.Facing.DOWN)
			get_tree().create_timer(2.6, false).timeout.connect(_resume_walker.bind(w.get_instance_id()))


func _resume_walker(id: int) -> void:
	var w := instance_from_id(id) as StreetNPC
	if w and w.is_inside_tree() and w.get_meta("walker", false) and w.mode == StreetNPC.Mode.IDLE:
		w.go_to(w.get_meta("resume_to", w.position))


func add_crosswalk(column: int) -> Crosswalk:
	var c := Crosswalk.new()
	c.position = Vector2((column + 1) * TILE, (ROAD_TOP + ROAD_BOTTOM) / 2.0)
	c.half_width = TILE
	c.half_height = (ROAD_BOTTOM - ROAD_TOP) / 2.0 + 6.0
	add_ground_overlay(c)
	crosswalks.append(c)
	return c


## Bahía de parada: el borde de la acera sur se vuelve asfalto entre x0 y x1 para que un
## minibús se estacione FUERA de los carriles (el tráfico pasa sin rebasar).
## Devuelve la y de la línea de ruedas dentro de la bahía.
func add_bus_bay(x0: float, x1: float) -> float:
	var c0 := int(x0 / TILE)
	var c1 := int(ceil(x1 / TILE))
	for x in range(c0, c1):
		floor_layer.set_cell(Vector2i(x, 11), 0, Vector2i(0, 2))
	var edge := BayEdge.new()
	edge.position = Vector2(c0 * TILE, ROAD_BOTTOM)
	edge.length = (c1 - c0) * TILE
	add_ground_overlay(edge)
	return ROAD_BOTTOM + 28.0


## Dibujo pegado al suelo (pintura vial, bordillos): va justo encima de los tiles y
## debajo de personajes y vehículos.
func add_ground_overlay(node: Node2D) -> void:
	add_child(node)
	move_child(node, floor_layer.get_index() + 1)


class BayEdge extends Node2D:
	var length := 128.0

	func _draw() -> void:
		# Bordillo del fondo de la bahía y marcas de "parada"
		draw_rect(Rect2(0, 31, length, 2), Color("8e8a84"))
		draw_rect(Rect2(0, 33, length, 1), Color("4a4644"))
		draw_rect(Rect2(-2, 0, 2, 33), Color("8e8a84"))
		draw_rect(Rect2(length, 0, 2, 33), Color("8e8a84"))
		for x in range(8, int(length) - 8, 28):
			draw_rect(Rect2(x, 14, 14, 2), Color(0.95, 0.85, 0.35, 0.8))


func on_any_crosswalk(point: Vector2) -> bool:
	for c in crosswalks:
		if c.covers(point):
			return true
	return false


func is_on_road(point: Vector2) -> bool:
	return point.y > ROAD_TOP + 4.0 and point.y < ROAD_BOTTOM + 6.0


## Un vehículo casi atropella a Samuel: lo empuja a la acera más cercana y tropieza.
## Fuera del paso de cebra, además, llama la atención (on_reckless_crossing).
func _on_vehicle_hit(_vehicle: TrafficVehicle) -> void:
	if finished or not is_instance_valid(player) or is_busy():
		return
	var on_cross := on_any_crosswalk(player.position)
	var mid := (LANE_EAST_Y + LANE_WEST_Y) / 2.0 - 14.0
	var safe_y := NORTH_WALK_Y + 6.0 if player.position.y < mid else SOUTH_WALK_Y + 4.0
	player.stumble(0.8)
	var push := create_tween()
	push.tween_property(player, "position:y", safe_y, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	audio.play("horn")
	hud.toast("¡Casi te atropellan! Pide paso a la Cebra.", UIKit.RED)
	if not on_cross:
		on_reckless_crossing()


## Las subclases suman la sospecha que corresponda al cruce imprudente.
func on_reckless_crossing() -> void:
	GameManager.add_suspicion(14.0)


# --- Interacciones -------------------------------------------------------------

## Registra algo con lo que se puede interactuar con E.
## label: texto del indicador ("Hablar con Torrico"). action: Callable sin argumentos.
## enabled: Callable que devuelve bool (opcional). radius en px desde los pies.
func register(node: Node2D, label: Variant, action: Callable, enabled: Callable = Callable(), radius := 36.0) -> void:
	interactables.append({"node": node, "label": label, "action": action, "enabled": enabled, "radius": radius})


func unregister(node: Node2D) -> void:
	for i in range(interactables.size() - 1, -1, -1):
		if interactables[i].get("node") == node:
			interactables.remove_at(i)


func _nearest_interactable() -> Dictionary:
	var best: Dictionary = {}
	var best_d := INF
	for entry in interactables:
		var raw_node: Variant = entry.get("node")
		if not is_instance_valid(raw_node):
			continue
		var node: Node2D = raw_node as Node2D
		if node == null or not node.visible:
			continue
		if entry["enabled"].is_valid() and not entry["enabled"].call():
			continue
		var d := player.global_position.distance_to(node.global_position)
		if d < entry["radius"] and d < best_d:
			best_d = d
			best = entry
	return best


func _interactable_label(entry: Dictionary) -> String:
	var label: Variant = entry["label"]
	if label is Callable:
		return label.call()
	return str(label)


func _update_indicators() -> void:
	for entry in interactables:
		var node = entry["node"]
		if is_instance_valid(node) and node is CharacterNPC and node.indicator:
			node.indicator.visible = entry == current_interactable


# --- Diálogos ------------------------------------------------------------------

## Abre una conversación del JSON (clave) o una lista de líneas. on_done se llama al final.
func say(content: Variant, on_done: Callable = Callable(), on_top: Variant = null) -> void:
	if GameManager.trailer_mode:
		if on_done.is_valid():
			on_done.call()
		return
	var lines: Array = data.get(content, []) if content is String else content
	_dialogue_callback = on_done
	if is_instance_valid(player):
		player.can_move = false
		player.velocity = Vector2.ZERO
	on_dialogue_started()
	world.process_mode = Node.PROCESS_MODE_DISABLED
	hud.set_prompt("")
	var place_on_top: bool = false
	if on_top is bool:
		place_on_top = on_top
	elif is_instance_valid(player) and world_height <= 600 and player.position.y > 540.0:
		place_on_top = true
	elif is_instance_valid(player) and world_height > 600 and player.position.y > (world_height - 110.0):
		place_on_top = true
	if is_instance_valid(dialogue):
		dialogue.set_on_top(place_on_top)
		dialogue.start(lines)


## Gancho: se llama al empezar un diálogo (para medir exposición, etc.).
func on_dialogue_started() -> void:
	pass


func _on_dialogue_finished() -> void:
	var cb := _dialogue_callback
	_dialogue_callback = Callable()
	_resume_world()
	if is_instance_valid(dialogue):
		dialogue.set_on_top(false)
	if cb.is_valid():
		cb.call()
	on_dialogue_finished()


## Gancho: se llama al terminar un diálogo.
func on_dialogue_finished() -> void:
	pass


func _resume_world() -> void:
	if paused or finished or _choice_open:
		return
	world.process_mode = Node.PROCESS_MODE_INHERIT
	if is_instance_valid(player) and not dialogue.active:
		player.can_move = true


func choose(prompt: String, options: Array[String], on_choice: Callable) -> void:
	_choice_open = true
	world.process_mode = Node.PROCESS_MODE_DISABLED
	player.can_move = false
	hud.set_prompt("")
	on_choice_opened()
	var menu := ChoiceMenu.open(ui, prompt, options)
	menu.chosen.connect(func(index: int):
		_choice_open = false
		_resume_world()
		on_choice_closed()
		if index >= 0 and not on_choice.is_null():
			on_choice.call(index))


## Gancho: se llama al abrir un menú de opciones.
func on_choice_opened() -> void:
	pass


## Gancho: se llama al cerrar un menú de opciones.
func on_choice_closed() -> void:
	pass


func is_busy() -> bool:
	return paused or finished or dialogue.active or _choice_open or _busy_overlays > 0


func is_in_cutscene() -> bool:
	return _busy_overlays > 0 or is_busy()


## Bloquea la lógica del nivel durante una pequeña cinemática.
func begin_cutscene() -> void:
	_busy_overlays += 1
	player.can_move = false
	player.velocity = Vector2.ZERO
	hud.set_prompt("")


func end_cutscene() -> void:
	_busy_overlays = maxi(0, _busy_overlays - 1)
	if _busy_overlays == 0:
		_resume_world()


func fade(to_alpha: float, seconds := 0.35) -> ColorRect:
	var shade := UIKit.rect(ui, Vector2.ZERO, Vector2(640, 360), Color(0.03, 0.04, 0.06, 1.0 - to_alpha))
	var tween := shade.create_tween()
	tween.tween_property(shade, "color:a", to_alpha, seconds)
	return shade


# --- UI ------------------------------------------------------------------------

func _build_ui() -> void:
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 5
	add_child(ui_layer)
	ui = Control.new()
	ui.theme = preload("res://assets/ui/game_theme.tres")
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(ui)
	hud = DayHUD.new()
	ui.add_child(hud)
	hud.set_title(stage_title)
	dialogue = DIALOGUE_SCRIPT.new()
	ui.add_child(dialogue)
	dialogue.finished.connect(_on_dialogue_finished)
	dialogue.line_changed.connect(func(_i): audio.play("blip"))
	dialogue.letters_revealed.connect(func(): audio.play("blip"))
	notebook = Notebook.new()
	ui.add_child(notebook)
	notebook.resume_requested.connect(toggle_pause)
	notebook.menu_requested.connect(func(): menu_requested.emit())
	notebook.sound_toggled.connect(func():
		GameManager.toggle_audio_mute()
		audio.enabled = not GameManager.audio_muted
		hud.toast("Sonido: " + ("DESACTIVADO" if GameManager.audio_muted else "ACTIVADO"), UIKit.INK)
	)
	objective_guide = OBJECTIVE_GUIDE_SCRIPT.new()
	objective_guide.player_ref = player
	objective_guide.dialogue_ref = dialogue
	objective_guide.day_level_ref = self
	ui.add_child(objective_guide)


func set_objective(text: String, guide_target: Variant = null, guide_label := "") -> void:
	hud.set_objective(text)
	notebook.objective_text = text
	if guide_target != null:
		set_guide(guide_target, guide_label if not guide_label.is_empty() else text)


func set_guide(target: Variant, label_text := "") -> void:
	if is_instance_valid(objective_guide):
		objective_guide.player_ref = player
		objective_guide.dialogue_ref = dialogue
		objective_guide.day_level_ref = self
		objective_guide.set_target(target, label_text)


func clear_guide() -> void:
	if is_instance_valid(objective_guide):
		objective_guide.clear_target()


func show_tutorial(title: String, text: String, seconds := 4.8) -> void:
	if is_instance_valid(hud):
		hud.show_tutorial(title, text, seconds)


func note(id: StringName, text: String, category := "pista", source := "", reliable := true, toast_label := "") -> void:
	if GameManager.has_note(id):
		return
	GameManager.add_note(id, text, category, source, reliable)
	var label_to_show := toast_label
	if label_to_show.is_empty():
		if text.length() <= 38:
			label_to_show = text
		else:
			var cut := text.substr(0, 36)
			var last_space := cut.rfind(" ")
			label_to_show = (cut.substr(0, last_space) if last_space > 15 else cut) + "…"
	hud.toast("Libreta: " + label_to_show, UIKit.GREEN)


func toggle_pause() -> void:
	if finished or caught_screen:
		return
	paused = not paused
	if paused:
		world.process_mode = Node.PROCESS_MODE_DISABLED
		player.can_move = false
		dialogue.visible = false
		dialogue.set_process(false)
		notebook.open()
	else:
		notebook.close()
		dialogue.visible = dialogue.active
		dialogue.set_process(true)
		if not dialogue.active and not _choice_open and _busy_overlays == 0:
			_resume_world()


# --- Bucle ---------------------------------------------------------------------

func _process(delta: float) -> void:
	if is_busy() or caught_screen:
		return
	_tick_traffic(delta)
	_tick_walkers(delta)
	if player.sitting:
		GameManager.add_suspicion(-4.0 * delta)
	current_interactable = _nearest_interactable()
	_update_indicators()
	hud.set_prompt("E · " + _interactable_label(current_interactable) if not current_interactable.is_empty() else "")
	level_process(delta)


func _unhandled_input(event: InputEvent) -> void:
	if (event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE)) and not finished and caught_screen == null and not _choice_open:
		if is_instance_valid(ui.get_node_or_null("SettingsModal")):
			return
		get_viewport().set_input_as_handled()
		toggle_pause()
		return
	if is_busy() or caught_screen:
		return
	if event.is_action_pressed("interact"):
		var entry := _nearest_interactable()
		if not entry.is_empty():
			get_viewport().set_input_as_handled()
			entry["action"].call()
	elif event.is_action_pressed("action_secondary"):
		if on_secondary_action():
			get_viewport().set_input_as_handled()


## X / Espacio. Devuelve true si se usó.
func on_secondary_action() -> bool:
	return false


# --- Fallo y reintento -----------------------------------------------------------

func fail(reason: String) -> void:
	if finished or caught_screen:
		return
	_show_caught(reason)


func _on_caught() -> void:
	fail(caught_reason())


## Texto cuando la sospecha llega a 100. Las subclases lo personalizan.
func caught_reason() -> String:
	return "Te miraron demasiado. Se cayó la fachada."


## Título y sonido de la pantalla de fallo. Las subclases pueden cambiarlos (Sábado).
func caught_title() -> String:
	return "FACHADA DESCUBIERTA"


func caught_sound() -> String:
	return "whistle"


func _show_caught(reason: String) -> void:
	world.process_mode = Node.PROCESS_MODE_DISABLED
	player.can_move = false
	dialogue.hide()
	hud.set_prompt("")
	audio.play(caught_sound())
	caught_screen = Control.new()
	caught_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	caught_screen.mouse_filter = Control.MOUSE_FILTER_STOP
	ui.add_child(caught_screen)
	UIKit.rect(caught_screen, Vector2.ZERO, Vector2(640, 360), Color(0.04, 0.05, 0.07, 0.94))
	UIKit.label(caught_screen, caught_title(), Vector2(62, 85), Vector2(550, 45), 32, Color("d7a582"))
	var r := UIKit.label(caught_screen, reason, Vector2(62, 140), Vector2(520, 60), 16)
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.set_deferred("size", Vector2(520, 60))
	UIKit.label(caught_screen, "Reintentas desde el inicio de este tramo. Tu libreta y tu dinero vuelven a como estaban.", Vector2(62, 206), Vector2(520, 40), 16, UIKit.MUTED).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UIKit.button(caught_screen, "Reintentar", Vector2(62, 268), Vector2(200, 38), func(): retry_requested.emit()).grab_focus()
	UIKit.button(caught_screen, "Menú principal", Vector2(276, 268), Vector2(200, 38), func(): menu_requested.emit())


## Cierra el tramo con un fundido y avisa a Main.
func complete_stage() -> void:
	if GameManager.trailer_mode:
		return
	if finished:
		return
	finished = true
	world.process_mode = Node.PROCESS_MODE_DISABLED
	player.can_move = false
	hud.set_prompt("")
	var shade := fade(1.0, 0.45)
	await shade.create_tween().tween_interval(0.5).finished
	stage_completed.emit()
