extends Node2D
## Día 1 (Lunes, 18:00 PM) — "El Ultimátum": atardecer en el cuarto de Sam,
## visita de Don Torrico y Doña Julia, vigilia nocturna y mecánica de dormir > 22:00,
## con despertar matutino a las 05:30 AM del Martes para equipar la chamarra y salir.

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
var _is_tuesday_morning := false
var _last_clock_text := "18:00"
var time_minutes := 1080.0  # 18:00 = 1080 min

var _fx_layer: CanvasLayer
var _sleep_eyelids_layer: CanvasLayer
var _sleep_eyelids_overlay: Node2D
var _sleep_eyelid_open := 1.0
var door_open_sprite: Sprite2D
var door_blocker: CollisionShape2D
var chamarra_sprite: Sprite2D
var perchero_sprite: Sprite2D
var radio_sprite: Sprite2D
var croquis_sprite: Sprite2D
var steam_particles: CPUParticles2D
var embargo_sprite: Sprite2D
var sleeping_sprite: Sprite2D
var hotspot_indicator: Label
var drank_morning_tea := false

var exploration_active := false
var _hotspots: Array[Dictionary] = []
var _pulse_time := 0.0
var _sleep_anim_time := 0.0
var _visitors_entered := false
var _embargo_placed := false
var _zzz_active := false
var _zzz_timer := 0.0
var _yawn_triggered := false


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

	# Perchero de pared junto a la puerta principal con la chamarra colgada
	perchero_sprite = Sprite2D.new()
	perchero_sprite.texture = load("res://assets/sprites/props/perchero_con_chamarra.png")
	perchero_sprite.centered = false
	perchero_sprite.position = Vector2(488, 55)
	add_child(perchero_sprite)

	# Chamarra sprite compatibilidad (oculta o sincronizada con el perchero)
	chamarra_sprite = Sprite2D.new()
	chamarra_sprite.texture = load("res://assets/sprites/props/chamarra_cuarto.png")
	chamarra_sprite.centered = false
	chamarra_sprite.position = Vector2(488, 65)
	chamarra_sprite.hide()
	add_child(chamarra_sprite)

	# Mesa auxiliar con radio a transistores estilo retro entre el escritorio y la puerta
	radio_sprite = Sprite2D.new()
	radio_sprite.texture = load("res://assets/sprites/props/mesa_radio_cuarto.png")
	radio_sprite.centered = false
	radio_sprite.position = Vector2(456, 106)
	add_child(radio_sprite)

	# Croquis táctico ampliado de la ruta 131 sobre el escritorio
	croquis_sprite = Sprite2D.new()
	croquis_sprite.texture = load("res://assets/sprites/props/croquis_cuarto_ampliado.png")
	croquis_sprite.centered = false
	croquis_sprite.position = Vector2(266, 104)
	add_child(croquis_sprite)

	# Partículas de vapor ascendiendo de la taza/caldera de té caliente
	steam_particles = CPUParticles2D.new()
	steam_particles.position = Vector2(236, 88)
	steam_particles.amount = 6
	steam_particles.lifetime = 1.6
	steam_particles.direction = Vector2(0, -1)
	steam_particles.spread = 16.0
	steam_particles.gravity = Vector2(0, -8)
	steam_particles.initial_velocity_min = 5.0
	steam_particles.initial_velocity_max = 10.0
	steam_particles.scale_amount_min = 1.0
	steam_particles.scale_amount_max = 2.5
	steam_particles.color = Color(1.0, 1.0, 1.0, 0.28)
	add_child(steam_particles)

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
	hotspot_indicator.size = Vector2(24, 24)
	hotspot_indicator.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hotspot_indicator.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hotspot_indicator.add_theme_font_size_override("font_size", 14)
	hotspot_indicator.add_theme_color_override("font_color", Color("ffe494"))
	hotspot_indicator.add_theme_color_override("font_outline_color", Color("18120c"))
	hotspot_indicator.add_theme_constant_override("outline_size", 4)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.12, 0.16, 0.22, 0.90)
	sb.border_color = Color("ffcc44")
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	hotspot_indicator.add_theme_stylebox_override("normal", sb)
	hotspot_indicator.z_index = 5
	hotspot_indicator.hide()
	add_child(hotspot_indicator)

	_build_hotspots()
	if GameManager.trailer_mode:
		in_intro = false
		_visitors_entered = true
		exploration_active = true
		if is_instance_valid(samuel):
			samuel.can_move = true
			samuel.position = Vector2(246, 218)
			samuel.face(Vector2.RIGHT)
		if is_instance_valid(hotspot_indicator):
			hotspot_indicator.hide()
		if is_instance_valid(embargo_sprite):
			embargo_sprite.show()
		if is_instance_valid(torrico):
			torrico.show()
			torrico.position = Vector2(336, 214)
			torrico.set_facing(CharacterNPC.Facing.SIDE, true)
			if is_instance_valid(torrico.indicator):
				torrico.indicator.hide()
		if is_instance_valid(julia):
			julia.show()
			julia.position = Vector2(398, 222)
			julia.set_facing(CharacterNPC.Facing.SIDE, true)
			if is_instance_valid(julia.indicator):
				julia.indicator.hide()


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
		Rect2(454, 118, 38, 32),   # Mesa auxiliar de radio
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
	var perchero_prompt := ("E · Ponerse chamarra" if not GameManager.has_item("chamarra") else "E · Perchero vacío") if _is_tuesday_morning else "E · Revisar chamarra colgada"
	var puerta_prompt := "E · Salir a Plaza San Pedro" if _is_tuesday_morning else "E · Puerta de salida"
	var cama_prompt := "E · Acostarse a descansar"
	var caldera_prompt := "E · Tomar té caliente"
	if _is_tuesday_morning:
		caldera_prompt = "E · Tomar té de sultana caliente" if not drank_morning_tea else "E · Caldera de té de sultana"
	var radio_prompt := "E · Sintonizar noticias matutinas (05:35)" if _is_tuesday_morning else "E · Sintonizar radio"
	var ventana_prompt := "E · Mirar el amanecer en San Pedro" if _is_tuesday_morning else "E · Mirar por la ventana"
	var croquis_prompt := "E · Repasar tramo Plaza San Pedro" if _is_tuesday_morning else "E · Revisar croquis de la 131"

	_hotspots = [
		{
			"id": "perchero",
			"points": [Vector2(492, 110), Vector2(492, 134)],
			"radius": 46.0,
			"prompt": perchero_prompt,
			"badge": Vector2(482, 54),
			"face": Vector2.UP,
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
			"id": "puerta",
			"points": [Vector2(559, 144)],
			"radius": 46.0,
			"prompt": puerta_prompt,
			"badge": Vector2(549, 68),
			"face": Vector2.UP,
		},
		{
			"id": "caldera",
			"points": [Vector2(220, 196)],
			"radius": 34.0,
			"prompt": caldera_prompt,
			"badge": Vector2(212, 76),
			"face": Vector2.UP,
		},
		{
			"id": "radio",
			"points": [Vector2(473, 164), Vector2(473, 180)],
			"radius": 42.0,
			"prompt": radio_prompt,
			"badge": Vector2(463, 86),
			"face": Vector2.UP,
		},
		{
			"id": "ventana",
			"points": [Vector2(270, 196), Vector2(310, 196)],
			"radius": 38.0,
			"prompt": ventana_prompt,
			"badge": Vector2(260, 48),
			"face": Vector2.UP,
		},
		{
			"id": "croquis",
			"points": [Vector2(280, 196)],
			"radius": 36.0,
			"prompt": croquis_prompt,
			"badge": Vector2(272, 78),
			"face": Vector2.UP,
		},
		{
			"id": "periodicos",
			"points": [Vector2(320, 196)],
			"radius": 34.0,
			"prompt": "E · Revisar periódicos",
			"badge": Vector2(312, 82),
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

	if not _is_tuesday_morning:
		_hotspots.append({
			"id": "cama",
			"points": [Vector2(166, 166), Vector2(104, 254)],
			"radius": 44.0,
			"prompt": cama_prompt,
			"badge": Vector2(92, 74),
			"face": Vector2.LEFT,
		})


func _build_atmosphere(add_mat: CanvasItemMaterial) -> void:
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

		var sky_band := ColorRect.new()
		sky_band.position = pane.position
		sky_band.size = Vector2(pane.size.x, 22)
		sky_band.color = Color(0.04, 0.06, 0.22, 0.0)
		sky_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sky_band.z_index = 1
		add_child(sky_band)
		_window_sky_layers.append(sky_band)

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
	if _is_tuesday_morning:
		return "05:30"
	var total := int(time_minutes)
	var h := (total / 60) % 24
	var m := total % 60
	return "%02d:%02d" % [h, m]


func is_bedtime() -> bool:
	return time_minutes >= 1320.0  # 22:00 = 1320 min


func can_sleep() -> bool:
	return is_bedtime() and GameManager.has_item("aviso_embargo")


func advance_time_minutes(amount: float) -> void:
	if _is_tuesday_morning or _lights_off:
		return
	time_minutes = minf(1350.0, time_minutes + amount)
	var target_phase := clampf((time_minutes - 1080.0) / 270.0, 0.0, 1.0)
	advance_time_of_day(target_phase, 2.0)
	var clock_now := get_clock_text()
	if clock_now != _last_clock_text:
		_last_clock_text = clock_now
		clock_changed.emit(clock_now)


func advance_time_of_day(target_phase: float, duration: float = 2.6) -> void:
	if _lights_off or _is_tuesday_morning:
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
	if _lights_off or _is_tuesday_morning:
		return

	# Tinte global del cuarto: 18:00 (dorado) -> 19:30 (crepúsculo) -> 21:00 (azul violeta) -> 22:30 (noche cerrada).
	if is_instance_valid(room_modulate):
		room_modulate.color = _sample_color_stops(_time_phase, [
			[0.00, Color(1.04, 0.87, 0.66)],
			[0.25, Color(0.95, 0.76, 0.63)],
			[0.55, Color(0.78, 0.69, 0.79)],
			[0.80, Color(0.62, 0.62, 0.78)],
			[1.00, Color(0.50, 0.52, 0.72)],
		])

	var glass_tint := _sample_color_stops(_time_phase, [
		[0.00, Color(1.00, 0.74, 0.34, 0.12)],
		[0.25, Color(0.95, 0.36, 0.18, 0.36)],
		[0.55, Color(0.24, 0.16, 0.44, 0.58)],
		[0.80, Color(0.08, 0.10, 0.28, 0.78)],
		[1.00, Color(0.04, 0.06, 0.22, 0.88)],
	])
	for glass in _window_glass_layers:
		if is_instance_valid(glass):
			glass.color = glass_tint

	var sky_alpha := smoothstep(0.35, 0.95, _time_phase) * 0.48
	for sky in _window_sky_layers:
		if is_instance_valid(sky):
			sky.color = Color(0.03, 0.05, 0.18, sky_alpha)

	var sun_color := _sample_color_stops(_time_phase, [
		[0.00, Color(1.00, 0.64, 0.24, 0.28)],
		[0.25, Color(1.00, 0.42, 0.18, 0.24)],
		[0.55, Color(0.72, 0.38, 0.48, 0.09)],
		[0.75, Color(0.35, 0.28, 0.52, 0.0)],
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

	if is_instance_valid(interior_lamp_glow):
		interior_lamp_glow.modulate.a = smoothstep(0.50, 0.88, _time_phase) * 0.88
	if is_instance_valid(moonlight_overlay):
		moonlight_overlay.modulate.a = smoothstep(0.60, 1.0, _time_phase) * 0.40

	var sun_vis := clampf(1.0 - smoothstep(0.25, 0.68, _time_phase), 0.0, 1.0)
	for mote in _dust_motes:
		var node: ColorRect = mote["node"]
		if is_instance_valid(node):
			node.visible = sun_vis > 0.02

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

	# Progresión gradual del tiempo mientras Sam explora en Lunes
	if exploration_active and not _lights_off and not _is_tuesday_morning:
		time_minutes = minf(1350.0, time_minutes + delta * 0.30)
		var p := clampf((time_minutes - 1080.0) / 270.0, 0.0, 1.0)
		if p > _time_phase and not (is_instance_valid(_time_tween) and _time_tween.is_running()):
			_apply_atmosphere(p)
		var clock_now := get_clock_text()
		if clock_now != _last_clock_text:
			_last_clock_text = clock_now
			clock_changed.emit(clock_now)

	# Titileo de estrellas y motas de polvo
	var star_base := smoothstep(0.45, 0.92, _time_phase)
	for st in _stars:
		var snode: ColorRect = st["node"]
		if is_instance_valid(snode):
			var twinkle := 0.55 + 0.45 * sin(_pulse_time * 2.2 + float(st["phase"]))
			snode.color = Color(1.2, 1.3, 1.6, star_base * twinkle)

	var sun_vis := clampf(1.0 - smoothstep(0.25, 0.68, _time_phase), 0.0, 1.0)
	if sun_vis > 0.02 and not _lights_off and not _is_tuesday_morning:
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

	if GameManager.trailer_mode or not exploration_active or not is_instance_valid(samuel) or not samuel.can_move:
		if is_instance_valid(hotspot_indicator):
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
		if spot["id"] in ["chamarra", "perchero"] and _is_tuesday_morning and GameManager.has_item("chamarra"):
			continue
		if spot["id"] == "cama" and _is_tuesday_morning:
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

	await _walk_path(samuel, [Vector2(458, 224), Vector2(548, 148)], Vector2.UP, 140.0)
	if not is_inside_tree():
		return

	if is_instance_valid(audio):
		audio.play("door")
	door_open_sprite.show()
	await get_tree().create_timer(0.18).timeout
	if not is_inside_tree():
		return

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


## En Lunes: Samuel inspecciona que la chamarra colgada tenga llaves y monedas sin ponérsela.
func inspect_chamarra_on_rack(audio: Node = null) -> void:
	if is_instance_valid(audio):
		audio.play("cloth", 0.05, -2.0)


## En Martes mañana: Samuel descuelga la chamarra, se la pone y desactiva el sweater de entrecasa.
func equip_chamarra(audio: Node = null) -> void:
	if is_instance_valid(perchero_sprite):
		perchero_sprite.texture = load("res://assets/sprites/props/perchero_vacio.png")
	if is_instance_valid(chamarra_sprite):
		chamarra_sprite.hide()
	_apply_indoor_sweater(false)
	GameManager.set_item("chamarra", true)
	_build_hotspots()
	if is_instance_valid(audio):
		audio.play("cloth")


func on_morning_tea_drunk() -> void:
	drank_morning_tea = true
	_build_hotspots()


## Alias por compatibilidad
func pickup_chamarra(audio: Node = null) -> void:
	equip_chamarra(audio)


func walk_samuel_to_bed() -> void:
	var waypoints: Array[Vector2] = []
	if is_instance_valid(samuel):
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

	# Sam ya está en chompa de entrecasa; camina directo a la cabecera junto a la almohada.
	await _walk_path(samuel, [Vector2(164, 152)], Vector2.LEFT, 118.0)
	if not is_inside_tree():
		return

	# Solapa del aguayo de la cama para que Sam se meta físicamente debajo de la frazada.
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


func open_eyelids_morning() -> void:
	if not is_instance_valid(_sleep_eyelids_layer) or not is_instance_valid(_sleep_eyelids_overlay):
		return
	_sleep_eyelid_open = 0.0
	_sleep_eyelids_overlay.queue_redraw()
	var tw := create_tween()
	tw.tween_method(_set_sleep_eyelid_open, 0.0, 0.45, 0.65).set_trans(Tween.TRANS_SINE)
	tw.tween_method(_set_sleep_eyelid_open, 0.45, 0.25, 0.35).set_trans(Tween.TRANS_SINE)
	tw.tween_method(_set_sleep_eyelid_open, 0.25, 1.0, 0.70).set_trans(Tween.TRANS_SINE)
	await tw.finished
	if is_instance_valid(_sleep_eyelids_layer):
		_sleep_eyelids_layer.queue_free()
		_sleep_eyelids_layer = null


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


func _apply_morning_dawn() -> void:
	_lights_off = false
	_time_phase = 0.0
	if is_instance_valid(room_modulate):
		room_modulate.color = Color(0.72, 0.78, 0.95)
	for glass in _window_glass_layers:
		if is_instance_valid(glass):
			glass.color = Color(0.25, 0.45, 0.75, 0.45)
	for sky in _window_sky_layers:
		if is_instance_valid(sky):
			sky.color = Color(0.12, 0.22, 0.45, 0.40)
	if is_instance_valid(sunset_overlay):
		sunset_overlay.modulate.a = 0.0
	if is_instance_valid(left_sun_beam):
		left_sun_beam.modulate.a = 0.24
		left_sun_beam.vertex_colors = PackedColorArray([
			Color(0.65, 0.75, 0.95, 0.25),
			Color(0.65, 0.75, 0.95, 0.15),
			Color(0.65, 0.75, 0.95, 0.0),
			Color(0.65, 0.75, 0.95, 0.0),
		])
	if is_instance_valid(interior_lamp_glow):
		interior_lamp_glow.modulate.a = 0.0
	if is_instance_valid(moonlight_overlay):
		moonlight_overlay.modulate.a = 0.0
	for mote in _dust_motes:
		var mnode: ColorRect = mote["node"]
		if is_instance_valid(mnode):
			mnode.hide()
	for item in _city_lights:
		var glow: ColorRect = item["node"]
		if is_instance_valid(glow):
			glow.color = Color(1.2, 0.95, 0.5, 0.25)
	for st in _stars:
		var snode: ColorRect = st["node"]
		if is_instance_valid(snode):
			snode.color = Color(1.0, 1.0, 1.0, 0.0)


## Despertar matutino en el cuarto (Martes 05:30 AM).
func wake_up_tuesday_morning(audio: Node = null) -> void:
	_is_tuesday_morning = true
	time_minutes = 330.0  # 05:30 AM
	_apply_morning_dawn()
	_build_hotspots()
	clock_changed.emit("05:30")

	# Empieza la alarma al momento de despertar
	if is_instance_valid(audio) and audio.has_method("play_alarm_morning"):
		audio.play_alarm_morning()
	elif is_instance_valid(audio):
		audio.play("alarm_clock")

	# Abre los párpados pausadamente hacia la fría luz matutina
	await open_eyelids_morning()

	# La alarma suena unos 2.5s en total para distinguirse claramente antes de incorporarse
	if is_inside_tree():
		await get_tree().create_timer(1.0).timeout

	# Apagar la alarma justo en el momento en que Sam se incorpora de la cama
	if is_instance_valid(audio) and audio.has_method("stop_alarm_morning"):
		audio.stop_alarm_morning()

	# Sonido suave de la frazada/ropa al incorporarse
	if is_instance_valid(audio):
		audio.play("cloth", 0.05, -2.0)

	# Sam se levanta de la cama al pasillo despejado en su chompa de lana
	if is_instance_valid(sleeping_sprite):
		sleeping_sprite.hide()
	if is_instance_valid(samuel):
		samuel.position = Vector2(195, 235)
		samuel.face(Vector2.RIGHT)
		samuel.show()
		samuel.can_move = true
	exploration_active = true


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
