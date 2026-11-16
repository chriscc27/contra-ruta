class_name DayTransition
extends Control
## Pantalla de transición entre días:
## 1) Modo calendario semanal (open): muestra el calendario LUNES → DOMINGO, tablero y dinero.
## 2) Modo tarjeta (show_day): pantalla negra con título, cuenta regresiva y ubicación.

signal finished
signal jump_stage_requested(stage_idx: int)

const CELL := Vector2(78, 64)

var day: int = -1
var _ready_to_close := false
var _closing := false
var _stamp: Label
var _elapsed := 0.0
var auto_close_after := 9.0

# Componentes del modo tarjeta (show_day)
var _bg: ColorRect
var _content: VBoxContainer
var _title_lbl: Label
var _countdown_lbl: Label
var _location_lbl: Label
var _hint_lbl: Label
var _can_skip := false
var _waiting := false
var _is_show_day_mode := false


static func open(parent: Control, new_day: int) -> DayTransition:
	var t := DayTransition.new()
	t.day = new_day
	parent.add_child(t)
	return t


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

	if day >= 0:
		_setup_calendar_ui()
	else:
		_setup_card_ui()


func _setup_calendar_ui() -> void:
	UIKit.rect(self, Vector2.ZERO, Vector2(640, 360), Color("12171d"))
	# Pared del cuarto con el aviso de remate clavado
	UIKit.rect(self, Vector2(0, 0), Vector2(640, 6), Color("2a2118"))
	UIKit.label(self, "SEMANA DEL REMATE", Vector2(32, 16), Vector2(300, 22), 16, UIKit.MUTED)
	var heading := UIKit.label(self, "DÍA %d · %s" % [day + 1, GameManager.DAY_NAMES[day]], Vector2(32, 34), Vector2(380, 40), 32, UIKit.GOLD)
	heading.modulate.a = 0.0
	var subtitle := UIKit.label(self, "«%s»" % GameManager.DAY_TITLES[day], Vector2(34, 70), Vector2(400, 22), 16, UIKit.INK)
	subtitle.modulate.a = 0.0
	var left := GameManager.days_left(day)
	var warn := UIKit.label(self, "FALTAN %d DÍAS PARA EL REMATE" % left if left != 1 else "FALTA 1 DÍA PARA EL REMATE", Vector2(330, 40), Vector2(290, 22), 16, UIKit.RED)
	warn.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	UIKit.label(self, "Domingo 07:00 · Inversiones Valdivia S.A.", Vector2(330, 60), Vector2(290, 22), 16, UIKit.MUTED).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	# Calendario
	var x0 := (640 - CELL.x * 7 - 6 * 6) / 2.0
	for i in 7:
		var at := Vector2(x0 + i * (CELL.x + 6), 100)
		var past := i < day
		var today := i == day
		var bg := Color("e9dfc4") if not past else Color("b9ae94")
		if i == GameManager.Day.DOMINGO:
			bg = Color("e6c2b4")
		UIKit.rect(self, at, CELL, bg)
		UIKit.rect(self, at, Vector2(CELL.x, 14), Color("b4483a") if i == GameManager.Day.DOMINGO else Color("5a4a34"))
		var name_label := UIKit.label(self, GameManager.DAY_NAMES[i].substr(0, 3), at + Vector2(0, -3), Vector2(CELL.x, 18), 16, Color("f4ead2"))
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var number := UIKit.label(self, str(i + 1), at + Vector2(0, 16), Vector2(CELL.x, 40), 32, Color("3a2e24") if not past else Color("7a6e5c"))
		number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if i == GameManager.Day.DOMINGO:
			var r := UIKit.label(self, "REMATE", at + Vector2(0, 44), Vector2(CELL.x, 18), 16, Color("9a2a20"))
			r.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if past:
			_cross(at)
		if today:
			var frame := Panel.new()
			frame.position = at - Vector2(3, 3)
			frame.size = CELL + Vector2(6, 6)
			var style := StyleBoxFlat.new()
			style.draw_center = false
			style.border_color = UIKit.GOLD_BRIGHT
			style.set_border_width_all(3)
			frame.add_theme_stylebox_override("panel", style)
			frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(frame)
			var pulse := frame.create_tween().set_loops()
			pulse.tween_property(frame, "modulate:a", 0.45, 0.6)
			pulse.tween_property(frame, "modulate:a", 1.0, 0.6)

	# Tablero del plan + dinero
	UIKit.rect(self, Vector2(32, 186), Vector2(576, 130), Color(0.07, 0.09, 0.12, 0.9))
	UIKit.label(self, "TABLERO DEL PLAN", Vector2(44, 190), Vector2(260, 20), 16, UIKit.GOLD)
	var y := 210
	for piece in GameManager.PLAN_PIECES:
		var done := GameManager.has_plan(piece["id"])
		var mark := UIKit.label(self, ("[x] " if done else "[ ] ") + piece["label"], Vector2(44, y), Vector2(420, 16), 16, UIKit.GREEN if done else UIKit.MUTED)
		mark.clip_text = true
		y += 15
	var coin := TextureRect.new()
	coin.texture = load("res://assets/sprites/items/monedas_bs.png")
	coin.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	coin.position = Vector2(478, 214)
	coin.size = Vector2(32, 32)
	coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	add_child(coin)
	UIKit.label(self, GameManager.format_money(GameManager.money_bs), Vector2(514, 214), Vector2(90, 40), 32, UIKit.GOLD_BRIGHT)
	UIKit.label(self, "ahorrados", Vector2(516, 248), Vector2(90, 20), 16, UIKit.MUTED)
	if GameManager.inventory.get("has_mm_template", false):
		var tpl := TextureRect.new()
		tpl.texture = load("res://assets/sprites/items/plantilla_milimetrada.png")
		tpl.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tpl.position = Vector2(478, 272)
		tpl.size = Vector2(32, 32)
		tpl.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		add_child(tpl)
		UIKit.label(self, "Plantilla milimetrada", Vector2(516, 280), Vector2(90, 20), 16, UIKit.INK)

	# Instrucción para continuar
	var prompt_text := "Pulsa E o Espacio para comenzar la jornada"
	if day == GameManager.Day.MARTES and "--dev-shortcuts" in OS.get_cmdline_user_args():
		prompt_text = "Pulsa E para San Pedro  ·  Pulsa 2 para ir directo a Obelisco"
	_stamp = UIKit.label(self, prompt_text, Vector2(32, 326), Vector2(576, 20), 16, UIKit.GOLD_BRIGHT)
	_stamp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stamp.modulate.a = 0.0

	var intro := create_tween()
	intro.tween_property(heading, "modulate:a", 1.0, 0.35)
	intro.parallel().tween_property(subtitle, "modulate:a", 1.0, 0.5)
	intro.tween_property(_stamp, "modulate:a", 1.0, 0.15)
	intro.tween_callback(func(): _ready_to_close = true)


func _cross(at: Vector2) -> void:
	var line := Line2D.new()
	line.width = 3
	line.default_color = Color(0.7, 0.18, 0.14, 0.85)
	line.points = PackedVector2Array([at + Vector2(8, 20), at + CELL - Vector2(8, 6)])
	add_child(line)
	var line2 := Line2D.new()
	line2.width = 3
	line2.default_color = Color(0.7, 0.18, 0.14, 0.85)
	line2.points = PackedVector2Array([at + Vector2(CELL.x - 8, 20), at + Vector2(8, CELL.y - 6)])
	add_child(line2)


func _setup_card_ui() -> void:
	_bg = ColorRect.new()
	_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg.color = Color(0.0, 0.0, 0.0, 0.0)
	_bg.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_bg)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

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
	_is_show_day_mode = true
	if _content == null:
		_setup_card_ui()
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
	_ready_to_close = true
	var hint_tween := create_tween()
	hint_tween.tween_property(_hint_lbl, "modulate:a", 1.0, 0.35)

	var elapsed := 0.0
	while _waiting and elapsed < 2.4 and is_inside_tree():
		await get_tree().process_frame
		elapsed += get_process_delta_time()

	_waiting = false
	var fade_out := create_tween()
	fade_out.tween_property(self, "modulate:a", 0.0, 0.4)
	await fade_out.finished
	finished.emit()
	queue_free()


func _process(delta: float) -> void:
	if _is_show_day_mode:
		return
	_elapsed += delta
	if _elapsed >= auto_close_after:
		close()


func _input(event: InputEvent) -> void:
	if day == GameManager.Day.MARTES and "--dev-shortcuts" in OS.get_cmdline_user_args() and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_2 or event.keycode == KEY_KP_2:
			get_viewport().set_input_as_handled()
			jump_stage_requested.emit(1)
			close()
			return
		if event.keycode == KEY_1 or event.keycode == KEY_KP_1:
			get_viewport().set_input_as_handled()
			jump_stage_requested.emit(0)
			close()
			return

	if _is_show_day_mode:
		if not _can_skip or not _waiting:
			return
		var clicked: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
		if event.is_action_pressed("interact") or event.is_action_pressed("action_secondary") or event.is_action_pressed("ui_accept") or clicked:
			get_viewport().set_input_as_handled()
			_waiting = false
		return

	if not _ready_to_close:
		return
	var clicked: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") or clicked:
		get_viewport().set_input_as_handled()
		close()


func close() -> void:
	if _closing:
		return
	_closing = true
	_waiting = false
	var fade := create_tween()
	fade.tween_property(self, "modulate:a", 0.0, 0.3)
	fade.tween_callback(func():
		finished.emit()
		queue_free())
