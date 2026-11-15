class_name KeyPhotoMinigame
extends Control
## Minijuego en Primera Persona: "La Foto en el Mostrador" (Viernes Tarde)
## Fondo de mesón de madera real de cafetería con la hoja milimetrada al medio.
## El jugador arrastra la llave con el ratón a la hoja, dispara con [Espacio] la Cara A,
## presiona [Espacio] para voltear y disparar la Cara B, y luego devuelve la llave al saco.

signal completed(success: bool)
signal cancelled()

var audio: Node
var _font: Font

# Texturas
var _wood_tex: Texture2D
var _grid_tex: Texture2D
var _saco_tex: Texture2D
var _key_tex: Texture2D

# Nodos visuales
var _wood_rect: TextureRect
var _saco_panel: Control
var _grid_panel: Control
var _key_container: Control
var _key_rect: TextureRect
var _viewfinder: Control
var _flash_rect: ColorRect
var _newspaper_cover: Panel

# HUD & Paneles
var _title_lbl: Label
var _status_lbl: Label
var _instructions_lbl: Label
var _tension_bar: ProgressBar
var _polaroid_a: Panel
var _polaroid_b: Panel
var _action_btn: Button

# Variables de estado (compatibles con test runner)
var _saco_slot := Vector2(88, 142)
var _target_slot := Vector2(296, 156)
var _key_pos := Vector2(88, 142)
var _focus_val := 0.72
var _target_focus := 0.72
var _side_a_done := false
var _side_b_done := false
var _is_flipped := false
var _is_covered := false
var _tension_timer := 22.0
var _tension_max := 22.0
var _is_finished := false
var _completed_emitted := false

# Flujo interactivo
enum Step { PLACE_KEY, SHOOT_SIDE_A, SHOOT_SIDE_B, RETURN_KEY, COMPLETE }
var _current_step: Step = Step.PLACE_KEY
var _is_dragging := false
var _drag_offset := Vector2.ZERO


func _ready() -> void:
	custom_minimum_size = Vector2(640, 360)
	size = Vector2(640, 360)
	mouse_filter = MOUSE_FILTER_STOP

	_font = load("res://assets/fonts/m5x7/m5x7.ttf")
	_wood_tex = load("res://assets/sprites/ui/meson_madera_640x360.png")
	_grid_tex = load("res://assets/sprites/ui/plantilla_milimetrada_hd.png")
	_saco_tex = load("res://assets/sprites/items/saco_mostrador.png")
	_key_tex = load("res://assets/sprites/items/llavero_dorado.png")

	_build_ui()
	_update_step_ui()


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
	# 1. Fondo de mesón de madera real de cafetería
	_wood_rect = TextureRect.new()
	_wood_rect.texture = _wood_tex
	_wood_rect.size = Vector2(640, 360)
	_wood_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_wood_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_wood_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_wood_rect)

	# 2. Saco de alpaca doblado a la izquierda (sobre el mostrador)
	_saco_panel = Control.new()
	_saco_panel.position = Vector2(30, 110)
	_saco_panel.size = Vector2(150, 120)
	_saco_panel.mouse_filter = MOUSE_FILTER_PASS
	add_child(_saco_panel)

	# Sombra suave del saco
	var saco_shadow := Panel.new()
	saco_shadow.position = Vector2(4, 30)
	saco_shadow.size = Vector2(144, 80)
	var ss_st := StyleBoxFlat.new()
	ss_st.bg_color = Color(0.08, 0.05, 0.03, 0.45)
	ss_st.set_corner_radius_all(10)
	saco_shadow.add_theme_stylebox_override("panel", ss_st)
	_saco_panel.add_child(saco_shadow)

	var saco_spr := TextureRect.new()
	saco_spr.texture = _saco_tex
	saco_spr.position = Vector2(0, 24)
	saco_spr.size = Vector2(148, 78)
	saco_spr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	saco_spr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	saco_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_saco_panel.add_child(saco_spr)

	_make_label(_saco_panel, "SACO DE MÉNDEZ", Vector2(10, 4), Vector2(130, 16), 16, Color(0.9, 0.85, 0.75))

	# 3. Hoja Milimetrada en el centro
	_grid_panel = Control.new()
	_grid_panel.position = Vector2(220, 75)
	_grid_panel.size = Vector2(200, 200)
	_grid_panel.mouse_filter = MOUSE_FILTER_PASS
	add_child(_grid_panel)

	# Sombra proyectada del papel sobre la madera
	var paper_shadow := Panel.new()
	paper_shadow.position = Vector2(6, 6)
	paper_shadow.size = Vector2(200, 200)
	var ps_st := StyleBoxFlat.new()
	ps_st.bg_color = Color(0.06, 0.04, 0.02, 0.45)
	ps_st.set_corner_radius_all(2)
	paper_shadow.add_theme_stylebox_override("panel", ps_st)
	_grid_panel.add_child(paper_shadow)

	var paper_rect := TextureRect.new()
	paper_rect.texture = _grid_tex
	paper_rect.position = Vector2.ZERO
	paper_rect.size = Vector2(200, 200)
	paper_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	paper_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	paper_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_grid_panel.add_child(paper_rect)

	_make_label(_grid_panel, "HOJA MILIMETRADA (1:1)", Vector2(10, -20), Vector2(180, 16), 16, Color(0.95, 0.9, 0.65), HORIZONTAL_ALIGNMENT_CENTER)

	# 4. Visor de Cámara (Bordes de encuadre en el centro)
	_viewfinder = Control.new()
	_viewfinder.position = Vector2(250, 105)
	_viewfinder.size = Vector2(140, 140)
	_viewfinder.mouse_filter = MOUSE_FILTER_IGNORE
	_viewfinder.draw.connect(_on_viewfinder_draw)
	_viewfinder.visible = false
	add_child(_viewfinder)

	# 5. Contenedor de la Llave Maestra (Móvil)
	_key_container = Control.new()
	_key_container.size = Vector2(48, 48)
	_key_container.pivot_offset = Vector2(24, 24)
	_key_container.position = _key_pos
	_key_container.mouse_filter = MOUSE_FILTER_STOP
	_key_container.gui_input.connect(_on_key_gui_input)
	add_child(_key_container)

	# Sombra suave de la llave
	var key_shadow := TextureRect.new()
	key_shadow.texture = _key_tex
	key_shadow.position = Vector2(3, 4)
	key_shadow.size = Vector2(48, 48)
	key_shadow.modulate = Color(0, 0, 0, 0.45)
	key_shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	key_shadow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	key_shadow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_key_container.add_child(key_shadow)

	_key_rect = TextureRect.new()
	_key_rect.texture = _key_tex
	_key_rect.size = Vector2(48, 48)
	_key_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_key_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_key_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_key_container.add_child(_key_rect)

	# 6. Panel Lateral Derecho: Fichas Polaroid
	var side_panel := Panel.new()
	side_panel.position = Vector2(446, 75)
	side_panel.size = Vector2(174, 206)
	var sp_st := StyleBoxFlat.new()
	sp_st.bg_color = Color(0.06, 0.07, 0.09, 0.94)
	sp_st.border_color = Color(0.72, 0.58, 0.28, 0.85)
	sp_st.set_border_width_all(1)
	sp_st.set_corner_radius_all(4)
	side_panel.add_theme_stylebox_override("panel", sp_st)
	add_child(side_panel)

	_make_label(side_panel, "REGISTRO FOTOGRÁFICO", Vector2(10, 8), Vector2(154, 18), 16, Color(1.0, 0.86, 0.38), HORIZONTAL_ALIGNMENT_CENTER)

	_polaroid_a = _build_polaroid(side_panel, "1. FOTO: CARA A", Vector2(10, 32))
	_polaroid_b = _build_polaroid(side_panel, "2. FOTO: CARA B", Vector2(10, 98))

	_action_btn = Button.new()
	_action_btn.name = "BotonAccion"
	_action_btn.position = Vector2(10, 164)
	_action_btn.size = Vector2(154, 32)
	_action_btn.text = "Acción [Espacio]"
	if _font:
		_action_btn.add_theme_font_override("font", _font)
		_action_btn.add_theme_font_size_override("font_size", 16)
	_action_btn.pressed.connect(_on_primary_action)
	side_panel.add_child(_action_btn)

	# 7. Barra Superior de Instrucciones y Tiempo
	var top_bar := Panel.new()
	top_bar.position = Vector2(10, 8)
	top_bar.size = Vector2(620, 36)
	var tb_st := StyleBoxFlat.new()
	tb_st.bg_color = Color(0.05, 0.06, 0.08, 0.94)
	tb_st.border_color = Color(0.75, 0.62, 0.30, 0.85)
	tb_st.set_border_width_all(1)
	tb_st.set_corner_radius_all(3)
	top_bar.add_theme_stylebox_override("panel", tb_st)
	add_child(top_bar)

	_title_lbl = _make_label(top_bar, "📷 REGISTRO 1:1 · CAFETERÍA", Vector2(12, 2), Vector2(230, 16), 16, Color(1.0, 0.86, 0.38))
	_instructions_lbl = _make_label(top_bar, "[Shift]: Tapar con paño  ·  [Esc]: Salir", Vector2(12, 18), Vector2(260, 14), 16, Color(0.7, 0.7, 0.7))

	_make_label(top_bar, "PASOS EN GALERÍA:", Vector2(370, 4), Vector2(130, 14), 16, Color(0.6, 0.85, 1.0))
	_tension_bar = ProgressBar.new()
	_tension_bar.position = Vector2(494, 6)
	_tension_bar.size = Vector2(116, 12)
	_tension_bar.max_value = _tension_max
	_tension_bar.value = _tension_timer
	_tension_bar.show_percentage = false
	var t_fill := StyleBoxFlat.new()
	t_fill.bg_color = Color(0.25, 0.65, 0.95, 0.9)
	t_fill.set_corner_radius_all(2)
	var t_bg := StyleBoxFlat.new()
	t_bg.bg_color = Color(0.08, 0.12, 0.16, 0.95)
	t_bg.set_corner_radius_all(2)
	_tension_bar.add_theme_stylebox_override("fill", t_fill)
	_tension_bar.add_theme_stylebox_override("background", t_bg)
	top_bar.add_child(_tension_bar)

	# 8. Mensaje de Instrucción Inferior (Centrado y llamativo)
	var bot_panel := Panel.new()
	bot_panel.position = Vector2(80, 318)
	bot_panel.size = Vector2(480, 32)
	var bp_st := StyleBoxFlat.new()
	bp_st.bg_color = Color(0.04, 0.05, 0.07, 0.9)
	bp_st.border_color = Color(0.3, 0.85, 0.45, 0.8)
	bp_st.set_border_width_all(1)
	bp_st.set_corner_radius_all(3)
	bot_panel.add_theme_stylebox_override("panel", bp_st)
	add_child(bot_panel)

	_status_lbl = _make_label(bot_panel, "", Vector2(10, 6), Vector2(460, 20), 16, Color(0.3, 0.95, 0.45), HORIZONTAL_ALIGNMENT_CENTER)

	# 9. Paño de cobertura (Botón de pánico [Shift])
	_newspaper_cover = Panel.new()
	_newspaper_cover.position = Vector2(10, 48)
	_newspaper_cover.size = Vector2(620, 302)
	var cov_st := StyleBoxFlat.new()
	cov_st.bg_color = Color(0.16, 0.14, 0.12, 0.98)
	cov_st.border_color = Color(0.45, 0.35, 0.25, 0.9)
	cov_st.set_border_width_all(2)
	cov_st.set_corner_radius_all(4)
	_newspaper_cover.add_theme_stylebox_override("panel", cov_st)
	_newspaper_cover.visible = false
	_make_label(_newspaper_cover, "MOSTRADOR CUBIERTO CON EL PAÑO DE SERVICIO", Vector2(60, 120), Vector2(500, 24), 16, Color(0.9, 0.85, 0.75), HORIZONTAL_ALIGNMENT_CENTER)
	_make_label(_newspaper_cover, "[Shift] para retirar el paño y continuar con la foto", Vector2(60, 148), Vector2(500, 20), 16, Color(0.7, 0.65, 0.6), HORIZONTAL_ALIGNMENT_CENTER)
	add_child(_newspaper_cover)

	# 10. Flash blanco de la cámara
	_flash_rect = ColorRect.new()
	_flash_rect.size = Vector2(640, 360)
	_flash_rect.color = Color(1, 1, 1, 0)
	_flash_rect.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_flash_rect)


func _build_polaroid(parent: Node, title: String, pos: Vector2) -> Panel:
	var p := Panel.new()
	p.position = pos
	p.size = Vector2(154, 58)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.10, 0.12, 0.15, 0.9)
	st.border_color = Color(0.35, 0.40, 0.45, 0.7)
	st.set_border_width_all(1)
	st.set_corner_radius_all(3)
	p.add_theme_stylebox_override("panel", st)
	parent.add_child(p)

	_make_label(p, title, Vector2(6, 4), Vector2(142, 16), 16, Color(0.85, 0.85, 0.85))

	var status := Label.new()
	status.name = "Status"
	status.position = Vector2(6, 22)
	status.size = Vector2(142, 16)
	status.text = "Pendiente"
	if _font:
		status.add_theme_font_override("font", _font)
		status.add_theme_font_size_override("font_size", 16)
	status.add_theme_color_override("font_color", Color(0.85, 0.4, 0.35))
	p.add_child(status)

	var hint := Label.new()
	hint.name = "Hint"
	hint.position = Vector2(6, 38)
	hint.size = Vector2(142, 16)
	hint.text = "Arrastra la llave aquí"
	if _font:
		hint.add_theme_font_override("font", _font)
		hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_color_override("font_color", Color(0.55, 0.6, 0.65))
	p.add_child(hint)
	return p


func _update_step_ui() -> void:
	match _current_step:
		Step.PLACE_KEY:
			_status_lbl.text = "1. Arrastra la llave con el ratón hacia la hoja milimetrada."
			_viewfinder.visible = false
			if is_instance_valid(_action_btn):
				_action_btn.text = "Llevar a Hoja"
		Step.SHOOT_SIDE_A:
			_status_lbl.text = "2. ¡Llave centrada! Presiona [Espacio] para la foto (Cara A)."
			_viewfinder.visible = true
			_viewfinder.queue_redraw()
			if is_instance_valid(_action_btn):
				_action_btn.text = "Foto Cara A [Espacio]"
		Step.SHOOT_SIDE_B:
			_status_lbl.text = "3. Llave volteada. Presiona [Espacio] para fotografiar la Cara B."
			_viewfinder.visible = true
			_viewfinder.queue_redraw()
			if is_instance_valid(_action_btn):
				_action_btn.text = "Foto Cara B [Espacio]"
		Step.RETURN_KEY:
			_status_lbl.text = "4. ¡Rápido! Arrastra la llave de vuelta al saco de Méndez."
			_viewfinder.visible = false
			if is_instance_valid(_action_btn):
				_action_btn.text = "Guardar en Saco"
		Step.COMPLETE:
			_status_lbl.text = "¡Huellas borradas! Ambas caras registradas con éxito."
			_viewfinder.visible = false
			if is_instance_valid(_action_btn):
				_action_btn.text = "¡Listo!"


func _on_viewfinder_draw() -> void:
	var color := Color(0.25, 0.95, 0.45, 0.95)
	var sz := _viewfinder.size
	var arm := 18.0
	var th := 2.5

	# 4 Esquinas de encuadre de cámara
	_viewfinder.draw_line(Vector2(0, 0), Vector2(arm, 0), color, th)
	_viewfinder.draw_line(Vector2(0, 0), Vector2(0, arm), color, th)
	_viewfinder.draw_line(Vector2(sz.x, 0), Vector2(sz.x - arm, 0), color, th)
	_viewfinder.draw_line(Vector2(sz.x, 0), Vector2(sz.x, arm), color, th)
	_viewfinder.draw_line(Vector2(0, sz.y), Vector2(arm, sz.y), color, th)
	_viewfinder.draw_line(Vector2(0, sz.y), Vector2(0, sz.y - arm), color, th)
	_viewfinder.draw_line(Vector2(sz.x, sz.y), Vector2(sz.x - arm, sz.y), color, th)
	_viewfinder.draw_line(Vector2(sz.x, sz.y), Vector2(sz.x, sz.y - arm), color, th)

	# Cruz central sutil
	var c := sz * 0.5
	_viewfinder.draw_line(Vector2(c.x - 8, c.y), Vector2(c.x + 8, c.y), color * 0.7, 1.0)
	_viewfinder.draw_line(Vector2(c.x, c.y - 8), Vector2(c.x, c.y + 8), color * 0.7, 1.0)


func _on_primary_action() -> void:
	if _is_finished or _is_covered:
		return

	match _current_step:
		Step.PLACE_KEY:
			_snap_key_to_paper()
		Step.SHOOT_SIDE_A:
			_attempt_capture_photo()
			_flip_key()
		Step.SHOOT_SIDE_B:
			if not _is_flipped:
				_flip_key()
			_attempt_capture_photo()
		Step.RETURN_KEY:
			_snap_key_to_saco()


func _on_key_gui_input(event: InputEvent) -> void:
	if _is_finished or _is_covered:
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_is_dragging = true
			_drag_offset = _key_container.position - get_local_mouse_position()
		else:
			if _is_dragging:
				_is_dragging = false
				_check_drop_zone()


func _input(event: InputEvent) -> void:
	if _is_finished or _is_covered:
		return

	if event is InputEventMouseMotion and _is_dragging:
		var mouse_pos := get_local_mouse_position()
		_key_container.position = mouse_pos + _drag_offset
		_key_pos = _key_container.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		if _is_dragging:
			_is_dragging = false
			_check_drop_zone()


func _check_drop_zone() -> void:
	var key_center := _key_container.position + _key_container.size * 0.5

	if _current_step == Step.PLACE_KEY:
		# Si soltó sobre la hoja milimetrada (área entre X=200 y X=430, Y=60 a Y=290)
		if key_center.x >= 200 and key_center.x <= 440 and key_center.y >= 60 and key_center.y <= 290:
			_snap_key_to_paper()
		else:
			# Vuelve al saco
			_snap_key_to_saco(false)
	elif _current_step == Step.RETURN_KEY:
		# Si soltó de vuelta en el área del saco (X < 190)
		if key_center.x < 190:
			_snap_key_to_saco(true)
		else:
			# Vuelve al centro de la hoja
			_snap_key_to_paper(false)


func _snap_key_to_paper(advance: bool = true) -> void:
	if is_instance_valid(audio):
		audio.play("clink")
	var tw := create_tween()
	tw.tween_property(_key_container, "position", _target_slot, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func():
		_key_pos = _target_slot
		if advance:
			_current_step = Step.SHOOT_SIDE_A
			_update_step_ui()
	)


func _snap_key_to_saco(complete: bool = true) -> void:
	if is_instance_valid(audio):
		audio.play("cloth")
	var tw := create_tween()
	tw.tween_property(_key_container, "position", _saco_slot, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func():
		_key_pos = _saco_slot
		if complete and _current_step == Step.RETURN_KEY:
			_current_step = Step.COMPLETE
			_update_step_ui()
			_complete_success()
	)


func _attempt_capture_photo() -> void:
	if _is_finished or _is_covered:
		return

	# Destello fotográfico
	_flash()
	if is_instance_valid(audio):
		audio.play("clink")

	if not _side_a_done:
		_side_a_done = true
		_update_polaroid_card(_polaroid_a, "¡Cara A Registrada!", true)
		_current_step = Step.SHOOT_SIDE_B
		_update_step_ui()
	elif not _side_b_done:
		_side_b_done = true
		_update_polaroid_card(_polaroid_b, "¡Cara B Registrada!", true)
		_current_step = Step.RETURN_KEY
		_update_step_ui()


func _flip_key() -> void:
	_is_flipped = not _is_flipped
	if is_instance_valid(audio):
		audio.play("clink")
	var tw := create_tween()
	tw.tween_property(_key_container, "scale:x", -1.0 if _is_flipped else 1.0, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _flash() -> void:
	_flash_rect.color = Color(1, 1, 1, 0.9)
	var tw := create_tween()
	tw.tween_property(_flash_rect, "color:a", 0.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _update_polaroid_card(card: Panel, text: String, done: bool) -> void:
	if not is_instance_valid(card):
		return
	var st := card.get_node_or_null("Status") as Label
	var hint := card.get_node_or_null("Hint") as Label
	if st:
		st.text = text
		st.add_theme_color_override("font_color", Color(0.25, 0.95, 0.45) if done else Color(0.85, 0.4, 0.35))
	if hint:
		hint.text = "Escala 1:1 verificada ✓" if done else "Pendiente"
		hint.add_theme_color_override("font_color", Color(0.9, 0.85, 0.5) if done else Color(0.55, 0.6, 0.65))
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.12, 0.16, 0.14, 0.95) if done else Color(0.10, 0.12, 0.15, 0.9)
	box.border_color = Color(0.3, 0.9, 0.4, 0.9) if done else Color(0.35, 0.40, 0.45, 0.7)
	box.set_border_width_all(1)
	box.set_corner_radius_all(3)
	card.add_theme_stylebox_override("panel", box)


func _toggle_newspaper_cover() -> void:
	_is_covered = not _is_covered
	if is_instance_valid(_newspaper_cover):
		_newspaper_cover.visible = _is_covered
	if is_instance_valid(audio):
		audio.play("cloth")


func _complete_success() -> void:
	if _is_finished or _completed_emitted:
		return
	_is_finished = true
	_completed_emitted = true
	if is_instance_valid(audio):
		audio.play("success")
	get_tree().create_timer(0.65, false).timeout.connect(func():
		completed.emit(true)
		queue_free()
	)


func cancel() -> void:
	if _is_finished or _completed_emitted:
		return
	_is_finished = true
	_completed_emitted = true
	cancelled.emit()
	queue_free()


func _fail_caught() -> void:
	if _is_finished or _completed_emitted:
		return
	_is_finished = true
	_completed_emitted = true
	completed.emit(false)
	queue_free()


func _process(delta: float) -> void:
	if _is_finished or _completed_emitted:
		return

	if not _is_covered:
		_tension_timer = maxf(0.0, _tension_timer - delta)
		if is_instance_valid(_tension_bar):
			_tension_bar.value = _tension_timer
		if _tension_timer <= 0.0:
			_fail_caught()


func _unhandled_input(event: InputEvent) -> void:
	if _is_finished or _completed_emitted:
		return

	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE):
		get_viewport().set_input_as_handled()
		cancel()
		return

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SHIFT:
			get_viewport().set_input_as_handled()
			_toggle_newspaper_cover()
			return
		elif event.keycode == KEY_SPACE or event.keycode == KEY_E or event.keycode == KEY_ENTER:
			get_viewport().set_input_as_handled()
			_on_primary_action()
			return
		elif event.keycode == KEY_F:
			get_viewport().set_input_as_handled()
			_flip_key()
			return


func _make_label(parent: Node, text: String, pos: Vector2, sz: Vector2, font_sz: int, color: Color, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.size = sz
	l.horizontal_alignment = align
	if _font:
		l.add_theme_font_override("font", _font)
		l.add_theme_font_size_override("font_size", font_sz)
	l.add_theme_color_override("font_color", color)
	parent.add_child(l)
	return l
