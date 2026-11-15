class_name ChoiceMenu
extends Control
## Menú de respuestas para diálogos (seña secreta, decisiones). Navegable con
## flechas + E/Z/Enter o con el ratón. Emite chosen(index) y se destruye.

signal chosen(index: int)

var _buttons: Array[Button] = []
var _done := false


static func open(parent: Control, prompt: String, options: Array[String]) -> ChoiceMenu:
	var menu := ChoiceMenu.new()
	parent.add_child(menu)
	menu._build(prompt, options)
	return menu


func _build(prompt: String, options: Array[String]) -> void:
	z_index = 25
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	UIKit.rect(self, Vector2.ZERO, Vector2(640, 360), Color(0.02, 0.03, 0.05, 0.55))
	var height := 40 + options.size() * 30
	var top := 330 - height
	var panel := Panel.new()
	panel.position = Vector2(48, top)
	panel.size = Vector2(544, height)
	panel.add_theme_stylebox_override("panel", UIKit.panel_style())
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	UIKit.label(self, prompt, Vector2(62, top + 6), Vector2(400, 22), 16, UIKit.GOLD)
	var esc_lbl := UIKit.label(self, "[Esc] Cancelar", Vector2(460, top + 8), Vector2(120, 18), 12, UIKit.MUTED)
	esc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for i in options.size():
		var b := UIKit.button(self, "%d. %s" % [i + 1, options[i]], Vector2(60, top + 32 + i * 30), Vector2(520, 26), _pick.bind(i))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.clip_text = true
		_buttons.append(b)
	for i in _buttons.size():
		_buttons[i].focus_neighbor_top = _buttons[(i - 1 + _buttons.size()) % _buttons.size()].get_path()
		_buttons[i].focus_neighbor_bottom = _buttons[(i + 1) % _buttons.size()].get_path()
	_buttons[0].grab_focus.call_deferred()


func _input(event: InputEvent) -> void:
	if _done or not is_visible_in_tree():
		return
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE):
		get_viewport().set_input_as_handled()
		cancel()
		return
	if event.is_action_pressed("interact"):
		var focused := get_viewport().gui_get_focus_owner()
		var index := _buttons.find(focused)
		if index >= 0:
			get_viewport().set_input_as_handled()
			_pick(index)
	elif event.is_action_pressed("move_down") or event.is_action_pressed("move_up"):
		var focused := get_viewport().gui_get_focus_owner()
		var index := maxi(_buttons.find(focused), 0)
		index = (index + (1 if event.is_action_pressed("move_down") else -1) + _buttons.size()) % _buttons.size()
		_buttons[index].grab_focus()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo:
		var n: int = event.keycode - KEY_1
		if n >= 0 and n < _buttons.size():
			get_viewport().set_input_as_handled()
			_pick(n)


func cancel() -> void:
	if _done:
		return
	_done = true
	chosen.emit(-1)
	queue_free()


func pick(index: int) -> void:
	_pick(index)


func _pick(index: int) -> void:
	if _done:
		return
	_done = true
	chosen.emit(index)
	queue_free()
