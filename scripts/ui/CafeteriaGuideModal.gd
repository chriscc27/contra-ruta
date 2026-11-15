class_name CafeteriaGuideModal
extends Control
## Ventana modal con las directrices y controles de servicio en la cafetería de Doña Julia.

signal closed

var _open_guard := 0.16
var _card: Panel
var _backdrop: ColorRect


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()


func _build_ui() -> void:
	_backdrop = ColorRect.new()
	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop.color = Color(0.02, 0.03, 0.05, 0.78)
	_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_backdrop)

	_card = Panel.new()
	_card.position = Vector2(40, 32)
	_card.size = Vector2(560, 296)
	_card.add_theme_stylebox_override("panel", UIKit.panel_style(Color(0.08, 0.10, 0.12, 0.98), UIKit.GOLD_BRIGHT, 2))
	add_child(_card)

	# Encabezado
	UIKit.label(_card, "GUÍA DE SERVICIO · CAFETERÍA DOÑA JULIA", Vector2(16, 10), Vector2(528, 20), 16, UIKit.GOLD_BRIGHT)
	UIKit.label(_card, "Mecánicas de atención y despacho en el mostrador:", Vector2(16, 32), Vector2(528, 16), 16, UIKit.MUTED)

	var instructions: Array[Dictionary] = [
		{
			"key": "[E]",
			"title": "Recoger:",
			"desc": "En estaciones traseras (cafetera, vitrina de empanadas o queque)."
		},
		{
			"key": "[E]",
			"title": "Servir:",
			"desc": "Frente al cliente con los pedidos solicitados en tu bandeja."
		},
		{
			"key": "[Q]",
			"title": "Descartar:",
			"desc": "Quita el último producto servido en tu bandeja si te equivocaste."
		},
		{
			"key": "[E]",
			"title": "Caja:",
			"desc": "Ingresa el pago del platillo a la caja registradora del negocio."
		}
	]

	var y_pos := 54.0
	for inst in instructions:
		var row := Panel.new()
		row.position = Vector2(16, y_pos)
		row.size = Vector2(528, 44)
		row.add_theme_stylebox_override("panel", UIKit.panel_style(Color(0.04, 0.06, 0.07, 0.90), Color("3d434d"), 1))
		_card.add_child(row)

		var k_lbl := UIKit.label(row, inst["key"], Vector2(8, 12), Vector2(40, 20), 16, UIKit.GOLD_BRIGHT)
		k_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

		var t_lbl := UIKit.label(row, inst["title"], Vector2(52, 12), Vector2(90, 20), 16, Color(1.0, 0.95, 0.85))

		var d_lbl := UIKit.label(row, inst["desc"], Vector2(146, 4), Vector2(372, 36), 16, Color(0.75, 0.80, 0.85))
		d_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

		y_pos += 48.0

	var btn := Button.new()
	btn.text = "¡Entendido! Comenzar turno [E / Espacio]"
	btn.position = Vector2(120, 252)
	btn.size = Vector2(320, 30)
	btn.add_theme_font_size_override("font_size", 16)
	btn.add_theme_color_override("font_color", Color(0.05, 0.05, 0.05))
	var btn_style := StyleBoxFlat.new()
	btn_style.bg_color = UIKit.GOLD_BRIGHT
	btn_style.set_corner_radius_all(3)
	btn.add_theme_stylebox_override("normal", btn_style)
	btn.add_theme_stylebox_override("hover", btn_style)
	btn.add_theme_stylebox_override("pressed", btn_style)
	_card.add_child(btn)

	btn.pressed.connect(close)


func _process(delta: float) -> void:
	if visible and _open_guard > 0.0:
		_open_guard = maxf(0.0, _open_guard - delta)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if _open_guard > 0.0:
		if event.is_action_pressed("interact") or event.is_action_pressed("pause"):
			get_viewport().set_input_as_handled()
		return
	var clicked: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if event.is_action_pressed("interact") or event.is_action_pressed("pause") or event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel") or clicked:
		get_viewport().set_input_as_handled()
		close()


func close() -> void:
	if not visible:
		return
	hide()
	closed.emit()
	queue_free()
