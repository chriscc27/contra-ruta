extends Node2D
## DOMINGO · FINAL B · «¡A Contra-Ruta!» — persecución arcade de 45 s en la 131.
##
## Vista lateral con parallax al amanecer (cielo fijo → ladera → casas → calle). La 131 de
## Don Torrico avanza hacia la derecha; el tráfico viene de frente hacia la izquierda.
## - W/S o Flechas: cambio de carril (tween de 0.15 s, con buffer de entrada).
## - X/Espacio: bocina/voceo (recarga de 4 s). Los taxis y minibuses del tráfico pueden
##   ayudar a frenar a las vagonetas, cambiando de carril solo si hay espacio detrás de la 131.
## - 3 LLANTAS (impactos). Al tercero la 131 pincha y la fuga se reinicia al instante, sin
##   recargar el tramo (y con un poco menos de tráfico: se gana al 2º–3er intento).
## - PERSECUCIÓN: las vagonetas negras vienen desde atrás; si el medidor llega al tope, te
##   embisten (1 impacto). La policía solo atiende el reporte: nunca es el enemigo.
## - Obstáculos y corredor libre garantizado: FugaGenerator.
## Señales hacia Main: stage_completed, retry_requested (no se usa: la fuga se reinicia sola),
## menu_requested.

signal stage_completed
@warning_ignore("unused_signal")
signal retry_requested
signal menu_requested

const AUDIO_SCRIPT := preload("res://scripts/core/GameAudio.gd")
const THEME := preload("res://assets/ui/game_theme.tres")
const DIALOGUE_FILE := "res://data/dialogues/domingo_fuga.json"
const FUGA_ART := "res://assets/sprites/environments/fuga/%s.png"
const VEHICLE_ART := "res://assets/sprites/vehicles/v2/%s.png"
const SAMUEL_SHEETS := ["res://assets/sprites/characters/samuel_noche_32x48.png", "res://assets/sprites/characters/samuel_villca_32x48.png"]

## Geometría (medida en fuga_calle.png: la calle ocupa y 176-360 de la pantalla).
const STREET_Y := 176.0
const LADERA_Y := 18.0
const CASAS_Y := 0.0
## Línea de ruedas de cada carril (0 arriba, 1 medio, 2 abajo) y de la acera superior.
const LANE_Y := [238.0, 282.0, 326.0]
const SIDEWALK_Y := 196.0
const LANE_TOLERANCE := 20.0
const LANE_TIME := 0.15
const INPUT_BUFFER := 0.22
const PLAYER_X := FugaGenerator.PLAYER_X
const RUN_TIME := FugaGenerator.RUN_TIME

const MAX_HEALTH := 3
const INVULN_TIME := 1.2
const HORN_COOLDOWN := 4.0
## Aliados tomados del trafico existente, sin spawns adicionales.
const ALLY_KINDS := ["taxi_blanco", "taxi_radio", "minibus_celeste", "minibus_rojo"]
const ALLY_RANGE := Vector2(-170.0, 215.0)
const ALLY_DROP := 60.0
const ALLY_BLOCK := 2.0
const ALLY_MERGE_TIME := 0.28
const PURSUIT_START := 6.0
const PURSUIT_ENTRY := 22.0
const PURSUIT_RATE := [0.0, 2.6, 4.0, 5.6]
const PURSUIT_HIT := 8.0
const PURSUIT_HONK := 5.0
const RAM_RESET := 42.0
const SECOND_VAGONETA_T := 30.0
## Reloj: 06:07 → 06:52 (montaje arcade: un minuto narrativo por segundo).
const CLOCK_START := 6 * 60 + 7
const BRAKE_TIME := 2.0
const RADIO_STOP_X := 330.0
## Intro: momentos clave (s).
const INTRO_TORRICO := 1.5
const INTRO_SAMUEL := 2.05
const COUNT_START := 2.4
const COUNT_STEP := 0.5
const RESTART_PANEL_TIME := 2.2

enum State { INTRO, RUN, RESTART, OUTRO, DONE }

var audio: Node
var player = null
var data: Dictionary = {}
var state: State = State.INTRO
var paused := false
## Solo tests: la 131 no recibe daño.
var invincible := false
## true cuando ya se emitió stage_completed.
var completed := false

var gen: FugaGenerator
var seed_base := 0
var restarts := 0
var run_t := 0.0
var intro_t := 0.0
var restart_t := 0.0
var outro_t := 0.0
var speed := 0.0
var vis_dist := 0.0
var health := MAX_HEALTH
var invuln := 0.0
var horn_cd := 0.0
var horns_used := 0
var hits_taken := 0
var pursuit := 0.0
var block_t := 0.0
var vag_entered := false
var lane := 1
var lane_k := 1.0
var lane_from_y := 0.0
var buffered_dir := 0
var buffer_t := 0.0
var shake := 0.0
var brake_speed := 0.0
var celebrated := false
var ram_pending := false

var mundo: Node2D
var calzada: Node2D
var fx_back: Node2D
var layers: Array[Sprite2D] = []
var bus: Node2D
var bus_sprite: Sprite2D
var samuel: Sprite2D
var dust: CPUParticles2D
var torrico_bubble: SpeechBubble
var samuel_bubble: SpeechBubble
var speed_lines: SpeedLines
var avisos: Avisos
var police_lights: PoliceLights
var engine: FugaEngineLoop
var radio: Sprite2D
var obstacles: Array[Dictionary] = []
var pending: Array[Dictionary] = []
var allies: Array[Dictionary] = []
var vags: Array[Dictionary] = []

var ui_layer: CanvasLayer
var ui: Control
var hud: HudCanvas
var clock_label: Label
var hint_box: Control
var hint_label: Label
var sub_box: Control
var big_label: Label
var restart_panel: Control
var pause_menu: Control
var pause_buttons: Array[Button] = []
var horn_label: Label

var _marks: Dictionary = {}
var _bubble_timers := {"torrico": 0.0, "samuel": 0.0}
var _bark_t := 8.0
var _heart_t := 0.0
var _lane_pick_t := 0.0
var _anim_t := 0.0
var _rng := RandomNumberGenerator.new()
var _hint_tween: Tween
## La vagoneta frena por el tráfico lento como mucho cada 1.5 s.
var _brake_until := 0.0


func _ready() -> void:
	if FileAccess.file_exists(DIALOGUE_FILE):
		data = JSON.parse_string(FileAccess.get_file_as_string(DIALOGUE_FILE))
	if audio == null:
		audio = AUDIO_SCRIPT.new()
		add_child(audio)
	if is_instance_valid(audio) and audio.has_method("play_music"):
		audio.play_music("res://assets/audio/music/CONTRA-RUTA.mp3", 0.6, -14.0)
	GameManager.ending = GameManager.Ending.B_CONTRARUTA
	_rng.randomize()
	seed_base = _rng.randi()
	gen = FugaGenerator.new(seed_base, 0)
	_build_world()
	_build_ui()
	engine = FugaEngineLoop.new()
	engine.audio = audio
	add_child(engine)
	_reset_run()
	_start_intro(false)


# --- Construcción -----------------------------------------------------------------

## Textura del juego o, si el arte todavía no existe, un bloque de color del mismo tamaño.
func _tex(path: String, fallback_size: Vector2i, color: Color) -> Texture2D:
	if ResourceLoader.exists(path):
		var t: Texture2D = load(path)
		if t:
			return t
	var img := Image.create(fallback_size.x, fallback_size.y, false, Image.FORMAT_RGBA8)
	img.fill(color)
	return ImageTexture.create_from_image(img)


func _build_world() -> void:
	var sky := Sprite2D.new()
	sky.name = "Cielo"
	sky.centered = false
	sky.texture = _tex(FUGA_ART % "fuga_cielo", Vector2i(640, 360), Color("e7a184"))
	add_child(sky)
	mundo = Node2D.new()
	mundo.name = "Mundo"
	add_child(mundo)
	police_lights = PoliceLights.new()
	layers.append(_scroll_layer("fuga_ladera", Vector2i(640, 160), Color(0.42, 0.33, 0.45, 0.0), LADERA_Y))
	mundo.add_child(police_lights)
	layers.append(_scroll_layer("fuga_casas", Vector2i(1280, 176), Color(0.3, 0.24, 0.3, 0.0), CASAS_Y))
	layers.append(_scroll_layer("fuga_calle", Vector2i(640, 184), Color("4b4650"), STREET_Y))
	fx_back = Node2D.new()
	fx_back.name = "OndasBocina"
	mundo.add_child(fx_back)
	calzada = Node2D.new()
	calzada.name = "Calzada"
	calzada.y_sort_enabled = true
	mundo.add_child(calzada)
	speed_lines = SpeedLines.new()
	mundo.add_child(speed_lines)
	avisos = Avisos.new()
	avisos.font = THEME.default_font
	mundo.add_child(avisos)
	_build_bus()
	for i in 2:
		var s := _vehicle_sprite("vagoneta_valdivia", false)
		s.name = "Vagoneta%d" % (i + 1)
		var lights := Headlights.new()
		lights.position = Vector2(58, -18)
		s.add_child(lights)
		calzada.add_child(s)
		vags.append({"sprite": s, "x": -260.0, "y": float(LANE_Y[2 - i * 2]), "lane": 2 - i * 2, "ram": 0.0})


func _scroll_layer(art: String, size: Vector2i, color: Color, y: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.name = art.to_pascal_case()
	s.centered = false
	s.texture = _tex(FUGA_ART % art, size, color)
	s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	s.region_enabled = true
	s.region_rect = Rect2(0, 0, 680, s.texture.get_height())
	s.position = Vector2(-20, y)
	mundo.add_child(s)
	return s


func _vehicle_sprite(kind: String, left: bool) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = _tex(VEHICLE_ART % (kind + ("_izq" if left else "")), Vector2i(228, 46), Color("6c6873"))
	s.hframes = 2
	s.offset = Vector2(0, -s.texture.get_height() / 2.0 + 1.0)
	return s


func _build_bus() -> void:
	bus = Node2D.new()
	bus.name = "La131"
	bus.position = Vector2(PLAYER_X, LANE_Y[1])
	calzada.add_child(bus)
	bus_sprite = _vehicle_sprite("minibus_131", false)
	bus.add_child(bus_sprite)
	samuel = Sprite2D.new()
	samuel.name = "Samuel"
	for path in SAMUEL_SHEETS:
		if ResourceLoader.exists(path):
			samuel.texture = load(path)
			break
	samuel.hframes = 4
	samuel.vframes = 8
	samuel.frame = 24
	samuel.offset = Vector2(0, -24)
	samuel.position = _samuel_spot()
	bus.add_child(samuel)
	dust = CPUParticles2D.new()
	dust.name = "Polvo"
	dust.amount = 26
	dust.lifetime = 0.6
	dust.position = Vector2(-50, -3)
	dust.direction = Vector2(-1, -0.3)
	dust.spread = 22.0
	dust.gravity = Vector2(0, -24)
	dust.initial_velocity_min = 50.0
	dust.initial_velocity_max = 120.0
	dust.scale_amount_min = 2.0
	dust.scale_amount_max = 4.0
	dust.local_coords = false
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.86, 0.74, 0.64, 0.6))
	ramp.set_color(1, Color(0.86, 0.74, 0.64, 0.0))
	dust.color_ramp = ramp
	dust.emitting = false
	bus.add_child(dust)
	torrico_bubble = _bubble(bus, Vector2(46, -66))
	samuel_bubble = _bubble(bus, _samuel_spot() + Vector2(-6, -50))


## Samuel colgado de la pisadera, en la puerta corrediza de la 131.
func _samuel_spot() -> Vector2:
	return Vector2(-6, -7)


func _bubble(parent: Node2D, at: Vector2) -> SpeechBubble:
	var b := SpeechBubble.new()
	b.text = ""
	b.font_size = 16
	b.position = at
	b.z_index = 40
	b.hide()
	parent.add_child(b)
	return b


func _build_ui() -> void:
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 5
	add_child(ui_layer)
	ui = Control.new()
	ui.theme = THEME
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(ui)
	hud = HudCanvas.new()
	ui.add_child(hud)
	UIKit.label(hud, "LLANTAS", Vector2(10, 1), Vector2(110, 20), 16, UIKit.GOLD)
	clock_label = UIKit.label(hud, _clock_text(CLOCK_START), Vector2(172, 1), Vector2(60, 20), 16, UIKit.GOLD_BRIGHT)
	var goal := UIKit.label(hud, "RADIO COMUNITARIA  »  06:52", Vector2(236, 1), Vector2(236, 20), 16, UIKit.INK)
	goal.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	UIKit.label(hud, "PERSECUCIÓN", Vector2(492, 1), Vector2(140, 20), 16, Color("e58a76"))
	horn_label = UIKit.label(hud, "BOCINA", Vector2(32, 337), Vector2(124, 20), 16, UIKit.INK)
	hint_box = Control.new()
	hint_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_box.modulate.a = 0.0
	ui.add_child(hint_box)
	UIKit.rect(hint_box, Vector2(90, 44), Vector2(460, 24), Color(0.05, 0.06, 0.09, 0.88))
	UIKit.rect(hint_box, Vector2(90, 67), Vector2(460, 1), Color("a58a60"))
	hint_label = UIKit.label(hint_box, "", Vector2(94, 46), Vector2(452, 20), 16, UIKit.GOLD_BRIGHT)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_box = Control.new()
	sub_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sub_box.modulate.a = 0.0
	ui.add_child(sub_box)
	big_label = UIKit.label(ui, "", Vector2(0, 112), Vector2(640, 44), 32, UIKit.GOLD_BRIGHT)
	big_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	big_label.add_theme_color_override("font_outline_color", Color("10131c"))
	big_label.add_theme_constant_override("outline_size", 8)


# --- Estado de la carrera --------------------------------------------------------------

## Deja la fuga en su segundo 0 (salud, persecución, tráfico). No toca el intento.
func _reset_run() -> void:
	run_t = 0.0
	speed = 0.0
	health = MAX_HEALTH
	invuln = 0.0
	horn_cd = 0.0
	pursuit = 0.0
	block_t = 0.0
	vag_entered = false
	ram_pending = false
	celebrated = false
	lane = 1
	lane_k = 1.0
	buffered_dir = 0
	bus.position.y = LANE_Y[1]
	bus_sprite.modulate = Color.WHITE
	samuel.modulate = Color.WHITE
	bus_sprite.rotation = 0.0
	samuel.position = _samuel_spot()
	_marks.clear()
	_brake_until = 0.0
	_bark_t = 8.0
	gen.reset(seed_base + restarts * 7919, mini(restarts, 2))
	for o in obstacles:
		o["node"].queue_free()
	obstacles.clear()
	pending.clear()
	avisos.items.clear()
	_clear_allies()
	for v in vags:
		v["x"] = -260.0
		v["yielding"] = false
		v["ram"] = 0.0
		v["sprite"].position.x = -260.0
	if is_instance_valid(radio):
		radio.queue_free()
	radio = null
	police_lights.alpha = 1.0


func _clear_allies() -> void:
	for a in allies:
		for key in ["marker", "bubble"]:
			if is_instance_valid(a[key]):
				a[key].queue_free()
	allies.clear()


func assist_level() -> int:
	return mini(restarts, 2)


func lane_y(index: int) -> float:
	return LANE_Y[clampi(index, 0, LANE_Y.size() - 1)]


func phase() -> int:
	return FugaGenerator.phase_at(run_t)


# --- Intro y reinicio ----------------------------------------------------------------

func _start_intro(after_restart: bool) -> void:
	state = State.INTRO
	intro_t = COUNT_START if after_restart else 0.0
	if not after_restart:
		samuel.position = _samuel_spot() + Vector2(-14, -58)


func _process_intro(delta: float) -> void:
	var prev := intro_t
	intro_t += delta
	engine.throttle = 0.12 + (0.25 if intro_t > COUNT_START else 0.0)
	speed = 0.0
	# Samuel baja del techo a la pisadera.
	if intro_t < 1.45:
		var k := clampf((intro_t - 1.0) / 0.45, 0.0, 1.0)
		samuel.position = (_samuel_spot() + Vector2(-14, -58)).lerp(_samuel_spot(), k) + Vector2(0, -sin(k * PI) * 10.0)
	elif prev < 1.45:
		samuel.position = _samuel_spot()
		audio.play("footstep")
	if _crossed(prev, INTRO_TORRICO):
		_say_line("torrico", _line("fuga_intro", 0, "¡Agárrate, Sam!"), 1.6)
		audio.play("horn", 0.0, -4.0)
	if _crossed(prev, INTRO_SAMUEL):
		_say_line("samuel", _line("fuga_intro", 1, "¡Dale, padrino, dale!"), 1.4)
	for i in 3:
		if _crossed(prev, COUNT_START + COUNT_STEP * i):
			_big(str(3 - i), COUNT_STEP - 0.05)
			audio.play("blip", 0.0, 4.0)
	# Motor acelerando en el sitio.
	bus_sprite.position = Vector2(0, roundf(sin(intro_t * 40.0) * 0.6)) if intro_t > COUNT_START else Vector2.ZERO
	if intro_t >= COUNT_START + COUNT_STEP * 3:
		_go()


func _crossed(prev: float, mark: float) -> bool:
	return prev < mark and intro_t >= mark


func skip_intro() -> void:
	if state == State.INTRO:
		samuel.position = _samuel_spot()
		_go()


func _go() -> void:
	state = State.RUN
	samuel.position = _samuel_spot()
	_big("¡YA!", 0.7)
	audio.play("tire_screech", 0.05, -4.0)
	audio.play("horn", 0.0, -2.0)


func _flat_tire() -> void:
	restarts += 1
	hits_taken += 1
	audio.play("tire_screech")
	audio.play("crash", 0.05)
	shake = 9.0
	_reset_run()
	_clear_hint()
	state = State.RESTART
	restart_t = 0.0
	_show_restart_panel()


func _show_restart_panel() -> void:
	if is_instance_valid(restart_panel):
		restart_panel.queue_free()
	restart_panel = Control.new()
	restart_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(restart_panel)
	UIKit.rect(restart_panel, Vector2(100, 116), Vector2(440, 108), Color("a58a60"))
	UIKit.rect(restart_panel, Vector2(102, 118), Vector2(436, 104), Color(0.06, 0.08, 0.11, 0.97))
	var lines: Array = data.get("fuga_pinchazo", [])
	var entry: Dictionary = lines[(restarts - 1) % lines.size()] if not lines.is_empty() else {"speaker": "¡PINCHAMOS!", "text": "¡Otra vez, que todavía llegamos!"}
	var title := UIKit.label(restart_panel, str(entry.get("speaker", "")), Vector2(114, 120), Vector2(412, 40), 32, UIKit.RED)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var body := UIKit.label(restart_panel, str(entry.get("text", "")), Vector2(116, 160), Vector2(408, 40), 16, UIKit.INK)
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var foot := UIKit.label(restart_panel, "La fuga vuelve a empezar  ·  E para seguir", Vector2(116, 200), Vector2(408, 20), 16, UIKit.MUTED)
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _process_restart(delta: float) -> void:
	restart_t += delta
	engine.throttle = 0.1
	if restart_t >= RESTART_PANEL_TIME:
		_end_restart_panel()


func _end_restart_panel() -> void:
	if is_instance_valid(restart_panel):
		restart_panel.queue_free()
	restart_panel = null
	_start_intro(true)


# --- Bucle --------------------------------------------------------------------------

func _process(delta: float) -> void:
	if paused:
		return
	_anim_t += delta
	match state:
		State.INTRO:
			_process_intro(delta)
		State.RESTART:
			_process_restart(delta)
		State.RUN:
			_process_run(delta)
		State.OUTRO:
			_process_outro(delta)
	_update_bubbles(delta)
	_update_visuals(delta)
	_update_hud()


func _process_run(delta: float) -> void:
	run_t += delta
	speed = FugaGenerator.speed_at(run_t) * clampf(run_t / 0.6, 0.15, 1.0)
	engine.throttle = clampf(speed / 310.0, 0.0, 1.0)
	invuln = maxf(0.0, invuln - delta)
	horn_cd = maxf(0.0, horn_cd - delta)
	buffer_t = maxf(0.0, buffer_t - delta)
	if buffer_t <= 0.0:
		buffered_dir = 0
	_update_lane(delta)
	for ev in gen.update(run_t):
		pending.append(ev)
		if ev["kind"] == "pumakatari":
			_hint("¡PUMAKATARI EN EL CARRIL %s! Cámbiate a tiempo." % ["DE ARRIBA", "DEL MEDIO", "DE ABAJO"][ev["lane"]], UIKit.RED, 2.4)
			audio.play("horn", 0.0, -6.0)
	_spawn_pending()
	_update_obstacles()
	_check_collisions()
	if state != State.RUN:
		return
	_update_pursuit(delta)
	if state != State.RUN:
		return
	_update_allies(delta)
	_update_vagonetas(delta)
	_update_radio()
	_script_events()
	gen.forget_before(run_t)
	if run_t >= RUN_TIME:
		_start_outro()


func _update_lane(delta: float) -> void:
	_try_consume_buffer()
	if lane_k < 1.0:
		lane_k = minf(1.0, lane_k + delta / LANE_TIME)
		var e := lane_k * lane_k * (3.0 - 2.0 * lane_k)
		bus.position.y = lerpf(lane_from_y, lane_y(lane), e)
		bus_sprite.rotation = sin(lane_k * PI) * 0.05 * signf(lane_y(lane) - lane_from_y)
	else:
		bus.position.y = lane_y(lane)
		bus_sprite.rotation = 0.0


func queue_lane(dir: int) -> void:
	buffered_dir = dir
	buffer_t = INPUT_BUFFER
	_try_consume_buffer()


func _try_consume_buffer() -> void:
	if buffered_dir == 0 or lane_k < 0.55:
		return
	var target := clampi(lane + buffered_dir, 0, LANE_Y.size() - 1)
	buffered_dir = 0
	if target == lane:
		return
	lane_from_y = bus.position.y
	lane = target
	lane_k = 0.0


# --- Obstáculos ----------------------------------------------------------------------

func _spawn_pending() -> void:
	var still: Array[Dictionary] = []
	avisos.items.clear()
	for ev in pending:
		if ev["spawn_t"] <= run_t:
			_spawn_obstacle(ev)
		else:
			still.append(ev)
			avisos.items.append({"y": lane_y(ev["lane"]) - 20.0, "kind": ev["kind"]})
	pending = still


func _spawn_obstacle(ev: Dictionary) -> void:
	var kind: String = ev["kind"]
	var node: Node2D
	match kind:
		"conos":
			node = Node2D.new()
			var cone_tex := _tex(FUGA_ART % "cono", Vector2i(16, 24), Color("f07a2a"))
			for i in 3:
				var c := Sprite2D.new()
				c.texture = cone_tex
				c.offset = Vector2(0, -cone_tex.get_height() / 2.0)
				c.position = Vector2(-24 + i * 24, [-2.0, 3.0, -1.0][i])
				node.add_child(c)
		"barrera":
			var b := Sprite2D.new()
			b.texture = _tex(FUGA_ART % "barrera_obra", Vector2i(48, 36), Color("e8c040"))
			b.offset = Vector2(0, -b.texture.get_height() / 2.0)
			node = b
		_:
			node = _vehicle_sprite(kind, true)
	node.name = "%s_%d" % [kind, ev["id"]]
	node.position = Vector2(roundf(FugaGenerator.x_at(ev, run_t)), lane_y(ev["lane"]))
	calzada.add_child(node)
	var obstacle := {"ev": ev, "node": node, "knocked": false}
	obstacles.append(obstacle)
	if kind in ALLY_KINDS:
		_register_traffic_ally(obstacle)


func _update_obstacles() -> void:
	var keep: Array[Dictionary] = []
	for o in obstacles:
		var ev: Dictionary = o["ev"]
		var node: Node2D = o["node"]
		o["previous_x"] = node.position.x
		var x := FugaGenerator.x_at(ev, run_t)
		if x < -ev["half"] - 60.0:
			node.queue_free()
			continue
		node.position.x = roundf(x)
		_animate_wheels(node, 0.0)
		keep.append(o)
	obstacles = keep


func _animate_wheels(node: Node2D, phase_offset: float) -> void:
	if node is Sprite2D and (node as Sprite2D).hframes > 1:
		(node as Sprite2D).frame = int(_anim_t * 14.0 + phase_offset) % 2


func _check_collisions() -> void:
	if invuln > 0.0:
		return
	var half := FugaGenerator.PLAYER_HALF - 4.0 * assist_level()
	for o in obstacles:
		if o["knocked"]:
			continue
		var ev: Dictionary = o["ev"]
		if absf(bus.position.y - float(o["node"].position.y)) >= LANE_TOLERANCE:
			continue
		if FugaGenerator.overlaps_player(ev, run_t, half):
			_knock(o)
			_take_hit("choque", Vector2(PLAYER_X + 50.0, bus.position.y - 20.0))
			return


## El obstáculo chocado sale despedido (sin volver a golpear).
func _knock(o: Dictionary) -> void:
	o["knocked"] = true
	var node: Node2D = o["node"]
	var tw := node.create_tween().set_parallel(true)
	tw.tween_property(node, "rotation", -0.22 if node.position.y > bus.position.y else 0.22, 0.25)
	tw.tween_property(node, "modulate:a", 0.0, 0.55).set_delay(0.15)
	tw.tween_property(node, "position:y", node.position.y + (10.0 if node.position.y >= bus.position.y else -10.0), 0.3)


func _take_hit(source: String, at: Vector2) -> void:
	if invincible or state != State.RUN:
		return
	invuln = INVULN_TIME
	shake = 7.0
	audio.play("crash", 0.08)
	audio.play("spark", 0.1, -4.0)
	_sparks(at)
	health -= 1
	if health <= 0:
		_flat_tire()
		return
	hits_taken += 1
	if source != "embestida":
		pursuit = minf(99.0, pursuit + PURSUIT_HIT)
	var pool := "fuga_rams" if source == "embestida" else "fuga_hits"
	var lines: Array = data.get(pool, [])
	if not lines.is_empty():
		var entry: Dictionary = lines[_rng.randi() % lines.size()]
		_say_line("samuel" if str(entry.get("speaker", "")) == "SAMUEL" else "torrico", str(entry.get("text", "")), 1.4)
	if health == 1:
		_hint("¡Última llanta! Un golpe más y pinchamos.", UIKit.RED, 2.2)


func _sparks(at: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.position = at
	p.z_index = 30
	p.amount = 26
	p.one_shot = true
	p.explosiveness = 1.0
	p.lifetime = 0.45
	p.direction = Vector2(-0.4, -1)
	p.spread = 120.0
	p.initial_velocity_min = 70.0
	p.initial_velocity_max = 170.0
	p.gravity = Vector2(-120, 320)
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.0
	var ramp := Gradient.new()
	ramp.set_color(0, Color("fff3b0"))
	ramp.set_color(1, Color(1.0, 0.45, 0.15, 0.0))
	p.color_ramp = ramp
	mundo.add_child(p)
	p.emitting = true
	get_tree().create_timer(0.8, false).timeout.connect(p.queue_free)


# --- Persecución (vagonetas de Valdivia) ------------------------------------------

func _update_pursuit(delta: float) -> void:
	if not vag_entered and run_t >= PURSUIT_START:
		vag_entered = true
		pursuit = maxf(pursuit, PURSUIT_ENTRY)
		audio.play("tire_screech", 0.05, -6.0)
		_hint(_line("fuga_hints", 2, "¡Las vagonetas de Valdivia! Que no te emparejen."), Color("e58a76"), 3.2)
	if not vag_entered:
		return
	if block_t > 0.0:
		block_t -= delta
		pursuit = maxf(0.0, pursuit - 16.0 * delta)
	else:
		pursuit += float(PURSUIT_RATE[phase()]) * (1.0 - 0.15 * assist_level()) * delta
	if pursuit >= 100.0:
		pursuit = 100.0
		if invuln <= 0.0 and _vag_adjacent(vags[0]):
			_ram()
	if pursuit > 80.0:
		_heart_t -= delta
		if _heart_t <= 0.0:
			_heart_t = 0.75
			audio.play("heartbeat", 0.0, -4.0)


## ¿La vagoneta ya está emparejada al costado de la 131 (carril vecino y a su altura)?
func _vag_adjacent(v: Dictionary) -> bool:
	return absi(int(v["lane"]) - lane) == 1 and absf(float(v["y"]) - lane_y(int(v["lane"]))) < 4.0 and float(v["x"]) >= _vag_target_x(0) - 14.0


## La vagoneta de adelante se cruza contra la 131: un impacto.
func _ram() -> void:
	var v: Dictionary = vags[0]
	var dir := signf(bus.position.y - float(v["y"]))
	var tw := create_tween()
	tw.tween_method(func(k: float): v["ram"] = k * dir * 22.0, 0.0, 1.0, 0.12)
	tw.tween_method(func(k: float): v["ram"] = k * dir * 22.0, 1.0, 0.0, 0.3)
	_take_hit("embestida", Vector2(PLAYER_X - 30.0, bus.position.y - 24.0))
	if state == State.RUN:
		pursuit = RAM_RESET
		_hint("¡Te embistieron! Pide ayuda a un auto con la marca X.", Color("e58a76"), 2.4)


func _vag_target_x(i: int) -> float:
	var k := pursuit / 100.0
	if i == 0:
		return lerpf(-150.0, PLAYER_X - 34.0, k)
	return lerpf(-175.0, PLAYER_X - 112.0, k)


func _update_vagonetas(delta: float) -> void:
	_lane_pick_t -= delta
	var pick := _lane_pick_t <= 0.0
	if pick:
		_lane_pick_t = 0.12
	for i in vags.size():
		var v: Dictionary = vags[i]
		var active := vag_entered and (i == 0 or run_t >= SECOND_VAGONETA_T) and state == State.RUN
		if i == 1 and active and not _marks.has("vag2"):
			_marks["vag2"] = true
			_hint("¡Otra vagoneta más! ¡Y hay obras en la bajada!", Color("e58a76"), 2.6)
			audio.play("tire_screech", 0.05, -6.0)
		if pick and active:
			_pick_vag_lane(i)
		var target := _vag_target_x(i) if active else -260.0
		if active and v.get("yielding", false):
			target = minf(target, PLAYER_X - 230.0)
		var room := _vag_room_x(i, float(v["y"]))
		if active and room < target and float(v["x"]) >= room - 20.0:
			for a in allies:
				if a["state"] == "active" and not a.get("helped", false) and float(a["x"]) > -100.0 and absf(float(v["y"]) - float(a["node"].position.y)) < 36.0 and absf(room - (float(a["x"]) - float(a["source"]["ev"]["half"]) - 76.0)) < 4.0:
					a["helped"] = true
					pursuit = maxf(0.0, pursuit - ALLY_DROP)
					block_t = maxf(block_t, ALLY_BLOCK)
					ram_pending = false
					audio.play("tire_screech", 0.0, -5.0)
					_hint("¡Frenaron! ¡Sigue, Torrico!", UIKit.GREEN, 2.0)
		target = minf(target, room)
		var x: float = v["x"]
		# Frena rápido (aliado, choque, 131 en su carril), alcanza despacio.
		x = minf(move_toward(x, target, (620.0 if target < x else 150.0) * delta), _vag_room_x(i, float(v["y"])))
		v["x"] = x
		var next_y := move_toward(float(v["y"]), lane_y(int(v["lane"])), 150.0 * delta)
		if _vag_path_clear(i, Vector2(x, float(v["y"])), Vector2(x, next_y), 0.0):
			v["y"] = next_y
		x = minf(x, _vag_room_x(i, float(v["y"])))
		v["x"] = x
		var s: Sprite2D = v["sprite"]
		s.position = Vector2(roundf(x), roundf(float(v["y"]) + float(v["ram"])))
		s.visible = x > -230.0
		_animate_wheels(s, float(i))


## x máxima a la que puede ir la vagoneta i sin encimarse con la 131, la otra vagoneta
## o un aliado que comparta su altura (nunca se dibujan uno dentro del otro).
func _vag_room_x(i: int, y: float) -> float:
	var room := INF
	if absf(y - bus.position.y) < 36.0:
		room = minf(room, PLAYER_X - 67.0 - 64.0)
	if i == 1 and absf(y - float(vags[0]["y"])) < 36.0:
		room = minf(room, float(vags[0]["x"]) - 128.0)
	var vx: float = vags[i]["x"]
	for o in obstacles:
		if o["knocked"] or absf(y - float(o["node"].position.y)) >= 36.0:
			continue
		var ox: float = o["node"].position.x
		var previous: float = o.get("previous_x", ox)
		var half: float = o["ev"]["half"]
		# Barrido del trafico: tampoco puede saltar de un lado al otro entre frames.
		if maxf(previous, ox) + half > vx - 64.0:
			room = minf(room, ox - half - 76.0)
	return room


## La vagoneta busca un carril libre al costado de la 131 (para emparejarse).
func _pick_vag_lane(i: int) -> void:
	var v: Dictionary = vags[i]
	var x: float = v["x"]
	var current: int = v["lane"]
	var options: Array[int] = []
	for l in LANE_Y.size():
		if absi(l - current) > 1:
			continue
		if i == 1 and l == int(vags[0]["lane"]) and float(vags[0]["x"]) > -230.0:
			continue
		# Muy cerca de la 131, nunca en su mismo carril (se emparejan al costado).
		if l == lane and x > PLAYER_X - 190.0:
			continue
		if _rear_lane_free(l, x) and _vag_path_clear(i, Vector2(x, float(v["y"])), Vector2(x, lane_y(l)), 0.4):
			options.append(l)
	if options.is_empty():
		v["yielding"] = not _rear_lane_free(current, x)
		# Tráfico lento en todos lados: frenazo.
		if x > -120.0 and i == 0 and run_t >= _brake_until:
			_brake_until = run_t + 1.5
			pursuit = maxf(0.0, pursuit - 3.0)
		return
	v["yielding"] = false
	var best := options[0]
	for l in options:
		var score := absi(l - lane) * 3 + absi(l - current)
		if absi(l - lane) == 1:
			score -= 2
		var best_score := absi(best - lane) * 3 + absi(best - current) - (2 if absi(best - lane) == 1 else 0)
		if score < best_score:
			best = l
	if best != current and absf(float(v["y"]) - lane_y(current)) < 2.0:
		v["lane"] = best


func _rear_lane_free(l: int, x: float) -> bool:
	for o in obstacles:
		if o["knocked"] or absf(float(o["node"].position.y) - lane_y(l)) >= 36.0:
			continue
		var ox: float = o["node"].position.x
		var future := FugaGenerator.x_at(o["ev"], run_t + 0.5)
		var half: float = o["ev"]["half"]
		if maxf(ox, future) + half > x - 76.0 and minf(ox, future) - half < x + 90.0:
			return false
	return true


func _vag_path_clear(i: int, start: Vector2, finish: Vector2, prediction: float) -> bool:
	var left := minf(start.x, finish.x) - 64.0
	var right := maxf(start.x, finish.x) + 64.0
	var top := minf(start.y, finish.y) - 36.0
	var bottom := maxf(start.y, finish.y) + 36.0
	if bus.position.y > top and bus.position.y < bottom and PLAYER_X + 67.0 > left and PLAYER_X - 67.0 < right:
		return false
	for j in vags.size():
		if j == i:
			continue
		var v: Dictionary = vags[j]
		if float(v["y"]) > top and float(v["y"]) < bottom and float(v["x"]) + 64.0 > left and float(v["x"]) - 64.0 < right:
			return false
	for o in obstacles:
		if o["knocked"]:
			continue
		var y: float = o["node"].position.y
		var ox: float = o["node"].position.x
		var future := FugaGenerator.x_at(o["ev"], run_t + prediction)
		if y > top and y < bottom and maxf(ox, future) + float(o["ev"]["half"]) > left and minf(ox, future) - float(o["ev"]["half"]) < right:
			return false
	return true


func honk() -> bool:
	if horn_cd > 0.0 or state != State.RUN:
		return false
	horn_cd = HORN_COOLDOWN
	horns_used += 1
	audio.play("horn")
	audio.play("voice", 0.06, -3.0)
	VoceoWave.emit_at(fx_back, bus.position + Vector2(20, -26))
	var ally := _ally_in_range()
	if ally.is_empty():
		pursuit = maxf(0.0, pursuit - PURSUIT_HONK)
		_say_line("samuel", _line("fuga_bocina_sola", horns_used % 2, "¡Contra-ruta, contra-ruta!"), 1.2)
	else:
		_say_line("samuel", "¡Ayúdanos, compadre!", 1.2)
		_activate_ally(ally)
	return true


func _ally_in_range() -> Dictionary:
	for a in allies:
		if a["state"] != "cruising" or a["source"]["knocked"]:
			continue
		var rel := float(a["node"].position.x) - PLAYER_X
		if rel >= ALLY_RANGE.x and rel <= ALLY_RANGE.y:
			return a
	return {}


func _register_traffic_ally(o: Dictionary) -> Dictionary:
	var node: Sprite2D = o["node"]
	var marker := AllyMarker.new()
	marker.font = THEME.default_font
	marker.position = Vector2(0, -node.texture.get_height() - 4.0)
	marker.z_index = 35
	node.add_child(marker)
	var bubble := _bubble(node, Vector2(0, -node.texture.get_height() - 2.0))
	var a := {"node": node, "source": o, "marker": marker, "bubble": bubble,
		"x": node.position.x, "state": "cruising", "lane": int(o["ev"]["lane"]),
		"timer": 0.0, "helped": false, "target_lane": int(o["ev"]["lane"])}
	allies.append(a)
	return a


func _update_allies(delta: float) -> void:
	var keep: Array[Dictionary] = []
	for a in allies:
		var node: Node2D = a["node"]
		if not is_instance_valid(node) or node.is_queued_for_deletion() or not a["source"] in obstacles:
			continue
		a["x"] = node.position.x
		var rel := node.position.x - PLAYER_X
		a["marker"].visible = a["state"] == "cruising" and not a["source"]["knocked"]
		a["marker"].in_range = rel >= ALLY_RANGE.x and rel <= ALLY_RANGE.y and horn_cd <= 0.0
		a["marker"].cooling = rel >= ALLY_RANGE.x and rel <= ALLY_RANGE.y and horn_cd > 0.0
		if a["marker"].in_range and a["state"] == "cruising" and not _marks.has("ally_hint"):
			_marks["ally_hint"] = true
			_hint(_line("fuga_hints", 3, "X / Espacio · Pide ayuda a ese chofer."), UIKit.GREEN, 3.0)
		if a["state"] == "active":
			a["timer"] = float(a["timer"]) + delta
			a["bubble"].visible = float(a["timer"]) < 2.0
			_update_traffic_ally(a, delta)
		keep.append(a)
	allies = keep


func _update_traffic_ally(a: Dictionary, delta: float) -> void:
	var node: Node2D = a["node"]
	var half: float = float(a["source"]["ev"]["half"])
	var current: int = a["lane"]
	var target: int = a["target_lane"]
	if target == current:
		var desired: int = int(vags[0]["lane"]) if vag_entered and float(vags[0]["x"]) > -220.0 else lane
		if desired != current:
			var step := clampi(desired - current, -1, 1)
			var next_lane: int = current + step
			if _traffic_ally_path_clear(a, next_lane):
				target = next_lane
				a["target_lane"] = target
	# Si va a cruzar al carril de la 131, esperar a quedar detrás de Samuel para no colisionar con él
	if target == lane and node.position.x + half >= PLAYER_X - FugaGenerator.PLAYER_HALF - 8.0:
		return
	if target == current or not _traffic_ally_path_clear(a, target):
		return
	node.position.y = move_toward(node.position.y, lane_y(target), 44.0 / ALLY_MERGE_TIME * delta)
	if is_equal_approx(node.position.y, lane_y(target)):
		a["lane"] = target
		a["source"]["ev"]["lane"] = target
		node.position.y = lane_y(target)


func _traffic_ally_path_clear(a: Dictionary, target_lane: int) -> bool:
	var node: Node2D = a["node"]
	var half: float = a["source"]["ev"]["half"]
	var top := minf(node.position.y, lane_y(target_lane)) - 36.0
	var bottom := maxf(node.position.y, lane_y(target_lane)) + 36.0
	var future_x := FugaGenerator.x_at(a["source"]["ev"], run_t + ALLY_MERGE_TIME)
	for o in obstacles:
		if o == a["source"] or o["knocked"]:
			continue
		var y: float = o["node"].position.y
		var future := FugaGenerator.x_at(o["ev"], run_t + ALLY_MERGE_TIME)
		if y > top and y < bottom and minf(node.position.x, future_x) - half - 12.0 < maxf(float(o["node"].position.x), future) + float(o["ev"]["half"]) and maxf(node.position.x, future_x) + half + 12.0 > minf(float(o["node"].position.x), future) - float(o["ev"]["half"]):
			return false
	for v in vags:
		if float(v["y"]) > top and float(v["y"]) < bottom:
			var vx: float = float(v["x"])
			if vx >= node.position.x - half - 16.0 and vx <= node.position.x + half + 48.0:
				return false
	return true


func _activate_ally(a: Dictionary) -> void:
	a["state"] = "active"
	a["timer"] = 0.0
	a["marker"].hide()
	a["bubble"].text = "¡Dale, compadre, yo los freno!"
	a["bubble"].show()
	audio.play("horn", 0.0, -3.0)
	_hint("¡Ese chofer te ayuda! Sigue esquivando el tráfico.", UIKit.GREEN, 2.0)


func _update_radio() -> void:
	var stop_dist := FugaGenerator.distance_at(RUN_TIME) - FugaGenerator.distance_at(run_t)
	if radio == null and stop_dist <= 150.0:
		radio = Sprite2D.new()
		radio.name = "RadioComunitaria"
		radio.texture = _tex(FUGA_ART % "radio_comunitaria", Vector2i(256, 176), Color("8a5a48"))
		radio.offset = Vector2(0, -radio.texture.get_height() / 2.0)
		calzada.add_child(radio)
	if radio:
		# En t = 45 queda en x = 640; frena 310 px más hasta RADIO_STOP_X.
		radio.position = Vector2(roundf(640.0 + stop_dist), STREET_Y + 16.0)


func _start_outro() -> void:
	state = State.OUTRO
	outro_t = 0.0
	brake_speed = speed
	invuln = 0.0
	bus_sprite.modulate = Color.WHITE
	samuel.modulate = Color.WHITE
	block_t = 0.0
	audio.play("tire_screech")
	if radio == null:
		run_t = RUN_TIME
		_update_radio()
	_hint("¡Ahí está la radio! ¡Frena, padrino!", UIKit.GOLD_BRIGHT, 2.0)


func _process_outro(delta: float) -> void:
	outro_t += delta
	var k := clampf(outro_t / BRAKE_TIME, 0.0, 1.0)
	speed = brake_speed * (1.0 - k)
	engine.throttle = clampf(speed / 310.0, 0.0, 1.0) * 0.8
	# Sube al carril de arriba (junto a la radio) carril por carril.
	if lane > 0 and lane_k >= 1.0:
		queue_lane(-1)
	_update_lane(delta)
	for o in obstacles:
		var node: Node2D = o["node"]
		node.position.x -= (speed + float(o["ev"]["own"])) * delta
	pursuit = move_toward(pursuit, 0.0, 60.0 * delta)
	if radio:
		radio.position.x -= speed * delta
	for i in vags.size():
		var v: Dictionary = vags[i]
		v["x"] = move_toward(float(v["x"]), -260.0, 300.0 * delta)
		v["sprite"].position.x = roundf(float(v["x"]))
	if outro_t >= BRAKE_TIME and not celebrated:
		celebrated = true
		_celebrate()
	if outro_t >= BRAKE_TIME + 3.4:
		_complete()


func _celebrate() -> void:
	audio.play("success")
	audio.play("applause", 0.0, -2.0)
	_big("¡LLEGARON A LA RADIO!", 3.2, 272.0)
	_say_line("torrico", _line("fuga_llegada", 0, "¡Llegamos! ¡06:52 en punto!"), 2.0)
	get_tree().create_timer(1.3, false).timeout.connect(_celebrate_samuel)
	var tw := samuel.create_tween()
	for i in 2:
		tw.tween_property(samuel, "position:y", _samuel_spot().y - 12.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(samuel, "position:y", _samuel_spot().y, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	var confetti := CPUParticles2D.new()
	confetti.position = Vector2(RADIO_STOP_X, 120)
	confetti.z_index = 30
	confetti.amount = 60
	confetti.lifetime = 2.2
	confetti.one_shot = true
	confetti.explosiveness = 0.85
	confetti.direction = Vector2(0, -1)
	confetti.spread = 70.0
	confetti.initial_velocity_min = 90.0
	confetti.initial_velocity_max = 180.0
	confetti.gravity = Vector2(0, 160)
	confetti.scale_amount_min = 2.0
	confetti.scale_amount_max = 3.0
	confetti.color_initial_ramp = _confetti_ramp()
	mundo.add_child(confetti)
	confetti.emitting = true


func _celebrate_samuel() -> void:
	_say_line("samuel", _line("fuga_llegada", 1, "¡Al aire, al aire!"), 1.8)


func _confetti_ramp() -> Gradient:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.25, 0.5, 0.75, 1.0])
	g.colors = PackedColorArray([Color("ffd34e"), Color("e8513f"), Color("4fb3e8"), Color("8fc27a"), Color("f6f2e8")])
	g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	return g


func _complete() -> void:
	if state == State.DONE:
		return
	state = State.DONE
	engine.throttle = 0.0
	if is_instance_valid(audio) and audio.has_method("stop_music"):
		audio.stop_music(0.8)
	var shade := UIKit.rect(ui, Vector2.ZERO, Vector2(640, 360), Color(0.03, 0.04, 0.06, 0.0))
	var tw := shade.create_tween()
	tw.tween_property(shade, "color:a", 1.0, 0.45)
	tw.tween_interval(0.35)
	await tw.finished
	completed = true
	stage_completed.emit()


# --- Guion: avisos, sirenas y frases ----------------------------------------------------

func _script_events() -> void:
	if _once("hint_controls", 0.2):
		_hint(_line("fuga_hints", 0, "W / S  o  Flechas  ·  cambiar de carril") if restarts == 0 else "¡Otra vez! W/S carril  ·  X bocina junto a los aliados", UIKit.GOLD_BRIGHT, 4.0)
	if _once("hint_front", 4.6) and restarts == 0:
		_hint(_line("fuga_hints", 1, "¡Todo viene de frente! Busca el carril libre."), UIKit.GOLD_BRIGHT, 3.0)
	for t in [1.5, 7.5, 13.5, 19.5]:
		if _once("siren_%d" % int(t), t):
			audio.play("siren", 0.0, -4.0 - t * 0.6)
	if _once("radio_patrulla", 9.6):
		_subtitle("RADIO PATRULLA", "Unidad doce: atendemos el reporte de alarma en Pura Pura.", 3.4)
	if _once("fase2", 15.0):
		_hint("06:22  ·  ¡Se llena la avenida!", UIKit.GOLD_BRIGHT, 2.0)
	police_lights.alpha = clampf(1.0 - run_t / 22.0, 0.0, 1.0)
	_bark_t -= get_process_delta_time()
	if _bark_t <= 0.0:
		_bark_t = _rng.randf_range(6.5, 9.5)
		var who := "torrico" if _rng.randf() < 0.55 else "samuel"
		var lines: Array = data.get("fuga_barks_" + who, [])
		if not lines.is_empty() and _bubble_timers[who] <= 0.0:
			_say_line(who, str(lines[_rng.randi() % lines.size()].get("text", "")), 1.6)


func _once(id: String, at: float) -> bool:
	if run_t >= at and not _marks.has(id):
		_marks[id] = true
		return true
	return false


func _line(key: String, index: int, fallback: String) -> String:
	var lines: Array = data.get(key, [])
	if index < lines.size():
		return str(lines[index].get("text", fallback))
	return fallback


func _say_line(who: String, text: String, seconds: float) -> void:
	var b := torrico_bubble if who == "torrico" else samuel_bubble
	b.text = text
	b.show()
	_bubble_timers[who] = seconds


func _update_bubbles(delta: float) -> void:
	for who in _bubble_timers:
		if _bubble_timers[who] > 0.0:
			_bubble_timers[who] -= delta
			if _bubble_timers[who] <= 0.0:
				(torrico_bubble if who == "torrico" else samuel_bubble).hide()
	# Que el globo de Samuel no tape al de Torrico.
	samuel_bubble.position.y = -88.0 if torrico_bubble.visible else _samuel_spot().y - 50.0
	samuel_bubble.position.x = _samuel_spot().x - 6.0


func _hint(text: String, color: Color, seconds: float) -> void:
	hint_label.text = text
	hint_label.add_theme_color_override("font_color", color)
	_clear_hint()
	var tw := hint_box.create_tween()
	_hint_tween = tw
	tw.tween_property(hint_box, "modulate:a", 1.0, 0.15)
	tw.tween_interval(seconds)
	tw.tween_property(hint_box, "modulate:a", 0.0, 0.3)


func _clear_hint() -> void:
	if _hint_tween and _hint_tween.is_valid():
		_hint_tween.kill()
	hint_box.modulate.a = 0.0


func _subtitle(speaker: String, text: String, seconds: float) -> void:
	for c in sub_box.get_children():
		c.queue_free()
	UIKit.rect(sub_box, Vector2(110, 72), Vector2(420, 40), Color(0.04, 0.05, 0.08, 0.82))
	UIKit.label(sub_box, speaker, Vector2(118, 72), Vector2(404, 18), 16, Color("9fc4e8"))
	var body := UIKit.label(sub_box, "«%s»" % text, Vector2(118, 90), Vector2(404, 20), 16, UIKit.INK)
	body.clip_text = true
	var tw := sub_box.create_tween()
	sub_box.modulate.a = 0.0
	tw.tween_property(sub_box, "modulate:a", 1.0, 0.2)
	tw.tween_interval(seconds)
	tw.tween_property(sub_box, "modulate:a", 0.0, 0.4)


func _big(text: String, seconds: float, y := 112.0) -> void:
	big_label.text = text
	big_label.position.y = y
	big_label.scale = Vector2.ONE
	var tw := big_label.create_tween()
	big_label.modulate.a = 1.0
	tw.tween_interval(seconds)
	tw.tween_property(big_label, "modulate:a", 0.0, 0.2)


# --- Visuales -----------------------------------------------------------------------

func _update_visuals(delta: float) -> void:
	vis_dist += speed * delta
	var factors := [0.1, 0.42, 1.0]
	var widths := [640.0, 1280.0, 640.0]
	for i in layers.size():
		var off := fmod(vis_dist * float(factors[i]), float(widths[i]))
		layers[i].region_rect.position.x = floorf(off)
	speed_lines.speed = speed
	dust.emitting = speed > 60.0
	if state in [State.RUN, State.OUTRO]:
		bus_sprite.position.y = roundf(sin(_anim_t * 21.0) * 0.6) if speed > 30.0 else 0.0
		if speed > 5.0:
			bus_sprite.frame = int(_anim_t * clampf(speed / 18.0, 4.0, 16.0)) % 2
	samuel.frame = 24 + (int(_anim_t * 3.0) % 2 if speed > 30.0 else 0)
	samuel.rotation = -0.07 if speed > 120.0 else 0.0
	# Parpadeo de invulnerabilidad.
	var blink := 0.35 if invuln > 0.0 and fmod(invuln, 0.16) < 0.08 else 1.0
	bus_sprite.modulate.a = blink
	samuel.modulate.a = blink
	# Sacudida de cámara.
	shake = maxf(0.0, shake - delta * 18.0)
	var amp := shake + (0.6 if speed > 280.0 else 0.0)
	mundo.position = Vector2(roundf(_rng.randf_range(-amp, amp)), roundf(_rng.randf_range(-amp, amp))) if amp > 0.3 else Vector2.ZERO


func _clock_text(minutes: int) -> String:
	return "%02d:%02d" % [floori(minutes / 60.0), minutes % 60]


func _update_hud() -> void:
	var minutes := CLOCK_START + int(clampf(run_t, 0.0, RUN_TIME))
	if state == State.OUTRO or state == State.DONE:
		minutes = CLOCK_START + 45
	clock_label.text = _clock_text(minutes)
	hud.health = health
	hud.progress = clampf(run_t / RUN_TIME, 0.0, 1.0) if state != State.OUTRO and state != State.DONE else 1.0
	hud.pursuit = pursuit
	hud.horn_ready = 1.0 - horn_cd / HORN_COOLDOWN
	hud.blocked = block_t > 0.0
	hud.queue_redraw()
	horn_label.text = "BOCINA  ·  LISTA" if horn_cd <= 0.0 else "BOCINA  ·  %0.1f s" % horn_cd
	horn_label.add_theme_color_override("font_color", UIKit.GOLD_BRIGHT if horn_cd <= 0.0 else UIKit.MUTED)


# --- Entrada y pausa ----------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if state == State.DONE:
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE):
		if is_instance_valid(ui.get_node_or_null("SettingsModal")):
			return
		get_viewport().set_input_as_handled()
		toggle_pause()
		return
	if paused:
		if is_instance_valid(ui.get_node_or_null("SettingsModal")):
			return
		_pause_menu_input(event)
		return
	var accept := event.is_action_pressed("interact") or event.is_action_pressed("ui_accept")
	match state:
		State.INTRO:
			if accept or event.is_action_pressed("action_secondary"):
				get_viewport().set_input_as_handled()
				skip_intro()
		State.RESTART:
			if accept or event.is_action_pressed("action_secondary"):
				get_viewport().set_input_as_handled()
				_end_restart_panel()
		State.RUN:
			if event.is_action_pressed("move_up"):
				get_viewport().set_input_as_handled()
				queue_lane(-1)
			elif event.is_action_pressed("move_down"):
				get_viewport().set_input_as_handled()
				queue_lane(1)
			elif event.is_action_pressed("action_secondary"):
				get_viewport().set_input_as_handled()
				honk()
		State.OUTRO:
			if accept and outro_t > BRAKE_TIME + 0.6:
				get_viewport().set_input_as_handled()
				_complete()


func toggle_pause() -> void:
	if state == State.DONE:
		return
	paused = not paused
	mundo.process_mode = Node.PROCESS_MODE_DISABLED if paused else Node.PROCESS_MODE_INHERIT
	engine.stream_paused = paused
	audio.play("notebook", 0.05)
	if paused:
		_open_pause_menu()
	elif is_instance_valid(pause_menu):
		var sm := ui.get_node_or_null("SettingsModal")
		if is_instance_valid(sm):
			sm.queue_free()
		pause_menu.queue_free()
		pause_menu = null
		get_viewport().gui_release_focus()


func _open_pause_menu() -> void:
	pause_menu = Control.new()
	pause_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_menu.mouse_filter = Control.MOUSE_FILTER_STOP
	ui.add_child(pause_menu)
	UIKit.rect(pause_menu, Vector2.ZERO, Vector2(640, 360), Color(0.02, 0.03, 0.05, 0.6))
	UIKit.rect(pause_menu, Vector2(178, 64), Vector2(284, 232), Color("a58a60"))
	UIKit.rect(pause_menu, Vector2(180, 66), Vector2(280, 228), Color(0.06, 0.08, 0.11, 0.98))
	var title := UIKit.label(pause_menu, "PAUSA", Vector2(180, 72), Vector2(280, 40), 32, UIKit.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var sub := UIKit.label(pause_menu, "¡A CONTRA-RUTA!  ·  " + _clock_text(CLOCK_START + int(run_t)), Vector2(180, 108), Vector2(280, 20), 16, UIKit.MUTED)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_buttons.clear()
	pause_buttons.append(UIKit.button(pause_menu, "Continuar", Vector2(206, 134), Vector2(228, 30), toggle_pause))
	pause_buttons.append(UIKit.button(pause_menu, "Reiniciar fuga", Vector2(206, 170), Vector2(228, 30), _restart_from_pause))
	var settings_btn: Button
	settings_btn = UIKit.button(pause_menu, "Ajustes", Vector2(206, 206), Vector2(228, 30), func():
		var modal = SettingsModal.open_modal(ui)
		modal.closed.connect(func():
			if is_instance_valid(settings_btn):
				settings_btn.grab_focus()
		)
	)
	pause_buttons.append(settings_btn)
	pause_buttons.append(UIKit.button(pause_menu, "Menú principal", Vector2(206, 242), Vector2(228, 30), _menu_from_pause))
	for i in pause_buttons.size():
		pause_buttons[i].focus_neighbor_top = pause_buttons[(i - 1 + pause_buttons.size()) % pause_buttons.size()].get_path()
		pause_buttons[i].focus_neighbor_bottom = pause_buttons[(i + 1) % pause_buttons.size()].get_path()
	pause_buttons[0].grab_focus()


func _pause_menu_input(event: InputEvent) -> void:
	if pause_buttons.is_empty():
		return
	var focused := get_viewport().gui_get_focus_owner()
	var index := maxi(pause_buttons.find(focused), 0)
	if event.is_action_pressed("move_down") or event.is_action_pressed("move_up"):
		get_viewport().set_input_as_handled()
		index = (index + (1 if event.is_action_pressed("move_down") else -1) + pause_buttons.size()) % pause_buttons.size()
		pause_buttons[index].grab_focus()
	elif event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		pause_buttons[index].pressed.emit()


## Reinicio voluntario desde la pausa: igual que pinchar, pero sin contar como intento fallido.
func restart_run() -> void:
	if paused:
		toggle_pause()
	_reset_run()
	if is_instance_valid(restart_panel):
		restart_panel.queue_free()
	_start_intro(true)


func _restart_from_pause() -> void:
	restart_run()


func _menu_from_pause() -> void:
	paused = false
	menu_requested.emit()


# --- Atajos para tests ----------------------------------------------------------------

## Salta a un instante de la carrera (limpia el tráfico y replanifica desde ahí).
func debug_skip_to(t: float) -> void:
	if state == State.INTRO:
		skip_intro()
	for o in obstacles:
		o["node"].queue_free()
	obstacles.clear()
	pending.clear()
	_clear_allies()
	block_t = 0.0
	run_t = t
	gen.fast_forward(t)
	vag_entered = t >= PURSUIT_START
	for id in ["hint_controls", "hint_front", "radio_patrulla", "fase2", "siren_1", "siren_7", "siren_13", "siren_19"]:
		if t > 2.0:
			_marks[id] = true


## Coloca un obstáculo ya en pantalla (x = centro) en un carril.
func debug_spawn_obstacle(kind: String, lane_index: int, x: float) -> Dictionary:
	var spec: Dictionary = FugaGenerator.KINDS[kind]
	var ev := {"id": 9000 + obstacles.size(), "kind": kind, "lane": lane_index, "warn_t": run_t, "spawn_t": run_t,
		"x0": x, "own": 0.0, "half": spec["half"], "hit": spec["hit"]}
	ev["tin"] = run_t
	ev["tout"] = run_t + 5.0
	_spawn_obstacle(ev)
	return ev


func hide_obstacles_for_capture() -> void:
	for o in obstacles:
		o["node"].visible = false


# --- Clases internas de dibujo ---------------------------------------------------------

## Líneas de velocidad sobre el cielo y la calzada.
class SpeedLines extends Node2D:
	var speed := 0.0
	var _lines: Array[Vector3] = []

	func _ready() -> void:
		z_index = 20
		for i in 16:
			_lines.append(_new_line(randf() * 700.0))

	func _new_line(x: float) -> Vector3:
		var y := randf_range(70.0, 170.0) if randf() < 0.45 else randf_range(200.0, 352.0)
		return Vector3(x, y, randf_range(14.0, 44.0))

	func _process(delta: float) -> void:
		for i in _lines.size():
			var l := _lines[i]
			l.x -= speed * 1.9 * delta
			if l.x + l.z < -10.0:
				l = _new_line(650.0 + randf() * 90.0)
			_lines[i] = l
		queue_redraw()

	func _draw() -> void:
		var a := clampf((speed - 140.0) / 300.0, 0.0, 0.42)
		if a <= 0.0:
			return
		for l in _lines:
			draw_rect(Rect2(roundf(l.x), roundf(l.y), roundf(l.z), 1), Color(1.0, 0.97, 0.9, a))


## Marcadores del borde derecho: lo que viene por cada carril (telegrafía).
class Avisos extends Node2D:
	var items: Array[Dictionary] = []
	var font: Font
	var _t := 0.0

	func _ready() -> void:
		z_index = 25

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var on := fmod(_t, 0.26) < 0.17
		for it in items:
			var y: float = it["y"]
			var kind: String = it["kind"]
			var col := Color("ffd04a")
			if kind == "conos" or kind == "barrera":
				col = Color("ff8c3a")
			elif kind == "pumakatari":
				col = Color("ff5a48")
			if not on:
				col = col.darkened(0.35)
			var x := 630.0
			var h := 11.0 if kind != "pumakatari" else 14.0
			var outline := PackedVector2Array([Vector2(x - h * 2.4 - 2, y), Vector2(x - h * 1.2, y - h - 2), Vector2(x + 2, y - h - 2), Vector2(x + 2, y + h + 2), Vector2(x - h * 1.2, y + h + 2)])
			draw_colored_polygon(outline, Color("10131c"))
			var fill := PackedVector2Array([Vector2(x - h * 2.4, y), Vector2(x - h * 1.2, y - h), Vector2(x, y - h), Vector2(x, y + h), Vector2(x - h * 1.2, y + h)])
			draw_colored_polygon(fill, col)
			if font:
				draw_string(font, Vector2(x - h * 1.3, y + 5), "!", HORIZONTAL_ALIGNMENT_CENTER, 12, 16, Color("10131c"))
			if kind == "pumakatari" and font:
				draw_string(font, Vector2(x - 86, y + 5), "PUMA", HORIZONTAL_ALIGNMENT_RIGHT, 50, 16, col)


## Indicador «X» sobre un taxi o minibús del tráfico que puede ayudar.
class AllyMarker extends Node2D:
	var font: Font
	var in_range := false
	var cooling := false
	var _t := 0.0

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var bob := roundf(sin(_t * 8.0) * 2.0) if in_range else 0.0
		var y := -22.0 + bob
		var key_col := Color("ffe17a") if in_range else (Color("b7b0a0") if cooling else Color("d9cfb8"))
		var bg := Color("10131c")
		draw_rect(Rect2(-12, y - 1, 24, 22), bg)
		draw_rect(Rect2(-11, y, 22, 20), key_col)
		draw_rect(Rect2(-11, y + 17, 22, 3), key_col.darkened(0.3))
		if font:
			draw_string(font, Vector2(-11, y + 14), "X", HORIZONTAL_ALIGNMENT_CENTER, 22, 16, bg)
			var text := "¡AHORA!" if in_range else "ALIADO"
			var w := 70.0
			draw_rect(Rect2(14, y + 1, w, 18), Color(0.06, 0.08, 0.11, 0.9))
			draw_string(font, Vector2(16, y + 15), text, HORIZONTAL_ALIGNMENT_CENTER, w - 4, 16, Color("8fe07a") if in_range else Color("d9cfb8"))
		# Flecha hacia el minibús
		draw_colored_polygon(PackedVector2Array([Vector2(-5, y + 22), Vector2(5, y + 22), Vector2(0, y + 27)]), key_col)


## Luces altas de las vagonetas (amanecer todavía oscuro).
class Headlights extends Node2D:
	func _draw() -> void:
		draw_colored_polygon(PackedVector2Array([Vector2(0, -2), Vector2(46, -12), Vector2(46, 10), Vector2(0, 3)]), Color(1.0, 0.95, 0.7, 0.16))
		draw_rect(Rect2(-2, -2, 3, 4), Color("fff6c8"))


## Luces de patrulla lejanas en la ladera (se van quedando atrás).
class PoliceLights extends Node2D:
	var alpha := 1.0
	var _t := 0.0

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		if alpha <= 0.01:
			return
		var red_on := fmod(_t, 0.5) < 0.25
		for i in 2:
			var p := Vector2(34 + i * 26, 168 - i * 6)
			draw_rect(Rect2(p, Vector2(3, 2)), Color(0.95, 0.2, 0.2, alpha * (1.0 if red_on else 0.25)))
			draw_rect(Rect2(p + Vector2(4, 0), Vector2(3, 2)), Color(0.3, 0.5, 1.0, alpha * (0.25 if red_on else 1.0)))
			draw_circle(p + Vector2(3, 1), 7.0, Color(0.9, 0.3, 0.5, alpha * 0.10))


## HUD dibujado: llantas, barra de ruta, persecución y recarga de bocina.
class HudCanvas extends Control:
	var health := 3
	var progress := 0.0
	var pursuit := 0.0
	var horn_ready := 1.0
	var blocked := false
	var _t := 0.0

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		_t += delta

	func _draw() -> void:
		# Banda superior
		draw_rect(Rect2(0, 0, 640, 38), Color(0.04, 0.06, 0.08, 0.88))
		draw_rect(Rect2(0, 38, 640, 1), Color("5a4a34"))
		# Llantas
		for i in 3:
			var c := Vector2(20 + i * 22, 28)
			var alive := i < health
			draw_circle(c, 8.0, Color("0e0f14"))
			draw_circle(c, 7.0, Color("2d2f38") if alive else Color("24252b"))
			draw_circle(c, 3.5, Color("b9bcc6") if alive else Color("4a4b52"))
			draw_circle(c, 1.5, Color("6d707a") if alive else Color("33343a"))
			if not alive:
				draw_line(c + Vector2(-6, -6), c + Vector2(6, 6), Color("d76a52"), 2.0)
				draw_line(c + Vector2(-6, 6), c + Vector2(6, -6), Color("d76a52"), 2.0)
		# Ruta hacia la radio
		var x0 := 172.0
		var w := 300.0
		draw_rect(Rect2(x0 - 1, 24, w + 2, 8), Color("9c886b"))
		draw_rect(Rect2(x0, 25, w, 6), Color("2b3136"))
		draw_rect(Rect2(x0, 25, roundf(w * progress), 6), Color("dfba78"))
		for k in range(1, 9):
			draw_rect(Rect2(x0 + roundf(w * k / 9.0), 25, 1, 6), Color(0.06, 0.07, 0.09, 0.6))
		var bx := minf(roundf(x0 + w * progress) - 7.0, x0 + w - 16.0)
		draw_rect(Rect2(bx - 1, 21, 16, 11), Color("10131c"))
		draw_rect(Rect2(bx, 22, 14, 8), Color("eadfc6"))
		draw_rect(Rect2(bx + 2, 23, 9, 3), Color("4d6f8e"))
		draw_rect(Rect2(bx, 27, 14, 1), Color("3b5fa8"))
		# Antena de la radio al final
		var ax := x0 + w + 8.0
		draw_rect(Rect2(ax, 18, 2, 16), Color("d9cfb8"))
		draw_rect(Rect2(ax - 3, 33, 8, 2), Color("d9cfb8"))
		if fmod(_t, 0.8) < 0.5:
			draw_arc(Vector2(ax + 1, 19), 5.0, -2.4, -0.7, 6, Color("ffe17a"), 1.0)
			draw_arc(Vector2(ax + 1, 19), 9.0, -2.4, -0.7, 8, Color(1.0, 0.88, 0.48, 0.6), 1.0)
		# Persecución
		var px := 494.0
		var pw := 138.0
		var danger := pursuit > 75.0
		var border := Color("d76a52") if danger and fmod(_t, 0.3) < 0.15 else Color("9c886b")
		draw_rect(Rect2(px - 1, 24, pw + 2, 8), border)
		draw_rect(Rect2(px, 25, pw, 6), Color("2b3136"))
		var fill := Color("8fc27a") if blocked else Color("d84a3a")
		draw_rect(Rect2(px, 25, roundf(pw * clampf(pursuit / 100.0, 0.0, 1.0)), 6), fill)
		# Bocina (abajo a la izquierda)
		draw_rect(Rect2(4, 334, 160, 24), Color(0.04, 0.06, 0.08, 0.88))
		draw_rect(Rect2(4, 333, 160, 1), Color("5a4a34"))
		var is_ready := horn_ready >= 1.0
		draw_rect(Rect2(8, 337, 20, 18), Color("10131c"))
		draw_rect(Rect2(9, 338, 18, 16), Color("ffe17a") if is_ready else Color("8a8578"))
		draw_rect(Rect2(32, 354, roundf(126 * clampf(horn_ready, 0.0, 1.0)), 2), Color("ffe17a") if is_ready else Color("9c886b"))
		var font := get_theme_default_font()
		if font:
			draw_string(font, Vector2(9, 351), "X", HORIZONTAL_ALIGNMENT_CENTER, 18, 16, Color("10131c"))
