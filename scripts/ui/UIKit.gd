class_name UIKit
extends RefCounted
## Utilidades de estilo compartidas por la UI de la semana (paleta y cajas pixel art).

const INK := Color("eee4d1")
const GOLD := Color("dfba78")
const GOLD_BRIGHT := Color("ffe1a1")
const MUTED := Color("b7b0a0")
const RED := Color("d76a52")
const GREEN := Color("8fc27a")
const PANEL := Color(0.07, 0.09, 0.12, 0.94)
const BORDER := Color("a58a60")


static func panel_style(bg := PANEL, border := BORDER, width := 2) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(0)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	return style


static func label(parent: Node, text: String, at: Vector2, bounds: Vector2, size := 16, color := INK) -> Label:
	var l := Label.new()
	l.text = text
	l.position = at
	l.size = bounds
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if is_instance_valid(parent):
		parent.add_child(l)
	return l


static func rect(parent: Node, at: Vector2, bounds: Vector2, color: Color) -> ColorRect:
	var r := ColorRect.new()
	r.position = at
	r.size = bounds
	r.color = color
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if is_instance_valid(parent):
		parent.add_child(r)
	return r


static func button(parent: Node, text: String, at: Vector2, bounds: Vector2, callback: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.position = at
	b.size = bounds
	b.add_theme_font_size_override("font_size", 16)
	b.add_theme_color_override("font_color", Color("f6ecd5"))
	b.add_theme_color_override("font_hover_color", Color("ffffff"))
	b.add_theme_color_override("font_focus_color", Color("ffffff"))
	b.add_theme_color_override("font_pressed_color", GOLD_BRIGHT)
	for state in ["normal", "hover", "pressed", "focus"]:
		var style := StyleBoxFlat.new()
		style.set_corner_radius_all(0)
		style.set_border_width_all(2)
		style.content_margin_left = 8
		style.content_margin_right = 8
		match state:
			"normal":
				style.bg_color = Color(0.08, 0.08, 0.11, 0.94)
				style.border_color = Color("b89354")
			"hover", "focus":
				style.bg_color = Color(0.24, 0.19, 0.13, 0.98)
				style.border_color = GOLD_BRIGHT
			"pressed":
				style.bg_color = Color(0.14, 0.11, 0.08, 0.98)
				style.border_color = Color("dfba78")
		b.add_theme_stylebox_override(state, style)
	b.pressed.connect(callback)
	if is_instance_valid(parent):
		parent.add_child(b)
	return b


static func bar_styles(bar: ProgressBar, fill_color: Color) -> void:
	var track := StyleBoxFlat.new()
	track.bg_color = Color("2b3136")
	track.border_color = Color("9c886b")
	track.set_border_width_all(1)
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	bar.add_theme_stylebox_override("background", track)
	bar.add_theme_stylebox_override("fill", fill)
	bar.show_percentage = false
