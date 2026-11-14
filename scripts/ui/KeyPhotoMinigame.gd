class_name KeyPhotoMinigame
extends Control
## Minijuego Cenital: "La Foto en el Mostrador" (Viernes Tarde)
## Samuel alinea la llave maestra sobre la plantilla milimetrada de El Choco,
## ajusta el enfoque óptico de su cámara/visor y toma las fotos Cara A y Cara B,
## con la opción de tapar todo con el paño de mostrador ante cualquier sospecha.

signal completed(success: bool)

var audio: Node
var _font: Font
var _plantilla_tex: Texture2D
var _llavero_tex: Texture2D

# Nodos visuales
var _desk_bg: Panel
var _grid_rect: TextureRect
var _key_rect: TextureRect
var _guide_box: Panel
var _viewfinder_overlay: Control
var _newspaper_cover: Panel
var _flash_rect: ColorRect

# Indicadores de estado
var _title_lbl: Label
var _instructions_lbl: Label
var _focus_bar: ProgressBar
var _focus_lbl: Label
var _tension_bar: ProgressBar
var _tension_lbl: Label
var _polaroid_a: Panel
var _polaroid_b: Panel
var _panic_indicator: Panel
var _shutter_btn: Button

# Variables de juego (compatibles con test runner)
var _key_pos := Vector2(380, 165)
var _target_slot := Vector2(230, 175)
var _focus_val := 0.25
var _target_focus := 0.72
var _side_a_done := false
var _side_b_done := false
var _is_flipped := false
var _is_covered := false
var _tension_timer := 22.0
var _tension_max := 22.0
var _faucet_audio_cooldown := 0.0
var _is_finished := false
var _completed_emitted := false
var _has_played_beep := false


func _ready() -> void:
	custom_minimum_size = Vector2(640, 360)
	size = Vector2(640, 360)
	mouse_filter = MOUSE_FILTER_STOP

	_font = load("res://assets/fonts/m5x7/m5x7.ttf")
	_plantilla_tex = load("res://assets/sprites/items/plantilla_milimetrada.png")
	_llavero_tex = load("res://assets/sprites/items/llavero_dorado.png")

	_build_ui()
	_update_visuals()


func set_remaining_time(time_left: float, max_time: float = 22.0) -> void:
	if _is_finished or _completed_emitted:
		return
	_tension_max = max_time
	_tension_timer = clampf(time_left, 1.0, max_time)
	if is_instance_valid(_tension_bar):
		_tension_bar.max_value = _tension_max
		_tension_bar.value = _tension_timer


func get_remaining_time() -> float:
	return _tension_timer


func _build_ui() -> void:
	# 1. Fondo de mesa de mármol y madera caoba del mostrador
	_desk_bg = Panel.new()
	_desk_bg.size = Vector2(640, 360)
	var bg_style := StyleBoxFlat.new()
	bg_style.bg_color = Color(0.06, 0.07, 0.09, 0.98)
	bg_style.border_color = Color(0.72, 0.58, 0.28, 0.9)
	bg_style.set_border_width_all(2)
	_desk_bg.add_theme_stylebox_override("panel", bg_style)
	add_child(_desk_bg)

	# Tapa de mármol del mostrador
	var marble := Panel.new()
	marble.position = Vector2(20, 48)
	marble.size = Vector2(600, 264)
	var m_style := StyleBoxFlat.new()
	m_style.bg_color = Color(0.14, 0.16, 0.18, 0.95)
	m_style.border_color = Color(0.28, 0.32, 0.36, 0.8)
	m_style.set_border_width_all(1)
	marble.add_theme_stylebox_override("panel", m_style)
	_desk_bg.add_child(marble)

	# 2. Barra Superior: Visor de Cámara y Pasos de Méndez
	var top_bar := Panel.new()
	top_bar.position = Vector2(10, 8)
	top_bar.size = Vector2(620, 36)
	var tb_style := StyleBoxFlat.new()
	tb_style.bg_color = Color(0.03, 0.04, 0.06, 0.95)
	tb_style.border_color = Color(0.65, 0.52, 0.25, 0.85)
	tb_style.set_border_width_all(1)
	top_bar.add_theme_stylebox_override("panel", tb_style)
	add_child(top_bar)

	_title_lbl = _make_label(top_bar, "VISOR RÉFLEX 1:1 · CAFETERÍA", Vector2(12, 4), Vector2(280, 18), 16, Color(1.0, 0.86, 0.38))
	_instructions_lbl = _make_label(top_bar, "[WASD]: Alinear  ·  [Q / E]: Foco  ·  [Espacio]: Disparar  ·  [F]: Voltear  ·  [Shift]: Tapar", Vector2(12, 20), Vector2(400, 14), 16, Color(0.85, 0.85, 0.85))

	# Medidor de Tiempo / Pasos de Méndez
	_make_label(top_bar, "PASOS EN GALERÍA:", Vector2(416, 4), Vector2(96, 16), 16, Color(0.6, 0.85, 1.0))
	_tension_bar = ProgressBar.new()
	_tension_bar.position = Vector2(516, 6)
	_tension_bar.size = Vector2(94, 12)
	_tension_bar.max_value = _tension_max
	_tension_bar.value = _tension_timer
	_tension_bar.show_percentage = false
	var wb_fill := StyleBoxFlat.new()
	wb_fill.bg_color = Color(0.25, 0.65, 0.95, 0.9)
	var wb_bg := StyleBoxFlat.new()
	wb_bg.bg_color = Color(0.08, 0.12, 0.16, 0.95)
	_tension_bar.add_theme_stylebox_override("fill", wb_fill)
	_tension_bar.add_theme_stylebox_override("background", wb_bg)
	top_bar.add_child(_tension_bar)

	_tension_lbl = _make_label(top_bar, "Méndez en el baño...", Vector2(416, 20), Vector2(194, 14), 16, Color(0.4, 0.75, 0.95))
	_tension_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	# 3. Hoja Milimetrada de El Choco (Centro-Izquierda)
	_grid_rect = TextureRect.new()
	_grid_rect.texture = _plantilla_tex
	_grid_rect.position = Vector2(120, 70)
	_grid_rect.size = Vector2(220, 220)
	_grid_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_grid_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_desk_bg.add_child(_grid_rect)

	# Marco guía de silueta objetivo sobre la plantilla
	_guide_box = Panel.new()
	_guide_box.position = _target_slot
	_guide_box.size = Vector2(44, 44)
	var g_style := StyleBoxFlat.new()
	g_style.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	g_style.border_color = Color(0.9, 0.25, 0.25, 0.85)
	g_style.set_border_width_all(2)
	_guide_box.add_theme_stylebox_override("panel", g_style)
	_desk_bg.add_child(_guide_box)

	# 4. Llavero Dorado (Controlable / Arrastrable)
	_key_rect = TextureRect.new()
	_key_rect.texture = _llavero_tex
	_key_rect.position = _key_pos
	_key_rect.size = Vector2(40, 40)
	_key_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_key_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_key_rect.z_index = 5
	_desk_bg.add_child(_key_rect)

	# 5. Superposición de Visor Óptico Réflex (Retículas y Marco de Cámara)
	_viewfinder_overlay = Control.new()
	_viewfinder_overlay.size = Vector2(240, 240)
	_viewfinder_overlay.position = Vector2(110, 60)
	_viewfinder_overlay.mouse_filter = MOUSE_FILTER_IGNORE
	_viewfinder_overlay.draw.connect(_on_viewfinder_draw)
	_desk_bg.add_child(_viewfinder_overlay)

	# 6. Panel Derecho: Calibración Óptica y Revelado Polaroid
	var side_panel := Panel.new()
	side_panel.position = Vector2(366, 68)
	side_panel.size = Vector2(244, 236)
	var sp_style := StyleBoxFlat.new()
	sp_style.bg_color = Color(0.05, 0.07, 0.09, 0.94)
	sp_style.border_color = Color(0.55, 0.45, 0.25, 0.75)
	sp_style.set_border_width_all(1)
	side_panel.add_theme_stylebox_override("panel", sp_style)
	_desk_bg.add_child(side_panel)

	_make_label(side_panel, "CALIBRACIÓN ÓPTICA", Vector2(14, 8), Vector2(216, 18), 16, Color(1.0, 0.85, 0.4))

	# Barra de enfoque de lente
	_make_label(side_panel, "ENFOQUE [Q / E]:", Vector2(14, 28), Vector2(216, 16), 16, Color(0.8, 0.85, 0.9))
	_focus_bar = ProgressBar.new()
	_focus_bar.position = Vector2(14, 46)
	_focus_bar.size = Vector2(216, 12)
	_focus_bar.max_value = 1.0
	_focus_bar.value = _focus_val
	_focus_bar.show_percentage = false
	var fb_fill := StyleBoxFlat.new()
	fb_fill.bg_color = Color(0.2, 0.85, 0.4, 0.9)
	var fb_bg := StyleBoxFlat.new()
	fb_bg.bg_color = Color(0.12, 0.15, 0.18, 0.9)
	_focus_bar.add_theme_stylebox_override("fill", fb_fill)
	_focus_bar.add_theme_stylebox_override("background", fb_bg)
	side_panel.add_child(_focus_bar)

	_focus_lbl = _make_label(side_panel, "NITIDEZ: 35% (BORROSO)", Vector2(14, 62), Vector2(216, 16), 16, Color(0.95, 0.4, 0.35))

	# Botón físico de obturador en pantalla
	_shutter_btn = Button.new()
	_shutter_btn.text = "● DISPARAR OBTURADOR [ESPACIO]"
	_shutter_btn.position = Vector2(14, 82)
	_shutter_btn.size = Vector2(216, 26)
	if _font:
		_shutter_btn.add_theme_font_override("font", _font)
		_shutter_btn.add_theme_font_size_override("font_size", 16)
	_shutter_btn.pressed.connect(_attempt_capture_photo)
	side_panel.add_child(_shutter_btn)

	# Tarjetas de revelado instantáneo (Cara A y Cara B)
	_polaroid_a = _build_polaroid(side_panel, "FOTO 1: CARA A (ANVERSO)", Vector2(14, 116), false)
	_polaroid_b = _build_polaroid(side_panel, "FOTO 2: CARA B (REVERSO)", Vector2(14, 172), false)

	# 7. Cubierta de Pánico: El Paño de Mostrador de la cafetería
	_newspaper_cover = Panel.new()
	_newspaper_cover.position = Vector2(70, 52)
	_newspaper_cover.size = Vector2(500, 256)
	var np_style := StyleBoxFlat.new()
	np_style.bg_color = Color(0.92, 0.90, 0.84, 0.98)
	np_style.border_color = Color(0.18, 0.25, 0.35, 0.98)
	np_style.set_border_width_all(3)
	_newspaper_cover.add_theme_stylebox_override("panel", np_style)
	_newspaper_cover.visible = false
	_newspaper_cover.z_index = 25
	_desk_bg.add_child(_newspaper_cover)

	var np_title := _make_label(_newspaper_cover, "PAÑO DE MOSTRADOR · CAFETERÍA DOÑA JULIA", Vector2(20, 18), Vector2(460, 28), 24, Color(0.12, 0.15, 0.2))
	np_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var np_sub := _make_label(_newspaper_cover, "REPASADOR DE CAMARERO  ·  MÁRMOL EN LIMPIEZA", Vector2(20, 48), Vector2(460, 18), 16, Color(0.35, 0.4, 0.45))
	np_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var np_body := _make_label(_newspaper_cover, "Cubres la plantilla milimetrada y la llave con el paño de cocina limpio,\nfingiendo repasar el mostrador de mármol con total naturalidad.\nCualquiera que se asome solo ve a un ayudante aseando la barra.", Vector2(30, 84), Vector2(440, 80), 16, Color(0.18, 0.2, 0.22))
	np_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	# 8. Barra inferior de control de pánico
	_panic_indicator = Panel.new()
	_panic_indicator.position = Vector2(20, 318)
	_panic_indicator.size = Vector2(600, 30)
	var pi_style := StyleBoxFlat.new()
	pi_style.bg_color = Color(0.06, 0.08, 0.10, 0.95)
	pi_style.border_color = Color(0.35, 0.35, 0.35, 0.6)
	pi_style.set_border_width_all(1)
	_panic_indicator.add_theme_stylebox_override("panel", pi_style)
	add_child(_panic_indicator)

	_make_label(_panic_indicator, "ESTADO: MOSTRADOR EXPUESTO  ·  [SHIFT] / [P] PARA TAPAR CON EL PAÑO", Vector2(12, 6), Vector2(576, 18), 16, Color(0.5, 0.95, 0.5))

	# 9. Flash de obturador fotográfico
	_flash_rect = ColorRect.new()
	_flash_rect.size = Vector2(640, 360)
	_flash_rect.color = Color(1.0, 1.0, 1.0, 0.0)
	_flash_rect.mouse_filter = MOUSE_FILTER_IGNORE
	_flash_rect.z_index = 50
	add_child(_flash_rect)


func _on_viewfinder_draw() -> void:
	# Dibujar retículas esquineras de visor de cámara analógica
	var col := Color(0.9, 0.8, 0.3, 0.75) if not _has_played_beep else Color(0.2, 0.95, 0.4, 0.9)
	var sz := Vector2(240, 240)
	var arm := 18.0
	# Esquina sup-izq
	_viewfinder_overlay.draw_line(Vector2(4, 4), Vector2(4 + arm, 4), col, 2.0)
	_viewfinder_overlay.draw_line(Vector2(4, 4), Vector2(4, 4 + arm), col, 2.0)
	# Esquina sup-der
	_viewfinder_overlay.draw_line(Vector2(sz.x - 4, 4), Vector2(sz.x - 4 - arm, 4), col, 2.0)
	_viewfinder_overlay.draw_line(Vector2(sz.x - 4, 4), Vector2(sz.x - 4, 4 + arm), col, 2.0)
	# Esquina inf-izq
	_viewfinder_overlay.draw_line(Vector2(4, sz.y - 4), Vector2(4 + arm, sz.y - 4), col, 2.0)
	_viewfinder_overlay.draw_line(Vector2(4, sz.y - 4), Vector2(4, sz.y - 4 - arm), col, 2.0)
	# Esquina inf-der
	_viewfinder_overlay.draw_line(Vector2(sz.x - 4, sz.y - 4), Vector2(sz.x - 4 - arm, sz.y - 4), col, 2.0)
	_viewfinder_overlay.draw_line(Vector2(sz.x - 4, sz.y - 4), Vector2(sz.x - 4, sz.y - 4 - arm), col, 2.0)


func _make_label(parent: Node, text: String, pos: Vector2, sz: Vector2, font_sz: int, color: Color) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.position = pos
	lbl.size = sz
	if _font:
		lbl.add_theme_font_override("font", _font)
		lbl.add_theme_font_size_override("font_size", font_sz)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.9))
	lbl.add_theme_constant_override("shadow_offset_x", 1)
	lbl.add_theme_constant_override("shadow_offset_y", 1)
	parent.add_child(lbl)
	return lbl


func _build_polaroid(parent: Node, title: String, pos: Vector2, done: bool) -> Panel:
	var p := Panel.new()
	p.position = pos
	p.size = Vector2(216, 48)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.24, 0.16, 0.95) if done else Color(0.14, 0.11, 0.11, 0.9)
	style.border_color = Color(0.3, 0.9, 0.45) if done else Color(0.7, 0.35, 0.3)
	style.set_border_width_all(1)
	p.add_theme_stylebox_override("panel", style)
	parent.add_child(p)

	var icon_str := "[✓] " if done else "[ ] "
	var lbl := _make_label(p, icon_str + title, Vector2(8, 6), Vector2(200, 18), 16, Color(0.4, 1.0, 0.5) if done else Color(0.9, 0.5, 0.5))
	lbl.name = "Texto"
	var sub := _make_label(p, "ESCALA 1:1 REVELADA" if done else "PENDIENTE DE REGISTRO", Vector2(8, 24), Vector2(200, 16), 16, Color(0.7, 0.9, 0.7) if done else Color(0.65, 0.65, 0.65))
	sub.name = "Sub"
	return p


func _process(delta: float) -> void:
	if _is_finished:
		return

	# Temporizador de Pasos de Méndez en la galería
	_tension_timer = maxf(0.0, _tension_timer - delta)
	_tension_bar.value = _tension_timer

	# Sonido periódico de agua / pasos distantes
	_faucet_audio_cooldown -= delta
	if _faucet_audio_cooldown <= 0.0 and _tension_timer > 0.0:
		_faucet_audio_cooldown = 1.15
		if audio and audio.has_method("play"):
			audio.play("water_faucet", 0.05, -10.0)

	if _tension_timer > 6.0:
		_tension_lbl.text = "Méndez en baño (%.1fs)..." % _tension_timer
		_tension_lbl.add_theme_color_override("font_color", Color(0.4, 0.75, 0.95))
		var fill_style := _tension_bar.get_theme_stylebox("fill") as StyleBoxFlat
		if fill_style: fill_style.bg_color = Color(0.25, 0.65, 0.95, 0.9)
	elif _tension_timer > 0.0:
		_tension_lbl.text = "¡PASOS EN PASILLO! (%.1fs)" % _tension_timer
		_tension_lbl.add_theme_color_override("font_color", Color(1.0, 0.6, 0.2))
		var fill_style := _tension_bar.get_theme_stylebox("fill") as StyleBoxFlat
		if fill_style: fill_style.bg_color = Color(0.95, 0.55, 0.2, 0.95)
	else:
		_tension_lbl.text = "¡MÉNDEZ ASOMA AL LOCAL!"
		_tension_lbl.add_theme_color_override("font_color", Color(1.0, 0.25, 0.25))

		# Si el tiempo expira y la mesa NO está tapada con el paño, Méndez atrapa a Samuel
		if not _is_covered:
			_fail_caught()

	_handle_input_movement(delta)
	_update_visuals()


func _handle_input_movement(delta: float) -> void:
	if _is_covered:
		return

	var move := Vector2.ZERO
	if Input.is_action_pressed("ui_right") or Input.is_key_pressed(KEY_D):
		move.x += 1.0
	if Input.is_action_pressed("ui_left") or Input.is_key_pressed(KEY_A):
		move.x -= 1.0
	if Input.is_action_pressed("ui_down") or Input.is_key_pressed(KEY_S):
		move.y += 1.0
	if Input.is_action_pressed("ui_up") or Input.is_key_pressed(KEY_W):
		move.y -= 1.0

	if move != Vector2.ZERO:
		_key_pos += move.normalized() * 115.0 * delta
		_key_pos.x = clampf(_key_pos.x, 130, 560)
		_key_pos.y = clampf(_key_pos.y, 75, 275)
		_key_rect.position = _key_pos

	# Calibración de foco óptico con Q y E
	if Input.is_key_pressed(KEY_Q):
		_focus_val = maxf(0.0, _focus_val - 0.75 * delta)
	elif Input.is_key_pressed(KEY_E):
		_focus_val = minf(1.0, _focus_val + 0.75 * delta)
	_focus_bar.value = _focus_val


func _unhandled_input(event: InputEvent) -> void:
	if _is_finished:
		return

	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_SHIFT or event.keycode == KEY_P:
			_toggle_newspaper_cover()
		elif event.keycode == KEY_F and not _is_covered:
			_flip_key()
		elif event.keycode == KEY_SPACE and not _is_covered:
			_attempt_capture_photo()


func _toggle_newspaper_cover() -> void:
	_is_covered = not _is_covered
	_newspaper_cover.visible = _is_covered
	if audio and audio.has_method("play"):
		audio.play("wood_tap")

	var lbl := _panic_indicator.get_node_or_null("Texto") as Label
	if not lbl:
		for c in _panic_indicator.get_children():
			if c is Label:
				lbl = c
				break
	if lbl:
		if _is_covered:
			lbl.text = "ESTADO: MOSTRADOR TAPADO CON EL PAÑO · [SHIFT] / [P] PARA DESTAPAR"
			lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		else:
			lbl.text = "ESTADO: MOSTRADOR EXPUESTO  ·  [SHIFT] / [P] PARA TAPAR CON EL PAÑO"
			lbl.add_theme_color_override("font_color", Color(0.5, 0.95, 0.5))


func _flip_key() -> void:
	_is_flipped = not _is_flipped
	_key_rect.flip_h = _is_flipped
	if audio and audio.has_method("play"):
		audio.play("clink")
	# Reajustar ligeramente el foco óptico tras voltear
	_target_focus = 0.60
	_has_played_beep = false


func _update_visuals() -> void:
	# 1. Distancia de alineación a la plantilla
	var dist: float = (_key_pos - _target_slot).length()
	var is_aligned: bool = dist <= 12.0

	var g_style := _guide_box.get_theme_stylebox("panel") as StyleBoxFlat
	if g_style:
		g_style.border_color = Color(0.2, 0.95, 0.4, 0.95) if is_aligned else Color(0.95, 0.25, 0.25, 0.8)

	# 2. Nitidez de lente
	var diff: float = absf(_focus_val - _target_focus)
	var sharpness: float = maxf(0.0, 1.0 - diff * 3.8)
	var pct: int = int(sharpness * 100.0)

	if sharpness >= 0.85 and is_aligned:
		_focus_lbl.text = "NITIDEZ: %d%% · FOCO ÓPTIMO" % pct
		_focus_lbl.add_theme_color_override("font_color", Color(0.25, 1.0, 0.4))
		if not _has_played_beep:
			_has_played_beep = true
			if audio and audio.has_method("play"):
				audio.play("ting")
			_viewfinder_overlay.queue_redraw()
	else:
		_focus_lbl.text = "NITIDEZ: %d%% · (DESENFOCADO)" % pct
		_focus_lbl.add_theme_color_override("font_color", Color(0.95, 0.4, 0.3))
		if _has_played_beep:
			_has_played_beep = false
			_viewfinder_overlay.queue_redraw()


func _attempt_capture_photo() -> void:
	var dist: float = (_key_pos - _target_slot).length()
	var is_aligned: bool = dist <= 12.0
	var sharpness: float = maxf(0.0, 1.0 - absf(_focus_val - _target_focus) * 3.8)

	if not is_aligned:
		if audio and audio.has_method("play"):
			audio.play("wood_tap")
		return

	if sharpness < 0.85:
		if audio and audio.has_method("play"):
			audio.play("scratch")
		return

	# Captura válida con obturador y flash
	if audio and audio.has_method("play"):
		audio.play("camera_shutter")

	var tw := create_tween()
	_flash_rect.color.a = 0.92
	tw.tween_property(_flash_rect, "color:a", 0.0, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	if not _side_a_done:
		_side_a_done = true
		_update_polaroid(_polaroid_a, "FOTO 1: CARA A (ANVERSO)", true)
		_target_focus = 0.58
		_has_played_beep = false
	elif not _side_b_done:
		if not _is_flipped:
			# Requiere haber volteado la llave con F
			return
		_side_b_done = true
		_update_polaroid(_polaroid_b, "FOTO 2: CARA B (REVERSO)", true)
		_complete_success()


func _update_polaroid(card: Panel, text: String, done: bool) -> void:
	var style := card.get_theme_stylebox("panel") as StyleBoxFlat
	if style:
		style.bg_color = Color(0.12, 0.24, 0.16, 0.95)
		style.border_color = Color(0.3, 0.9, 0.45)
	var lbl := card.get_node_or_null("Texto") as Label
	if lbl:
		lbl.text = "[✓] " + text
		lbl.add_theme_color_override("font_color", Color(0.4, 1.0, 0.5))
	var sub := card.get_node_or_null("Sub") as Label
	if sub:
		sub.text = "ESCALA 1:1 REVELADA"
		sub.add_theme_color_override("font_color", Color(0.7, 0.9, 0.7))


func _complete_success() -> void:
	if _is_finished or _completed_emitted:
		return
	_is_finished = true
	if audio and audio.has_method("play"):
		audio.play("ting")

	var tw := create_tween()
	tw.tween_interval(0.65)
	tw.tween_callback(func():
		if not _completed_emitted:
			_completed_emitted = true
			completed.emit(true)
		queue_free()
	)


func _fail_caught() -> void:
	if _is_finished or _completed_emitted:
		return
	_is_finished = true
	if audio and audio.has_method("play"):
		audio.play("alarm")

	var tw := create_tween()
	tw.tween_interval(0.85)
	tw.tween_callback(func():
		if not _completed_emitted:
			_completed_emitted = true
			completed.emit(false)
		queue_free()
	)
