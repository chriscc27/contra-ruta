class_name CoffeeMinigame
extends Control
## Minijuego rápido de verter café: mantener E para llenar hasta la franja verde óptima.

signal completed(quality: String)

var fill_level := 0.0
var pouring := false
var done := false

var _bar_bg: ColorRect
var _bar_fill: ColorRect
var _target_zone: ColorRect
var _steam_label: Label
var _status_label: Label


func _init() -> void:
	custom_minimum_size = Vector2(240, 80)
	mouse_filter = MOUSE_FILTER_IGNORE


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	offset_left = -120
	offset_top = -60
	offset_right = 120
	offset_bottom = 20

	# Panel de fondo
	var panel := Panel.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(panel)

	var title := Label.new()
	title.text = "☕ SERVIR CAFÉ"
	title.position = Vector2(10, 6)
	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_color_override("font_color", Color(1.0, 0.9, 0.6))
	add_child(title)

	_steam_label = Label.new()
	_steam_label.text = "Mantén [E] para verter"
	_steam_label.position = Vector2(10, 24)
	_steam_label.add_theme_font_size_override("font_size", 11)
	_steam_label.add_theme_color_override("font_color", Color(0.85, 0.85, 0.85))
	add_child(_steam_label)

	# Barra de fondo (x = 10..230, y = 46..62)
	_bar_bg = ColorRect.new()
	_bar_bg.color = Color(0.12, 0.12, 0.16)
	_bar_bg.position = Vector2(10, 46)
	_bar_bg.size = Vector2(220, 16)
	add_child(_bar_bg)

	# Zona verde óptima (65% a 88%)
	_target_zone = ColorRect.new()
	_target_zone.color = Color(0.15, 0.65, 0.25, 0.6)
	_target_zone.position = Vector2(10 + 220 * 0.65, 46)
	_target_zone.size = Vector2(220 * (0.88 - 0.65), 16)
	add_child(_target_zone)

	# Relleno de café
	_bar_fill = ColorRect.new()
	_bar_fill.color = Color(0.75, 0.45, 0.15)
	_bar_fill.position = Vector2(10, 46)
	_bar_fill.size = Vector2(0, 16)
	add_child(_bar_fill)

	_status_label = Label.new()
	_status_label.text = "Zona Verde: Temperatura Perfecta"
	_status_label.position = Vector2(10, 64)
	_status_label.add_theme_font_size_override("font_size", 10)
	_status_label.add_theme_color_override("font_color", Color(0.4, 0.8, 0.4))
	add_child(_status_label)


func _process(delta: float) -> void:
	if done:
		return

	if Input.is_action_pressed("interact") or Input.is_key_pressed(KEY_E) or pouring:
		fill_level = minf(fill_level + delta * 0.55, 1.0)
		_bar_fill.size.x = 220 * fill_level
		_steam_label.text = "Vertiendo... ~~~ ♨ ♨"
	elif fill_level > 0.05 and not done:
		# Soltó la tecla: evaluar resultado
		_finish_minigame()


func _unhandled_input(event: InputEvent) -> void:
	if done:
		return
	if event.is_action_released("interact"):
		if fill_level > 0.05:
			_finish_minigame()


func _finish_minigame() -> void:
	done = true
	var quality := "perfecto"
	if fill_level < 0.60:
		quality = "tibio"
		_status_label.text = "Café tibio / apresurado..."
		_status_label.add_theme_color_override("font_color", Color(0.9, 0.7, 0.2))
	elif fill_level <= 0.90:
		quality = "perfecto"
		_status_label.text = "¡Temperatura y aroma perfectos!"
		_status_label.add_theme_color_override("font_color", Color(0.2, 0.9, 0.3))
	else:
		quality = "quemado"
		_status_label.text = "¡Hervido de más!"
		_status_label.add_theme_color_override("font_color", Color(0.9, 0.2, 0.2))

	get_tree().create_timer(0.45, false).timeout.connect(func():
		completed.emit(quality)
		queue_free()
	)


## Función para simulación / smoke test
func complete_with(quality: String) -> void:
	done = true
	completed.emit(quality)
	queue_free()
