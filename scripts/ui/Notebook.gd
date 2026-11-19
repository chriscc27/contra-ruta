class_name Notebook
extends Control
## Libreta de Samuel (pausa): objetivos, dinero, piezas del plan y pistas anotadas.
## Las pistas confiables (Lustrabotas) y los testimonios de la calle se separan para
## que el jugador coteje y descarte rumores falsos.

signal resume_requested
signal menu_requested
signal sound_toggled
signal settings_requested

const SETTINGS_MODAL := preload("res://scripts/ui/SettingsModal.gd")

var _body: RichTextLabel
var _side: RichTextLabel
var _first_button: Button
var _settings_button: Button
var objective_text := ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	UIKit.rect(self, Vector2.ZERO, Vector2(640, 360), Color(0.03, 0.04, 0.06, 0.95))
	# Hoja de libreta
	UIKit.rect(self, Vector2(20, 14), Vector2(600, 284), Color("e9dfc4"))
	UIKit.rect(self, Vector2(20, 14), Vector2(600, 4), Color("b4483a"))
	UIKit.rect(self, Vector2(318, 26), Vector2(2, 264), Color("c9b994"))
	var icon := TextureRect.new()
	icon.texture = load("res://assets/sprites/items/libreta.png")
	icon.position = Vector2(30, 22)
	icon.size = Vector2(16, 16)
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(icon)
	UIKit.label(self, "LIBRETA DE SAMUEL", Vector2(52, 20), Vector2(260, 22), 16, Color("5a3b2a"))
	_side = _rich(Vector2(30, 44), Vector2(282, 248))
	_body = _rich(Vector2(328, 22), Vector2(284, 270))
	_first_button = UIKit.button(self, "Continuar", Vector2(20, 310), Vector2(138, 36), func(): resume_requested.emit())
	_settings_button = UIKit.button(self, "Ajustes", Vector2(174, 310), Vector2(138, 36), _open_settings)
	var sound_btn := UIKit.button(self, "Sonido on/off", Vector2(328, 310), Vector2(138, 36), func(): sound_toggled.emit())
	var menu_btn := UIKit.button(self, "Menú principal", Vector2(482, 310), Vector2(138, 36), func(): menu_requested.emit())

	var btns: Array[Button] = [_first_button, _settings_button, sound_btn, menu_btn]
	for i in btns.size():
		btns[i].focus_neighbor_left = btns[(i - 1 + btns.size()) % btns.size()].get_path()
		btns[i].focus_neighbor_right = btns[(i + 1) % btns.size()].get_path()
	hide()


func _rich(at: Vector2, bounds: Vector2) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.position = at
	r.size = bounds
	r.scroll_active = true
	r.add_theme_font_size_override("normal_font_size", 16)
	r.add_theme_font_size_override("bold_font_size", 16)
	r.add_theme_color_override("default_color", Color("2e2620"))
	r.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(r)
	return r


func _open_settings() -> void:
	settings_requested.emit()
	var parent_node := get_parent() if is_instance_valid(get_parent()) else self
	var modal: Node = SETTINGS_MODAL.open_modal(parent_node)
	modal.closed.connect(func():
		if is_instance_valid(self) and visible and is_instance_valid(_settings_button):
			_settings_button.grab_focus()
	)


func open() -> void:
	refresh()
	show()
	_first_button.grab_focus()


func close() -> void:
	var parent_node := get_parent() if is_instance_valid(get_parent()) else self
	var modal := parent_node.get_node_or_null("SettingsModal")
	if is_instance_valid(modal):
		modal.queue_free()
	hide()
	get_viewport().gui_release_focus()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	var parent_node := get_parent() if is_instance_valid(get_parent()) else self
	if is_instance_valid(parent_node.get_node_or_null("SettingsModal")):
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause") or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE):
		get_viewport().set_input_as_handled()
		resume_requested.emit()


func refresh() -> void:
	var gm := GameManager
	var s := "[color=#7a2e22]%s · FALTAN %d DÍAS[/color]\n" % [gm.day_name(), gm.days_left()]
	if not objective_text.is_empty():
		s += "[color=#5a3b2a]Ahora:[/color] %s\n" % objective_text
	s += "\n[color=#5a3b2a]Dinero:[/color] %s\n" % gm.format_money(gm.money_bs)
	s += "\n[color=#5a3b2a]PLAN DEL GOLPE[/color]\n"
	for piece in GameManager.PLAN_PIECES:
		var done := gm.has_plan(piece["id"])
		s += ("[color=#3d7a3a][x][/color] " if done else "[color=#8a7a62][ ][/color] ") + piece["label"] + "\n"
	if gm.inventory.get("has_mm_template", false):
		s += "\n[color=#5a3b2a]Bolsillo:[/color] plantilla milimetrada de El Choco\n"
	if gm.inventory.get("saw_contador_key", false):
		s += "[color=#5a3b2a]Ojo:[/color] llavero dorado del Contador\n"
	_side.text = s

	var b := ""
	b += _section("EL CHOCO · según el Lustrabotas", gm.notes_in("choco"), "#2e2620")
	b += _section("SEÑA SECRETA", gm.notes_in("sena"), "#2e2620")
	b += _section("RECONOCIMIENTO · EL PRADO", gm.notes_in("prado"), "#2e2620")
	b += _section("TESTIMONIOS EN LA CALLE", gm.notes_in("testimonio"), "#4a4036")
	b += _section("LO QUE ESCUCHASTE", gm.notes_in("plan"), "#2e2620")
	if b.is_empty():
		b = "[color=#8a7a62]Todavía no anotaste nada.[/color]"
	_body.text = b


func _section(title: String, entries: Array[Dictionary], color: String) -> String:
	if entries.is_empty():
		return ""
	var s := "[color=#7a2e22]%s[/color]\n" % title
	for e in entries:
		var src: String = e.get("source", "")
		s += "[color=%s]- %s[/color]" % [color, e["text"]]
		if not src.is_empty() and e.get("category", "") == "testimonio":
			s += " [color=#8a7a62](%s)[/color]" % src
		s += "\n"
	return s + "\n"
