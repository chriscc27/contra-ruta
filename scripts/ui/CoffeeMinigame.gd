class_name CoffeeMinigame
extends Control
## Minijuego retro de verter café caliente en la Cafetería de Doña Julia.
## Permite mantener presionado [E] o [Espacio], o tocar para iniciar/detener en la zona verde óptima.

signal completed(quality: String)

const FONT_PATH := "res://assets/fonts/m5x7/m5x7.ttf"
const BAR_WIDTH := 320.0
const BAR_HEIGHT := 26.0

var fill_level := 0.0
var is_pouring := false
var done := false
var _startup_timer := 0.12

var _bar_bg: ColorRect
var _bar_fill: ColorRect
var _target_zone: ColorRect
var _steam_label: Label
var _status_label: Label


func _init() -> void:
	custom_minimum_size = Vector2(360, 136)
	mouse_filter = MOUSE_FILTER_IGNORE


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	offset_left = -180
	offset_top = -68
	offset_right = 180
	offset_bottom = 68

	var pixel_font := load(FONT_PATH) as Font

	# Panel de fondo estilo retro de cafetería
	var panel := Panel.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.09, 0.08, 0.06, 0.98)
	st.border_color = Color(0.88, 0.72, 0.32, 0.98)
	st.set_border_width_all(2)
	st.set_corner_radius_all(4)
	panel.add_theme_stylebox_override("panel", st)
	add_child(panel)

	var title := Label.new()
	title.text = "☕ SERVIR CAFÉ TINTO PASADO"
	title.position = Vector2(16, 8)
	if pixel_font:
		title.add_theme_font_override("font", pixel_font)
		title.add_theme_font_size_override("font_size", 20)
	else:
		title.add_theme_font_size_override("font_size", 14)
	title.add_theme_color_override("font_color", Color(1.0, 0.92, 0.45))
	add_child(title)

	_steam_label = Label.new()
	_steam_label.text = "Mantén o pulsa [E] / [Espacio] para verter"
	_steam_label.position = Vector2(16, 32)
	if pixel_font:
		_steam_label.add_theme_font_override("font", pixel_font)
		_steam_label.add_theme_font_size_override("font_size", 16)
	else:
		_steam_label.add_theme_font_size_override("font_size", 11)
	_steam_label.add_theme_color_override("font_color", Color(0.92, 0.92, 0.92))
	add_child(_steam_label)

	# Barra de fondo (x = 20..340, y = 56..82)
	_bar_bg = ColorRect.new()
	_bar_bg.color = Color(0.12, 0.11, 0.14)
	_bar_bg.position = Vector2(20, 56)
	_bar_bg.size = Vector2(BAR_WIDTH, BAR_HEIGHT)
	add_child(_bar_bg)

	# Zona verde óptima (50% a 92%)
	_target_zone = ColorRect.new()
	_target_zone.color = Color(0.18, 0.78, 0.32, 0.85)
	_target_zone.position = Vector2(20 + BAR_WIDTH * 0.50, 56)
	_target_zone.size = Vector2(BAR_WIDTH * (0.92 - 0.50), BAR_HEIGHT)
	add_child(_target_zone)

	var target_label := Label.new()
	target_label.text = "ÓPTIMO"
	target_label.position = Vector2(20 + BAR_WIDTH * 0.65, 60)
	if pixel_font:
		target_label.add_theme_font_override("font", pixel_font)
		target_label.add_theme_font_size_override("font_size", 16)
	else:
		target_label.add_theme_font_size_override("font_size", 10)
	target_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.95))
	add_child(target_label)

	# Relleno de café caliente
	_bar_fill = ColorRect.new()
	_bar_fill.color = Color(0.82, 0.48, 0.16)
	_bar_fill.position = Vector2(20, 56)
	_bar_fill.size = Vector2(0, BAR_HEIGHT)
	add_child(_bar_fill)

	_status_label = Label.new()
	_status_label.text = "Franja verde: Temperatura y volumen óptimos"
	_status_label.position = Vector2(16, 92)
	if pixel_font:
		_status_label.add_theme_font_override("font", pixel_font)
		_status_label.add_theme_font_size_override("font_size", 16)
	else:
		_status_label.add_theme_font_size_override("font_size", 11)
	_status_label.add_theme_color_override("font_color", Color(0.45, 0.92, 0.45))
	add_child(_status_label)


func _process(delta: float) -> void:
	if done:
		return

	if _startup_timer > 0.0:
		_startup_timer -= delta
		return

	var pressing := Input.is_action_pressed("interact") or Input.is_key_pressed(KEY_E) or Input.is_key_pressed(KEY_SPACE)

	if pressing:
		is_pouring = true

	if is_pouring:
		fill_level = minf(fill_level + delta * 0.52, 1.0)
		_bar_fill.size.x = BAR_WIDTH * fill_level
		_steam_label.text = "Vertiendo café caliente... ~~~ ♨ ♨"

		# Si el jugador suelta después de haber vertido
		if not pressing and fill_level > 0.08:
			_finish_minigame()
			return

		# Si se desborda al 100%
		if fill_level >= 1.0:
			_finish_minigame()


func _unhandled_input(event: InputEvent) -> void:
	if done:
		return
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE):
		get_viewport().set_input_as_handled()
		cancel()
		return
	if _startup_timer > 0.0:
		return
	if event.is_action_released("interact") or (event is InputEventKey and not event.pressed and (event.keycode == KEY_E or event.keycode == KEY_SPACE)):
		get_viewport().set_input_as_handled()
		if fill_level > 0.08:
			_finish_minigame()


func cancel() -> void:
	if done:
		return
	done = true
	completed.emit("cancelado")
	queue_free()


func _finish_minigame() -> void:
	if done:
		return
	done = true
	var quality := "perfecto"
	if fill_level < 0.50:
		quality = "tibio"
		_status_label.text = "Café tibio / apresurado..."
		_status_label.add_theme_color_override("font_color", Color(0.95, 0.75, 0.2))
	elif fill_level <= 0.92:
		quality = "perfecto"
		_status_label.text = "¡Aroma y temperatura ideales!"
		_status_label.add_theme_color_override("font_color", Color(0.25, 0.95, 0.35))
	else:
		quality = "quemado"
		_status_label.text = "¡Se desbordó la taza!"
		_status_label.add_theme_color_override("font_color", Color(0.95, 0.25, 0.25))

	get_tree().create_timer(0.45, false).timeout.connect(func():
		completed.emit(quality)
		queue_free()
	)


## Función para simulación / smoke test
func complete_with(quality: String) -> void:
	done = true
	completed.emit(quality)
	queue_free()
