class_name CounterOrderUI
extends Control
## Minijuego de despacho en la cafetería de Doña Julia (640×360, teclado o ratón).
## Permite servir café del termo (zona verde 60%–85%), elegir salteñas/llauchas y servir porción de queque casero.

signal customer_served(customer_index: int, earned_bs: int, exact: bool, order: Dictionary)
signal queue_finished(total_earned_bs: int, exact_count: int)

const ZONE_MIN := 60.0
const ZONE_MAX := 85.0
const POUR_RATE := 62.0

var _audio: Node
var _orders: Array[Dictionary] = []
var _index := 0
var _total_earned := 0
var _exact_count := 0

var _coffee_level := 0.0
var _coffee_poured := false
var _pouring := false
var _selected_pastry := 0
var _selected_paper := false
var _patience_left := 20.0
var _patience_max := 20.0
var _accepting_input := false

var _card: Panel
var _header_lbl: Label
var _patience_bar: ProgressBar
var _customer_lbl: Label
var _line_lbl: Label
var _coffee_bar: ProgressBar
var _coffee_state_lbl: Label
var _pour_btn: Button
var _pastry_btns: Array[Button] = []
var _paper_btn: Button
var _paper_state_lbl: Label
var _hint_lbl: Label
var _deliver_btn: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	hide()


func _build_ui() -> void:
	UIKit.rect(self, Vector2(0, 53), Vector2(640, 281), Color(0.02, 0.03, 0.05, 0.62))
	_card = Panel.new()
	_card.position = Vector2(56, 60)
	_card.size = Vector2(528, 240)
	_card.add_theme_stylebox_override("panel", UIKit.panel_style(Color(0.08, 0.11, 0.09, 0.97), UIKit.GOLD, 2))
	add_child(_card)

	_header_lbl = UIKit.label(_card, "MOSTRADOR DE LA CAFETERÍA", Vector2(14, 7), Vector2(310, 20), 16, UIKit.GOLD)
	UIKit.label(_card, "PACIENCIA", Vector2(332, 7), Vector2(68, 20), 16, UIKit.MUTED)
	_patience_bar = ProgressBar.new()
	_patience_bar.position = Vector2(400, 11)
	_patience_bar.size = Vector2(114, 11)
	_patience_bar.max_value = 100.0
	UIKit.bar_styles(_patience_bar, UIKit.GREEN)
	_card.add_child(_patience_bar)

	var order_box := Panel.new()
	order_box.position = Vector2(14, 29)
	order_box.size = Vector2(500, 46)
	order_box.add_theme_stylebox_override("panel", UIKit.panel_style(Color(0.05, 0.07, 0.08, 0.95), Color("5d503a"), 1))
	_card.add_child(order_box)
	_customer_lbl = UIKit.label(order_box, "", Vector2(8, 2), Vector2(484, 18), 16, UIKit.GOLD_BRIGHT)
	_line_lbl = UIKit.label(order_box, "", Vector2(8, 20), Vector2(484, 24), 16, UIKit.INK)
	_line_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	# Estación 1: Termo de café
	var st1 := _station_panel(Vector2(14, 82), Vector2(170, 106), "1. TERMO (Mantén C / Esp)")
	_coffee_bar = ProgressBar.new()
	_coffee_bar.position = Vector2(8, 28)
	_coffee_bar.size = Vector2(154, 18)
	_coffee_bar.max_value = 100.0
	UIKit.bar_styles(_coffee_bar, Color("c78846"))
	st1.add_child(_coffee_bar)
	# Marca visual de zona verde 60%-85% sobre la barra
	var z_x := 8.0 + 154.0 * (ZONE_MIN / 100.0)
	var z_w := 154.0 * ((ZONE_MAX - ZONE_MIN) / 100.0)
	UIKit.rect(st1, Vector2(z_x, 26), Vector2(z_w, 22), Color(0.45, 0.85, 0.35, 0.28))
	UIKit.rect(st1, Vector2(z_x, 25), Vector2(1, 24), UIKit.GREEN)
	UIKit.rect(st1, Vector2(z_x + z_w, 25), Vector2(1, 24), UIKit.GREEN)

	_coffee_state_lbl = UIKit.label(st1, "Sin servir", Vector2(8, 50), Vector2(154, 18), 16, UIKit.MUTED)
	_coffee_state_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pour_btn = UIKit.button(st1, "Servir Café [C]", Vector2(8, 71), Vector2(154, 27), func(): pass)
	_pour_btn.button_down.connect(_start_pour)
	_pour_btn.button_up.connect(_stop_pour)

	# Estación 2: Vitrina de masitas
	var st2 := _station_panel(Vector2(190, 82), Vector2(168, 106), "2. VITRINA (Teclas 1-3)")
	var names := ["[1] Salteña carne", "[2] Salteña pollo", "[3] Llaucha queso"]
	for i in 3:
		var idx := i + 1
		var btn := UIKit.button(st2, names[i], Vector2(8, 24 + i * 26), Vector2(152, 23), func(): _toggle_pastry(idx))
		_pastry_btns.append(btn)

	# Estación 3: Repostería casera
	var st3 := _station_panel(Vector2(364, 82), Vector2(150, 106), "3. REPOSTERÍA (Tecla F)")
	_paper_state_lbl = UIKit.label(st3, "No requerido", Vector2(8, 34), Vector2(134, 24), 16, UIKit.MUTED)
	_paper_state_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_paper_btn = UIKit.button(st3, "[F] Servir Queque", Vector2(8, 69), Vector2(134, 28), _toggle_paper)

	_hint_lbl = UIKit.label(_card, "", Vector2(14, 198), Vector2(320, 32), 16, UIKit.MUTED)
	_hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_deliver_btn = UIKit.button(_card, "Entregar (Enter)", Vector2(344, 194), Vector2(170, 34), _deliver)


func _station_panel(at: Vector2, bounds: Vector2, caption: String) -> Panel:
	var p := Panel.new()
	p.position = at
	p.size = bounds
	p.add_theme_stylebox_override("panel", UIKit.panel_style(Color(0.06, 0.08, 0.08, 0.94), Color("625640"), 1))
	_card.add_child(p)
	UIKit.label(p, caption, Vector2(6, 4), Vector2(bounds.x - 12, 18), 16, UIKit.GOLD)
	return p


func open(orders: Array[Dictionary], audio_node: Node = null) -> void:
	_audio = audio_node
	_orders = orders
	_index = 0
	_total_earned = 0
	_exact_count = 0
	_load_customer(0)
	show()
	_accepting_input = true
	set_process(true)
	_play("bell_counter")


func _load_customer(idx: int) -> void:
	_index = idx
	var o := _orders[idx]
	_header_lbl.text = "MOSTRADOR DE LA CAFETERÍA · %d / %d" % [idx + 1, _orders.size()]
	_customer_lbl.text = str(o.get("name", "Cliente"))
	_line_lbl.text = "«%s»" % str(o.get("line", ""))
	_coffee_level = 0.0
	_coffee_poured = false
	_pouring = false
	_selected_pastry = 0
	_selected_paper = false
	_patience_max = float(o.get("patience", 22.0))
	_patience_left = _patience_max
	var tut: String = str(o.get("tutorial", ""))
	_hint_lbl.text = tut if not tut.is_empty() else "Zona verde 60-85% · R reinicia taza · Enter entrega"
	_hint_lbl.add_theme_color_override("font_color", UIKit.GOLD_BRIGHT if not tut.is_empty() else UIKit.MUTED)
	_refresh_visuals()


func _process(delta: float) -> void:
	if not visible or not _accepting_input:
		return
	if _pouring:
		_coffee_level = clampf(_coffee_level + POUR_RATE * delta, 0.0, 100.0)
		_coffee_poured = true
		if _coffee_level >= 100.0:
			_stop_pour()
		_refresh_coffee_state()
	_patience_left = maxf(0.0, _patience_left - delta)
	_patience_bar.value = 100.0 * (_patience_left / maxf(1.0, _patience_max))
	var p_col := UIKit.GREEN if _patience_bar.value > 50.0 else (UIKit.GOLD if _patience_bar.value > 22.0 else UIKit.RED)
	UIKit.bar_styles(_patience_bar, p_col)
	if _patience_left <= 0.0:
		_deliver(true)


func _input(event: InputEvent) -> void:
	if not visible or not _accepting_input:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var kc := (event as InputEventKey).keycode
		if kc in [KEY_C, KEY_SPACE]:
			_start_pour()
			get_viewport().set_input_as_handled()
		elif kc == KEY_1:
			_toggle_pastry(1)
			get_viewport().set_input_as_handled()
		elif kc == KEY_2:
			_toggle_pastry(2)
			get_viewport().set_input_as_handled()
		elif kc == KEY_3:
			_toggle_pastry(3)
			get_viewport().set_input_as_handled()
		elif kc == KEY_0:
			_toggle_pastry(0)
			get_viewport().set_input_as_handled()
		elif kc in [KEY_F, KEY_TAB]:
			_toggle_paper()
			get_viewport().set_input_as_handled()
		elif kc == KEY_R:
			_reset_coffee()
			get_viewport().set_input_as_handled()
		elif kc in [KEY_ENTER, KEY_KP_ENTER, KEY_Z]:
			_deliver(false)
			get_viewport().set_input_as_handled()
	elif event is InputEventKey and not event.pressed:
		var kc := (event as InputEventKey).keycode
		if kc in [KEY_C, KEY_SPACE] and _pouring:
			_stop_pour()
			get_viewport().set_input_as_handled()


func _start_pour() -> void:
	if _pouring or _coffee_level >= 100.0:
		return
	_pouring = true
	_play("coffee_pour", 0.04)
	_refresh_coffee_state()


func _stop_pour() -> void:
	_pouring = false
	_refresh_coffee_state()


func _reset_coffee() -> void:
	_pouring = false
	_coffee_level = 0.0
	_coffee_poured = false
	_refresh_coffee_state()


func _toggle_pastry(kind: int) -> void:
	_selected_pastry = 0 if _selected_pastry == kind else kind
	_play("wood_tap", 0.05)
	_refresh_visuals()


func _toggle_paper() -> void:
	_selected_paper = not _selected_paper
	_play("wood_tap", 0.04)
	_refresh_visuals()


func _refresh_visuals() -> void:
	_refresh_coffee_state()
	var base_names := ["[1] Salteña carne", "[2] Salteña pollo", "[3] Llaucha queso"]
	for i in _pastry_btns.size():
		var active := _selected_pastry == (i + 1)
		_pastry_btns[i].text = ("> " + base_names[i]) if active else base_names[i]
		_pastry_btns[i].add_theme_color_override("font_color", UIKit.GOLD_BRIGHT if active else Color("f6ecd5"))
	_paper_btn.text = "[F] Quitar Queque" if _selected_paper else "[F] Servir Queque"
	_paper_state_lbl.text = "Queque servido OK" if _selected_paper else "En la campana"
	_paper_state_lbl.add_theme_color_override("font_color", UIKit.GREEN if _selected_paper else UIKit.MUTED)


func _refresh_coffee_state() -> void:
	_coffee_bar.value = _coffee_level
	if not _coffee_poured and not _pouring:
		_coffee_state_lbl.text = "Sin servir"
		_coffee_state_lbl.add_theme_color_override("font_color", UIKit.MUTED)
		UIKit.bar_styles(_coffee_bar, Color("c78846"))
	elif _pouring:
		_coffee_state_lbl.text = "Sirviendo... %d%%" % int(_coffee_level)
		_coffee_state_lbl.add_theme_color_override("font_color", UIKit.GOLD_BRIGHT if _coffee_level >= ZONE_MIN and _coffee_level <= ZONE_MAX else UIKit.INK)
		UIKit.bar_styles(_coffee_bar, UIKit.GREEN if _coffee_level >= ZONE_MIN and _coffee_level <= ZONE_MAX else Color("c78846"))
	elif _coffee_level >= ZONE_MIN and _coffee_level <= ZONE_MAX:
		_coffee_state_lbl.text = "¡En su punto!"
		_coffee_state_lbl.add_theme_color_override("font_color", UIKit.GREEN)
		UIKit.bar_styles(_coffee_bar, UIKit.GREEN)
	elif _coffee_level < ZONE_MIN:
		_coffee_state_lbl.text = "Algo tibio (%d%%)" % int(_coffee_level)
		_coffee_state_lbl.add_theme_color_override("font_color", UIKit.GOLD)
		UIKit.bar_styles(_coffee_bar, UIKit.GOLD)
	else:
		_coffee_state_lbl.text = "Rebalsado (%d%%)" % int(_coffee_level)
		_coffee_state_lbl.add_theme_color_override("font_color", UIKit.RED)
		UIKit.bar_styles(_coffee_bar, UIKit.RED)


## Evaluador determinístico del pedido actual (también útil para pruebas).
func evaluate_current() -> Dictionary:
	var o := _orders[_index]
	var want_coffee := bool(o.get("coffee", false))
	var want_pastry := int(o.get("pastry", 0))
	var want_paper := bool(o.get("paper", false))
	var coffee_green := _coffee_poured and _coffee_level >= ZONE_MIN and _coffee_level <= ZONE_MAX
	var coffee_ok := (not want_coffee and not _coffee_poured) or (want_coffee and coffee_green)
	var coffee_partial := not want_coffee or _coffee_poured
	var pastry_ok := _selected_pastry == want_pastry
	var paper_ok := _selected_paper == want_paper
	var exact := coffee_ok and pastry_ok and paper_ok
	var base_pay := int(o.get("base_pay", 6))
	var tip_pay := int(o.get("tip_pay", 3))
	var earned := (base_pay + tip_pay) if exact else (base_pay if (coffee_partial and pastry_ok and paper_ok) else maxi(3, base_pay - 3))
	return {"exact": exact, "earned": earned}


func _deliver(timed_out := false) -> void:
	if not _accepting_input:
		return
	_pouring = false
	var res := evaluate_current()
	if timed_out:
		res["exact"] = false
		res["earned"] = 3
	var exact := bool(res["exact"])
	var earned := int(res["earned"])
	_total_earned += earned
	if exact:
		_exact_count += 1
		_play("bell_counter")
	_play("coin")
	var current_order := _orders[_index]
	var finished_idx := _index
	customer_served.emit(finished_idx, earned, exact, current_order)
	if _index + 1 < _orders.size():
		_load_customer(_index + 1)
	else:
		_accepting_input = false
		set_process(false)
		hide()
		queue_finished.emit(_total_earned, _exact_count)


func _play(cue: String, jitter := 0.0) -> void:
	if is_instance_valid(_audio) and _audio.has_method("play"):
		_audio.play(cue, jitter)
