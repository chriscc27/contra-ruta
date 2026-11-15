class_name DialogueBox
extends PanelContainer
## Conversación reutilizable. El contenido vive en data/dialogues/.

signal finished
signal line_changed(index: int)
signal letters_revealed
signal character_revealed

var lines: Array = []
var line_index := 0
var speaker: Label
var body: RichTextLabel
var hint: Label
var reveal := 0.0
var active := false
var _last_sound_count := 0


func _ready() -> void:
	_setup()


func set_on_top(on_top: bool) -> void:
	_setup()
	position.y = 56.0 if on_top else 238.0


func _setup() -> void:
	if speaker != null:
		return
	z_index = 10
	position = Vector2(16, 238)
	size = Vector2(608, 108)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("182029")
	style.border_color = Color("a58a60")
	style.set_border_width_all(2)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 8
	style.content_margin_bottom = 7
	add_theme_stylebox_override("panel", style)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 2)
	add_child(column)
	speaker = Label.new()
	speaker.add_theme_color_override("font_color", Color("dfba78"))
	speaker.add_theme_font_size_override("font_size", 16)
	column.add_child(speaker)
	body = RichTextLabel.new()
	body.bbcode_enabled = false
	body.custom_minimum_size = Vector2(576, 50)
	body.add_theme_font_size_override("normal_font_size", 16)
	body.add_theme_color_override("default_color", Color("eee4d1"))
	body.scroll_active = false
	column.add_child(body)
	hint = Label.new()
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint.add_theme_font_size_override("font_size", 16)
	hint.add_theme_color_override("font_color", Color("b7b7ad"))
	column.add_child(hint)
	hide()


func start(content: Array) -> void:
	_setup()
	lines = content
	line_index = 0
	active = not lines.is_empty()
	visible = active
	if active:
		_show_line()
	else:
		finished.emit()


func _process(delta: float) -> void:
	if not active:
		return
	reveal += delta * 46.0
	body.visible_characters = int(reveal)
	if body.visible_characters >= _last_sound_count + 3 and body.visible_characters < body.get_total_character_count():
		_last_sound_count = body.visible_characters
		letters_revealed.emit()
		character_revealed.emit()
	hint.text = "E / clic · continuar" if body.visible_characters >= body.get_total_character_count() else "E / clic · mostrar texto"


func advance() -> void:
	if not active:
		return
	if body.visible_characters < body.get_total_character_count():
		reveal = float(body.get_total_character_count())
		body.visible_characters = body.get_total_character_count()
		return
	line_index += 1
	if line_index >= lines.size():
		active = false
		hide()
		finished.emit()
	else:
		_show_line()


func _show_line() -> void:
	speaker.text = str(lines[line_index].get("speaker", ""))
	body.text = str(lines[line_index].get("text", ""))
	reveal = 0.0
	_last_sound_count = 0
	body.visible_characters = 0
	line_changed.emit(line_index)


func _input(event: InputEvent) -> void:
	if not active or not visible:
		return
	var clicked: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") or clicked:
		get_viewport().set_input_as_handled()
		advance()
