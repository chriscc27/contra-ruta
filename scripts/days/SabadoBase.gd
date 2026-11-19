class_name SabadoBase
extends DayLevel
## SÁBADO · "El Golpe en Pura Pura" — base reutilizable del sigilo nocturno.
##
## Cada tramo del Sábado (Patio, Despacho, Galpón+Bóveda) hereda de esta clase. Sigue siendo
## un DayLevel normal: mismas señales (stage_completed, retry_requested, menu_requested),
## `var audio` (Main lo asigna antes de add_child), `player`, `hud`, `say()`, `choose()`,
## `register()`, `note()`, `set_objective()`, `complete_stage()`, `fail()`.
## Tráfico, peatones y bancas de DayLevel simplemente no se usan de noche.
##
## ── 1. MAPA POR REJILLA ────────────────────────────────────────────────────────────────
## Sobrescribe `map_rows()` y devuelve una fila de texto por fila de tiles (32 px).
## world_width/height salen de la rejilla (filas más cortas se rellenan con vacío).
##     func map_rows() -> PackedStringArray:
##         return PackedStringArray([
##             "^^^^^^^^^^",      # cielo (deja ver el telón nocturno)
##             "BBBBBBBBBB",      # muro de ladrillo (2 filas: remate + cara)
##             "BBBBBBBBBB",
##             ".@..-----.",      # grava, inicio de Samuel (@), rieles
##         ])
## Leyenda por defecto (DEFAULT_LEGEND; tileset tiles_purapura.png, (col, fila)):
##   Suelo exterior: `.` grava · `,` tierra · `_` losa de hormigón · `=` franja de seguridad
##     · `a` asfalto · `-` riel horizontal · `|` riel vertical · `t` tope de riel
##     · `"` pasto seco · `~` charco · `+` rejilla de desagüe
##   Interior: `p` parquet · `r` alfombra vino · `k` alfombra con borde dorado
##     · `g` hormigón de galpón · `y` línea amarilla · `m` plancha de bóveda · `n` pasarela
##   Extras: `z` paso pintado · `o` tapa de registro · `e` aceite · `s` durmientes
##     · `q` adoquín · `b` bordillo · `v` acera
##   MUROS (colisión + tapan la vista): `B` ladrillo · `O` revoque de oficina · `C` chapa
##     · `V` acero de bóveda · `W` ventana con reja · `R` remate suelto · ` `/`#` vacío negro
##     · `^` cielo (sin tile: se ve el telón)
##   `D` vano de puerta (se camina) · `@` punto de inicio de Samuel (sobre grava)
## Muros en 3/4: si una celda de muro tiene OTRO muro debajo se pinta el remate (tapa
## oscura); la última fila muestra la cara (ladrillo, chapa…). Un muro "grueso" de 2-3 filas
## se ve con techo y cara automáticamente. Las colisiones se fusionan en rectángulos.
## Para personalizar: `map_legend()` → `var l := super.map_legend(); l["K"] = {...}; return l`.
## Entrada de leyenda: {"tile": Vector2i | [Vector2i, ...] (variantes; la 1.ª sale más),
##   "wall": bool, "cap": bool (remate automático, true por defecto), "sky": bool,
##   "marker": "nombre"}. Las posiciones de cada marker quedan en `markers["nombre"]`
##   (centro de la celda) y `marker("nombre")` devuelve la primera.
## Helpers: `cell_center(Vector2i)`, `cell_base(Vector2i)` (centro del borde inferior,
##   para props), `world_to_cell(Vector2)`, `find_path(a, b)` (A* por la rejilla).
## Variables: `interior` (true = sin telón, vacío negro), `fog_enabled`, `night_color`
##   (CanvasModulate, por defecto #2b3448), `backdrop_path`. Ponlas en `_init()`.
##
## ── 2. CONSTRUCCIÓN (llamar dentro de build_level()) ────────────────────────────────────
## add_night_prop(nombre, pos, colision := Vector2(24, 8)) -> Node2D
##     PNG de assets/sprites/props/purapura/<nombre>.png con origen en el centro del borde
##     inferior; si aún no existe, rectángulo de respaldo con el nombre. colision = base
##     sólida en px (Vector2.ZERO = decorativo). Los props sólidos tapan la vista.
## add_lamp(pos, radio := 110, color := ámbar, energia := 1.1, sector := "") -> PointLight2D
##     Charco de luz. Dentro de su núcleo te ven desde lejos (LIT_RANGE). Se apaga con su sector.
## add_streetlamp(pos, sector := "") -> PointLight2D   (luminaria + lámpara + brillo)
## add_guard(id, ruta: Array[Vector2], esperas := [3.0], miradas := []) -> NightGuard
##     Patrulla por puntos (camina por la rejilla con A*). 1 punto = guardia fijo que barre.
##     miradas: dirección a la que mira en cada parada (Vector2.ZERO = la de llegada).
## add_searchlight(pos, sector := "", dir := Vector2.DOWN, barrido_grados := 60,
##     alcance := 160, periodo := 6.0, con_torre := true) -> Searchlight
## add_fuse_box(pos, sector) -> FuseBox      (E: alicate = corte silencioso; sin alicate 3 s)
## set_sector_power(sector, encendido) · sector_powered(sector) -> bool
## add_alarm_wire(a, b) -> AlarmWire         (invisible salvo con linterna o muy de cerca)
## add_guard_dog(pos, con_cama := true) -> GuardDog
## add_pickup(icono, pos, texto, accion: Callable) -> Node2D
##     Recogible flotante (assets/sprites/items/<icono>.png). texto = indicador ("Tomar la
##     Carpeta Roja"). accion se llama al recogerlo (el nodo desaparece solo).
## add_door(pos, cerrada := "puerta_interior", abierta := "puerta_interior_abierta",
##     colision := Vector2(32, 12)) -> NightDoor   (door.open() / door.is_open)
## add_exit(pos, texto, requisitos := [], al_salir := complete_stage) -> Node2D
##     Salida del tramo con requisitos: [[chequeo, "lo que falta"], ...]. chequeo puede ser
##     clave de inventario ("has_fraud_folder"), "note:<id>", "plan:<id>" o Callable -> bool.
##     Si falta algo, Samuel lo recuerda y no sale.
## missing_requirements(reqs) -> Array[String] · remind_missing(faltantes)
## open_safe_dial(clave := GameManager.vault_code, al_resolver, al_cancelar) -> SafeDial
##     Pausa el mundo mientras Samuel gira los tambores.
## emit_noise(pos, radio, segundos, fuente := null, anillo := true)
##     Ruido genérico: guardias (y el perro) dentro del radio van a investigar.
##
## ── 3. JUGADOR ────────────────────────────────────────────────────────────────────────
## X/Espacio: linterna (toggle_flashlight / set_flashlight). Apagada te ven a ≤65 px dentro
## de su cono; encendida +80% (117 px) o +25% (81 px) con has_tactical_flashlight; revela
## cables. Q/C: señuelo (despertador, ~140 px hacia donde miras, suena 8 s) o CARNE si hay
## un perro activo a ≤170 px. Shift: correr hace ruido. detection_range() da el alcance.
##
## ── 4. GANCHOS (sobrescribir si hace falta) ────────────────────────────────────────────
## caught_reason() · night_status() -> String (texto extra en la línea de estado)
## on_guard_alert(guard, nivel) · on_dog_bark(dog) · on_wire_tripped(wire)
## on_sector_power(sector, encendido) · level_process(delta) (como en DayLevel)

signal noise_emitted(at: Vector2, radius: float)

const TILESET_PATH := "res://assets/sprites/environments/tiles_purapura.png"
const PROPS_DIR := "res://assets/sprites/props/purapura/%s.png"
const NIGHT_PLAYER_SHEET := "res://assets/sprites/characters/samuel_noche_32x48.png"
const BACKDROP_NIGHT := "res://assets/sprites/props/purapura/fondo_noche_illimani.png"
const ATLAS_COLS := 8
const ATLAS_ROWS := 5

## Alcance (px) al que te detecta un guardia dentro de su cono, a oscuras.
const DARK_RANGE := 65.0
## Multiplicadores con la linterna encendida (normal / táctica).
const FLASHLIGHT_FACTOR := 1.8
const TACTICAL_FACTOR := 1.25
## Alcance si estás bajo una lámpara encendida (te ven desde lejos).
const LIT_RANGE := 120.0
## Cerca de un guardia (casi tocándolo) te nota aunque no mire hacia ti.
const TOUCH_RANGE := 22.0
const FLASHLIGHT_REACH := 150.0
const FLASHLIGHT_HALF_ANGLE := 0.42
const SEARCHLIGHT_RATE := 32.0
const SUSPICION_DECAY := 3.0
const SPRINT_NOISE_RADIUS := 130.0
const DECOY_DISTANCE := 140.0
const DECOY_NOISE_RADIUS := 240.0
const DECOY_SECONDS := 8.0
const MEAT_RANGE := 170.0
const DOG_BARK_SUSPICION := 30.0
const DOG_BARK_NOISE := 320.0
const WIRE_NOISE := 300.0

const DEFAULT_LEGEND := {
	".": {"tile": [Vector2i(0, 0), Vector2i(1, 0)]},
	",": {"tile": [Vector2i(2, 0), Vector2i(3, 0)]},
	"_": {"tile": [Vector2i(4, 0), Vector2i(5, 0)]},
	"=": {"tile": Vector2i(6, 0)},
	"a": {"tile": Vector2i(7, 0)},
	"-": {"tile": [Vector2i(0, 1), Vector2i(1, 1)]},
	"|": {"tile": Vector2i(2, 1)},
	"t": {"tile": Vector2i(3, 1)},
	"\"": {"tile": [Vector2i(4, 1), Vector2i(5, 1)]},
	"~": {"tile": Vector2i(6, 1)},
	"+": {"tile": Vector2i(7, 1)},
	"p": {"tile": [Vector2i(0, 2), Vector2i(1, 2)]},
	"r": {"tile": Vector2i(2, 2)},
	"k": {"tile": Vector2i(3, 2)},
	"g": {"tile": Vector2i(4, 2)},
	"y": {"tile": Vector2i(5, 2)},
	"m": {"tile": Vector2i(6, 2)},
	"n": {"tile": Vector2i(7, 2)},
	"B": {"tile": Vector2i(0, 3), "wall": true},
	"O": {"tile": Vector2i(1, 3), "wall": true},
	"C": {"tile": Vector2i(2, 3), "wall": true},
	"R": {"tile": Vector2i(3, 3), "wall": true, "cap": false},
	"V": {"tile": Vector2i(4, 3), "wall": true},
	"D": {"tile": Vector2i(5, 3)},
	"W": {"tile": Vector2i(6, 3), "wall": true},
	" ": {"tile": Vector2i(7, 3), "wall": true, "cap": false},
	"#": {"tile": Vector2i(7, 3), "wall": true, "cap": false},
	"z": {"tile": Vector2i(0, 4)},
	"o": {"tile": Vector2i(1, 4)},
	"e": {"tile": Vector2i(2, 4)},
	"s": {"tile": Vector2i(3, 4)},
	"q": {"tile": [Vector2i(4, 4), Vector2i(5, 4)]},
	"b": {"tile": Vector2i(6, 4)},
	"v": {"tile": Vector2i(7, 4)},
	"^": {"sky": true, "wall": true, "cap": false},
	"@": {"tile": [Vector2i(0, 0), Vector2i(1, 0)], "marker": "spawn"},
}
const CAP_TILE := Vector2i(3, 3)

## Tamaños del contrato de assets (para que el respaldo ocupe lo mismo que el PNG final).
const PROP_SIZES := {
	"vagon_carga": Vector2i(160, 88), "vagon_plataforma": Vector2i(160, 72), "vagon_tolva": Vector2i(128, 88),
	"cajas_madera": Vector2i(64, 56), "caja_madera": Vector2i(32, 36), "pallet_bultos": Vector2i(64, 48),
	"contenedor": Vector2i(128, 80), "bidones": Vector2i(48, 44), "torre_reflector": Vector2i(48, 120),
	"caja_fusibles": Vector2i(32, 56), "caja_fusibles_off": Vector2i(32, 56), "cerca_malla": Vector2i(64, 64),
	"porton_reja": Vector2i(192, 88), "porton_reja_abierto": Vector2i(192, 88), "galpon_fachada": Vector2i(384, 176),
	"oficinas_fachada": Vector2i(256, 160), "caseta_guardia": Vector2i(64, 88), "luminaria": Vector2i(16, 88),
	"transformador": Vector2i(48, 72), "transformador_roto": Vector2i(48, 72), "escritorio_valdivia": Vector2i(96, 60),
	"archivador": Vector2i(32, 60), "estante_cajas": Vector2i(64, 80), "estante_alto": Vector2i(64, 96),
	"sillon": Vector2i(48, 52), "planta": Vector2i(24, 44), "cuadro_valdivia": Vector2i(32, 36),
	"mesa_guardia": Vector2i(64, 48), "silla": Vector2i(20, 32), "cama_perro": Vector2i(40, 20),
	"puerta_interior": Vector2i(64, 64), "puerta_interior_abierta": Vector2i(64, 64), "puerta_boveda": Vector2i(64, 88),
	"puerta_boveda_abierta": Vector2i(64, 88), "casilleros_boveda": Vector2i(96, 72), "caja_escrituras_prop": Vector2i(32, 28),
}

## Color de la noche (CanvasModulate). Se fija en _init() de la subclase si hace falta.
@export var night_color := Color("2b3448")
## Interior: sin telón ni neblina por defecto.
@export var interior := false
@export var fog_enabled := true
var backdrop_path := BACKDROP_NIGHT

var grid: PackedStringArray = PackedStringArray()
var legend: Dictionary = {}
var grid_size := Vector2i.ZERO
var markers: Dictionary = {}
var astar: AStarGrid2D
var walls_body: StaticBody2D
var canvas_modulate: CanvasModulate
var guards: Array[NightGuard] = []
var dogs: Array[GuardDog] = []
var searchlights: Array[Searchlight] = []
var fuse_boxes: Array[FuseBox] = []
var alarm_wires: Array[AlarmWire] = []
var lamps: Array[PointLight2D] = []
## sector → encendido (bool).
var sectors: Dictionary = {}
var flashlight_on := false
var flashlight: PointLight2D
var player_glow: PointLight2D
## Dirección en la que mira Samuel (8 direcciones; la usan linterna y señuelos).
var aim := Vector2.DOWN
var forcing_box: FuseBox
var inventory_panel: NightInventory
var _wall_cells: Dictionary = {}
var _sky_bottom := 0
var _prev_player_pos := Vector2.ZERO
var _sprint_noise_timer := 0.0
var _forcing_origin := Vector2.ZERO
var _buzz_timer := 0.0
var _searchlight_exposure := 0.0
var _searchlight_call_cd := 0.0
var _alert_sound_cd := 0.0
var _warned_seen := false
var _status_vis := ""


func _init() -> void:
	music_track = "res://assets/audio/music/Sombras en Linares.mp3"


# --- API de rejilla (sobrescribir) --------------------------------------------------

## Filas ASCII del mapa. Las subclases DEBEN sobrescribirlo.
func map_rows() -> PackedStringArray:
	return PackedStringArray([
		"^^^^^^^^^^^^^^^^^^^^",
		"BBBBBBBBBBBBBBBBBBBB",
		"BBBBBBBBBBBBBBBBBBBB",
		"....................",
		"..@.................",
		"....................",
		"--------------------",
		"....................",
		"BBBBBBBBBBBBBBBBBBBB",
	])


## Leyenda carácter → tile. Por defecto, DEFAULT_LEGEND.
func map_legend() -> Dictionary:
	return DEFAULT_LEGEND.duplicate(true)


## Texto extra para la línea de estado (gancho).
func night_status() -> String:
	return ""


func on_guard_alert(_guard: NightGuard, _level: int) -> void:
	pass


func on_dog_bark(_dog: GuardDog) -> void:
	pass


func on_wire_tripped(_wire: AlarmWire) -> void:
	pass


func on_sector_power(_sector: String, _on: bool) -> void:
	pass


func caught_reason() -> String:
	return "Los guardias privados de Valdivia te retuvieron y llamaron a la policía. Una patrulla te lleva a declarar: esta noche no hay golpe."


func caught_title() -> String:
	return "¡TE ATRAPARON!"


func caught_sound() -> String:
	return "siren"


# --- Rejilla → suelo, muros y colisiones -----------------------------------------------

func cell_center(cell: Vector2i) -> Vector2:
	return Vector2(cell.x * TILE + TILE / 2.0, cell.y * TILE + TILE / 2.0)


## Centro del borde inferior de la celda (origen de props y personajes).
func cell_base(cell: Vector2i) -> Vector2:
	return Vector2(cell.x * TILE + TILE / 2.0, (cell.y + 1) * TILE - 2.0)


func world_to_cell(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / TILE), floori(p.y / TILE))


func is_wall_cell(cell: Vector2i) -> bool:
	if cell.x < 0 or cell.y < 0 or cell.x >= grid_size.x or cell.y >= grid_size.y:
		return true
	return _wall_cells.has(cell)


## Primera posición de un marker de la rejilla (o Vector2.ZERO).
func marker(marker_name: String, index := 0) -> Vector2:
	var list: Array = markers.get(marker_name, [])
	return list[index] if index < list.size() else Vector2.ZERO


func _char_at(x: int, y: int) -> String:
	var row := grid[y]
	return row[x] if x < row.length() else " "


func _entry(ch: String) -> Dictionary:
	return legend.get(ch, legend.get(" ", {"tile": Vector2i(7, 3), "wall": true}))


func _build_floor() -> void:
	grid = map_rows()
	legend = map_legend()
	var cols := 1
	for row in grid:
		cols = maxi(cols, row.length())
	grid_size = Vector2i(cols, maxi(1, grid.size()))
	world_width = grid_size.x * TILE
	world_height = grid_size.y * TILE
	# Fondo de cielo nocturno detrás de todo (lo que no tiene tile).
	var bg := ColorRect.new()
	bg.name = "Cielo"
	bg.color = Color("0b1020") if not interior else Color("030405")
	bg.size = Vector2(world_width, world_height)
	bg.material = NightFX.unshaded()
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	floor_layer = TileMapLayer.new()
	floor_layer.name = "Suelo"
	floor_layer.tile_set = _make_tileset()
	add_child(floor_layer)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(stage_title + str(grid_size))
	markers.clear()
	_wall_cells.clear()
	_sky_bottom = 0
	for y in grid_size.y:
		for x in cols:
			var ch := _char_at(x, y)
			var e := _entry(ch)
			var cell := Vector2i(x, y)
			if e.get("wall", false):
				_wall_cells[cell] = true
			if e.has("marker"):
				var list: Array = markers.get(e["marker"], [])
				list.append(cell_center(cell) + Vector2(0, 6))
				markers[e["marker"]] = list
			if e.get("sky", false):
				_sky_bottom = maxi(_sky_bottom, (y + 1) * TILE)
				continue
			var atlas := _pick_tile(e, rng)
			if ch == "@" and interior:
				# En interiores no pintar balasto de piedra exterior: heredar suelo continuo de baldosa/parquet
				atlas = Vector2i(4, 2)
			if e.get("wall", false) and e.get("cap", true) and y + 1 < grid_size.y:
				var below := _entry(_char_at(x, y + 1))
				if below.get("wall", false) and not below.get("sky", false):
					atlas = CAP_TILE
			floor_layer.set_cell(cell, 0, atlas)


func _pick_tile(e: Dictionary, rng: RandomNumberGenerator) -> Vector2i:
	var t: Variant = e.get("tile", Vector2i(7, 3))
	if t is Array:
		var arr: Array = t
		if arr.size() == 1 or rng.randf() < 0.62:
			return arr[0]
		return arr[1 + rng.randi() % (arr.size() - 1)]
	return t


func _make_tileset() -> TileSet:
	var tex := NightFX.load_texture(TILESET_PATH)
	if tex == null or tex.get_width() < ATLAS_COLS * TILE or tex.get_height() < ATLAS_ROWS * TILE:
		tex = ImageTexture.create_from_image(_fallback_tileset_image())
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TILE, TILE)
	var src := TileSetAtlasSource.new()
	src.texture = tex
	src.texture_region_size = Vector2i(TILE, TILE)
	for y in ATLAS_ROWS:
		for x in ATLAS_COLS:
			src.create_tile(Vector2i(x, y))
	ts.add_source(src, 0)
	return ts


## Telón nocturno (solo exterior): ladera e Illimani detrás de las filas de cielo `^`.
func _build_backdrop() -> void:
	if interior or _sky_bottom <= 0:
		return
	var tex := NightFX.load_texture(backdrop_path)
	var back: Node2D
	if tex != null:
		var s := Sprite2D.new()
		s.texture = tex
		s.centered = false
		s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		s.region_enabled = true
		s.region_rect = Rect2(0, 0, world_width, tex.get_height())
		s.position = Vector2(0, _sky_bottom - tex.get_height())
		back = s
	else:
		var f := SkyFallback.new()
		f.width = world_width
		f.height = _sky_bottom
		back = f
	back.name = "TelonNoche"
	back.material = NightFX.unshaded()
	add_child(back)
	move_child(back, floor_layer.get_index())


## Muros de la rejilla (rectángulos fusionados) + bordes del mapa + A* para patrullas.
func _build_borders() -> void:
	walls_body = StaticBody2D.new()
	walls_body.name = "Muros"
	walls_body.collision_layer = 1 | NightFX.OCCLUDER_LAYER
	add_child(walls_body)
	for r in merged_wall_rects():
		_wall(walls_body, Vector2(r.position * TILE) + Vector2(r.size * TILE) / 2.0, Vector2(r.size * TILE))
	var w := float(world_width)
	var h := float(world_height)
	_wall(walls_body, Vector2(w / 2.0, -16.0), Vector2(w + 64.0, 32))
	_wall(walls_body, Vector2(w / 2.0, h + 16.0), Vector2(w + 64.0, 32))
	_wall(walls_body, Vector2(-16.0, h / 2.0), Vector2(32, h))
	_wall(walls_body, Vector2(w + 16.0, h / 2.0), Vector2(32, h))
	astar = AStarGrid2D.new()
	astar.region = Rect2i(Vector2i.ZERO, grid_size)
	astar.cell_size = Vector2(TILE, TILE)
	astar.offset = Vector2(TILE / 2.0, TILE / 2.0)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	astar.update()
	for cell in _wall_cells:
		astar.set_point_solid(cell)


## Rectángulos (en celdas) que cubren todos los muros: tramos por fila fusionados con la
## fila siguiente cuando coinciden. Un mapa de 80×40 queda en unas pocas decenas de shapes.
func merged_wall_rects() -> Array[Rect2i]:
	var rects: Array[Rect2i] = []
	var open: Dictionary = {}
	for y in grid_size.y:
		var next_open: Dictionary = {}
		var x := 0
		while x < grid_size.x:
			if not _wall_cells.has(Vector2i(x, y)):
				x += 1
				continue
			var start := x
			while x < grid_size.x and _wall_cells.has(Vector2i(x, y)):
				x += 1
			var key := Vector2i(start, x)
			if open.has(key):
				var idx: int = open[key]
				var r := rects[idx]
				r.size.y += 1
				rects[idx] = r
				next_open[key] = idx
			else:
				rects.append(Rect2i(start, y, x - start, 1))
				next_open[key] = rects.size() - 1
		open = next_open
	return rects


## Camino por la rejilla (centros de celda) evitando muros y props sólidos.
func find_path(from: Vector2, to: Vector2) -> PackedVector2Array:
	if astar == null:
		return PackedVector2Array([to])
	var a := _nearest_open(world_to_cell(from))
	var b := _nearest_open(world_to_cell(to))
	var cells := astar.get_id_path(a, b)
	if cells.is_empty():
		return PackedVector2Array([to])
	var pts := PackedVector2Array()
	for c in cells:
		pts.append(cell_center(c))
	if not astar.is_point_solid(world_to_cell(to)) and astar.is_in_boundsv(world_to_cell(to)):
		pts[pts.size() - 1] = to
	# Recorta esquinas: salta puntos mientras la recta esté libre.
	var out := PackedVector2Array()
	var cur := from
	var i := 0
	while i < pts.size():
		var j := pts.size() - 1
		while j > i and not _grid_clear(cur, pts[j]):
			j -= 1
		out.append(pts[j])
		cur = pts[j]
		i = j + 1
	return out


func _grid_clear(a: Vector2, b: Vector2) -> bool:
	var d := a.distance_to(b)
	if d < 1.0:
		return true
	var n := int(d / 6.0) + 1
	var side := (b - a).normalized().orthogonal() * 7.0
	for k in n + 1:
		var p := a.lerp(b, float(k) / n)
		for off in [Vector2.ZERO, side, -side]:
			var c := world_to_cell(p + off)
			if not astar.is_in_boundsv(c) or astar.is_point_solid(c):
				return false
	return true


func _nearest_open(cell: Vector2i) -> Vector2i:
	cell = Vector2i(clampi(cell.x, 0, grid_size.x - 1), clampi(cell.y, 0, grid_size.y - 1))
	if not astar.is_point_solid(cell):
		return cell
	for r in range(1, 6):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var c := cell + Vector2i(dx, dy)
				if astar.is_in_boundsv(c) and not astar.is_point_solid(c):
					return c
	return cell


func _mark_solid(rect: Rect2) -> void:
	if astar == null:
		return
	var grown := rect.grow(4.0)
	for y in range(floori(grown.position.y / TILE), floori(grown.end.y / TILE) + 1):
		for x in range(floori(grown.position.x / TILE), floori(grown.end.x / TILE) + 1):
			var c := Vector2i(x, y)
			if astar.is_in_boundsv(c) and grown.has_point(cell_center(c)):
				astar.set_point_solid(c)


# --- Noche: ambiente, jugador y HUD ------------------------------------------------------

## DayLevel llama a _build_ui() después de crear jugador y cámara y antes de build_level():
## aquí se monta todo lo nocturno para que las subclases ya lo tengan disponible.
func _build_ui() -> void:
	super._build_ui()
	_setup_night()


func _setup_night() -> void:
	canvas_modulate = CanvasModulate.new()
	canvas_modulate.name = "Noche"
	canvas_modulate.color = night_color
	add_child(canvas_modulate)
	var night_sheet := NightFX.load_texture(NIGHT_PLAYER_SHEET)
	if night_sheet != null:
		player.sprite.texture = night_sheet
	player_glow = NightFX.make_point_light(46.0, Color("aebde6"), 0.55)
	player_glow.position = Vector2(0, -16)
	player.add_child(player_glow)
	flashlight = NightFX.make_cone_light(FLASHLIGHT_REACH, FLASHLIGHT_HALF_ANGLE, Color("fff0c4"), 1.7)
	flashlight.position = Vector2(0, -8)
	flashlight.enabled = false
	player.add_child(flashlight)
	camera.position = Vector2(0, -20)
	if markers.has("spawn"):
		player.position = marker("spawn")
	if fog_enabled and not interior:
		_add_fog()
	# Inventario nocturno en el primer renglón de medidores del HUD.
	hud.meters["_inventario"] = {}
	inventory_panel = NightInventory.new()
	inventory_panel.level = self
	hud.add_child(inventory_panel)
	_prev_player_pos = player.position


func _add_fog() -> void:
	var fog := CPUParticles2D.new()
	fog.name = "Neblina"
	fog.texture = NightFX.radial_texture(64)
	fog.amount = clampi(int(world_width * world_height / 16000.0), 20, 120)
	fog.lifetime = 18.0
	fog.preprocess = 18.0
	fog.position = Vector2(world_width / 2.0, world_height / 2.0)
	fog.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	fog.emission_rect_extents = Vector2(world_width / 2.0 + 60.0, world_height / 2.0)
	fog.direction = Vector2(1, 0)
	fog.spread = 25.0
	fog.gravity = Vector2.ZERO
	fog.initial_velocity_min = 3.0
	fog.initial_velocity_max = 8.0
	fog.scale_amount_min = 1.8
	fog.scale_amount_max = 3.4
	var ramp := Gradient.new()
	ramp.colors = PackedColorArray([Color(0.62, 0.7, 0.85, 0.0), Color(0.62, 0.7, 0.85, 0.075), Color(0.62, 0.7, 0.85, 0.0)])
	ramp.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	fog.color_ramp = ramp
	fog.material = NightFX.unshaded()
	fog.z_index = 10
	add_child(fog)


func toggle_flashlight() -> void:
	set_flashlight(not flashlight_on)


func set_flashlight(on: bool) -> void:
	flashlight_on = on
	flashlight.enabled = on
	audio.play("flashlight")
	if inventory_panel:
		inventory_panel.refresh()


## X / Espacio = linterna.
func on_secondary_action() -> bool:
	toggle_flashlight()
	return true


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("tool_focus_or_decoy") and not is_busy() and caught_screen == null:
		get_viewport().set_input_as_handled()
		use_tool()
		return
	if (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_T) and not is_busy() and caught_screen == null:
		get_viewport().set_input_as_handled()
		drink_thermos()
		return
	super._unhandled_input(event)


## Alcance con el que un guardia te detecta ahora mismo (dentro de su cono).
func detection_range() -> float:
	var r := DARK_RANGE
	if flashlight_on:
		r *= TACTICAL_FACTOR if GameManager.has_item("has_tactical_flashlight") else FLASHLIGHT_FACTOR
	if player_is_lit():
		r = maxf(r, LIT_RANGE)
	return r


## ¿Samuel está dentro del núcleo de una lámpara encendida?
func player_is_lit() -> bool:
	for l in lamps:
		var rad: float = float(l.get_meta("radius")) if l.has_meta("radius") else 100.0
		if l.enabled and l.global_position.distance_to(player.global_position) < rad * 0.55:
			return true
	return false


# --- Bucle nocturno --------------------------------------------------------------------

func _process(delta: float) -> void:
	super._process(delta)
	if is_busy() or caught_screen:
		return
	tick_night(delta)


## Lógica nocturna de un frame. Pública para que los tests puedan avanzarla a mano.
func tick_night(delta: float) -> void:
	if not is_instance_valid(player):
		return
	var moved := player.position.distance_to(_prev_player_pos) > 0.3
	if player.velocity.length() > 5.0 and player.can_move:
		aim = player.velocity.normalized()
	flashlight.rotation = aim.angle()
	_alert_sound_cd = maxf(0.0, _alert_sound_cd - delta)
	_searchlight_call_cd = maxf(0.0, _searchlight_call_cd - delta)
	# Correr hace ruido.
	if player.sprinting and moved:
		_sprint_noise_timer -= delta
		if _sprint_noise_timer <= 0.0:
			_sprint_noise_timer = 0.5
			emit_noise(player.position, SPRINT_NOISE_RADIUS, 2.5, player)
	else:
		_sprint_noise_timer = 0.0
	var rate := 0.0
	# Guardias
	var eff := detection_range()
	for g in guards:
		if not is_instance_valid(g) or not g.visible:
			continue
		var r := minf(g.view_reach, eff)
		g.detect_range = r
		var sees := guard_sees_player(g, r)
		rate += g.update_sight(sees, player.position, delta)
	# Reflectores y cámaras de seguridad
	var hit_by_light := false
	var hit_cam := false
	for s in searchlights:
		var hit := s.covers(player.position)
		s.alerted = hit
		if hit:
			hit_by_light = true
			if s is SecurityCamera:
				hit_cam = true
	if hit_by_light:
		rate += SEARCHLIGHT_RATE
		_searchlight_exposure += delta
		if _searchlight_exposure > 0.5 and _searchlight_call_cd <= 0.0:
			_searchlight_call_cd = 4.0
			var msg := "¡Cámara de seguridad te enfoca!" if hit_cam else "¡Te alumbra el reflector!"
			hud.toast(msg, UIKit.RED)
			var g := nearest_guard(player.position)
			if g:
				g.hear(player.position, 3.0)
	else:
		_searchlight_exposure = 0.0
	# Perros
	for d in dogs:
		if is_instance_valid(d):
			d.check_player(player.position, moved)
	# Cables de alarma
	for w in alarm_wires:
		var near := w.distance_to_point(player.position) < AlarmWire.NEAR_REVEAL
		var lit := flashlight_on and _flashlight_covers_any(w.sample_points())
		w.reveal_target = 1.0 if near or lit or w.trip_count > 0 else 0.0
		if w.crossed_by(_prev_player_pos, player.position):
			_trip_wire(w)
	_tick_forcing(delta)
	if rate > 0.0:
		GameManager.add_suspicion(rate * delta)
		if not _warned_seen and rate >= NightGuard.ALERT_RATE:
			_warned_seen = true
	else:
		GameManager.add_suspicion(-SUSPICION_DECAY * delta)
	_prev_player_pos = player.position
	_update_status()
	inventory_panel.refresh()


## true si el guardia te ve dentro del alcance r (cono + línea de vista sin muros/props).
func guard_sees_player(g: NightGuard, r: float) -> bool:
	var to := player.global_position - g.global_position
	var d := to.length()
	if d > TOUCH_RANGE:
		if d > r or absf(g.look_direction.angle_to(to)) > g.view_half_angle:
			return false
	return _line_of_sight(g, player)


func _line_of_sight(from_node: CollisionObject2D, target: CollisionObject2D) -> bool:
	var q := PhysicsRayQueryParameters2D.create(from_node.global_position + Vector2(0, -4), target.global_position - Vector2(0, 5))
	var ex: Array[RID] = [from_node.get_rid()]
	for g in guards:
		if is_instance_valid(g):
			ex.append(g.get_rid())
	q.exclude = ex
	var hit := get_world_2d().direct_space_state.intersect_ray(q)
	return hit.is_empty() or hit.get("collider") == target


func _flashlight_covers(p: Vector2) -> bool:
	var to := p - (player.position + Vector2(0, -2))
	return to.length() <= FLASHLIGHT_REACH and absf(aim.angle_to(to)) <= FLASHLIGHT_HALF_ANGLE + 0.05


func _flashlight_covers_any(points: PackedVector2Array) -> bool:
	for p in points:
		if _flashlight_covers(p):
			return true
	return false


func _update_status() -> void:
	var vis := "A OSCURAS · te ven a %d px" % int(detection_range())
	if player_is_lit():
		vis = "¡ILUMINADO! · te ven a %d px" % int(detection_range())
	elif flashlight_on:
		vis = "LINTERNA · te ven a %d px" % int(detection_range())
	var extra := night_status()
	var coffee_txt := " · T termo" if GameManager.item_count("coffee_charges") > 0 else ""
	var text := "E usar · Espacio linterna · Q señuelo%s · Shift correr · Esc libreta   " % coffee_txt + vis
	if not extra.is_empty():
		text += "   " + extra
	if text != _status_vis:
		_status_vis = text
		hud.set_status(text)


# --- Ruido ------------------------------------------------------------------------------

## Ruido genérico: guardias y perros dentro del radio van a investigar `pos`.
## fuente: nodo que lo causa (no se atrae a sí mismo). anillo: dibuja la onda de ruido.
func emit_noise(pos: Vector2, radius: float, seconds: float, source: Object = null, ring := true) -> void:
	for g in guards:
		if is_instance_valid(g) and g != source and g.position.distance_to(pos) <= radius:
			g.hear(pos, seconds)
	for d in dogs:
		if is_instance_valid(d) and d != source and d.position.distance_to(pos) <= radius:
			d.hear(pos, seconds)
	if ring:
		var r := NoiseRing.new()
		r.radius = radius
		r.position = pos
		add_child(r)
	noise_emitted.emit(pos, radius)


func nearest_guard(pos: Vector2) -> NightGuard:
	var best: NightGuard = null
	var best_d := INF
	for g in guards:
		if is_instance_valid(g) and g.visible:
			var d := g.position.distance_to(pos)
			if d < best_d:
				best_d = d
				best = g
	return best


func _on_guard_alert(lvl: int, g: NightGuard) -> void:
	if lvl > 0 and _alert_sound_cd <= 0.0:
		_alert_sound_cd = 0.4
		audio.play("guard_alert" if lvl == 2 else "guard_curious")
	if lvl == 2:
		g.say("¡Alto ahí!", 1.4)
	on_guard_alert(g, lvl)


# --- Constructores -----------------------------------------------------------------------

func add_night_prop(prop_name: String, pos: Vector2, collision := Vector2(24, 8)) -> Node2D:
	var prop: Prop = PROP_SCRIPT.new()
	prop.name = prop_name.to_pascal_case()
	prop.snap_to_grid = false
	var tex := NightFX.load_texture(PROPS_DIR % prop_name)
	var fallback := tex == null
	if fallback:
		tex = _placeholder_texture(prop_name)
	prop.texture = tex
	prop.footprint_tiles = Vector2i(maxi(1, int(tex.get_width() / 32.0)), 1)
	if collision == Vector2.ZERO:
		prop.solid = false
	else:
		prop.collision_size = collision
	prop.collision_layer = 1 | NightFX.OCCLUDER_LAYER
	prop.position = pos
	world.add_child(prop)
	if fallback:
		var l := Label.new()
		l.text = prop_name
		l.add_theme_font_size_override("font_size", 16)
		l.add_theme_color_override("font_color", Color("f0d9a0"))
		l.add_theme_color_override("font_outline_color", Color("10131c"))
		l.add_theme_constant_override("outline_size", 3)
		l.position = Vector2(-tex.get_width() / 2.0 + 2.0, -tex.get_height() + 2.0)
		l.material = NightFX.unshaded()
		prop.add_child(l)
	if collision != Vector2.ZERO:
		_mark_solid(Rect2(pos - Vector2(collision.x / 2.0, collision.y), collision))
	return prop


func _placeholder_texture(prop_name: String) -> Texture2D:
	var size: Vector2i = PROP_SIZES.get(prop_name, Vector2i(32, 32))
	var img := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	img.fill(Color("4a4038"))
	img.fill_rect(Rect2i(1, 1, size.x - 2, size.y - 2), Color("6a5a48"))
	for x in range(-size.y, size.x, 6):
		for k in size.y:
			var px := x + k
			if px >= 1 and px < size.x - 1 and k >= 1 and k < size.y - 1:
				img.set_pixel(px, k, Color("5e5040"))
	img.fill_rect(Rect2i(0, size.y - 3, size.x, 3), Color("2c2622"))
	return ImageTexture.create_from_image(img)


func add_lamp(pos: Vector2, radius := 110.0, color := Color("ffc86e"), energy := 1.1, sector := "") -> PointLight2D:
	var l := NightFX.make_point_light(radius, color, energy)
	l.position = pos + Vector2(0, -6)
	l.set_meta("radius", radius)
	l.set_meta("sector", sector)
	l.set_meta("glow", null)
	add_child(l)
	lamps.append(l)
	if not sector.is_empty():
		l.enabled = sector_powered(sector)
	return l


## Luminaria de sodio completa: poste + charco de luz + brillo en la lámpara.
func add_streetlamp(pos: Vector2, sector := "") -> PointLight2D:
	add_night_prop("luminaria", pos, Vector2(6, 6))
	var l := add_lamp(pos + Vector2(0, 4), 120.0, Color("ffbf5e"), 1.15, sector)
	var glow := Sprite2D.new()
	glow.texture = NightFX.radial_texture(32)
	glow.position = pos + Vector2(0, -84)
	glow.modulate = Color(1.0, 0.8, 0.45, 0.85)
	glow.material = NightFX.additive()
	glow.z_index = 11
	add_child(glow)
	l.set_meta("glow", glow)
	glow.visible = l.enabled
	return l


func add_guard(id: String, route: Array, waits: Array = [3.0], looks: Array = []) -> NightGuard:
	var g := NightGuard.new()
	g.character_id = id
	g.display_name = "Guardia privado"
	g.level = self
	var pts: Array[Vector2] = []
	pts.assign(route)
	var w: Array[float] = []
	for x in waits:
		w.append(float(x))
	var lk: Array[Vector2] = []
	lk.assign(looks)
	g.waypoints = pts
	g.waits = w if not w.is_empty() else ([3.0] as Array[float])
	g.looks = lk
	if not pts.is_empty():
		g.position = pts[0]
	world.add_child(g)
	g.alert_changed.connect(_on_guard_alert.bind(g))
	guards.append(g)
	return g


func add_searchlight(pos: Vector2, sector := "", dir := Vector2.DOWN, sweep_degrees := 60.0, reach := 160.0, period := 6.0, with_tower := true) -> Searchlight:
	var s := Searchlight.new()
	s.sector = sector
	s.reach = reach
	s.center_angle = dir.angle()
	s.sweep = deg_to_rad(sweep_degrees)
	s.period = period
	s.position = pos
	s.powered = sector_powered(sector)
	if with_tower:
		s.head_offset = Vector2(0, -104)
	add_ground_overlay(s)
	searchlights.append(s)
	if with_tower:
		add_night_prop("torre_reflector", pos + Vector2(0, -2), Vector2(18, 8))
	return s


func add_security_camera(pos: Vector2, sector := "", dir := Vector2.DOWN, sweep_degrees := 45.0, reach := 160.0, period := 4.8) -> SecurityCamera:
	var cam := SecurityCamera.new()
	cam.sector = sector
	cam.reach = reach
	cam.center_angle = dir.angle()
	cam.sweep = deg_to_rad(sweep_degrees)
	cam.period = period
	cam.position = pos
	cam.powered = sector_powered(sector)
	add_ground_overlay(cam)
	searchlights.append(cam)
	return cam


func add_fuse_box(pos: Vector2, sector: String) -> FuseBox:
	var box := FuseBox.new()
	box.sector = sector
	box.position = pos
	world.add_child(box)
	fuse_boxes.append(box)
	register(box, _fuse_label, _use_fuse_box.bind(box), _fuse_usable.bind(box), 40.0)
	_mark_solid(Rect2(pos - Vector2(8, 8), Vector2(16, 8)))
	return box


func _fuse_label() -> String:
	if GameManager.has_item("has_wire_cutters"):
		return "Cortar los fusibles con el alicate"
	return "Forzar la caja de fusibles (3 s, zumba)"


func _fuse_usable(box: FuseBox) -> bool:
	return not box.is_cut and forcing_box == null


func sector_powered(sector: String) -> bool:
	return bool(sectors.get(sector, true))


## Enciende/apaga reflectores y lámparas de un sector eléctrico.
func set_sector_power(sector: String, on: bool) -> void:
	sectors[sector] = on
	for s in searchlights:
		if s.sector == sector:
			s.set_powered(on)
	for l in lamps:
		var sec: String = l.get_meta("sector") if l.has_meta("sector") else ""
		if sec == sector:
			l.enabled = on
			if l.has_meta("glow"):
				var glow: Variant = l.get_meta("glow")
				if glow is Node2D and is_instance_valid(glow):
					glow.visible = on
	on_sector_power(sector, on)


func _use_fuse_box(box: FuseBox) -> void:
	if box.is_cut or forcing_box != null:
		return
	if GameManager.has_item("has_wire_cutters"):
		_cut_box(box, true)
	else:
		start_forcing(box)


## Empieza a forzar una caja sin alicate: zumba y atrae al guardia más cercano.
func start_forcing(box: FuseBox) -> void:
	forcing_box = box
	box.forcing = true
	box.progress = 0.0
	_forcing_origin = player.position
	_buzz_timer = 0.0
	var g := nearest_guard(box.global_position)
	if g:
		g.hear(box.global_position, 4.0)
	var ring := NoiseRing.new()
	ring.radius = 90.0
	ring.position = box.global_position
	add_child(ring)
	hud.toast("Forzando la caja... ¡no te muevas!", UIKit.GOLD_BRIGHT)


func cancel_forcing(reason := "") -> void:
	if forcing_box == null:
		return
	forcing_box.forcing = false
	forcing_box.progress = 0.0
	forcing_box = null
	hud.remove_meter("forzar")
	if not reason.is_empty():
		hud.toast(reason, UIKit.MUTED)


func _tick_forcing(delta: float) -> void:
	if forcing_box == null:
		return
	if player.position.distance_to(_forcing_origin) > 3.0:
		cancel_forcing("Te moviste: la caja queda a medias.")
		return
	forcing_box.progress = minf(1.0, forcing_box.progress + delta / FuseBox.FORCE_TIME)
	_buzz_timer -= delta
	if _buzz_timer <= 0.0:
		_buzz_timer = 0.7
		audio.play("buzz", 0.05)
	hud.set_meter("forzar", "FORZANDO", forcing_box.progress * 100.0, 100.0, Color("e0b85a"))
	if forcing_box.progress >= 1.0:
		_cut_box(forcing_box, false)


func _cut_box(box: FuseBox, silent: bool) -> void:
	if forcing_box == box:
		forcing_box = null
		hud.remove_meter("forzar")
	if not box.cut_power():
		return
	audio.play("cut" if silent else "spark")
	if not silent:
		audio.play("buzz", 0.0, -6.0)
	set_sector_power(box.sector, false)
	hud.toast("¡Sector sin luz!" if silent else "¡Chispazo! Sector sin luz.", UIKit.GREEN)


func add_alarm_wire(a: Vector2, b: Vector2) -> AlarmWire:
	var w := AlarmWire.new()
	w.a = a
	w.b = b
	add_ground_overlay(w)
	alarm_wires.append(w)
	return w


func add_scrap_hazard(a: Vector2, b: Vector2) -> AlarmWire:
	return add_alarm_wire(a, b)


func add_scrap_pile(pos: Vector2, pile_type := "auto") -> AlarmWire:
	var w := AlarmWire.new()
	w.a = pos - Vector2(10, 0)
	w.b = pos + Vector2(10, 0)
	w.hazard_type = pile_type
	add_ground_overlay(w)
	alarm_wires.append(w)
	return w


func _trip_wire(w: AlarmWire) -> void:
	w.trip()
	GameManager.add_suspicion(AlarmWire.TRIP_SUSPICION)
	audio.play("clang")
	hud.toast("¡Pisaste chatarra ruidosa! +%d" % int(AlarmWire.TRIP_SUSPICION), UIKit.RED)
	emit_noise(player.position, WIRE_NOISE, 5.0)
	on_wire_tripped(w)


func add_guard_dog(pos: Vector2, with_bed := true) -> GuardDog:
	if with_bed:
		var bed := Sprite2D.new()
		var bed_tex := NightFX.load_texture(PROPS_DIR % "cama_perro")
		if bed_tex == null:
			bed_tex = _placeholder_texture("cama_perro")
		bed.texture = bed_tex
		bed.position = pos + Vector2(0, -8)
		add_ground_overlay(bed)
	var d := GuardDog.new()
	d.level = self
	d.position = pos
	d.home = pos
	world.add_child(d)
	d.barked.connect(_on_dog_barked.bind(d))
	dogs.append(d)
	return d


func _on_dog_barked(d: GuardDog) -> void:
	GameManager.add_suspicion(DOG_BARK_SUSPICION)
	audio.play("bark", 0.05)
	hud.toast("¡El perro te escuchó! +%d" % int(DOG_BARK_SUSPICION), UIKit.RED)
	emit_noise(d.position, DOG_BARK_NOISE, 5.0, d)
	on_dog_bark(d)


## Recogible con icono flotante. label = texto del indicador ("Tomar la Carpeta Roja").
func add_pickup(icon: String, pos: Vector2, label: String, action: Callable = Callable(), radius := 30.0) -> Node2D:
	var p := NightPickup.new()
	p.icon_tex = NightFX.item_icon(icon)
	p.position = pos
	world.add_child(p)
	register(p, label, _take_pickup.bind(p, action), Callable(), radius)
	return p


func _take_pickup(p: Node2D, action: Callable) -> void:
	if not is_instance_valid(p) or not p.visible:
		return
	audio.play("clink")
	p.hide()
	p.queue_free()
	if action.is_valid():
		action.call()


func add_door(pos: Vector2, closed_sprite := "puerta_interior", open_sprite := "puerta_interior_abierta", collision := Vector2(32, 12)) -> NightDoor:
	var door := NightDoor.new()
	door.closed_tex = NightFX.load_texture(PROPS_DIR % closed_sprite)
	door.open_tex = NightFX.load_texture(PROPS_DIR % open_sprite)
	if door.closed_tex == null:
		door.closed_tex = _placeholder_texture(closed_sprite)
	door.collision = collision
	door.position = pos
	door.level = self
	world.add_child(door)
	return door


func add_vent_wall_prop(pos: Vector2, label: String, inspect_text: String) -> Node2D:
	var v := VentWallProp.new()
	v.position = pos
	world.add_child(v)
	register(v, label, func(): say([{"speaker": "SAMUEL", "text": inspect_text}]), Callable(), 42.0)
	return v


## Salida del tramo. reqs: [[chequeo, "lo que falta"], ...]; ver missing_requirements().
## exit_type: "vent" (conducto de ventilación), "trapdoor" (trampilla de piso), "catwalk" (pasarela), "fence_hole".
func add_exit(pos: Vector2, label: String, reqs: Array = [], on_exit: Callable = Callable(), radius := 40.0, exit_type := "vent") -> Node2D:
	var m := ExitMarker.new()
	m.exit_type = exit_type
	m.position = pos
	add_ground_overlay(m)
	register(m, label, try_exit.bind(reqs, on_exit), Callable(), radius)
	return m


## Intenta salir: si falta algo, Samuel lo recuerda; si no, on_exit (o complete_stage()).
func try_exit(reqs: Array, on_exit: Callable = Callable()) -> bool:
	var missing := missing_requirements(reqs)
	if not missing.is_empty():
		remind_missing(missing)
		return false
	if on_exit.is_valid():
		on_exit.call()
	else:
		complete_stage()
	return true


## Lo que falta de una lista de requisitos [[chequeo, nombre], ...].
## chequeo: clave de inventario · "note:<id>" · "plan:<id>" · Callable -> bool.
func missing_requirements(reqs: Array) -> Array[String]:
	var missing: Array[String] = []
	for r in reqs:
		var check: Variant = r[0]
		var ok := false
		if check is Callable:
			ok = check.call()
		elif str(check).begins_with("note:"):
			ok = GameManager.has_note(StringName(str(check).substr(5)))
		elif str(check).begins_with("plan:"):
			ok = GameManager.has_plan(StringName(str(check).substr(5)))
		else:
			ok = GameManager.has_item(str(check))
		if not ok:
			missing.append(str(r[1]))
	return missing


## Samuel recuerda en voz baja lo que le falta.
func remind_missing(missing: Array[String]) -> void:
	var text := ""
	for i in missing.size():
		if i > 0:
			text += " y " if i == missing.size() - 1 else ", "
		text += missing[i]
	audio.play("door_locked")
	say([{"speaker": "SAMUEL", "text": "Todavía no me voy de aquí: me falta %s." % text}])


## Abre el minijuego de la bóveda y pausa el mundo mientras tanto.
func open_safe_dial(code: Array = [], on_solved: Callable = Callable(), on_cancel: Callable = Callable()) -> SafeDial:
	if code.is_empty():
		code = GameManager.vault_code
	begin_cutscene()
	world.process_mode = Node.PROCESS_MODE_DISABLED
	var dial := SafeDial.open(ui, code, audio)
	dial.solved.connect(func():
		end_cutscene()
		if on_solved.is_valid():
			on_solved.call())
	dial.cancelled.connect(func():
		end_cutscene()
		if on_cancel.is_valid():
			on_cancel.call())
	return dial


# --- Señuelos y carne (Q) ---------------------------------------------------------------

## Q / C: carne si hay un perro activo cerca y te queda; si no, señuelo sonoro.
func use_tool() -> void:
	var dog := dog_in_meat_range()
	if dog != null and GameManager.item_count("dog_meat_charges") > 0:
		throw_meat(dog)
		return
	if GameManager.item_count("decoy_charges") > 0:
		throw_decoy()
		return
	if dog != null:
		hud.toast("No te queda carne... ni señuelos.", UIKit.MUTED)
	else:
		hud.toast("No te quedan señuelos. Toca ir con calma.", UIKit.MUTED)
	audio.play("door_locked", 0.0, -6.0)


## T: Beber sorbo de café del termo para recuperar energía y seguir corriendo.
func drink_thermos() -> bool:
	var charges: int = GameManager.item_count("coffee_charges")
	if charges <= 0:
		hud.toast("El termo de café está vacío o no lo compraste.", UIKit.MUTED)
		audio.play("door_locked", 0.0, -6.0)
		return false
	if GameManager.energy >= GameManager.MAX_ENERGY:
		hud.toast("Tu energía ya está al máximo.", UIKit.MUTED)
		return false
	GameManager.set_count("coffee_charges", charges - 1)
	GameManager.add_energy(45.0)
	audio.play("tea_sip")
	var remaining: int = charges - 1
	hud.toast("¡Sorbo de café caliente del termo! (+45 Energía, te quedan %d)" % remaining, UIKit.GREEN)
	if inventory_panel:
		inventory_panel.refresh()
	_update_status()
	return true


func dog_in_meat_range() -> GuardDog:
	var best: GuardDog = null
	var best_d := MEAT_RANGE
	for d in dogs:
		if is_instance_valid(d) and not d.is_neutralized():
			var dist := d.position.distance_to(player.position)
			if dist <= best_d:
				best_d = dist
				best = d
	return best


## Lanza el despertador ~140 px hacia donde mira Samuel (se detiene antes de un muro).
func throw_decoy(target := Vector2.INF) -> NoiseDecoy:
	if not GameManager.use_charge("decoy_charges"):
		return null
	if target == Vector2.INF:
		target = _clamped_throw(player.position + aim * DECOY_DISTANCE)
	var decoy := _spawn_throwable(NoiseDecoy.Kind.DECOY, target)
	decoy.landed.connect(func(at: Vector2): emit_noise(at, DECOY_NOISE_RADIUS, DECOY_SECONDS, decoy))
	hud.toast("¡Señuelo! Suena 8 s.", UIKit.GOLD_BRIGHT)
	return decoy


func throw_meat(dog: GuardDog) -> NoiseDecoy:
	if not GameManager.use_charge("dog_meat_charges"):
		return null
	var target := _clamped_throw(dog.position + (player.position - dog.position).normalized() * 16.0)
	var meat := _spawn_throwable(NoiseDecoy.Kind.MEAT, target)
	meat.landed.connect(func(_at: Vector2): dog.offer_meat(meat))
	hud.toast("Le lanzas la carne al perro.", UIKit.GOLD_BRIGHT)
	return meat


func _spawn_throwable(kind: NoiseDecoy.Kind, target: Vector2) -> NoiseDecoy:
	var t := NoiseDecoy.new()
	t.kind = kind
	t.level = self
	t.position = player.position + Vector2(0, -2)
	t.target = target
	world.add_child(t)
	audio.play("throw", 0.08)
	return t


func _clamped_throw(target: Vector2) -> Vector2:
	var from := player.position + Vector2(0, -4)
	var q := PhysicsRayQueryParameters2D.create(from, target, NightFX.OCCLUDER_LAYER)
	var hit := get_world_2d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return target
	var dir := (target - from).normalized()
	return hit["position"] - dir * 12.0


# --- Respaldo del tileset (mismo layout que tiles_purapura.png) --------------------------

func _fallback_tileset_image() -> Image:
	var img := Image.create(ATLAS_COLS * TILE, ATLAS_ROWS * TILE, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2603
	var bases := [
		["6a655d", "6f695f", "6e5a46", "735f49", "86857f", "807f78", "86857f", "3b3c41"],
		["5e5a52", "5e5a52", "5e5a52", "5e5a52", "6f6a44", "686340", "4a5562", "45474c"],
		["7e5434", "835a38", "6a2430", "6a2430", "8a8a86", "8a8a86", "6f777f", "4d5359"],
		["8a4a32", "c8bfae", "7a8288", "26242a", "5c646c", "1e1a18", "3a4048", "000000"],
		["5f5e5b", "5f5e5b", "5f5e5b", "5e5a52", "6a6460", "706a64", "8e8a84", "7a766e"],
	]
	for row in ATLAS_ROWS:
		for col in ATLAS_COLS:
			var o := Vector2i(col * TILE, row * TILE)
			var base := Color(bases[row][col])
			img.fill_rect(Rect2i(o, Vector2i(TILE, TILE)), base)
			if not (row == 3 and col == 7):
				for k in 26:
					var p := o + Vector2i(rng.randi() % TILE, rng.randi() % TILE)
					img.set_pixelv(p, base.darkened(0.12) if k % 2 == 0 else base.lightened(0.07))
			_fallback_detail(img, o, row, col, base)
	return img


func _fallback_detail(img: Image, o: Vector2i, row: int, col: int, base: Color) -> void:
	var dark := base.darkened(0.3)
	var light := base.lightened(0.18)
	match Vector2i(col, row):
		Vector2i(4, 0), Vector2i(5, 0):
			img.fill_rect(Rect2i(o.x, o.y + 31, 32, 1), dark)
			img.fill_rect(Rect2i(o.x + 31, o.y, 1, 32), dark)
			if col == 5:
				for k in 12:
					img.set_pixel(o.x + 6 + k, o.y + 10 + (k * 7) % 5, dark)
		Vector2i(6, 0):
			for y in 32:
				for x in 32:
					if floori((x + y) / 8.0) % 2 == 0 and y > 8 and y < 24:
						img.set_pixel(o.x + x, o.y + y, Color("d8b23a"))
					elif y > 8 and y < 24:
						img.set_pixel(o.x + x, o.y + y, Color("1e1e20"))
		Vector2i(0, 1), Vector2i(1, 1):
			for x in [3, 13, 23]:
				img.fill_rect(Rect2i(o.x + x, o.y + 6, 6, 21), Color("4a3626"))
			img.fill_rect(Rect2i(o.x, o.y + 10, 32, 2), Color("9aa0a6"))
			img.fill_rect(Rect2i(o.x, o.y + 21, 32, 2), Color("9aa0a6"))
			img.fill_rect(Rect2i(o.x, o.y + 12, 32, 1), Color("3a3c40"))
			img.fill_rect(Rect2i(o.x, o.y + 23, 32, 1), Color("3a3c40"))
			if col == 1:
				for k in 6:
					img.fill_rect(Rect2i(o.x + 2 + k * 5, o.y + 26 - k % 3, 2, 4), Color("5e6a3a"))
		Vector2i(2, 1):
			for y in [3, 13, 23]:
				img.fill_rect(Rect2i(o.x + 6, o.y + y, 21, 6), Color("4a3626"))
			img.fill_rect(Rect2i(o.x + 10, o.y, 2, 32), Color("9aa0a6"))
			img.fill_rect(Rect2i(o.x + 21, o.y, 2, 32), Color("9aa0a6"))
		Vector2i(3, 1):
			img.fill_rect(Rect2i(o.x + 4, o.y + 8, 24, 14), Color("7a2a22"))
			img.fill_rect(Rect2i(o.x + 4, o.y + 8, 24, 3), Color("a8443a"))
		Vector2i(6, 1):
			img.fill_rect(Rect2i(o.x + 4, o.y + 8, 24, 16), Color("3a4a5c"))
			img.fill_rect(Rect2i(o.x + 8, o.y + 11, 10, 1), Color("8aa0b8"))
		Vector2i(7, 1):
			for x in range(4, 28, 4):
				img.fill_rect(Rect2i(o.x + x, o.y + 6, 2, 20), Color("26282c"))
		Vector2i(0, 2), Vector2i(1, 2):
			for y in range(0, 32, 8):
				img.fill_rect(Rect2i(o.x, o.y + y, 32, 1), dark)
				img.fill_rect(Rect2i(o.x + (floori(y / 8.0) * 11 + col * 5) % 32, o.y + y, 1, 8), dark)
		Vector2i(3, 2):
			img.fill_rect(Rect2i(o.x, o.y, 32, 3), Color("c09a48"))
			img.fill_rect(Rect2i(o.x, o.y + 3, 32, 1), Color("4a1820"))
		Vector2i(5, 2):
			img.fill_rect(Rect2i(o.x, o.y + 14, 32, 4), Color("d8b23a"))
		Vector2i(6, 2):
			img.fill_rect(Rect2i(o.x, o.y + 31, 32, 1), dark)
			for p in [Vector2i(3, 3), Vector2i(28, 3), Vector2i(3, 28), Vector2i(28, 28)]:
				img.set_pixelv(o + p, light)
		Vector2i(7, 2):
			for x in range(0, 32, 4):
				img.fill_rect(Rect2i(o.x + x, o.y, 1, 32), Color("2a2e33"))
			for y in range(0, 32, 4):
				img.fill_rect(Rect2i(o.x, o.y + y, 32, 1), Color("2a2e33"))
		Vector2i(0, 3):
			for y in range(0, 32, 6):
				img.fill_rect(Rect2i(o.x, o.y + y, 32, 1), Color("4a2a1e"))
				var off := 0 if floori(y / 6.0) % 2 == 0 else 8
				for x in range(off, 32, 16):
					img.fill_rect(Rect2i(o.x + x, o.y + y, 1, 6), Color("4a2a1e"))
			img.fill_rect(Rect2i(o.x, o.y + 28, 32, 4), Color("3a2018"))
		Vector2i(1, 3):
			img.fill_rect(Rect2i(o.x, o.y + 22, 32, 10), Color("5a4a3a"))
			img.fill_rect(Rect2i(o.x, o.y + 22, 32, 1), Color("8a7a62"))
		Vector2i(2, 3):
			for x in range(0, 32, 4):
				img.fill_rect(Rect2i(o.x + x, o.y, 2, 32), light)
			img.fill_rect(Rect2i(o.x, o.y + 29, 32, 3), dark)
		Vector2i(3, 3):
			img.fill_rect(Rect2i(o.x, o.y + 30, 32, 2), Color("3e3a40"))
		Vector2i(4, 3):
			for p in [Vector2i(4, 4), Vector2i(27, 4), Vector2i(4, 26), Vector2i(27, 26), Vector2i(15, 4), Vector2i(15, 26)]:
				img.fill_rect(Rect2i(o + p, Vector2i(2, 2)), light)
			img.fill_rect(Rect2i(o.x, o.y + 29, 32, 3), dark)
		Vector2i(5, 3):
			img.fill_rect(Rect2i(o.x, o.y, 4, 32), Color("3a3028"))
			img.fill_rect(Rect2i(o.x + 28, o.y, 4, 32), Color("3a3028"))
		Vector2i(6, 3):
			img.fill_rect(Rect2i(o.x + 5, o.y + 5, 22, 18), Color("1c2430"))
			img.fill_rect(Rect2i(o.x + 7, o.y + 7, 8, 6), Color("e8c060"))
			for x in range(7, 26, 4):
				img.fill_rect(Rect2i(o.x + x, o.y + 5, 1, 18), Color("101418"))
			img.fill_rect(Rect2i(o.x, o.y + 26, 32, 6), Color("4a2a1e"))
		Vector2i(0, 4):
			for x in range(2, 32, 8):
				img.fill_rect(Rect2i(o.x + x, o.y + 4, 4, 24), Color("a8a49a"))
		Vector2i(1, 4):
			img.fill_rect(Rect2i(o.x + 6, o.y + 6, 20, 20), Color("4a4c50"))
			img.fill_rect(Rect2i(o.x + 8, o.y + 8, 16, 16), Color("5c5e62"))
		Vector2i(2, 4):
			img.fill_rect(Rect2i(o.x + 6, o.y + 10, 16, 10), Color("2a2a30"))
		Vector2i(3, 4):
			for x in [3, 13, 23]:
				img.fill_rect(Rect2i(o.x + x, o.y + 6, 6, 21), Color("4a3626"))
		Vector2i(4, 4), Vector2i(5, 4):
			for y in range(0, 32, 8):
				img.fill_rect(Rect2i(o.x, o.y + y, 32, 1), dark)
				var off2 := 0 if floori(y / 8.0) % 2 == 0 else 6
				for x in range(off2, 32, 12):
					img.fill_rect(Rect2i(o.x + x, o.y + y, 1, 8), dark)
		Vector2i(6, 4):
			img.fill_rect(Rect2i(o.x, o.y + 12, 32, 8), light)
			img.fill_rect(Rect2i(o.x, o.y + 20, 32, 2), dark)
		Vector2i(7, 4):
			img.fill_rect(Rect2i(o.x, o.y + 31, 32, 1), dark)
			img.fill_rect(Rect2i(o.x + 15, o.y, 1, 32), dark)


# --- Nodos auxiliares --------------------------------------------------------------------

## Onda de ruido: anillo que se expande hasta el radio de alcance y se desvanece.
class NoiseRing extends Node2D:
	var radius := 120.0
	var t := 0.0

	func _ready() -> void:
		material = NightFX.unshaded()
		z_index = 12

	func _process(delta: float) -> void:
		t += delta / 0.7
		if t >= 1.0:
			queue_free()
		queue_redraw()

	func _draw() -> void:
		var r := radius * clampf(t, 0.05, 1.0)
		var c := Color(0.95, 0.88, 0.62, 0.55 * (1.0 - t))
		var steps := 48
		for i in steps:
			if i % 3 == 2:
				continue
			var a0 := TAU * i / steps
			var a1 := TAU * (i + 1) / steps
			draw_line(Vector2(cos(a0), sin(a0)) * r, Vector2(cos(a1), sin(a1)) * r, c, 1.0)


## Recogible: icono que flota con un halo suave (no se oscurece: se encuentra de noche).
class NightPickup extends Node2D:
	var icon_tex: Texture2D
	var sprite: Sprite2D
	var t := 0.0

	func _ready() -> void:
		material = NightFX.unshaded()
		sprite = Sprite2D.new()
		sprite.texture = icon_tex
		sprite.material = NightFX.unshaded()
		add_child(sprite)
		t = randf() * TAU

	func _process(delta: float) -> void:
		t += delta
		sprite.position = Vector2(0, -14.0 + round(sin(t * 2.6) * 2.0))
		queue_redraw()

	func _draw() -> void:
		var pulse := 0.5 + 0.5 * sin(t * 2.6)
		draw_rect(Rect2(-6, -2, 12, 3), Color(0, 0, 0, 0.35))
		var pts := PackedVector2Array()
		for i in 16:
			var a := TAU * i / 16.0
			pts.append(Vector2(cos(a) * 12.0, -14.0 + sin(a) * 12.0))
		draw_colored_polygon(pts, Color(1.0, 0.88, 0.55, 0.10 + 0.08 * pulse))


## Puerta con colisión que se abre (sprites cerrada/abierta o respaldo dibujado).
class NightDoor extends StaticBody2D:
	signal opened

	var closed_tex: Texture2D
	var open_tex: Texture2D
	var collision := Vector2(32, 12)
	var level: Node
	var is_open := false
	var sprite: Sprite2D
	var shape: CollisionShape2D

	func _ready() -> void:
		collision_layer = 1 | NightFX.OCCLUDER_LAYER
		sprite = Sprite2D.new()
		sprite.centered = false
		add_child(sprite)
		shape = CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = collision
		shape.shape = rect
		shape.position = Vector2(0, -collision.y / 2.0)
		add_child(shape)
		_refresh()

	func open(sound := "door") -> void:
		if is_open:
			return
		is_open = true
		shape.set_deferred("disabled", true)
		z_index = -1
		if level != null:
			level.audio.play(sound)
		_refresh()
		opened.emit()

	func _refresh() -> void:
		z_index = -1 if is_open else 0
		var tex := open_tex if is_open and open_tex != null else closed_tex
		sprite.texture = tex
		sprite.visible = not (is_open and open_tex == null)
		if tex:
			sprite.position = Vector2(-floorf(tex.get_width() / 2.0), -tex.get_height())
		queue_redraw()

	func _draw() -> void:
		if is_open and open_tex == null:
			# Respaldo: vano oscuro abierto.
			draw_rect(Rect2(-collision.x / 2.0, -40, collision.x, 40), Color(0.02, 0.02, 0.03, 0.85))


## Acceso físico entre zonas: conducto de ventilación, trampilla de piso o pasarela industrial.
class ExitMarker extends Node2D:
	var t := 0.0
	var exit_type := "vent"

	func _ready() -> void:
		material = NightFX.unshaded()

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		match exit_type:
			"vent":
				_draw_vent()
			"trapdoor":
				_draw_trapdoor()
			"catwalk":
				_draw_catwalk()
			_:
				_draw_fence_hole()

	func _draw_vent() -> void:
		# Conducto / rejilla de ventilación industrial con sprite pixel-art dedicado
		var tex := NightFX.load_texture("res://assets/sprites/props/purapura/conducto_ventilacion_mural.png")
		if tex:
			draw_texture(tex, Vector2(-16, -22))
		# Filtración sutil de luz cálida interior
		var pulse := 0.20 + 0.08 * sin(t * 2.4)
		draw_rect(Rect2(-8, -12, 16, 20), Color(0.95, 0.78, 0.38, pulse * 0.28))

	func _draw_trapdoor() -> void:
		# Trampilla de piso industrial sobria y realista (hierro fundido y chapa estriada)
		# Marco exterior de acero oscuro empotrado al suelo
		draw_rect(Rect2(-20, -14, 40, 28), Color(0.14, 0.16, 0.20, 1.0))
		draw_rect(Rect2(-19, -13, 38, 26), Color(0.24, 0.28, 0.34, 1.0))
		# Placa metálica de fundición interior
		draw_rect(Rect2(-16, -10, 32, 20), Color(0.16, 0.18, 0.22, 1.0))
		# Bisagras de hierro macizo
		for hx in [-10.0, 5.0]:
			draw_rect(Rect2(hx, -13, 5, 3), Color(0.42, 0.46, 0.54, 1.0))
			draw_rect(Rect2(hx + 1, -12, 3, 1), Color(0.68, 0.72, 0.80, 1.0))
		# Trama antideslizante diamond-plate
		var tread_col := Color(0.30, 0.35, 0.42, 0.85)
		for k in 4:
			var x0 := -12.0 + k * 7.0
			draw_line(Vector2(x0, -6), Vector2(x0 + 3, -2), tread_col, 1.0)
			draw_line(Vector2(x0, 2), Vector2(x0 + 3, 6), tread_col, 1.0)
		# Argolla de elevación empotrada
		draw_circle(Vector2(0, 0), 4.0, Color(0.08, 0.09, 0.12, 1.0))
		draw_arc(Vector2(0, 0), 2.8, 0, TAU, 16, Color(0.65, 0.68, 0.75, 0.9), 1.2)
		# Luz que se filtra suavemente por la ranura inferior
		var light_a := 0.25 + 0.15 * sin(t * 2.8)
		draw_line(Vector2(-14, 10), Vector2(14, 10), Color(0.95, 0.82, 0.45, light_a), 1.0)

	func _draw_catwalk() -> void:
		# Pasarela industrial elevada con escaleras, barandillas y puerta exterior de emergencia
		var tex := NightFX.load_texture("res://assets/sprites/props/purapura/pasarela_extraccion.png")
		if tex:
			draw_texture(tex, Vector2(-48, -60))
		# Destello suave del cartel de 'SALIDA' de emergencia
		var a := 0.45 + 0.35 * sin(t * 3.5)
		draw_rect(Rect2(24, -48, 18, 5), Color(0.40, 1.0, 0.65, a * 0.45))

	func _draw_fence_hole() -> void:
		draw_rect(Rect2(-16, -12, 32, 24), Color(0.12, 0.12, 0.16, 1.0))
		draw_line(Vector2(-16, -12), Vector2(16, -12), Color(0.4, 0.42, 0.48, 1.0), 1.0)
		draw_line(Vector2(-16, 12), Vector2(16, 12), Color(0.4, 0.42, 0.48, 1.0), 1.0)
		var a := 0.3 + 0.2 * sin(t * 3.0)
		draw_circle(Vector2.ZERO, 6.0, Color(0.56, 0.86, 0.62, a * 0.4))


## Rejilla de ventilación decorativa e interactiva en la pared
class VentWallProp extends Node2D:
	var sprite: Sprite2D
	var t := 0.0

	func _ready() -> void:
		sprite = Sprite2D.new()
		sprite.texture = NightFX.load_texture("res://assets/sprites/props/purapura/conducto_ventilacion_mural.png")
		sprite.centered = true
		add_child(sprite)

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		# Corriente sutil de aire
		var wisp := 0.25 + 0.18 * sin(t * 3.0)
		draw_line(Vector2(-6, -6), Vector2(6, -4), Color(0.65, 0.75, 0.85, wisp * 0.4), 1.0)


## Inventario nocturno en el HUD: linterna, señuelos, carne, alicate, llave y botín.
class NightInventory extends Control:
	var level: Node
	var _sig := ""

	func _ready() -> void:
		position = Vector2(8, 58)
		size = Vector2(250, 20)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		refresh()

	func refresh() -> void:
		var inv := GameManager.inventory
		var sig := "%s|%s|%s|%s|%s|%s|%s|%s|%s" % [level.flashlight_on, GameManager.item_count("decoy_charges"), GameManager.item_count("dog_meat_charges"), GameManager.item_count("coffee_charges"), inv.get("has_wire_cutters", false), inv.get("has_master_key", false), inv.get("has_tactical_flashlight", false), inv.get("has_fraud_folder", false), inv.get("has_deeds_box", false)]
		if sig == _sig:
			return
		_sig = sig
		for c in get_children():
			remove_child(c)
			c.queue_free()
		UIKit.rect(self, Vector2.ZERO, size, Color(0.05, 0.07, 0.1, 0.85))
		var x := 4.0
		var on: bool = level.flashlight_on
		x = _icon("linterna", x, true)
		var tag := ("ON" if on else "off") + ("·T" if GameManager.has_item("has_tactical_flashlight") else "")
		var l := UIKit.label(self, tag, Vector2(x, 0), Vector2(40, 20), 16, UIKit.GOLD_BRIGHT if on else UIKit.MUTED)
		x += l.get_minimum_size().x + 8.0
		x = _icon("senuelo", x, GameManager.item_count("decoy_charges") > 0)
		x = _count(GameManager.item_count("decoy_charges"), x)
		x = _icon("carne", x, GameManager.item_count("dog_meat_charges") > 0)
		x = _count(GameManager.item_count("dog_meat_charges"), x)
		if GameManager.item_count("coffee_charges") > 0:
			x = _icon("termo", x, true)
			x = _count(GameManager.item_count("coffee_charges"), x)
		if GameManager.has_item("has_wire_cutters"):
			x = _icon("alicate", x, true) + 2.0
		if GameManager.has_item("has_master_key"):
			x = _icon("llave_maestra", x, true) + 2.0
		if GameManager.has_item("has_fraud_folder"):
			x = _icon("carpeta_roja", x, true) + 2.0
		if GameManager.has_item("has_deeds_box"):
			x = _icon("caja_escrituras", x, true) + 2.0
		size.x = maxf(120.0, x + 2.0)
		get_child(0).size = size

	func _icon(id: String, x: float, active: bool) -> float:
		var r := TextureRect.new()
		r.texture = NightFX.item_icon(id)
		r.position = Vector2(x, 2)
		r.size = Vector2(16, 16)
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.modulate = Color.WHITE if active else Color(1, 1, 1, 0.35)
		add_child(r)
		return x + 18.0

	func _count(n: int, x: float) -> float:
		var l := UIKit.label(self, "%d" % n, Vector2(x, 0), Vector2(16, 20), 16, UIKit.INK if n > 0 else UIKit.MUTED)
		return x + l.get_minimum_size().x + 8.0


## Cielo nocturno de respaldo (si fondo_noche_illimani.png aún no existe): degradado,
## estrellas, luna, Illimani en silueta y ladera con ventanitas encendidas.
class SkyFallback extends Node2D:
	var width := 640
	var height := 192

	func _draw() -> void:
		var top := Color("070b18")
		var bottom := Color("1c2744")
		for y in range(0, height, 4):
			draw_rect(Rect2(0, y, width, 4), top.lerp(bottom, float(y) / height))
		var rng := RandomNumberGenerator.new()
		rng.seed = 77
		for i in int(width / 9.0):
			var p := Vector2(rng.randf() * width, rng.randf() * height * 0.6)
			draw_rect(Rect2(p.round(), Vector2.ONE), Color(0.85, 0.88, 1.0, rng.randf_range(0.35, 0.9)))
		var moon := Vector2(width * 0.78, height * 0.22)
		draw_circle(moon, 11.0, Color("e8e4d0"))
		draw_circle(moon + Vector2(4, -2), 10.0, top.lerp(bottom, 0.22))
		var base_y := float(height)
		var x := 0.0
		while x < width:
			# Illimani: tres picos nevados repetidos cada 640 px.
			var m := PackedVector2Array([Vector2(x, base_y), Vector2(x + 120, base_y - 70), Vector2(x + 210, base_y - 96), Vector2(x + 260, base_y - 84), Vector2(x + 330, base_y - 112), Vector2(x + 420, base_y - 80), Vector2(x + 520, base_y - 60), Vector2(x + 640, base_y)])
			draw_colored_polygon(m, Color("2a3550"))
			draw_colored_polygon(PackedVector2Array([Vector2(x + 300, base_y - 100), Vector2(x + 330, base_y - 112), Vector2(x + 360, base_y - 98), Vector2(x + 340, base_y - 102)]), Color("9aa8c8"))
			draw_colored_polygon(PackedVector2Array([Vector2(x + 190, base_y - 90), Vector2(x + 210, base_y - 96), Vector2(x + 232, base_y - 88)]), Color("8a98b8"))
			x += 640.0
		draw_rect(Rect2(0, base_y - 44, width, 44), Color("151a26"))
		for i in int(width / 5.0):
			var p := Vector2(rng.randf() * width, base_y - 40 + rng.randf() * 36)
			draw_rect(Rect2(p.round(), Vector2(2, 1)), Color(1.0, 0.82, 0.45, rng.randf_range(0.4, 0.95)))
