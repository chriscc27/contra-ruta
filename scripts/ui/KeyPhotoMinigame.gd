class_name KeyPhotoMinigame
extends Control
## Minijuego Cenital: "La Foto en el Mostrador" (Viernes Tarde)
## Samuel alinea la llave maestra sobre la plantilla milimetrada de El Choco,
## ajusta el enfoque óptico y toma las fotos Cara A y Cara B,
## con la opción de tapar todo con El Diario ante cualquier sospecha.

signal completed(success: bool)

var audio: Node
var _font: Font
var _plantilla_tex: Texture2D
var _llavero_tex: Texture2D
var _diario_tex: Texture2D

# Nodos visuales
var _desk_bg: Panel
var _grid_rect: TextureRect
var _key_rect: TextureRect
var _guide_box: Panel
var _newspaper_cover: Panel
var _flash_rect: ColorRect

# Indicadores de estado
var _title_lbl: Label
var _instructions_lbl: Label
var _focus_bar: ProgressBar
var _focus_lbl: Label
var _water_bar: ProgressBar
var _water_lbl: Label
var _side_a_badge: Panel
var _side_b_badge: Panel
var _panic_indicator: Panel

# Variables de juego
var _key_pos := Vector2(400, 160)
var _target_slot := Vector2(230, 175)
var _focus_val := 0.25
var _target_focus := 0.72
var _side_a_done := false
var _side_b_done := false
var _is_flipped := false
var _is_covered := false
var _water_timer := 24.0
var _water_max := 24.0
var _grace_timer := 3.2
var _faucet_audio_cooldown := 0.0
var _is_finished := false


func _ready() -> void:
	custom_minimum_size = Vector2(640, 360)
	size = Vector2(640, 360)
	mouse_filter = MOUSE_FILTER_STOP

	_font = load("res://assets/fonts/m5x7/m5x7.ttf")
	_plantilla_tex = load("res://assets/sprites/items/plantilla_milimetrada.png")
	_llavero_tex = load("res://assets/sprites/items/llavero_dorado.png")

	_build_ui()
	_update_visuals()


func _build_ui() -> void:
	# 1. Fondo de mesa de mármol y madera caoba del mostrador
	_desk_bg = Panel.new()
	_desk_bg.size = Vector2(640, 360)
	var bg_style := StyleBoxFlat.new()
	bg_style.bg_color = Color(0.06, 0.07, 0.09, 0.96)
	bg_style.border_color = Color(0.72, 0.58, 0.28, 0.9)
	bg_style.set_border_width_all(2)
	_desk_bg.add_theme_stylebox_override("panel", bg_style)
	add_child(_desk_bg)

	# Tapa de mármol central simulada
	var marble := Panel.new()
	marble.position = Vector2(24, 46)
	marble.size = Vector2(592, 268)
	var m_style := StyleBoxFlat.new()
	m_style.bg_color = Color(0.18, 0.20, 0.22, 0.95)
	m_style.border_color = Color(0.32, 0.35, 0.38, 0.8)
	m_style.set_border_width_all(1)
	marble.add_theme_stylebox_override("panel", m_style)
	_desk_bg.add_child(marble)

	# 2. Barra Superior de Título e Indicadores
	var top_bar := Panel.new()
	top_bar.position = Vector2(10, 8)
	top_bar.size = Vector2(620, 34)
	var tb_style := StyleBoxFlat.new()
	tb_style.bg_color = Color(0.03, 0.04, 0.05, 0.9)
	tb_style.border_color = Color(0.55, 0.45, 0.22, 0.7)
	tb_style.set_border_width_all(1)
	top_bar.add_theme_stylebox_override("panel", tb_style)
	add_child(top_bar)

	_title_lbl = _make_label(top_bar, "FOTOGRAFÍA A ESCALA 1:1  ·  MOSTRADOR", Vector2(12, 4), Vector2(300, 16), 16, Color(1.0, 0.85, 0.35))
	_instructions_lbl = _make_label(top_bar, "[WASD]: Alinear · [Q/E]: Enfocar · [Espacio]: Capturar · [F]: Voltear · [Shift]: Tapar", Vector2(12, 18), Vector2(420, 14), 12, Color(0.75, 0.75, 0.75))

	# Barra de agua del grifo (Baño de la galería)
	_make_label(top_bar, "GRIFO BAÑO:", Vector2(434, 4), Vector2(70, 14), 12, Color(0.6, 0.8, 1.0))
	_water_bar = ProgressBar.new()
	_water_bar.position = Vector2(504, 6)
	_water_bar.size = Vector2(104, 10)
	_water_bar.max_value = _water_max
	_water_bar.value = _water_timer
	_water_bar.show_percentage = false
	var wb_fill := StyleBoxFlat.new()
	wb_fill.bg_color = Color(0.25, 0.65, 0.95, 0.9)
	var wb_bg := StyleBoxFlat.new()
	wb_bg.bg_color = Color(0.1, 0.15, 0.2, 0.9)
	_water_bar.add_theme_stylebox_override("fill", wb_fill)
	_water_bar.add_theme_stylebox_override("background", wb_bg)
	top_bar.add_child(_water_bar)

	_water_lbl = _make_label(top_bar, "Agua corriendo...", Vector2(504, 18), Vector2(104, 12), 11, Color(0.4, 0.7, 0.9))

	# 3. Hoja Milimetrada de El Choco (Centro-Izquierda)
	_grid_rect = TextureRect.new()
	_grid_rect.texture = _plantilla_tex
	_grid_rect.position = Vector2(140, 75)
	_grid_rect.size = Vector2(200, 200)
	_grid_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_grid_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_desk_bg.add_child(_grid_rect)

	# Marco guía de silueta objetivo sobre la hoja
	_guide_box = Panel.new()
	_guide_box.position = _target_slot
	_guide_box.size = Vector2(40, 40)
	var g_style := StyleBoxFlat.new()
	g_style.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	g_style.border_color = Color(0.9, 0.2, 0.2, 0.85)
	g_style.set_border_width_all(2)
	_guide_box.add_theme_stylebox_override("panel", g_style)
	_desk_bg.add_child(_guide_box)

	# 4. Llavero Dorado (Arrastrable / Controlable)
	_key_rect = TextureRect.new()
	_key_rect.texture = _llavero_tex
	_key_rect.position = _key_pos
	_key_rect.size = Vector2(36, 36)
	_key_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_key_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_key_rect.z_index = 5
	_desk_bg.add_child(_key_rect)

	# 5. Panel Derecho: Visor de Enfoque y Estado de Fotos
	var status_panel := Panel.new()
	status_panel.position = Vector2(380, 75)
	status_panel.size = Vector2(220, 200)
	var sp_style := StyleBoxFlat.new()
	sp_style.bg_color = Color(0.05, 0.06, 0.08, 0.92)
	sp_style.border_color = Color(0.45, 0.40, 0.30, 0.7)
	sp_style.set_border_width_all(1)
	status_panel.add_theme_stylebox_override("panel", sp_style)
	_desk_bg.add_child(status_panel)

	_make_label(status_panel, "CALIBRACIÓN ÓPTICA", Vector2(12, 10), Vector2(196, 16), 14, Color(1.0, 0.85, 0.4))

	# Barra de enfoque
	_make_label(status_panel, "ENFOQUE DE LENTE [Q / E]:", Vector2(12, 34), Vector2(196, 14), 12, Color(0.8, 0.8, 0.8))
	_focus_bar = ProgressBar.new()
	_focus_bar.position = Vector2(12, 52)
	_focus_bar.size = Vector2(196, 12)
	_focus_bar.max_value = 1.0
	_focus_bar.value = _focus_val
	_focus_bar.show_percentage = false
	var fb_fill := StyleBoxFlat.new()
	fb_fill.bg_color = Color(0.2, 0.85, 0.4, 0.9)
	var fb_bg := StyleBoxFlat.new()
	fb_bg.bg_color = Color(0.12, 0.14, 0.16, 0.9)
	_focus_bar.add_theme_stylebox_override("fill", fb_fill)
	_focus_bar.add_theme_stylebox_override("background", fb_bg)
	status_panel.add_child(_focus_bar)

	_focus_lbl = _make_label(status_panel, "NITIDEZ: 35% (BORROSO)", Vector2(12, 68), Vector2(196, 14), 12, Color(0.9, 0.4, 0.4))

	# Badges de estado de captura Cara A y Cara B
	_side_a_badge = _make_badge(status_panel, "FOTO CARA A (FRENTE)", Vector2(12, 96), false)
	_side_b_badge = _make_badge(status_panel, "FOTO CARA B (DORSO)", Vector2(12, 136), false)

	# 6. Cubierta de Pánico: El Diario desplegado sobre el mostrador
	_newspaper_cover = Panel.new()
	_newspaper_cover.position = Vector2(100, 56)
	_newspaper_cover.size = Vector2(440, 240)
	var np_style := StyleBoxFlat.new()
	np_style.bg_color = Color(0.86, 0.82, 0.72, 0.98)
	np_style.border_color = Color(0.25, 0.22, 0.18, 0.95)
	np_style.set_border_width_all(3)
	_newspaper_cover.add_theme_stylebox_override("panel", np_style)
	_newspaper_cover.visible = false
	_newspaper_cover.z_index = 20
	_desk_bg.add_child(_newspaper_cover)

	var np_title := _make_label(_newspaper_cover, "EL DIARIO · LA PAZ", Vector2(20, 16), Vector2(400, 26), 24, Color(0.1, 0.1, 0.1))
	np_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var np_sub := _make_label(_newspaper_cover, "EDICIÓN DE LA TARDE  ·  LIMPIEZA DE MOSTRADOR", Vector2(20, 46), Vector2(400, 16), 14, Color(0.3, 0.3, 0.3))
	np_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var np_body := _make_label(_newspaper_cover, "«Cierran accesos a la autopista por obras...»\n\n(Tapas todo con el periódico y simulas ordenar la mesa con naturalidad. Nadie sospecha).", Vector2(30, 80), Vector2(380, 80), 14, Color(0.2, 0.2, 0.2))
	np_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	# Indicador de estado de pánico abajo
	_panic_indicator = Panel.new()
	_panic_indicator.position = Vector2(24, 320)
	_panic_indicator.size = Vector2(592, 28)
	var pi_style := StyleBoxFlat.new()
	pi_style.bg_color = Color(0.08, 0.09, 0.11, 0.9)
	pi_style.border_color = Color(0.35, 0.35, 0.35, 0.5)
	pi_style.set_border_width_all(1)
	_panic_indicator.add_theme_stylebox_override("panel", pi_style)
	add_child(_panic_indicator)

	_make_label(_panic_indicator, "ESTADO: MOSTRADOR DESPEJADO  ·  [SHIFT] / [P] PARA TAPAR CON PERIÓDICO", Vector2(10, 6), Vector2(572, 16), 13, Color(0.5, 0.9, 0.5))

	# 7. Flash blanco para captura de foto
	_flash_rect = ColorRect.new()
	_flash_rect.size = Vector2(640, 360)
	_flash_rect.color = Color(1.0, 1.0, 1.0, 0.0)
	_flash_rect.mouse_filter = MOUSE_FILTER_IGNORE
	_flash_rect.z_index = 50
	add_child(_flash_rect)


func _make_label(parent: Node, text: String, pos: Vector2, sz: Vector2, font_sz: int, color: Color) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.position = pos
	lbl.size = sz
	if _font:
		lbl.add_theme_font_override("font", _font)
		lbl.add_theme_font_size_override("font_size", font_sz)
	lbl.add_theme_color_override("font_color", color)
	parent.add_child(lbl)
	return lbl


func _make_badge(parent: Node, text: String, pos: Vector2, done: bool) -> Panel:
	var p := Panel.new()
	p.position = pos
	p.size = Vector2(196, 32)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.28, 0.16, 0.9) if done else Color(0.18, 0.12, 0.12, 0.9)
	style.border_color = Color(0.25, 0.85, 0.35) if done else Color(0.85, 0.3, 0.3)
	style.set_border_width_all(1)
	p.add_theme_stylebox_override("panel", style)
	parent.add_child(p)

	var icon_str := "[✓] " if done else "[ ] "
	var lbl := _make_label(p, icon_str + text, Vector2(8, 8), Vector2(180, 16), 13, Color(0.3, 1.0, 0.4) if done else Color(0.85, 0.4, 0.4))
	lbl.name = "Texto"
	return p


func _process(delta: float) -> void:
	if _is_finished:
		return

	# Temporizador de agua del baño
	_water_timer = maxf(0.0, _water_timer - delta)
	_water_bar.value = _water_timer

	# Sonido periódico de agua corriendo
	_faucet_audio_cooldown -= delta
	if _faucet_audio_cooldown <= 0.0 and _water_timer > 0.0:
		_faucet_audio_cooldown = 1.05
		if audio and audio.has_method("play"):
			audio.play("water_faucet", 0.05, -8.0)

	if _water_timer > 0.0:
		_water_lbl.text = "Grifo abierto (%.1fs)..." % _water_timer
		_water_lbl.add_theme_color_override("font_color", Color(0.4, 0.7, 0.9))
	else:
		_water_lbl.text = "¡GRIFO CERRADO! ¡VIENE!"
		_water_lbl.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))

		# Período de gracia: Si no está tapado con periódico, Méndez sale y descubre a Samuel
		if not _is_covered:
			_grace_timer -= delta
			if _grace_timer <= 0.0:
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
		_key_pos += move.normalized() * 110.0 * delta
		_key_pos.x = clampf(_key_pos.x, 140, 560)
		_key_pos.y = clampf(_key_pos.y, 75, 270)
		_key_rect.position = _key_pos

	# Control de enfoque óptico con Q y E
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
		audio.play("paper_fold")

	var lbl := _panic_indicator.get_node_or_null("Texto") as Label
	if not lbl:
		for c in _panic_indicator.get_children():
			if c is Label:
				lbl = c
				break
	if lbl:
		if _is_covered:
			lbl.text = "ESTADO: MOSTRADOR TAPADO CON EL DIARIO · [SHIFT] / [P] PARA DESTAPAR"
			lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
		else:
			lbl.text = "ESTADO: MOSTRADOR EXPUESTO  ·  [SHIFT] / [P] PARA TAPAR CON PERIÓDICO"
			lbl.add_theme_color_override("font_color", Color(0.5, 0.9, 0.5))


func _flip_key() -> void:
	_is_flipped = not _is_flipped
	_key_rect.flip_h = _is_flipped
	if audio and audio.has_method("play"):
		audio.play("clink")


func _update_visuals() -> void:
	# 1. Distancia al objetivo de la plantilla
	var dist: float = (_key_pos - _target_slot).length()
	var is_aligned: bool = dist <= 10.0

	var g_style := _guide_box.get_theme_stylebox("panel") as StyleBoxFlat
	if g_style:
		g_style.border_color = Color(0.2, 0.95, 0.35, 0.95) if is_aligned else Color(0.95, 0.25, 0.25, 0.8)

	# 2. Nitidez de lente
	var diff: float = absf(_focus_val - _target_focus)
	var sharpness: float = maxf(0.0, 1.0 - diff * 3.8)
	var pct: int = int(sharpness * 100.0)

	if sharpness >= 0.85:
		_focus_lbl.text = "NITIDEZ: %d%% (ÓPTIMO)" % pct
		_focus_lbl.add_theme_color_override("font_color", Color(0.25, 1.0, 0.4))
	else:
		_focus_lbl.text = "NITIDEZ: %d%% (BORROSO)" % pct
		_focus_lbl.add_theme_color_override("font_color", Color(0.95, 0.4, 0.3))


func _attempt_capture_photo() -> void:
	var dist: float = (_key_pos - _target_slot).length()
	var is_aligned: bool = dist <= 10.0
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
	_flash_rect.color.a = 0.85
	tw.tween_property(_flash_rect, "color:a", 0.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	if not _side_a_done:
		_side_a_done = true
		_update_badge(_side_a_badge, "FOTO CARA A (FRENTE)", true)
		# Descalibrar ligeramente para obligar a voltear y reenfocar
		_target_focus = 0.58
	elif not _side_b_done:
		if not _is_flipped:
			# Requiere haber volteado la llave con F
			return
		_side_b_done = true
		_update_badge(_side_b_badge, "FOTO CARA B (DORSO)", true)
		_complete_success()


func _update_badge(badge: Panel, text: String, done: bool) -> void:
	var style := badge.get_theme_stylebox("panel") as StyleBoxFlat
	if style:
		style.bg_color = Color(0.12, 0.28, 0.16, 0.9)
		style.border_color = Color(0.25, 0.85, 0.35)
	var lbl := badge.get_node_or_null("Texto") as Label
	if lbl:
		lbl.text = "[✓] " + text
		lbl.add_theme_color_override("font_color", Color(0.3, 1.0, 0.4))


func _complete_success() -> void:
	_is_finished = true
	if audio and audio.has_method("play"):
		audio.play("ting")

	var tw := create_tween()
	tw.tween_interval(0.6)
	tw.tween_callback(func():
		completed.emit(true)
		queue_free()
	)


func _fail_caught() -> void:
	_is_finished = true
	if audio and audio.has_method("play"):
		audio.play("alarm")

	var tw := create_tween()
	tw.tween_interval(0.8)
	tw.tween_callback(func():
		completed.emit(false)
		queue_free()
	)
