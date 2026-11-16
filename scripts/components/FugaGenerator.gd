class_name FugaGenerator
extends RefCounted
## Generador de obstáculos de la fuga «¡A Contra-Ruta!» (DomingoFuga).
##
## Trabaja en tiempo de carrera (segundos desde la largada) y con índices de carril
## (0 arriba, 1 medio, 2 abajo). El tráfico viene de frente hacia la izquierda: aparece por el borde
## derecho y avanza a la izquierda a la velocidad del scroll más la suya propia.
## S(t) es una función fija del tiempo, así que la posición de cada obstáculo es exacta:
##     x(t) = x0 - (D(t) - D(spawn_t)) - own · (t - spawn_t),   D = ∫ S
##
## Garantía de paso: el generador planifica primero un CORREDOR (un carril libre que cambia
## a un carril vecino como mucho cada ~1 s) y nunca coloca un obstáculo que lo pise, con
## márgenes en los cambios de carril. Así siempre existe una ruta alcanzable (lo verifica
## DomingoFugaSmoke con varias semillas y varios minutos simulados).

const RUN_TIME := 45.0
const LANES := 3
## x (pantalla) del centro de la 131 y medio largo de su caja de choque (sprite: 67).
const PLAYER_X := 320.0
const PLAYER_HALF := 46.0
## Borde derecho donde nacen los obstáculos (fuera de pantalla).
const SPAWN_EDGE := 646.0
## Segundos de aviso (marcador en el borde derecho) antes de que el obstáculo entre.
const WARN_LEAD := 0.9
const PUMA_WARN_LEAD := 1.9
## Holgura alrededor de cada ocupación y de cada tramo del corredor (s).
const PAD := 0.12
const TRANS := 0.32
const HORIZON := 7.0
## Último instante en que se toma una decisión de oleada en la carrera normal.
const LAST_DECISION := 41.0
## Velocidad del scroll: [t, px/s]; lineal entre nudos, constante después del último.
const SPEED_KNOTS := [[0.0, 230.0], [15.0, 230.0], [16.0, 270.0], [30.0, 270.0], [31.0, 310.0]]

## half: medio largo del sprite. hit: medio largo de la caja de choque (más chica, perdona).
## own: velocidad propia hacia la izquierda (px/s). frame_w: ancho de un cuadro de la hoja.
const KINDS := {
	"taxi_blanco": {"half": 57.0, "hit": 43.0, "own": Vector2(70, 96)},
	"taxi_radio": {"half": 57.0, "hit": 43.0, "own": Vector2(70, 96)},
	"auto_rojo": {"half": 57.0, "hit": 43.0, "own": Vector2(64, 90)},
	"auto_gris": {"half": 57.0, "hit": 43.0, "own": Vector2(64, 90)},
	"auto_verde": {"half": 57.0, "hit": 43.0, "own": Vector2(64, 90)},
	"auto_beige": {"half": 57.0, "hit": 43.0, "own": Vector2(64, 90)},
	"minibus_celeste": {"half": 67.0, "hit": 52.0, "own": Vector2(58, 78)},
	"minibus_rojo": {"half": 67.0, "hit": 52.0, "own": Vector2(58, 78)},
	"micro_azul": {"half": 99.0, "hit": 82.0, "own": Vector2(44, 56)},
	"pumakatari": {"half": 123.0, "hit": 106.0, "own": Vector2(26, 30)},
	"conos": {"half": 34.0, "hit": 26.0, "own": Vector2(0, 0)},
	"barrera": {"half": 24.0, "hit": 18.0, "own": Vector2(0, 0)},
}
const CARS := ["taxi_blanco", "taxi_radio", "auto_rojo", "auto_gris", "auto_verde", "auto_beige"]

var rng := RandomNumberGenerator.new()
## 0 = normal; 1–2 tras pinchar: menos densidad (ayuda para ganar al 2º–3er intento).
var assist := 0
## Instante máximo de decisión (los tests lo suben para simular varios minutos).
var cutoff := LAST_DECISION
## Tramos del corredor libre: {lane, t0, t1}.
var corridor: Array[Dictionary] = []
## Todos los obstáculos planificados: ver _make().
var events: Array[Dictionary] = []
var next_decision := 1.6
var puma_times: Array[float] = [31.6, 38.2]
var _serial := 0


func _init(seed_value: int = 0, assist_level := 0) -> void:
	reset(seed_value, assist_level)


func reset(seed_value: int, assist_level := 0) -> void:
	rng.seed = seed_value
	assist = clampi(assist_level, 0, 2)
	corridor.clear()
	events.clear()
	corridor.append({"lane": 1, "t0": -10.0, "t1": 2.4})
	next_decision = 1.6
	puma_times = [31.6, 38.2]
	_serial = 0


# --- Perfil de velocidad -------------------------------------------------------

static func speed_at(t: float) -> float:
	if t <= SPEED_KNOTS[0][0]:
		return SPEED_KNOTS[0][1]
	for i in SPEED_KNOTS.size() - 1:
		var a: Array = SPEED_KNOTS[i]
		var b: Array = SPEED_KNOTS[i + 1]
		if t <= b[0]:
			return lerpf(a[1], b[1], (t - a[0]) / (b[0] - a[0]))
	return SPEED_KNOTS[-1][1]


## Distancia recorrida por el scroll desde t = 0 (integral exacta del perfil lineal).
static func distance_at(t: float) -> float:
	if t <= 0.0:
		return t * float(SPEED_KNOTS[0][1])
	var d := 0.0
	for i in SPEED_KNOTS.size() - 1:
		var t0: float = SPEED_KNOTS[i][0]
		var s0: float = SPEED_KNOTS[i][1]
		var t1: float = SPEED_KNOTS[i + 1][0]
		var s1: float = SPEED_KNOTS[i + 1][1]
		if t <= t0:
			return d
		var tt := minf(t, t1)
		var dt := tt - t0
		d += s0 * dt + 0.5 * (s1 - s0) / (t1 - t0) * dt * dt
		if t <= t1:
			return d
	return d + float(SPEED_KNOTS[-1][1]) * (t - float(SPEED_KNOTS[-1][0]))


static func phase_at(t: float) -> int:
	if t < 15.0:
		return 1
	if t < 30.0:
		return 2
	return 3


## x en pantalla del centro de un obstáculo en el instante t.
static func x_at(ev: Dictionary, t: float) -> float:
	return ev["x0"] - (distance_at(t) - distance_at(ev["spawn_t"])) - ev["own"] * (t - ev["spawn_t"])


## ¿La caja del obstáculo pisa la de la 131 (en x) en el instante t?
static func overlaps_player(ev: Dictionary, t: float, player_half := PLAYER_HALF) -> bool:
	return absf(x_at(ev, t) - PLAYER_X) < player_half + ev["hit"]


## Primer instante (>= spawn_t) en que x(t) baja de x_limit (x es decreciente).
static func time_x_below(ev: Dictionary, x_limit: float) -> float:
	var lo: float = ev["spawn_t"]
	if x_at(ev, lo) < x_limit:
		return lo
	var hi := lo + 1.0
	while x_at(ev, hi) >= x_limit:
		hi += 1.0
	for i in 40:
		var mid := (lo + hi) * 0.5
		if x_at(ev, mid) < x_limit:
			hi = mid
		else:
			lo = mid
	return hi


# --- Planificación ---------------------------------------------------------------

## Avanza la planificación hasta `now`. Devuelve los obstáculos nuevos (ordenados por warn_t).
func update(now: float) -> Array[Dictionary]:
	var created: Array[Dictionary] = []
	_extend_corridor(now + HORIZON)
	while next_decision <= now and next_decision <= cutoff:
		created.append_array(_decide(next_decision))
		next_decision += _interval(next_decision)
		_extend_corridor(next_decision + HORIZON)
	return created


## Carril del corredor libre en el instante t.
func corridor_lane(t: float) -> int:
	for seg in corridor:
		if t >= seg["t0"] and t < seg["t1"]:
			return seg["lane"]
	return corridor[-1]["lane"]


func _extend_corridor(until: float) -> void:
	while corridor[-1]["t1"] < until:
		var last: Dictionary = corridor[-1]
		var t0: float = last["t1"]
		var phase := phase_at(t0)
		var seg_len := rng.randf_range(1.6, 2.6)
		if phase == 2:
			seg_len = rng.randf_range(1.1, 2.0)
		elif phase == 3:
			seg_len = rng.randf_range(0.95, 1.8)
		seg_len *= 1.0 + 0.15 * assist
		var lane: int = last["lane"]
		# Cambia de carril a menudo para que el jugador tenga que moverse.
		if rng.randf() < 0.65:
			if lane == 0:
				lane = 1
			elif lane == LANES - 1:
				lane = LANES - 2
			else:
				lane += 1 if rng.randf() < 0.5 else -1
		corridor.append({"lane": lane, "t0": t0, "t1": t0 + seg_len})


func _interval(t: float) -> float:
	var span := Vector2(1.25, 1.65)
	match phase_at(t):
		2:
			span = Vector2(0.85, 1.15)
		3:
			span = Vector2(0.72, 0.98)
	return rng.randf_range(span.x, span.y) * (1.0 + 0.14 * assist)


## Una oleada: 1 o 2 obstáculos que respetan el corredor.
func _decide(t: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var phase := phase_at(t)
	# PumaKatari obligatorio en la fase 3 (con aviso largo).
	if phase == 3 and not puma_times.is_empty() and t >= puma_times[0]:
		var puma := _try_place("pumakatari", t, PUMA_WARN_LEAD, _shuffled_lanes())
		if not puma.is_empty():
			puma_times.remove_at(0)
			out.append(puma)
			return out
	var count := 1
	var double_chance: float = [0.0, 0.0, 0.45, 0.55][phase] * (1.0 - 0.25 * assist)
	if rng.randf() < double_chance:
		count = 2
	var lanes := _shuffled_lanes()
	# Obra en la vía (fase 3): barrera + conos lado a lado.
	if phase == 3 and rng.randf() < 0.28:
		for kind in ["barrera", "conos"]:
			var ev := _try_place(kind, t, WARN_LEAD, lanes)
			if not ev.is_empty():
				out.append(ev)
				lanes.erase(ev["lane"])
		return out
	for i in count:
		var ev := _try_place(_pick_kind(phase), t, WARN_LEAD, lanes)
		if ev.is_empty():
			continue
		out.append(ev)
		lanes.erase(ev["lane"])
	return out


func _pick_kind(phase: int) -> String:
	var roll := rng.randf()
	match phase:
		1:
			return CARS[rng.randi() % CARS.size()]
		2:
			if roll < 0.14:
				return "micro_azul"
			if roll < 0.32:
				return ["minibus_celeste", "minibus_rojo"][rng.randi() % 2]
			if roll < 0.42:
				return "conos"
			return CARS[rng.randi() % CARS.size()]
	if roll < 0.12:
		return "micro_azul"
	if roll < 0.26:
		return ["minibus_celeste", "minibus_rojo"][rng.randi() % 2]
	if roll < 0.40:
		return "conos"
	if roll < 0.48:
		return "barrera"
	return CARS[rng.randi() % CARS.size()]


func _shuffled_lanes() -> Array[int]:
	var lanes: Array[int] = [0, 1, 2]
	for i in range(lanes.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp := lanes[i]
		lanes[i] = lanes[j]
		lanes[j] = tmp
	return lanes


## Intenta colocar un obstáculo en el primer carril válido. Devuelve {} si no cabe.
func _try_place(kind: String, decision_t: float, lead: float, lanes: Array[int]) -> Dictionary:
	for lane in lanes:
		var ev := _make(kind, lane, decision_t, lead)
		if _respects_corridor(ev) and _spaced_in_lane(ev):
			events.append(ev)
			return ev
	return {}


func _make(kind: String, lane: int, decision_t: float, lead: float) -> Dictionary:
	var spec: Dictionary = KINDS[kind]
	var own_span: Vector2 = spec["own"]
	_serial += 1
	var ev := {
		"id": _serial,
		"kind": kind,
		"lane": lane,
		"warn_t": decision_t,
		"spawn_t": decision_t + lead,
		"x0": SPAWN_EDGE + float(spec["half"]),
		# Velocidad del tráfico que viene de frente hacia la izquierda.
		# Se suma al desplazamiento relativo de la calzada.
		"own": rng.randf_range(own_span.x, own_span.y),
		"half": float(spec["half"]),
		"hit": float(spec["hit"]),
	}
	ev["tin"] = time_x_below(ev, PLAYER_X + PLAYER_HALF + ev["hit"])
	ev["tout"] = time_x_below(ev, PLAYER_X - PLAYER_HALF - ev["hit"])
	ev["t_gone"] = time_x_below(ev, -260.0)
	return ev


func _respects_corridor(ev: Dictionary) -> bool:
	var a: float = ev["tin"] - PAD
	var b: float = ev["tout"] + PAD
	for seg in corridor:
		if seg["t1"] + TRANS < a or seg["t0"] - TRANS > b:
			continue
		if seg["lane"] == ev["lane"]:
			return false
	# El corredor tiene que llegar más allá de la ocupación (si no, se planifica después).
	return corridor[-1]["t1"] > b + TRANS


## No se encima con el anterior del mismo carril (velocidades distintas: se revisa en ambos extremos).
func _spaced_in_lane(ev: Dictionary) -> bool:
	for other in events:
		if other["lane"] != ev["lane"]:
			continue
		var t_end: float = other["t_gone"]
		if t_end <= ev["spawn_t"]:
			continue
		for t in [ev["spawn_t"], t_end]:
			var gap: float = (x_at(ev, t) - ev["half"]) - (x_at(other, t) + other["half"])
			if gap < 28.0:
				return false
	return true


## ¿Algún obstáculo ocupa el carril a la altura de la 131 en el instante t?
func lane_blocked(lane: int, t: float, player_half := PLAYER_HALF) -> bool:
	for ev in events:
		if ev["lane"] == lane and t >= ev["spawn_t"] and overlaps_player(ev, t, player_half):
			return true
	return false


## Replanifica desde el instante t sin obstáculos previos (atajo de tests y capturas).
func fast_forward(t: float) -> void:
	events.clear()
	corridor.clear()
	corridor.append({"lane": 1, "t0": t - 10.0, "t1": t + 2.4})
	next_decision = t + 0.4
	var keep: Array[float] = []
	for p in puma_times:
		if p >= t:
			keep.append(p)
	puma_times = keep


## Borra los obstáculos que ya salieron de pantalla (para no crecer sin fin).
func forget_before(t: float) -> void:
	var keep: Array[Dictionary] = []
	for ev in events:
		if ev["tout"] + 3.0 > t:
			keep.append(ev)
	events = keep
	while corridor.size() > 2 and corridor[0]["t1"] < t - 5.0:
		corridor.remove_at(0)
