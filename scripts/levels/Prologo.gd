extends Node2D
## Día 1 (Lunes, 18:00 PM) — "El Ultimátum": atardecer en el cuarto de Sam,
## visita de Don Torrico y Doña Julia, exploración y mecánica de dormir para iniciar el Martes.

signal clock_changed(clock_text: String)

const ACTOR_SCALE := Vector2(2.4, 2.4)
const INDOOR_SHADER := preload("res://assets/shaders/indoor_sweater.gdshader")
const ACTOR_WALK_SPEED := 115.0

var samuel: Player
var torrico: CharacterNPC
var julia: CharacterNPC

var in_intro := true

var room_modulate: CanvasModulate
var sunset_overlay: Polygon2D
var left_sun_beam: Polygon2D
var left_dusk_veil: Polygon2D
var interior_lamp_glow: Sprite2D
var moonlight_overlay: Polygon2D
var _window_glass_layers: Array[ColorRect] = []
var _window_sky_layers: Array[ColorRect] = []
var _stars: Array[Dictionary] = []
var _city_lights: Array[Dictionary] = []
var _dust_motes: Array[Dictionary] = []
var _time_phase := 0.0
var _time_tween: Tween
var _lights_off := false
var _last_clock_text := "18:00"
var _fx_layer: CanvasLayer
var _sleep_eyelids_layer: CanvasLayer
var _sleep_eyelids_overlay: Node2D
var _sleep_eyelid_open := 1.0
var door_open_sprite: Sprite2D
var door_blocker: CollisionShape2D
var chamarra_sprite: Sprite2D
var embargo_sprite: Sprite2D
var sleeping_sprite: Sprite2D
var hotspot_indicator: Label

var exploration_active := false
var _hotspots: Array[Dictionary] = []
var _pulse_time := 0.0
var _sleep_anim_time := 0.0
var _visitors_entered := false
var _embargo_placed := false
var _zzz_active := false
var _zzz_timer := 0.0


func _ready() -> void:
	var background := Sprite2D.new()
	background.texture = load("res://assets/sprites/cutscenes/cuarto_samuel_ortografico.png")
	background.centered = false
	add_child(background)

	room_modulate = CanvasModulate.new()
	room_modulate.color = Color(1.04, 0.87, 0.66)
	add_child(room_modulate)

	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD

	_build_atmosphere(add_mat)
	_apply_atmosphere(0.0)

	_fx_layer = CanvasLayer.new()
	_fx_layer.layer = 1
	add_child(_fx_layer)

	door_open_sprite = Sprite2D.new()
	door_open_sprite.texture = load("res://assets/sprites/cutscenes/puerta_cuarto_abierta.png")
	door_open_sprite.centered = false
	door_open_sprite.position = Vector2(518, 14)
	door_open_sprite.hide()
	add_child(door_open_sprite)

	embargo_sprite = Sprite2D.new()
	embargo_sprite.texture = load("res://assets/sprites/props/sobre_embargo.png")
	embargo_sprite.centered = false
	embargo_sprite.position = Vector2(326, 100)
	embargo_sprite.hide()
	add_child(embargo_sprite)

	chamarra_sprite = Sprite2D.new()
	chamarra_sprite.texture = load("res://assets/sprites/props/chamarra_cuarto.png")
	chamarra_sprite.centered = false
	chamarra_sprite.position = Vector2(85, 178)
	add_child(chamarra_sprite)

	sleeping_sprite = Sprite2D.new()
	sleeping_sprite.texture = load("res://assets/sprites/characters/samuel_durmiendo.png")
	sleeping_sprite.centered = true
	sleeping_sprite.hframes = 4
	sleeping_sprite.frame = 0
	sleeping_sprite.scale = ACTOR_SCALE
	sleeping_sprite.position = Vector2(100, 126)
	sleeping_sprite.z_index = 2
	sleeping_sprite.hide()
	add_child(sleeping_sprite)

	_build_collisions()

	var actors := Node2D.new()
	actors.name = "Actores"
	actors.y_sort_enabled = true
	add_child(actors)

	samuel = load("res://scenes/entities/Player.tscn").instantiate()
	samuel.position = Vector2(236, 198)
	samuel.scale = ACTOR_SCALE
	samuel.can_move = false
	actors.add_child(samuel)
	samuel.face(Vector2.UP)
	_apply_indoor_sweater(true)

	torrico = _spawn_visitor("torrico", "Don Torrico", "res://assets/sprites/characters/torrico_32x48.png", Vector2(558, 130))
	julia = _spawn_visitor("julia", "Doña Julia", "res://assets/sprites/characters/vendedora_32x48.png", Vector2(562, 126))
	actors.add_child(torrico)
	actors.add_child(julia)

	hotspot_indicator = Label.new()
	hotspot_indicator.text = "E"
	hotspot_indicator.size = Vector2(20, 20)
	hotspot_indicator.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hotspot_indicator.add_theme_font_size_override("font_size", 16)
	hotspot_indicator.add_theme_color_override("font_color", Color("ffe0a0"))
	hotspot_indicator.add_theme_color_override("font_outline_color", Color("182029"))
	hotspot_indicator.add_theme_constant_override("outline_size", 4)
	hotspot_indicator.z_index = 5
	hotspot_indicator.hide()
	add_child(hotspot_indicator)

	_build_hotspots()


func _spawn_visitor(id: String, title: String, tex: String, pos: Vector2) -> CharacterNPC:
	var npc: CharacterNPC = load("res://scripts/entities/CharacterNPC.gd").new()
	npc.character_id = id
	npc.display_name = title
	npc.texture_path = tex
	npc.position = pos
	npc.scale = ACTOR_SCALE
	npc.collision_layer = 0
	npc.collision_mask = 0
	npc.hide()
	return npc


func _apply_indoor_sweater(enabled: bool) -> void:
	if not is_instance_valid(samuel) or not is_instance_valid(samuel.sprite):
		return
	if enabled:
		var mat := ShaderMaterial.new()
		mat.shader = INDOOR_SHADER
		samuel.sprite.material = mat
	else:
		samuel.sprite.material = null


func _build_collisions() -> void:
	var walls := StaticBody2D.new()
	walls.name = "ColisionesCuarto"
	add_child(walls)

	var rects := [
		Rect2(0, 0, 515, 122),     # Pared norte izquierda
		Rect2(604, 0, 36, 122),    # Pared norte derecha
		Rect2(-24, 0, 62, 360),    # Borde oeste
		Rect2(602, 0, 62, 360),    # Borde este
		Rect2(0, 336, 640, 36),    # Borde sur
		Rect2(50, 82, 98, 152),    # Cama
		Rect2(174, 86, 260, 88),   # Escritorio
	]
	for r in rects:
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = r.size
		col.shape = shape
		col.position = r.position + r.size * 0.5
		walls.add_child(col)

	door_blocker = CollisionShape2D.new()
	var door_shape := RectangleShape2D.new()
	door_shape.size = Vector2(89, 122)
	door_blocker.shape = door_shape
	door_blocker.position = Vector2(515 + 44.5, 61)
	walls.add_child(door_blocker)


func _build_hotspots() -> void:
	_hotspots = [
		{
			"id": "chamarra",
			"points": [Vector2(156, 224), Vector2(110, 248)],
			"radius": 44.0,
			"prompt": "E · Recoger chamarra",
			"badge": Vector2(94, 158),
			"face": Vector2.LEFT,
		},
		{
			"id": "aviso_embargo",
			"points": [Vector2(349, 196)],
			"radius": 42.0,
			"prompt": "E · Leer aviso de embargo",
			"badge": Vector2(339, 80),
			"face": Vector2.UP,
		},
		{
			"id": "cama",
			"points": [Vector2(166, 166), Vector2(104, 254)],
			"radius": 44.0,
			"prompt": "E · Acostarse a dormir",
			"badge": Vector2(92, 74),
			"face": Vector2.LEFT,
		},
		{
			"id": "puerta",
			"points": [Vector2(559, 144)],
			"radius": 46.0,
			"prompt": "E · Puerta de salida",
			"badge": Vector2(549, 68),
			"face": Vector2.UP,
		},
		{
			"id": "caldera",
			"points": [Vector2(230, 196)],
			"radius": 34.0,
			"prompt": "E · Caldera y taza",
			"badge": Vector2(220, 76),
			"face": Vector2.UP,
		},
		{
			"id": "periodicos",
			"points": [Vector2(292, 196)],
			"radius": 34.0,
			"prompt": "E · Revisar periódicos",
			"badge": Vector2(282, 82),
			"face": Vector2.UP,
		},
		{
			"id": "foto",
			"points": [Vector2(396, 196)],
			"radius": 34.0,
			"prompt": "E · Mirar foto volteada",
			"badge": Vector2(386, 82),
			"face": Vector2.UP,
		},
	]


func _build_atmosphere(add_mat: CanvasItemMaterial) -> void:
	# Tres hojas de cristal del ventanal (respetando marcos y parteluces oscuros del fondo).
	var pane_rects: Array[Rect2] = [
		Rect2(176, 5, 41, 59),
		Rect2(223, 5, 38, 59),
		Rect2(268, 5, 52, 59),
	]
	for pane in pane_rects:
		var glass := ColorRect.new()
		glass.position = pane.position
		glass.size = pane.size
		glass.color = Color(1.0, 0.65, 0.30, 0.0)
		glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
		glass.z_index = 1
		add_child(glass)
		_window_glass_layers.append(glass)

		# Banda superior extra de cielo para oscurecer más arriba que los tejados al anochecer.
		var sky_band := ColorRect.new()
		sky_band.position = pane.position
		sky_band.size = Vector2(pane.size.x, 22)
		sky_band.color = Color(0.04, 0.06, 0.22, 0.0)
		sky_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sky_band.z_index = 1
		add_child(sky_band)
		_window_sky_layers.append(sky_band)

	# Estrellitas en la franja de cielo sobre los cerros de San Pedro.
	var star_specs := [
		Vector2(196, 7), Vector2(208, 9), Vector2(213, 6),
		Vector2(228, 8), Vector2(239, 6), Vector2(249, 10), Vector2(255, 7), Vector2(244, 15),
		Vector2(273, 7), Vector2(284, 9), Vector2(294, 6), Vector2(281, 14), Vector2(272, 18),
	]
	for i in star_specs.size():
		var st := ColorRect.new()
		st.position = star_specs[i]
		st.size = Vector2(1, 1)
		st.color = Color(1.2, 1.3, 1.6, 0.0)
		st.material = add_mat
		st.mouse_filter = Control.MOUSE_FILTER_IGNORE
		st.z_index = 2
		add_child(st)
		_stars.append({"node": st, "phase": float(i) * 1.13})

	# Ventanas cálidas de casas vecinas y puntitos en la ladera que se encienden al caer la tarde.
	var light_specs := [
		{"rect": Rect2(294, 24, 2, 1), "thresh": 0.44},
		{"rect": Rect2(303, 27, 2, 1), "thresh": 0.48},
		{"rect": Rect2(311, 23, 2, 1), "thresh": 0.52},
		{"rect": Rect2(287, 30, 2, 1), "thresh": 0.56},
		{"rect": Rect2(242, 29, 2, 1), "thresh": 0.58},
		{"rect": Rect2(251, 31, 2, 1), "thresh": 0.64},
		{"rect": Rect2(308, 32, 2, 1), "thresh": 0.68},
		{"rect": Rect2(194, 46, 4, 4), "thresh": 0.50},
		{"rect": Rect2(199, 46, 4, 4), "thresh": 0.62},
		{"rect": Rect2(249, 51, 5, 5), "thresh": 0.70},
		{"rect": Rect2(302, 52, 5, 5), "thresh": 0.76},
	]
	for spec in light_specs:
		var glow := ColorRect.new()
		var r: Rect2 = spec["rect"]
		glow.position = r.position
		glow.size = r.size
		glow.color = Color(1.35, 1.0, 0.42, 0.0)
		glow.material = add_mat
		glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		glow.z_index = 2
		add_child(glow)
		_city_lights.append({"node": glow, "thresh": spec["thresh"]})

	# Atenuación del haz solar pintado arriba a la izquierda cuando se oculta el sol.
	left_dusk_veil = Polygon2D.new()
	left_dusk_veil.polygon = PackedVector2Array([
		Vector2(0, 0),
		Vector2(166, 0),
		Vector2(166, 178),
		Vector2(0, 178),
	])
	left_dusk_veil.color = Color.WHITE
	left_dusk_veil.vertex_colors = PackedColorArray([
		Color(0.24, 0.22, 0.38, 0.0),
		Color(0.24, 0.22, 0.38, 0.0),
		Color(0.24, 0.22, 0.38, 0.0),
		Color(0.24, 0.22, 0.38, 0.0),
	])
	left_dusk_veil.z_index = 1
	add_child(left_dusk_veil)

	# Rayos cálidos de sol de tarde (ventana izquierda + ventanal central).
	left_sun_beam = Polygon2D.new()
	left_sun_beam.polygon = PackedVector2Array([
		Vector2(0, 0),
		Vector2(154, 0),
		Vector2(212, 204),
		Vector2(0, 214),
	])
	left_sun_beam.color = Color.WHITE
	left_sun_beam.material = add_mat
	left_sun_beam.z_index = 2
	add_child(left_sun_beam)

	sunset_overlay = Polygon2D.new()
	sunset_overlay.polygon = PackedVector2Array([
		Vector2(168, 76),
		Vector2(324, 76),
		Vector2(414, 276),
		Vector2(182, 276),
	])
	sunset_overlay.color = Color.WHITE
	sunset_overlay.material = add_mat
	sunset_overlay.z_index = 2
	add_child(sunset_overlay)

	# Motitas de polvo dorado flotando en la luz de tarde.
	var mote_origins := [
		Vector2(86, 62), Vector2(128, 94), Vector2(198, 108), Vector2(246, 134),
		Vector2(288, 120), Vector2(218, 172), Vector2(310, 166), Vector2(154, 148),
	]
	for i in mote_origins.size():
		var m := ColorRect.new()
		m.position = mote_origins[i]
		m.size = Vector2(2, 2) if i % 2 == 0 else Vector2(1, 1)
		m.color = Color(1.0, 0.78, 0.42, 0.28)
		m.material = add_mat
		m.mouse_filter = Control.MOUSE_FILTER_IGNORE
		m.z_index = 3
		add_child(m)
		_dust_motes.append({"node": m, "origin": mote_origins[i], "phase": float(i) * 0.9})

	# Resplandor cálido radial de foco interior (sin bordes geométricos) al anochecer.
	var lamp_grad := Gradient.new()
	lamp_grad.colors = PackedColorArray([
		Color(1.0, 0.78, 0.42, 0.22),
		Color(1.0, 0.74, 0.38, 0.10),
		Color(1.0, 0.70, 0.34, 0.0),
	])
	lamp_grad.offsets = PackedFloat32Array([0.0, 0.48, 1.0])
	var lamp_tex := GradientTexture2D.new()
	lamp_tex.gradient = lamp_grad
	lamp_tex.fill = GradientTexture2D.FILL_RADIAL
	lamp_tex.fill_from = Vector2(0.5, 0.5)
	lamp_tex.fill_to = Vector2(1.0, 0.5)
	lamp_tex.width = 520
	lamp_tex.height = 300

	interior_lamp_glow = Sprite2D.new()
	interior_lamp_glow.texture = lamp_tex
	interior_lamp_glow.position = Vector2(320, 190)
	interior_lamp_glow.modulate.a = 0.0
	interior_lamp_glow.material = add_mat
	interior_lamp_glow.z_index = 2
	add_child(interior_lamp_glow)

	moonlight_overlay = Polygon2D.new()
	moonlight_overlay.polygon = PackedVector2Array([
		Vector2(168, 76),
		Vector2(324, 76),
		Vector2(342, 248),
		Vector2(132, 248),
	])
	moonlight_overlay.color = Color.WHITE
	moonlight_overlay.vertex_colors = PackedColorArray([
		Color(0.45, 0.58, 0.95, 0.24),
		Color(0.45, 0.58, 0.95, 0.24),
		Color(0.45, 0.58, 0.95, 0.0),
		Color(0.45, 0.58, 0.95, 0.0),
	])
	moonlight_overlay.modulate.a = 0.0
	moonlight_overlay.material = add_mat
	moonlight_overlay.z_index = 2
	add_child(moonlight_overlay)


func _sample_color_stops(p: float, stops: Array) -> Color:
	var t := clampf(p, 0.0, 1.0)
	for i in stops.size() - 1:
		var t0: float = stops[i][0]
		var t1: float = stops[i + 1][0]
		if t <= t1:
			var w := (t - t0) / maxf(0.0001, t1 - t0)
			return stops[i][1].lerp(stops[i + 1][1], w)
	return stops[-1][1]


func get_clock_text() -> String:
	if _lights_off:
		return "20:00"
	if _time_phase >= 0.92:
		return "19:35"
	if _time_phase >= 0.75:
		return "19:10"
	if _time_phase >= 0.52:
		return "18:45"
	if _time_phase >= 0.24:
		return "18:20"
	return "18:00"


func advance_time_of_day(target_phase: float, duration: float = 2.6) -> void:
	if _lights_off:
		return
	var clamped := clampf(target_phase, 0.0, 1.0)
	if clamped <= _time_phase + 0.005:
		return
	if is_instance_valid(_time_tween) and _time_tween.is_valid():
		_time_tween.kill()
	_time_tween = create_tween()
	_time_tween.tween_method(_apply_atmosphere, _time_phase, clamped, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _apply_atmosphere(phase: float) -> void:
	_time_phase = clampf(phase, 0.0, 1.0)
	if _lights_off:
		return

	# 1. Tinte global del cuarto: tarde dorada (18:00) -> ocaso cobrizo -> crepúsculo violeta -> anochecer.
	if is_instance_valid(room_modulate):
		room_modulate.color = _sample_color_stops(_time_phase, [
			[0.00, Color(1.04, 0.87, 0.66)],
			[0.30, Color(0.95, 0.76, 0.63)],
			[0.58, Color(0.78, 0.69, 0.79)],
			[0.82, Color(0.64, 0.63, 0.78)],
			[1.00, Color(0.56, 0.57, 0.74)],
		])

	# 2. Vidrios del ventanal: dorado tarde -> rojo ocaso -> crepúsculo morado -> noche azul cobalto.
	var glass_tint := _sample_color_stops(_time_phase, [
		[0.00, Color(1.00, 0.74, 0.34, 0.12)],
		[0.30, Color(0.95, 0.36, 0.18, 0.36)],
		[0.58, Color(0.24, 0.16, 0.44, 0.58)],
		[0.82, Color(0.08, 0.10, 0.28, 0.76)],
		[1.00, Color(0.05, 0.07, 0.22, 0.84)],
	])
	for glass in _window_glass_layers:
		if is_instance_valid(glass):
			glass.color = glass_tint

	var sky_alpha := smoothstep(0.35, 0.95, _time_phase) * 0.46
	for sky in _window_sky_layers:
		if is_instance_valid(sky):
			sky.color = Color(0.03, 0.05, 0.18, sky_alpha)

	# 3. Haz solar del ventanal y ventana izquierda: dorado intenso -> cobrizo -> violeta suave -> apagado.
	var sun_color := _sample_color_stops(_time_phase, [
		[0.00, Color(1.00, 0.64, 0.24, 0.28)],
		[0.30, Color(1.00, 0.42, 0.18, 0.24)],
		[0.58, Color(0.72, 0.38, 0.48, 0.09)],
		[0.80, Color(0.35, 0.28, 0.52, 0.0)],
		[1.00, Color(0.35, 0.28, 0.52, 0.0)],
	])
	if is_instance_valid(sunset_overlay):
		sunset_overlay.vertex_colors = PackedColorArray([
			Color(sun_color.r, sun_color.g, sun_color.b, sun_color.a),
			Color(sun_color.r, sun_color.g, sun_color.b, sun_color.a * 0.75),
			Color(sun_color.r, sun_color.g, sun_color.b, 0.0),
			Color(sun_color.r, sun_color.g, sun_color.b, 0.0),
		])
		sunset_overlay.modulate.a = 1.0 if sun_color.a > 0.005 else 0.0

	if is_instance_valid(left_sun_beam):
		left_sun_beam.vertex_colors = PackedColorArray([
			Color(sun_color.r, sun_color.g, sun_color.b, sun_color.a * 0.72),
			Color(sun_color.r, sun_color.g, sun_color.b, sun_color.a * 0.42),
			Color(sun_color.r, sun_color.g, sun_color.b, 0.0),
			Color(sun_color.r, sun_color.g, sun_color.b, 0.0),
		])

	if is_instance_valid(left_dusk_veil):
		var veil_a := smoothstep(0.40, 0.92, _time_phase) * 0.42
		left_dusk_veil.vertex_colors = PackedColorArray([
			Color(0.20, 0.20, 0.36, veil_a),
			Color(0.20, 0.20, 0.36, 0.0),
			Color(0.20, 0.20, 0.36, 0.0),
			Color(0.20, 0.20, 0.36, veil_a * 0.45),
		])

	# 4. Luz tibia interior al anochecer y resplandor lunar nocturno en el piso.
	if is_instance_valid(interior_lamp_glow):
		interior_lamp_glow.modulate.a = smoothstep(0.55, 0.92, _time_phase) * 0.85
	if is_instance_valid(moonlight_overlay):
		moonlight_overlay.modulate.a = smoothstep(0.62, 1.0, _time_phase) * 0.36

	# 5. Motas de polvo visibles mientras entra el sol de tarde.
	var sun_vis := clampf(1.0 - smoothstep(0.28, 0.72, _time_phase), 0.0, 1.0)
	for mote in _dust_motes:
		var node: ColorRect = mote["node"]
		if is_instance_valid(node):
			node.visible = sun_vis > 0.02

	# 6. Ventanitas encendidas en San Pedro al caer la noche.
	for item in _city_lights:
		var glow: ColorRect = item["node"]
		var thresh: float = item["thresh"]
		if is_instance_valid(glow):
			var lit := smoothstep(thresh - 0.08, thresh + 0.10, _time_phase)
			glow.color = Color(1.35, 1.0, 0.44, lit * 0.92)

	var clock_now := get_clock_text()
	if clock_now != _last_clock_text:
		_last_clock_text = clock_now
		clock_changed.emit(clock_now)


func _process(delta: float) -> void:
	_pulse_time += delta
	# Progresión gradual continua del anochecer mientras Sam explora su cuarto.
	if exploration_active and not _lights_off and _time_phase < 0.96 and not (is_instance_valid(_time_tween) and _time_tween.is_running()):
		_apply_atmosphere(minf(0.96, _time_phase + delta * 0.0055))

	# Titileo de estrellas al anochecer y motas de polvo flotando en la luz de tarde.
	var star_base := smoothstep(0.45, 0.92, _time_phase)
	for st in _stars:
		var snode: ColorRect = st["node"]
		if is_instance_valid(snode):
			var twinkle := 0.55 + 0.45 * sin(_pulse_time * 2.2 + float(st["phase"]))
			snode.color = Color(1.2, 1.3, 1.6, star_base * twinkle)

	var sun_vis := clampf(1.0 - smoothstep(0.28, 0.72, _time_phase), 0.0, 1.0)
	if sun_vis > 0.02 and not _lights_off:
		for mote in _dust_motes:
			var mnode: ColorRect = mote["node"]
			if is_instance_valid(mnode):
				var ph := float(mote["phase"])
				mnode.position = mote["origin"] + Vector2(sin(_pulse_time * 0.65 + ph) * 3.5, cos(_pulse_time * 0.48 + ph) * 2.5)
				mnode.color = Color(1.0, 0.80, 0.44, sun_vis * (0.18 + 0.12 * sin(_pulse_time * 1.4 + ph)))

	if is_instance_valid(sleeping_sprite) and sleeping_sprite.visible:
		_sleep_anim_time += delta * 1.75
		sleeping_sprite.frame = int(_sleep_anim_time) % 4
	if _zzz_active:
		_zzz_timer -= delta
		if _zzz_timer <= 0.0:
			_zzz_timer = 0.95
			_spawn_sleep_z()
	if is_instance_valid(embargo_sprite) and _embargo_placed and not GameManager.has_item("aviso_embargo"):
		embargo_sprite.modulate = Color(1.0, 0.96, 0.85).lerp(Color(1.08, 1.04, 0.96), 0.5 + 0.5 * sin(_pulse_time * 4.2))
	elif is_instance_valid(embargo_sprite) and _embargo_placed:
		embargo_sprite.modulate = Color.WHITE

	if not exploration_active or not is_instance_valid(samuel) or not samuel.can_move:
		hotspot_indicator.hide()
		return

	var spot := nearest_hotspot()
	if spot.is_empty():
		hotspot_indicator.hide()
	else:
		hotspot_indicator.position = spot["badge"] + Vector2(0, sin(_pulse_time * 5.0) * 2.0)
		hotspot_indicator.show()


func nearest_hotspot() -> Dictionary:
	if not is_instance_valid(samuel):
		return {}
	var best: Dictionary = {}
	var best_dist := 1e9
	for spot in _hotspots:
		if spot["id"] == "chamarra" and GameManager.has_item("chamarra"):
			continue
		var min_d := 1e9
		for pt in spot["points"]:
			min_d = minf(min_d, samuel.position.distance_to(pt))
		if min_d <= spot["radius"] and min_d < best_dist:
			best_dist = min_d
			best = spot
	return best


func _draw_slit_mask(overlay: Node2D, open_amount: float) -> void:
	if open_amount >= 1.0:
		return
	if open_amount <= 0.0:
		overlay.draw_rect(Rect2(0, 0, 640, 360), Color.BLACK)
		return
	var slit_h := 180.0 * open_amount
	var top_h := 180.0 - slit_h
	var bot_y := 180.0 + slit_h
	overlay.draw_rect(Rect2(0, 0, 640, top_h), Color.BLACK)
	overlay.draw_rect(Rect2(0, bot_y, 640, 360 - bot_y), Color.BLACK)
	var edge := minf(16.0, slit_h * 0.3)
	overlay.draw_rect(Rect2(0, top_h, 640, edge), Color(0, 0, 0, 0.55))
	overlay.draw_rect(Rect2(0, bot_y - edge, 640, edge), Color(0, 0, 0, 0.55))


func shake_room_knock() -> void:
	if is_instance_valid(samuel):
		samuel.face(Vector2.RIGHT)
	var tw := create_tween()
	tw.tween_property(self, "position", Vector2(2, -1), 0.04)
	tw.tween_property(self, "position", Vector2(-2, 1), 0.05)
	tw.tween_property(self, "position", Vector2(1, 1), 0.05)
	tw.tween_property(self, "position", Vector2.ZERO, 0.06)


func transition_to_room_and_welcome_visitors(audio: Node = null) -> void:
	if _visitors_entered:
		return
	_visitors_entered = true
	in_intro = false

	if not is_inside_tree():
		return

	# Sam camina desde la caldera hasta abrir la puerta.
	await _walk_path(samuel, [Vector2(458, 224), Vector2(548, 148)], Vector2.UP, 140.0)
	if not is_inside_tree():
		return

	if is_instance_valid(audio):
		audio.play("door")
	door_open_sprite.show()
	await get_tree().create_timer(0.18).timeout
	if not is_inside_tree():
		return

	# Sam despeja la puerta para que Don Torrico y Doña Julia entren juntos.
	await _walk_path(samuel, [Vector2(456, 216)], Vector2.RIGHT, 130.0)
	if not is_inside_tree():
		return

	var done_count := [0]
	_run_walk(samuel, [Vector2(246, 218)], Vector2.RIGHT, 125.0, done_count)
	torrico.position = Vector2(558, 134)
	torrico.show()
	_run_walk(torrico, [Vector2(476, 198), Vector2(332, 214)], Vector2.LEFT, 112.0, done_count)
	await get_tree().create_timer(0.28).timeout
	if not is_inside_tree():
		return
	julia.position = Vector2(562, 132)
	julia.show()
	_run_walk(julia, [Vector2(488, 206), Vector2(398, 224)], Vector2.LEFT, 112.0, done_count)

	while done_count[0] < 3 and is_inside_tree():
		await get_tree().process_frame

	door_open_sprite.hide()
	if is_instance_valid(audio):
		audio.play("door_close")


func focus_speaker(speaker_name: String) -> void:
	if not is_instance_valid(torrico) or not is_instance_valid(julia):
		return
	if "TORRICO" in speaker_name:
		torrico.set_facing(CharacterNPC.Facing.SIDE, true)
		julia.set_facing(CharacterNPC.Facing.SIDE, true)
		samuel.face(Vector2.RIGHT)
	elif "JULIA" in speaker_name:
		julia.set_facing(CharacterNPC.Facing.SIDE, true)
		torrico.set_facing(CharacterNPC.Facing.DOWN, false)
		samuel.face(Vector2.RIGHT)
	else:
		samuel.face(Vector2.RIGHT)
		torrico.set_facing(CharacterNPC.Facing.SIDE, true)
		julia.set_facing(CharacterNPC.Facing.SIDE, true)


func place_embargo_on_desk(audio: Node = null) -> void:
	if _embargo_placed:
		return
	_embargo_placed = true
	if is_instance_valid(torrico):
		torrico.set_facing(CharacterNPC.Facing.UP, false)
		get_tree().create_timer(0.35).timeout.connect(func() -> void:
			if is_instance_valid(torrico) and torrico.visible and is_instance_valid(door_open_sprite) and not door_open_sprite.visible:
				torrico.set_facing(CharacterNPC.Facing.SIDE, true)
		)
	if is_instance_valid(embargo_sprite):
		embargo_sprite.show()
		embargo_sprite.position = Vector2(326, 94)
		var tw := create_tween()
		tw.tween_property(embargo_sprite, "position:y", 100.0, 0.2).set_trans(Tween.TRANS_QUAD)
	if is_instance_valid(audio):
		audio.play("paper")


func visitors_depart(audio: Node = null) -> void:
	if not is_inside_tree():
		return
	place_embargo_on_desk(null)
	if is_instance_valid(audio):
		audio.play("door")
	door_open_sprite.show()

	var done_count := [0]
	_run_walk_then_hide(julia, [Vector2(488, 204), Vector2(560, 134)], Vector2.UP, 118.0, done_count)
	await get_tree().create_timer(0.22).timeout
	if not is_inside_tree():
		return
	_run_walk_then_hide(torrico, [Vector2(476, 196), Vector2(558, 134)], Vector2.UP, 118.0, done_count)

	while done_count[0] < 2 and is_inside_tree():
		await get_tree().process_frame

	door_open_sprite.hide()
	if is_instance_valid(audio):
		audio.play("door_close")
	samuel.face(Vector2.UP)


func _run_walk(actor: Node2D, waypoints: Array[Vector2], end_facing: Vector2, speed_px: float, done_count: Array) -> void:
	await _walk_path(actor, waypoints, end_facing, speed_px)
	done_count[0] += 1


func _run_walk_then_hide(actor: Node2D, waypoints: Array[Vector2], end_facing: Vector2, speed_px: float, done_count: Array) -> void:
	await _walk_path(actor, waypoints, end_facing, speed_px)
	if is_instance_valid(actor):
		actor.hide()
	done_count[0] += 1


func pickup_chamarra(audio: Node = null) -> void:
	if is_instance_valid(chamarra_sprite):
		chamarra_sprite.hide()
	_apply_indoor_sweater(false)
	if is_instance_valid(audio):
		audio.play("cloth")


func walk_samuel_to_bed() -> void:
	var waypoints: Array[Vector2] = []
	if is_instance_valid(samuel):
		# Si estaba abajo/a los pies de la cama, rodea sin rozar la esquina hacia el pasillo derecho.
		if samuel.position.y >= 228.0 or samuel.position.x < 150.0:
			waypoints.append(Vector2(166, 248))
		waypoints.append(Vector2(166, 212))
	await _walk_path(samuel, waypoints, Vector2.LEFT, 122.0)


func tuck_samuel_into_bed(audio: Node = null) -> void:
	if not is_inside_tree():
		return
	await get_tree().create_timer(0.10).timeout
	if not is_inside_tree():
		return

	# 1. Deja la chamarra doblada sobre los pies de la cama (rebote suave al apoyarla).
	_apply_indoor_sweater(true)
	if is_instance_valid(audio):
		audio.play("cloth")
	if is_instance_valid(chamarra_sprite):
		chamarra_sprite.position = Vector2(85, 168)
		chamarra_sprite.z_index = 2
		chamarra_sprite.modulate.a = 0.0
		chamarra_sprite.show()
		var jacket_tw := create_tween()
		jacket_tw.set_parallel(true)
		jacket_tw.tween_property(chamarra_sprite, "modulate:a", 1.0, 0.16)
		jacket_tw.tween_property(chamarra_sprite, "position:y", 178.0, 0.24).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

	await get_tree().create_timer(0.22).timeout
	if not is_inside_tree():
		return

	# 2. Camina ya en chompa hasta la cabecera junto a la almohada.
	await _walk_path(samuel, [Vector2(164, 152)], Vector2.LEFT, 118.0)
	if not is_inside_tree():
		return

	# 3. Solapa real del aguayo de la cama para que Sam se meta físicamente debajo de la frazada.
	var bed_blanket_lip := Sprite2D.new()
	bed_blanket_lip.texture = load("res://assets/sprites/cutscenes/cuarto_samuel_ortografico.png")
	bed_blanket_lip.centered = false
	bed_blanket_lip.region_enabled = true
	bed_blanket_lip.region_rect = Rect2(62, 134, 76, 74)
	bed_blanket_lip.position = Vector2(62, 134)
	bed_blanket_lip.z_index = 1
	add_child(bed_blanket_lip)

	if is_instance_valid(audio):
		audio.play("bed_tuck")
	if is_instance_valid(samuel):
		samuel.face(Vector2.DOWN)
		var hop_tw := create_tween()
		hop_tw.set_parallel(true)
		hop_tw.tween_property(samuel, "position:x", 100.0, 0.30).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		hop_tw.tween_property(samuel, "position:y", 136.0, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		hop_tw.tween_property(samuel, "position:y", 150.0, 0.15).set_delay(0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await hop_tw.finished
	if not is_inside_tree():
		if is_instance_valid(bed_blanket_lip):
			bed_blanket_lip.queue_free()
		return

	# 4. Se recuesta hacia la almohada detrás del aguayo y aparece su sprite dormido asentándose suave.
	if is_instance_valid(sleeping_sprite):
		_sleep_anim_time = 0.0
		sleeping_sprite.frame = 0
		sleeping_sprite.position = Vector2(100, 123)
		sleeping_sprite.modulate.a = 0.0
		sleeping_sprite.show()

	var tuck_tw := create_tween()
	tuck_tw.set_parallel(true)
	if is_instance_valid(samuel):
		tuck_tw.tween_property(samuel, "position:y", 142.0, 0.20).set_trans(Tween.TRANS_SINE)
		tuck_tw.tween_property(samuel, "scale", Vector2(2.4, 2.18), 0.20).set_trans(Tween.TRANS_SINE)
		tuck_tw.tween_property(samuel, "modulate:a", 0.0, 0.16)
	if is_instance_valid(sleeping_sprite):
		tuck_tw.tween_property(sleeping_sprite, "modulate:a", 1.0, 0.20).set_delay(0.05)
		tuck_tw.tween_property(sleeping_sprite, "position:y", 126.0, 0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT).set_delay(0.05)
	await tuck_tw.finished

	if is_instance_valid(bed_blanket_lip):
		bed_blanket_lip.queue_free()
	if is_instance_valid(chamarra_sprite):
		chamarra_sprite.z_index = 0
	if is_instance_valid(samuel):
		samuel.hide()
		samuel.modulate.a = 1.0
		samuel.scale = ACTOR_SCALE


func turn_off_lights_for_night(audio: Node = null) -> void:
	if not is_inside_tree():
		return
	await get_tree().create_timer(0.20).timeout
	if not is_inside_tree():
		return
	if is_instance_valid(_time_tween) and _time_tween.is_valid():
		_time_tween.kill()
	_lights_off = true
	clock_changed.emit(get_clock_text())
	if is_instance_valid(audio):
		audio.play("switch")
	var night_tw := create_tween()
	night_tw.set_parallel(true)
	if is_instance_valid(room_modulate):
		night_tw.tween_property(room_modulate, "color", Color(0.24, 0.28, 0.48), 0.55).set_trans(Tween.TRANS_SINE)
	if is_instance_valid(sunset_overlay):
		night_tw.tween_property(sunset_overlay, "modulate:a", 0.0, 0.55).set_trans(Tween.TRANS_SINE)
	if is_instance_valid(left_sun_beam):
		night_tw.tween_property(left_sun_beam, "modulate:a", 0.0, 0.55).set_trans(Tween.TRANS_SINE)
	if is_instance_valid(interior_lamp_glow):
		night_tw.tween_property(interior_lamp_glow, "modulate:a", 0.0, 0.35).set_trans(Tween.TRANS_SINE)
	if is_instance_valid(left_dusk_veil):
		left_dusk_veil.vertex_colors = PackedColorArray([
			Color(0.14, 0.16, 0.30, 0.48),
			Color(0.14, 0.16, 0.30, 0.0),
			Color(0.14, 0.16, 0.30, 0.0),
			Color(0.14, 0.16, 0.30, 0.22),
		])
	for glass in _window_glass_layers:
		if is_instance_valid(glass):
			night_tw.tween_property(glass, "color", Color(0.04, 0.06, 0.20, 0.90), 0.55).set_trans(Tween.TRANS_SINE)
	for sky in _window_sky_layers:
		if is_instance_valid(sky):
			night_tw.tween_property(sky, "color", Color(0.02, 0.04, 0.16, 0.52), 0.55).set_trans(Tween.TRANS_SINE)
	for mote in _dust_motes:
		var mnode: ColorRect = mote["node"]
		if is_instance_valid(mnode):
			mnode.hide()
	if is_instance_valid(moonlight_overlay):
		night_tw.tween_property(moonlight_overlay, "modulate:a", 1.0, 0.55).set_trans(Tween.TRANS_SINE)
	await night_tw.finished
	if not is_inside_tree():
		return
	if is_instance_valid(audio):
		audio.play("night_breeze", 0.0, -3.0)
	_zzz_active = true
	_zzz_timer = 0.0


func close_eyelids_to_sleep() -> void:
	_zzz_active = false
	if not is_inside_tree():
		return
	if not is_instance_valid(_sleep_eyelids_layer):
		_sleep_eyelids_layer = CanvasLayer.new()
		_sleep_eyelids_layer.layer = 20
		add_child(_sleep_eyelids_layer)
		_sleep_eyelids_overlay = Node2D.new()
		_sleep_eyelids_overlay.draw.connect(_draw_sleep_eyelids)
		_sleep_eyelids_layer.add_child(_sleep_eyelids_overlay)

	_sleep_eyelid_open = 1.0
	var tw := create_tween()
	tw.tween_method(_set_sleep_eyelid_open, 1.0, 0.36, 0.42).set_trans(Tween.TRANS_SINE)
	tw.tween_method(_set_sleep_eyelid_open, 0.36, 0.54, 0.22).set_trans(Tween.TRANS_SINE)
	tw.tween_method(_set_sleep_eyelid_open, 0.54, 0.0, 0.58).set_trans(Tween.TRANS_SINE)
	await tw.finished
	if is_inside_tree():
		await get_tree().create_timer(0.18).timeout


func _set_sleep_eyelid_open(val: float) -> void:
	_sleep_eyelid_open = clampf(val, 0.0, 1.0)
	if is_instance_valid(_sleep_eyelids_overlay):
		_sleep_eyelids_overlay.queue_redraw()


func _draw_sleep_eyelids() -> void:
	_draw_slit_mask(_sleep_eyelids_overlay, _sleep_eyelid_open)


func _spawn_sleep_z() -> void:
	if not is_instance_valid(_fx_layer):
		return
	var z_lbl := Label.new()
	z_lbl.text = "z"
	z_lbl.theme = preload("res://assets/ui/game_theme.tres")
	z_lbl.position = Vector2(102, 74)
	z_lbl.add_theme_font_size_override("font_size", 16)
	z_lbl.add_theme_color_override("font_color", Color("b4cbff"))
	z_lbl.add_theme_color_override("font_outline_color", Color("121826"))
	z_lbl.add_theme_constant_override("outline_size", 3)
	z_lbl.modulate.a = 0.0
	z_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx_layer.add_child(z_lbl)

	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(z_lbl, "position", Vector2(114, 48), 1.5).set_trans(Tween.TRANS_SINE)
	tw.tween_property(z_lbl, "modulate:a", 0.85, 0.35)
	tw.tween_property(z_lbl, "modulate:a", 0.0, 0.65).set_delay(0.85)
	tw.chain().tween_callback(z_lbl.queue_free)


func _walk_path(actor: Node2D, waypoints: Array[Vector2], end_facing: Vector2, speed_px: float = ACTOR_WALK_SPEED) -> void:
	if not is_instance_valid(actor) or not is_inside_tree():
		return
	for target in waypoints:
		var delta_vec := target - actor.position
		var dist := delta_vec.length()
		if dist < 2.0:
			continue
		_set_actor_facing_and_moving(actor, delta_vec, true)
		var tw := create_tween()
		tw.tween_property(actor, "position", target, dist / speed_px).set_trans(Tween.TRANS_LINEAR)
		await tw.finished
		if not is_instance_valid(actor) or not is_inside_tree():
			return
	_set_actor_facing_and_moving(actor, end_facing, false)


func _set_actor_facing_and_moving(actor: Node2D, dir: Vector2, moving: bool) -> void:
	if actor is Player:
		var p: Player = actor
		p.scripted_moving = moving
		p.face(dir)
	elif actor is CharacterNPC:
		var npc: CharacterNPC = actor
		npc.set_moving(moving)
		if absf(dir.x) >= absf(dir.y):
			npc.set_facing(CharacterNPC.Facing.SIDE, dir.x < 0.0)
		else:
			npc.set_facing(CharacterNPC.Facing.DOWN if dir.y > 0.0 else CharacterNPC.Facing.UP, false)
