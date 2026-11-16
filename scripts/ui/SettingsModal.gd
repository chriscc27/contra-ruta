class_name SettingsModal
extends Control
## Modal completo de Ajustes y Opciones reutilizable en todo el juego (Pausa, Libreta, Menú).
## Permite calibrar volúmenes (General, Música, SFX), sonido on/off, pantalla completa y guía de controles.

signal closed

var _settings_view: Control
var _controls_view: Control
var _master_slider: HSlider
var _music_slider: HSlider
var _sfx_slider: HSlider
var _master_lbl: Label
var _music_lbl: Label
var _sfx_lbl: Label
var _mute_btn: Button
var _screen_btn: Button
var _ctrl_nav_btn: Button
var _close_btn: Button
var _controls_back_btn: Button
var _toast: Panel = null


static func open_modal(parent: Node, initial_controls: bool = false) -> Control:
	var existing = parent.get_node_or_null("SettingsModal")
	if is_instance_valid(existing):
		existing.queue_free()
	var modal_script := load("res://scripts/ui/SettingsModal.gd")
	var modal: Control = modal_script.new()
	modal.name = "SettingsModal"
	parent.add_child(modal)
	modal.open(initial_controls)
	return modal


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = preload("res://assets/ui/game_theme.tres")

	# Fondo oscuro semitransparente que bloquea clics detrás
	var bg := ColorRect.new()
	bg.size = Vector2(640, 360)
	bg.position = Vector2.ZERO
	bg.color = Color(0.04, 0.05, 0.08, 0.94)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(bg)

	# Borde perimetral dorado
	var frame := ReferenceRect.new()
	frame.position = Vector2(16, 12)
	frame.size = Vector2(608, 336)
	frame.border_color = Color("c7a368")
	frame.border_width = 2.0
	frame.editor_only = false
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(frame)

	_build_settings_view()
	_build_controls_view()

	_controls_view.hide()
	_settings_view.show()


func _build_settings_view() -> void:
	_settings_view = Control.new()
	_settings_view.name = "SettingsView"
	_settings_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_settings_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_settings_view)

	var title := UIKit.label(_settings_view, "AJUSTES Y OPCIONES", Vector2(40, 20), Vector2(560, 24), 22, UIKit.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var dbar := ColorRect.new()
	dbar.position = Vector2(40, 48)
	dbar.size = Vector2(560, 2)
	dbar.color = Color("8c734b")
	_settings_view.add_child(dbar)

	# --- Fila 1: Volumen General ---
	UIKit.label(_settings_view, "Volumen General", Vector2(60, 64), Vector2(170, 22), 16, UIKit.INK)
	_master_slider = HSlider.new()
	_master_slider.position = Vector2(240, 66)
	_master_slider.size = Vector2(260, 18)
	_master_slider.min_value = 0.0
	_master_slider.max_value = 1.0
	_master_slider.step = 0.05
	_master_slider.value = GameManager.master_volume
	_master_slider.value_changed.connect(func(val: float):
		GameManager.set_master_volume(val)
		_update_labels()
	)
	_settings_view.add_child(_master_slider)

	_master_lbl = UIKit.label(_settings_view, "", Vector2(512, 64), Vector2(65, 22), 15, UIKit.MUTED)

	# --- Fila 2: Música de fondo ---
	UIKit.label(_settings_view, "Música de fondo", Vector2(60, 102), Vector2(170, 22), 16, UIKit.INK)
	_music_slider = HSlider.new()
	_music_slider.position = Vector2(240, 104)
	_music_slider.size = Vector2(260, 18)
	_music_slider.min_value = 0.0
	_music_slider.max_value = 1.0
	_music_slider.step = 0.05
	_music_slider.value = GameManager.music_volume
	_music_slider.value_changed.connect(func(val: float):
		GameManager.set_music_volume(val)
		_update_labels()
	)
	_settings_view.add_child(_music_slider)

	_music_lbl = UIKit.label(_settings_view, "", Vector2(512, 102), Vector2(65, 22), 15, UIKit.MUTED)

	# --- Fila 3: Efectos SFX ---
	UIKit.label(_settings_view, "Efectos de sonido (SFX)", Vector2(60, 140), Vector2(170, 22), 16, UIKit.INK)
	_sfx_slider = HSlider.new()
	_sfx_slider.position = Vector2(240, 142)
	_sfx_slider.size = Vector2(260, 18)
	_sfx_slider.min_value = 0.0
	_sfx_slider.max_value = 1.0
	_sfx_slider.step = 0.05
	_sfx_slider.value = GameManager.sfx_volume
	_sfx_slider.value_changed.connect(func(val: float):
		GameManager.set_sfx_volume(val)
		_update_labels()
	)
	_sfx_slider.drag_ended.connect(func(_val: bool):
		_play_test_sfx()
	)
	_settings_view.add_child(_sfx_slider)

	_sfx_lbl = UIKit.label(_settings_view, "", Vector2(512, 140), Vector2(65, 22), 15, UIKit.MUTED)

	# --- Fila 4: Botones Sonido Mute y Pantalla Completa ---
	_mute_btn = UIKit.button(_settings_view, "Sonido: ACTIVADO", Vector2(60, 178), Vector2(245, 36), _toggle_mute)
	_screen_btn = UIKit.button(_settings_view, "Pantalla: VENTANA", Vector2(335, 178), Vector2(245, 36), _toggle_screen)

	# --- Fila 5: Guía Completa de Controles ---
	_ctrl_nav_btn = UIKit.button(_settings_view, "Ver Guía Completa de Controles", Vector2(60, 226), Vector2(520, 36), _show_controls_view)

	# --- Fila 6: Botón Volver ---
	_close_btn = UIKit.button(_settings_view, "VOLVER", Vector2(60, 274), Vector2(520, 38), close)

	# Navegación por foco (teclado / gamepad)
	_master_slider.focus_neighbor_top = _close_btn.get_path()
	_master_slider.focus_neighbor_bottom = _music_slider.get_path()
	_music_slider.focus_neighbor_top = _master_slider.get_path()
	_music_slider.focus_neighbor_bottom = _sfx_slider.get_path()
	_sfx_slider.focus_neighbor_top = _music_slider.get_path()
	_sfx_slider.focus_neighbor_bottom = _mute_btn.get_path()

	_mute_btn.focus_neighbor_top = _sfx_slider.get_path()
	_mute_btn.focus_neighbor_bottom = _ctrl_nav_btn.get_path()
	_mute_btn.focus_neighbor_right = _screen_btn.get_path()

	_screen_btn.focus_neighbor_top = _sfx_slider.get_path()
	_screen_btn.focus_neighbor_bottom = _ctrl_nav_btn.get_path()
	_screen_btn.focus_neighbor_left = _mute_btn.get_path()

	_ctrl_nav_btn.focus_neighbor_top = _mute_btn.get_path()
	_ctrl_nav_btn.focus_neighbor_bottom = _close_btn.get_path()

	_close_btn.focus_neighbor_top = _ctrl_nav_btn.get_path()
	_close_btn.focus_neighbor_bottom = _master_slider.get_path()

	_update_labels()
	_update_mute_ui()
	_update_screen_ui()


func _build_controls_view() -> void:
	_controls_view = Control.new()
	_controls_view.name = "ControlsView"
	_controls_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_controls_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_controls_view)

	var title := UIKit.label(_controls_view, "CONTROLES DEL JUEGO · TECLADO Y RATÓN", Vector2(20, 16), Vector2(600, 22), 20, UIKit.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var dbar := ColorRect.new()
	dbar.position = Vector2(30, 42)
	dbar.size = Vector2(580, 2)
	dbar.color = Color("8c734b")
	_controls_view.add_child(dbar)

	# --- Tarjeta Izquierda: Movimiento y Acción ---
	var p_left := Panel.new()
	p_left.position = Vector2(36, 50)
	p_left.size = Vector2(276, 228)
	var sb_left := StyleBoxFlat.new()
	sb_left.bg_color = Color(0.07, 0.09, 0.13, 0.84)
	sb_left.border_color = Color("8c734b")
	sb_left.set_border_width_all(1)
	sb_left.set_corner_radius_all(3)
	p_left.add_theme_stylebox_override("panel", sb_left)
	p_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_controls_view.add_child(p_left)

	var h_mov := UIKit.label(_controls_view, "MOVIMIENTO Y ACCIÓN", Vector2(46, 56), Vector2(256, 18), 15, UIKit.GOLD_BRIGHT)
	h_mov.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var div_l := ColorRect.new()
	div_l.position = Vector2(46, 76)
	div_l.size = Vector2(256, 1)
	div_l.color = Color(0.55, 0.45, 0.30, 0.6)
	_controls_view.add_child(div_l)

	_create_key_badge(_controls_view, "W", Vector2(74, 86), Vector2(24, 22))
	_create_key_badge(_controls_view, "A", Vector2(48, 110), Vector2(24, 22))
	_create_key_badge(_controls_view, "S", Vector2(74, 110), Vector2(24, 22))
	_create_key_badge(_controls_view, "D", Vector2(100, 110), Vector2(24, 22))
	UIKit.label(_controls_view, "Moverse por La Paz", Vector2(132, 98), Vector2(165, 20), 14, UIKit.INK)

	_create_key_badge(_controls_view, "SHIFT", Vector2(48, 144), Vector2(72, 24))
	UIKit.label(_controls_view, "Correr / Acelerar", Vector2(130, 146), Vector2(170, 20), 14, UIKit.INK)

	_create_key_badge(_controls_view, "ESPACIO", Vector2(48, 180), Vector2(68, 24))
	_create_key_badge(_controls_view, "X", Vector2(120, 180), Vector2(24, 24))
	UIKit.label(_controls_view, "Vocear / Linterna / Bocina", Vector2(148, 182), Vector2(158, 20), 12, UIKit.INK)

	_create_key_badge(_controls_view, "Q", Vector2(48, 216), Vector2(26, 24))
	_create_key_badge(_controls_view, "T", Vector2(78, 216), Vector2(26, 24))
	UIKit.label(_controls_view, "Señuelo / Termo (noche)", Vector2(110, 218), Vector2(196, 20), 13, UIKit.INK)

	# --- Tarjeta Derecha: Interacción y Sistema ---
	var p_right := Panel.new()
	p_right.position = Vector2(328, 50)
	p_right.size = Vector2(276, 228)
	var sb_right := StyleBoxFlat.new()
	sb_right.bg_color = Color(0.07, 0.09, 0.13, 0.84)
	sb_right.border_color = Color("8c734b")
	sb_right.set_border_width_all(1)
	sb_right.set_corner_radius_all(3)
	p_right.add_theme_stylebox_override("panel", sb_right)
	p_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_controls_view.add_child(p_right)

	var h_sys := UIKit.label(_controls_view, "INTERACCIÓN Y SISTEMA", Vector2(338, 56), Vector2(256, 18), 15, UIKit.GOLD_BRIGHT)
	h_sys.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var div_r := ColorRect.new()
	div_r.position = Vector2(338, 76)
	div_r.size = Vector2(256, 1)
	div_r.color = Color(0.55, 0.45, 0.30, 0.6)
	_controls_view.add_child(div_r)

	_create_key_badge(_controls_view, "E", Vector2(342, 96), Vector2(26, 24))
	_create_key_badge(_controls_view, "ENTER", Vector2(374, 96), Vector2(58, 24))
	UIKit.label(_controls_view, "Interactuar / Hablar", Vector2(440, 98), Vector2(154, 20), 14, UIKit.INK)

	_create_key_badge(_controls_view, "CLIC IZQ", Vector2(342, 132), Vector2(80, 24))
	UIKit.label(_controls_view, "Seleccionar opciones", Vector2(430, 134), Vector2(164, 20), 14, UIKit.INK)

	_create_key_badge(_controls_view, "ESC", Vector2(342, 170), Vector2(52, 24))
	UIKit.label(_controls_view, "Pausa y libreta de notas", Vector2(404, 172), Vector2(190, 20), 14, UIKit.INK)

	_create_key_badge(_controls_view, "FLECHAS", Vector2(342, 208), Vector2(76, 24))
	UIKit.label(_controls_view, "Navegar menús y listas", Vector2(426, 210), Vector2(168, 20), 14, UIKit.INK)

	# Botón Volver a Ajustes
	_controls_back_btn = UIKit.button(_controls_view, "VOLVER A AJUSTES", Vector2(40, 290), Vector2(560, 38), _show_settings_view)
	_controls_back_btn.name = "BackButton"


func _create_key_badge(parent: Node, key_text: String, at: Vector2, b_size: Vector2) -> Panel:
	var p := Panel.new()
	p.position = at
	p.size = b_size
	var b_style := StyleBoxFlat.new()
	b_style.bg_color = Color(0.18, 0.20, 0.26, 0.98)
	b_style.border_color = Color("dfba78")
	b_style.set_border_width_all(2)
	b_style.set_corner_radius_all(3)
	p.add_theme_stylebox_override("panel", b_style)
	parent.add_child(p)

	var lbl := Label.new()
	lbl.text = key_text
	lbl.position = Vector2.ZERO
	lbl.size = b_size
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 14)
	lbl.add_theme_color_override("font_color", Color("ffffff"))
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(lbl)
	return p


func open(start_in_controls: bool = false) -> void:
	show()
	if start_in_controls:
		_show_controls_view()
	else:
		_show_settings_view()


func close() -> void:
	closed.emit()
	queue_free()


func _show_controls_view() -> void:
	_settings_view.hide()
	_controls_view.show()
	if is_instance_valid(_controls_back_btn):
		_controls_back_btn.grab_focus()


func _show_settings_view() -> void:
	_controls_view.hide()
	_settings_view.show()
	if is_instance_valid(_close_btn):
		_close_btn.grab_focus()


func _toggle_mute() -> void:
	GameManager.toggle_audio_mute()
	_update_mute_ui()
	var msg := "🔇 SONIDO: DESACTIVADO" if GameManager.audio_muted else "🔊 SONIDO: ACTIVADO"
	_show_toast(msg, GameManager.audio_muted)


func _toggle_screen() -> void:
	GameManager.toggle_fullscreen()
	_update_screen_ui()
	var msg := "⛶ PANTALLA: COMPLETA" if GameManager.fullscreen_enabled else "🗖 PANTALLA: VENTANA"
	_show_toast(msg, false)


func _update_labels() -> void:
	if is_instance_valid(_master_lbl):
		_master_lbl.text = "%d%%" % int(round(GameManager.master_volume * 100))
	if is_instance_valid(_music_lbl):
		_music_lbl.text = "%d%%" % int(round(GameManager.music_volume * 100))
	if is_instance_valid(_sfx_lbl):
		_sfx_lbl.text = "%d%%" % int(round(GameManager.sfx_volume * 100))


func _update_mute_ui() -> void:
	if not is_instance_valid(_mute_btn):
		return
	var muted := GameManager.audio_muted
	_mute_btn.text = "Sonido: DESACTIVADO" if muted else "Sonido: ACTIVADO"
	var b_style := StyleBoxFlat.new()
	b_style.set_corner_radius_all(0)
	b_style.set_border_width_all(2)
	b_style.content_margin_left = 8
	b_style.content_margin_right = 8
	if muted:
		b_style.bg_color = Color(0.18, 0.08, 0.08, 0.95)
		b_style.border_color = Color("c94a4a")
		_mute_btn.add_theme_color_override("font_color", Color("fca5a5"))
	else:
		b_style.bg_color = Color(0.08, 0.08, 0.11, 0.94)
		b_style.border_color = Color("b89354")
		_mute_btn.add_theme_color_override("font_color", Color("f6ecd5"))
	_mute_btn.add_theme_stylebox_override("normal", b_style)

	var slider_alpha := 0.45 if muted else 1.0
	if is_instance_valid(_master_slider): _master_slider.modulate.a = slider_alpha
	if is_instance_valid(_music_slider): _music_slider.modulate.a = slider_alpha
	if is_instance_valid(_sfx_slider): _sfx_slider.modulate.a = slider_alpha


func _update_screen_ui() -> void:
	if is_instance_valid(_screen_btn):
		_screen_btn.text = "Pantalla: COMPLETA" if GameManager.fullscreen_enabled else "Pantalla: VENTANA"


func _play_test_sfx() -> void:
	if GameManager.audio_muted or GameManager.master_volume <= 0.001 or GameManager.sfx_volume <= 0.001:
		return
	var p := AudioStreamPlayer.new()
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	var rate := 22050
	var duration := 0.05
	var n := int(rate * duration)
	var bytes := PackedByteArray()
	bytes.resize(n * 2)
	for i in n:
		var t := float(i) / rate
		var sample := sin(TAU * 520.0 * t) * (1.0 - t / duration) * 0.4
		var pcm := clampi(int(sample * 32767.0), -32768, 32767) & 0xffff
		bytes[i * 2] = pcm & 0xff
		bytes[i * 2 + 1] = (pcm >> 8) & 0xff
	stream.data = bytes
	p.stream = stream
	p.volume_db = GameManager.get_sfx_db(-14.0)
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()


func _show_toast(text: String, is_alert: bool = false) -> void:
	if is_instance_valid(_toast):
		_toast.queue_free()

	_toast = Panel.new()
	_toast.size = Vector2(280, 36)
	_toast.position = Vector2(180, 20)
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.08, 0.12, 0.96)
	style.border_color = Color("d9534f") if is_alert else Color("dfba78")
	style.set_border_width_all(2)
	style.set_corner_radius_all(3)
	_toast.add_theme_stylebox_override("panel", style)

	var lbl := Label.new()
	lbl.text = text
	lbl.size = Vector2(280, 36)
	lbl.position = Vector2.ZERO
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 15)
	lbl.add_theme_color_override("font_color", Color("ff8b80") if is_alert else Color("ffd685"))
	_toast.add_child(lbl)

	add_child(_toast)
	_toast.modulate.a = 0.0
	var tw := _toast.create_tween()
	tw.tween_property(_toast, "modulate:a", 1.0, 0.10)
	tw.tween_interval(1.2)
	tw.tween_property(_toast, "modulate:a", 0.0, 0.25)
	tw.tween_callback(_toast.queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE):
		get_viewport().set_input_as_handled()
		if _controls_view and _controls_view.visible:
			_show_settings_view()
		else:
			close()
