class_name DocumentViewer
extends Control
## Modal legible en 640x360 para inspeccionar documentos (ej. Aviso de Embargo).

signal closed

var _open_guard := 0.16
var _panel: PanelContainer
var _backdrop: ColorRect


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP


func show_document(doc_title: String, stamp_text: String, paragraphs: Array[String], footer_hint: String) -> void:
	for child in get_children():
		child.queue_free()
	_open_guard = 0.16

	_backdrop = ColorRect.new()
	_backdrop.position = Vector2.ZERO
	_backdrop.size = Vector2(640, 360)
	_backdrop.color = Color(0.03, 0.04, 0.06, 0.84)
	_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_backdrop)

	_panel = PanelContainer.new()
	_panel.position = Vector2(76, 30)
	_panel.size = Vector2(488, 300)
	var paper_style := StyleBoxFlat.new()
	paper_style.bg_color = Color("eadab8")
	paper_style.border_color = Color("433128")
	paper_style.set_border_width_all(3)
	paper_style.content_margin_left = 18
	paper_style.content_margin_right = 18
	paper_style.content_margin_top = 14
	paper_style.content_margin_bottom = 12
	_panel.add_theme_stylebox_override("panel", paper_style)
	add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	_panel.add_child(vbox)

	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 10)
	vbox.add_child(header_row)

	var title_lbl := Label.new()
	title_lbl.text = doc_title
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.add_theme_font_size_override("font_size", 16)
	title_lbl.add_theme_color_override("font_color", Color("2b1d17"))
	header_row.add_child(title_lbl)

	var stamp := PanelContainer.new()
	var stamp_style := StyleBoxFlat.new()
	stamp_style.bg_color = Color(0.68, 0.16, 0.18, 0.15)
	stamp_style.border_color = Color("a62a2e")
	stamp_style.set_border_width_all(2)
	stamp_style.content_margin_left = 8
	stamp_style.content_margin_right = 8
	stamp_style.content_margin_top = 2
	stamp_style.content_margin_bottom = 2
	stamp.add_theme_stylebox_override("panel", stamp_style)
	header_row.add_child(stamp)

	var stamp_lbl := Label.new()
	stamp_lbl.text = stamp_text
	stamp_lbl.add_theme_font_size_override("font_size", 16)
	stamp_lbl.add_theme_color_override("font_color", Color("962327"))
	stamp.add_child(stamp_lbl)

	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0, 2)
	divider.color = Color("9b8362")
	vbox.add_child(divider)

	for line in paragraphs:
		var body_lbl := Label.new()
		body_lbl.text = line
		body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body_lbl.custom_minimum_size = Vector2(446, 0)
		body_lbl.add_theme_font_size_override("font_size", 16)
		body_lbl.add_theme_color_override("font_color", Color("33231c"))
		vbox.add_child(body_lbl)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(spacer)

	var footer := Label.new()
	footer.text = footer_hint
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	footer.add_theme_font_size_override("font_size", 16)
	footer.add_theme_color_override("font_color", Color("6e5440"))
	vbox.add_child(footer)

	show()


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
