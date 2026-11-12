class_name DayTransition
extends Control
## Pantalla entre días: calendario LUNES → DOMINGO con el día actual marcado,
## "FALTAN X DÍAS PARA EL REMATE", dinero acumulado y tablero del plan.
## Se cierra con E / Z / Enter / clic (o tras unos segundos) y emite finished.

signal finished

const CELL := Vector2(78, 64)

var day: int = 0
var _ready_to_close := false
var _closing := false
var _stamp: Label
var _elapsed := 0.0
var auto_close_after := 9.0


static func open(parent: Control, new_day: int) -> DayTransition:
	var t := DayTransition.new()
	t.day = new_day
	parent.add_child(t)
	return t


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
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
	UIKit.label(self, "%d Bs." % GameManager.money_bs, Vector2(514, 214), Vector2(90, 40), 32, UIKit.GOLD_BRIGHT)
	UIKit.label(self, "ahorrados", Vector2(516, 248), Vector2(90, 20), 16, UIKit.MUTED)
	if GameManager.inventory.get("has_mm_template", false):
		var tpl := TextureRect.new()
		tpl.texture = load("res://assets/sprites/items/plantilla_milimetrada.png")
		tpl.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tpl.position = Vector2(560, 268)
		tpl.size = Vector2(32, 32)
		add_child(tpl)
		UIKit.label(self, "plantilla", Vector2(484, 276), Vector2(76, 20), 16, UIKit.MUTED).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var hint := UIKit.label(self, "E / Z · continuar", Vector2(400, 330), Vector2(220, 20), 16, UIKit.MUTED)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	# Sello del día con un golpe
	_stamp = UIKit.label(self, "HOY", Vector2(x0 + day * (CELL.x + 6), 150), Vector2(CELL.x, 20), 16, Color("b4483a"))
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


func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= auto_close_after:
		close()


func _input(event: InputEvent) -> void:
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
	var fade := create_tween()
	fade.tween_property(self, "modulate:a", 0.0, 0.3)
	fade.tween_callback(func():
		finished.emit()
		queue_free())
