class_name TrayHUD
extends Control
## HUD inferior que muestra la bandeja de servicio de Samuel con hasta 3 ítems,
## con indicadores claros de capacidad, nombres y atajo [Q] de descarte.

signal item_dropped(item_id: String)
signal items_changed

const TRAY_TEX := preload("res://assets/sprites/ui/hud_tray.png")
const ICONS := {
	"saltena_carne": preload("res://assets/sprites/ui/icon_saltena_carne.png"),
	"saltena_pollo": preload("res://assets/sprites/ui/icon_saltena_pollo.png"),
	"llaucha": preload("res://assets/sprites/ui/icon_llaucha.png"),
	"cafe_negro": preload("res://assets/sprites/ui/icon_cafe_negro.png"),
	"cafe_negro_tibio": preload("res://assets/sprites/ui/icon_cafe_tibio.png"),
	"cafe_negro_quemado": preload("res://assets/sprites/ui/icon_cafe_quemado.png"),
	"cafe_leche": preload("res://assets/sprites/ui/icon_cafe_leche.png"),
	"diario": preload("res://assets/sprites/ui/icon_diario.png"),
	"queque": preload("res://assets/sprites/ui/icon_queque.png")
}

const ITEM_NAMES := {
	"saltena_carne": "Salteña Carne",
	"saltena_pollo": "Salteña Pollo",
	"llaucha": "Llaucha Queso",
	"cafe_negro": "Café Tinto Óptimo ☕♨",
	"cafe_negro_tibio": "Café Tibio ❄",
	"cafe_negro_quemado": "Café Pasado/Quemado ♨",
	"cafe_leche": "Café c/ Leche",
	"diario": "Diario Presencia",
	"queque": "Porción de Queque Casero"
}

var items: Array[String] = []
var _slot_panels: Array[Panel] = []
var _slot_sprites: Array[TextureRect] = []
var _slot_labels: Array[Label] = []
var _title_label: Label
var _hint_label: Label


func _init() -> void:
	custom_minimum_size = Vector2(210, 68)
	mouse_filter = MOUSE_FILTER_IGNORE


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	offset_left = -225
	offset_top = -148
	offset_right = -15
	offset_bottom = -80

	# Panel de fondo con estilo retro paceño
	var bg := Panel.new()
	bg.size = Vector2(210, 68)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.08, 0.07, 0.06, 0.94)
	st.border_color = Color(0.85, 0.68, 0.28, 0.9)
	st.set_border_width_all(2)
	st.set_corner_radius_all(4)
	bg.add_theme_stylebox_override("panel", st)
	add_child(bg)

	_title_label = Label.new()
	_title_label.text = "BANDEJA DE SERVICIO (0/3)"
	_title_label.position = Vector2(8, 2)
	var pixel_font := load("res://assets/fonts/m5x7/m5x7.ttf") as Font
	if pixel_font:
		_title_label.add_theme_font_override("font", pixel_font)
		_title_label.add_theme_font_size_override("font_size", 16)
	else:
		_title_label.add_theme_font_size_override("font_size", 10)
	_title_label.add_theme_color_override("font_color", Color(0.98, 0.85, 0.45))
	add_child(_title_label)

	# 3 Slots enmarcados
	for i in range(3):
		var p := Panel.new()
		p.position = Vector2(10 + i * 44, 20)
		p.size = Vector2(38, 28)
		var pst := StyleBoxFlat.new()
		pst.bg_color = Color(0.14, 0.12, 0.10, 0.9)
		pst.border_color = Color(0.45, 0.38, 0.30, 0.8)
		pst.set_border_width_all(1)
		pst.set_corner_radius_all(2)
		p.add_theme_stylebox_override("panel", pst)
		add_child(p)
		_slot_panels.append(p)

		var slot := TextureRect.new()
		slot.position = Vector2(11 + i * 44, 22)
		slot.size = Vector2(36, 24)
		slot.pivot_offset = Vector2(18, 12)
		slot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		slot.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		add_child(slot)
		_slot_sprites.append(slot)

	_hint_label = Label.new()
	_hint_label.text = "[Q] Descartar ítem"
	_hint_label.position = Vector2(8, 50)
	if pixel_font:
		_hint_label.add_theme_font_override("font", pixel_font)
		_hint_label.add_theme_font_size_override("font_size", 14)
	else:
		_hint_label.add_theme_font_size_override("font_size", 9)
	_hint_label.add_theme_color_override("font_color", Color(0.7, 0.68, 0.62))
	add_child(_hint_label)

	_refresh()


func add_item(item_id: String) -> bool:
	if items.size() >= 3:
		return false
	items.append(item_id)
	_refresh()
	_animate_slot(items.size() - 1)
	items_changed.emit()
	return true


func has_item(item_id: String) -> bool:
	return items.has(item_id)


func remove_item(item_id: String) -> bool:
	var idx := items.find(item_id)
	if idx >= 0:
		items.remove_at(idx)
		_refresh()
		items_changed.emit()
		return true
	return false


func pop_item() -> String:
	if items.is_empty():
		return ""
	var it: String = items.pop_back()
	_refresh()
	items_changed.emit()
	return it


func clear_tray() -> void:
	items.clear()
	_refresh()
	items_changed.emit()


func _animate_slot(idx: int) -> void:
	if idx >= 0 and idx < _slot_sprites.size():
		var s := _slot_sprites[idx]
		s.scale = Vector2(1.3, 1.3)
		var tw := create_tween()
		tw.tween_property(s, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _refresh() -> void:
	if _title_label:
		_title_label.text = "BANDEJA DE SERVICIO (%d/3)" % items.size()
	if _hint_label:
		if items.is_empty():
			_hint_label.text = "Bandeja vacía (acércate a servir)"
			_hint_label.add_theme_color_override("font_color", Color(0.55, 0.52, 0.48))
		else:
			var last_it: String = items.back()
			var name_str: String = ITEM_NAMES.get(last_it, last_it)
			_hint_label.text = "[Q] Descartar: %s" % name_str
			_hint_label.add_theme_color_override("font_color", Color(0.98, 0.85, 0.45))

	for i in range(3):
		if i < items.size() and ICONS.has(items[i]):
			_slot_sprites[i].texture = ICONS[items[i]]
			_slot_sprites[i].visible = true
			if i < _slot_panels.size():
				var pst := _slot_panels[i].get_theme_stylebox("panel") as StyleBoxFlat
				if pst:
					pst.border_color = Color(0.95, 0.75, 0.25, 0.9)
		else:
			_slot_sprites[i].texture = null
			_slot_sprites[i].visible = false
			if i < _slot_panels.size():
				var pst := _slot_panels[i].get_theme_stylebox("panel") as StyleBoxFlat
				if pst:
					pst.border_color = Color(0.40, 0.35, 0.30, 0.6)
