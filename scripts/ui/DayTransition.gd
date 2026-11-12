class_name DayTransition
extends CanvasLayer
## Pantalla negra de transición entre días con tarjeta de calendario semanal (640x360).

signal finished

var _bg: ColorRect
var _content: VBoxContainer
var _title_lbl: Label
var _countdown_lbl: Label
var _location_lbl: Label
var _hint_lbl: Label
var _can_skip := false
var _waiting := false


func _ready() -> void:
	layer = 30
	var root_ctrl := Control.new()
	root_ctrl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_ctrl.theme = preload("res://assets/ui/game_theme.tres")
	root_ctrl.theme.default_font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	root_ctrl.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root_ctrl)

	_bg = ColorRect.new()
	_bg.position = Vector2.ZERO
	_bg.size = Vector2(640, 360)
	_bg.color = Color(0.0, 0.0, 0.0, 0.0)
	_bg.mouse_filter = Control.MOUSE_FILTER_STOP
	root_ctrl.add_child(_bg)

	var center := CenterContainer.new()
	center.position = Vector2.ZERO
	center.size = Vector2(640, 360)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ctrl.add_child(center)

	_content = VBoxContainer.new()
	_content.add_theme_constant_override("separation", 8)
	_content.modulate.a = 0.0
	center.add_child(_content)

	_title_lbl = _make_label(32, Color("dfba78"))
	_countdown_lbl = _make_label(16, Color("d7a582"))
	_location_lbl = _make_label(16, Color("eee4d1"))
	_hint_lbl = _make_label(16, Color("9d9688"))
	_hint_lbl.text = "E / Espacio · continuar"
	_hint_lbl.modulate.a = 0.0


func _make_label(font_size: int, color: Color) -> Label:
	var lbl := Label.new()
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	_content.add_child(lbl)
	return lbl


func show_day(day_title: String, countdown_text: String, location_text: String, fade_to_black: bool = true) -> void:
	_title_lbl.text = day_title
	_countdown_lbl.text = countdown_text
	_location_lbl.text = location_text
	_can_skip = false
	_waiting = false
	_hint_lbl.modulate.a = 0.0
	_content.modulate.a = 0.0

	if fade_to_black:
		_bg.color = Color(0.0, 0.0, 0.0, 0.0)
		var fade := create_tween()
		fade.tween_property(_bg, "color:a", 1.0, 0.55)
		await fade.finished
	else:
		_bg.color = Color.BLACK

	if not is_inside_tree():
		return

	var text_in := create_tween()
	text_in.tween_property(_content, "modulate:a", 1.0, 0.45)
	await text_in.finished
	if not is_inside_tree():
		return

	await get_tree().create_timer(0.85).timeout
	if not is_inside_tree():
		return

	_can_skip = true
	_waiting = true
	var hint_tween := create_tween()
	hint_tween.tween_property(_hint_lbl, "modulate:a", 1.0, 0.35)

	# Permite avance manual o automático después de mostrar la tarjeta el tiempo justo.
	var elapsed := 0.0
	while _waiting and elapsed < 2.4 and is_inside_tree():
		await get_tree().process_frame
		elapsed += get_process_delta_time()

	_waiting = false
	finished.emit()


func _input(event: InputEvent) -> void:
	if not _can_skip or not _waiting:
		return
	var clicked: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if event.is_action_pressed("interact") or event.is_action_pressed("action_secondary") or event.is_action_pressed("ui_accept") or clicked:
		get_viewport().set_input_as_handled()
		_waiting = false
