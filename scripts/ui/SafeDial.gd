class_name SafeDial
extends Control
## Minijuego de la bóveda (Sábado): 4 tambores numéricos (0-9) en una puerta de acero y latón.
## ← → elige tambor · ↑ ↓ gira · E abre · Esc sale.
## Al pasar por el dígito correcto suena un clic más GRAVE ("dial_thunk") y el panel tiembla
## apenas: se puede abrir "de oído". Si Samuel tiene la nota de la clave en la libreta, se
## muestra al costado. Emite `solved` (tras la animación de apertura) o `cancelled`.
##
## Uso: var dial := SafeDial.open(ui, GameManager.vault_code, audio)
##      dial.solved.connect(...) · dial.cancelled.connect(...)
## (SabadoBase.open_safe_dial() ya pausa el mundo y conecta todo.)

signal solved
signal cancelled

## Id de la nota de la libreta con la clave (GameManager.grant_vault_note()).
const NOTE_ID := &"clave_boveda"
const DRUMS := 4
const PANEL := Rect2(40, 28, 430, 296)
const WINDOW_SIZE := Vector2(60, 96)
const WINDOW_Y := 92.0
const STEEL := Color("4d555d")
const STEEL_LIGHT := Color("76808a")
const STEEL_DARK := Color("272c31")
const BRASS := Color("c09a48")
const BRASS_LIGHT := Color("ecd08a")
const BRASS_DARK := Color("6e5426")

var code: Array[int] = [0, 0, 0, 0]
var digits: Array[int] = [0, 0, 0, 0]
var selected := 0
var audio: Node
var is_open := false
var body: Control
var face: DialFace
var message: Label
var _strips: Array[Control] = []
var _labels: Array = []
var _locked := false


## Abre el minijuego sobre la UI del nivel. code: 4 dígitos (Array o Array[int]).
static func open(parent: Control, vault_code: Array, sfx: Node = null) -> SafeDial:
	var dial := SafeDial.new()
	dial.audio = sfx
	for i in DRUMS:
		dial.code[i] = int(vault_code[i]) if i < vault_code.size() else 0
	parent.add_child(dial)
	dial._build()
	return dial


func _build() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	# Arranca en una combinación que no es la correcta.
	for i in DRUMS:
		digits[i] = (code[i] + 3 + i * 2) % 10
	UIKit.rect(self, Vector2.ZERO, Vector2(640, 360), Color(0.02, 0.03, 0.05, 0.86))
	body = Control.new()
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.size = Vector2(640, 360)
	add_child(body)
	face = DialFace.new()
	face.dial = self
	face.size = Vector2(640, 360)
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(face)
	var plate := UIKit.label(body, "BÓVEDA  ·  INVERSIONES VALDIVIA", Vector2(PANEL.position.x + 70, PANEL.position.y + 15), Vector2(290, 20), 16, Color("2a1d0c"))
	plate.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for i in DRUMS:
		var win := Control.new()
		win.position = _window_pos(i)
		win.size = WINDOW_SIZE
		win.clip_contents = true
		win.mouse_filter = Control.MOUSE_FILTER_IGNORE
		body.add_child(win)
		var strip := Control.new()
		strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		strip.size = WINDOW_SIZE
		win.add_child(strip)
		var prev := UIKit.label(strip, "", Vector2(0, 4), Vector2(WINDOW_SIZE.x, 20), 16, Color(0.75, 0.72, 0.65, 0.45))
		var cur := UIKit.label(strip, "", Vector2(0, 28), Vector2(WINDOW_SIZE.x, 40), 32, Color("f4ead2"))
		var nxt := UIKit.label(strip, "", Vector2(0, 72), Vector2(WINDOW_SIZE.x, 20), 16, Color(0.75, 0.72, 0.65, 0.45))
		for l in [prev, cur, nxt]:
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		cur.add_theme_color_override("font_outline_color", Color("0c0e10"))
		cur.add_theme_constant_override("outline_size", 4)
		_strips.append(strip)
		_labels.append([prev, cur, nxt])
		_refresh_drum(i)
	message = UIKit.label(body, "", Vector2(PANEL.position.x + 20, WINDOW_Y + WINDOW_SIZE.y + 14), Vector2(PANEL.size.x - 40, 20), 16, UIKit.MUTED)
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# Nota de la libreta (si Samuel ya la tiene) o consejo para abrir de oído.
	var card_pos := Vector2(486, 64)
	UIKit.rect(self, card_pos + Vector2(3, 3), Vector2(132, 132), Color(0, 0, 0, 0.45))
	UIKit.rect(self, card_pos, Vector2(132, 132), Color("e9dfc4"))
	UIKit.rect(self, card_pos, Vector2(132, 4), Color("b4483a"))
	UIKit.label(self, "LIBRETA", Vector2(card_pos.x + 8, card_pos.y + 8), Vector2(116, 20), 16, Color("7a2e22"))
	if GameManager.has_note(NOTE_ID):
		UIKit.label(self, "Clave semanal:", Vector2(card_pos.x + 8, card_pos.y + 32), Vector2(116, 20), 16, Color("5a3b2a"))
		var digits_text := ""
		for i in DRUMS:
			digits_text += str(code[i]) + (" " if i < DRUMS - 1 else "")
		UIKit.label(self, digits_text, Vector2(card_pos.x + 8, card_pos.y + 54), Vector2(116, 40), 32, Color("2e2620"))
		var hint := UIKit.label(self, "(nota del despacho)", Vector2(card_pos.x + 8, card_pos.y + 100), Vector2(116, 20), 16, Color("8a7a62"))
		hint.clip_text = true
	else:
		var tip := UIKit.label(self, "Sin la nota... gira despacio y escucha el clic más grave.", Vector2(card_pos.x + 8, card_pos.y + 32), Vector2(116, 92), 16, Color("4a4036"))
		tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tip.set_deferred("size", Vector2(116, 92))
	UIKit.rect(self, Vector2(0, 334), Vector2(640, 26), Color(0.04, 0.06, 0.08, 0.9))
	UIKit.label(self, "Izq/Der: tambor   Arriba/Abajo: girar   E: abrir   Esc: salir", Vector2(10, 338), Vector2(620, 20), 16, UIKit.MUTED)


func _window_pos(i: int) -> Vector2:
	var cx := PANEL.position.x + PANEL.size.x / 2.0
	return Vector2(cx - 140.0 + i * 70.0 + 5.0, WINDOW_Y)


func _refresh_drum(i: int) -> void:
	var l: Array = _labels[i]
	l[0].text = str((digits[i] + 9) % 10)
	l[1].text = str(digits[i])
	l[2].text = str((digits[i] + 1) % 10)
	face.queue_redraw()


# --- API (también la usan los tests) ------------------------------------------

func select(i: int) -> void:
	selected = clampi(i, 0, DRUMS - 1)
	face.queue_redraw()


## Gira el tambor i un paso (+1 / -1). Suena clic; grave si cae en el dígito correcto.
func turn(i: int, dir: int) -> void:
	if _locked:
		return
	digits[i] = (digits[i] + dir + 10) % 10
	_refresh_drum(i)
	var strip := _strips[i]
	strip.position.y = -14.0 * dir
	strip.create_tween().tween_property(strip, "position:y", 0.0, 0.08)
	if digits[i] == code[i]:
		_play("dial_thunk")
		_tremble(1.0, 0.12)
	else:
		_play("dial_click", 0.06)
	message.text = ""


## Pone un dígito directo (tests / depuración).
func set_digit(i: int, value: int) -> void:
	digits[i] = posmod(value, 10)
	_refresh_drum(i)


func is_correct() -> bool:
	for i in DRUMS:
		if digits[i] != code[i]:
			return false
	return true


## E: intenta abrir. Devuelve true si la combinación calza (emite `solved` tras la animación).
func confirm() -> bool:
	if _locked:
		return false
	if not is_correct():
		_play("door_locked")
		_tremble(3.0, 0.3)
		message.text = "No calza. Los pernos no ceden."
		message.add_theme_color_override("font_color", UIKit.RED)
		return false
	_locked = true
	is_open = true
	message.text = "¡CLAC! Los pernos ceden..."
	message.add_theme_color_override("font_color", UIKit.GREEN)
	_play("vault_open")
	var tween := create_tween()
	tween.tween_property(face, "wheel_angle", PI * 1.5, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(face, "glow", 1.0, 0.25)
	tween.tween_property(self, "modulate:a", 0.0, 0.35)
	tween.tween_callback(func():
		solved.emit()
		queue_free())
	return true


func cancel() -> void:
	if _locked:
		return
	_locked = true
	cancelled.emit()
	queue_free()


func _play(cue: String, jitter := 0.0) -> void:
	if audio != null and audio.has_method("play"):
		audio.play(cue, jitter)


func _tremble(strength: float, seconds: float) -> void:
	var tween := body.create_tween()
	var steps := maxi(2, int(seconds / 0.03))
	for k in steps:
		tween.tween_property(body, "position", Vector2(randf_range(-strength, strength), randf_range(-strength * 0.5, strength * 0.5)).round(), 0.03)
	tween.tween_property(body, "position", Vector2.ZERO, 0.03)


func _input(event: InputEvent) -> void:
	if _locked or not is_visible_in_tree():
		return
	var handled := true
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE):
		cancel()
	elif event.is_action_pressed("interact"):
		confirm()
	elif event.is_action_pressed("move_left", true):
		select((selected + DRUMS - 1) % DRUMS)
		_play("dial_click", 0.2)
	elif event.is_action_pressed("move_right", true):
		select((selected + 1) % DRUMS)
		_play("dial_click", 0.2)
	elif event.is_action_pressed("move_up", true):
		turn(selected, 1)
	elif event.is_action_pressed("move_down", true):
		turn(selected, -1)
	else:
		handled = false
	if handled:
		get_viewport().set_input_as_handled()


## Puerta de acero con remaches, placa de latón, ventanillas de los tambores y volante.
class DialFace extends Control:
	var dial: SafeDial
	var wheel_angle := 0.0:
		set(v):
			wheel_angle = v
			queue_redraw()
	var glow := 0.0:
		set(v):
			glow = v
			queue_redraw()

	func _draw() -> void:
		var p := SafeDial.PANEL
		# Sombra y cuerpo de acero con bisel (luz arriba-izquierda).
		draw_rect(Rect2(p.position + Vector2(5, 6), p.size), Color(0, 0, 0, 0.5))
		draw_rect(p, SafeDial.STEEL_DARK)
		draw_rect(Rect2(p.position + Vector2(2, 2), p.size - Vector2(4, 4)), SafeDial.STEEL)
		draw_rect(Rect2(p.position + Vector2(2, 2), Vector2(p.size.x - 4, 3)), SafeDial.STEEL_LIGHT)
		draw_rect(Rect2(p.position + Vector2(2, 2), Vector2(3, p.size.y - 4)), SafeDial.STEEL_LIGHT)
		draw_rect(Rect2(p.position + Vector2(2, p.size.y - 5), Vector2(p.size.x - 4, 3)), SafeDial.STEEL_DARK)
		# Vetas de acero cepillado.
		for y in range(int(p.position.y) + 10, int(p.end.y) - 8, 6):
			draw_line(Vector2(p.position.x + 8, y), Vector2(p.end.x - 8, y), Color(1, 1, 1, 0.025), 1.0)
		# Marco interior y remaches.
		draw_rect(Rect2(p.position + Vector2(12, 12), p.size - Vector2(24, 24)), Color(0, 0, 0, 0.25), false, 2.0)
		var x := p.position.x + 20.0
		while x <= p.end.x - 18.0:
			_rivet(Vector2(x, p.position.y + 8))
			_rivet(Vector2(x, p.end.y - 9))
			x += 34.0
		var y2 := p.position.y + 40.0
		while y2 <= p.end.y - 30.0:
			_rivet(Vector2(p.position.x + 8, y2))
			_rivet(Vector2(p.end.x - 9, y2))
			y2 += 34.0
		# Placa de latón.
		var plate := Rect2(p.position.x + 66, p.position.y + 14, 298, 22)
		draw_rect(Rect2(plate.position + Vector2(1, 2), plate.size), Color(0, 0, 0, 0.4))
		draw_rect(plate, SafeDial.BRASS_DARK)
		draw_rect(Rect2(plate.position + Vector2(1, 1), plate.size - Vector2(2, 2)), SafeDial.BRASS)
		draw_rect(Rect2(plate.position + Vector2(1, 1), Vector2(plate.size.x - 2, 2)), SafeDial.BRASS_LIGHT)
		# Ventanillas de los tambores.
		for i in SafeDial.DRUMS:
			var wp := dial._window_pos(i)
			var r := Rect2(wp - Vector2(5, 5), SafeDial.WINDOW_SIZE + Vector2(10, 10))
			var sel := i == dial.selected and not dial.is_open
			draw_rect(r, SafeDial.BRASS_DARK)
			draw_rect(Rect2(r.position + Vector2(1, 1), r.size - Vector2(2, 2)), SafeDial.BRASS_LIGHT if sel else SafeDial.BRASS)
			draw_rect(Rect2(wp - Vector2(1, 1), SafeDial.WINDOW_SIZE + Vector2(2, 2)), Color("0b0d0f"))
			draw_rect(Rect2(wp, SafeDial.WINDOW_SIZE), Color("1a1e22"))
			# Cilindro: bandas de sombra arriba y abajo.
			draw_rect(Rect2(wp, Vector2(SafeDial.WINDOW_SIZE.x, 18)), Color(0, 0, 0, 0.35))
			draw_rect(Rect2(wp + Vector2(0, SafeDial.WINDOW_SIZE.y - 18), Vector2(SafeDial.WINDOW_SIZE.x, 18)), Color(0, 0, 0, 0.35))
			draw_rect(Rect2(wp + Vector2(0, 30), Vector2(SafeDial.WINDOW_SIZE.x, 1)), Color(1, 1, 1, 0.06))
			draw_rect(Rect2(wp + Vector2(0, 66), Vector2(SafeDial.WINDOW_SIZE.x, 1)), Color(1, 1, 1, 0.06))
			if sel:
				var cx := wp.x + SafeDial.WINDOW_SIZE.x / 2.0
				_triangle(Vector2(cx, wp.y - 13), 5, true)
				_triangle(Vector2(cx, wp.y + SafeDial.WINDOW_SIZE.y + 12), 5, false)
		# Volante de la bóveda.
		var c := Vector2(p.position.x + p.size.x / 2.0, p.end.y - 54.0)
		draw_circle(c + Vector2(2, 3), 36.0, Color(0, 0, 0, 0.4))
		draw_circle(c, 36.0, SafeDial.STEEL_DARK)
		draw_circle(c, 33.0, SafeDial.STEEL_LIGHT)
		draw_circle(c, 30.0, SafeDial.STEEL)
		for k in 3:
			var a := wheel_angle + TAU * k / 3.0
			var tip := c + Vector2.from_angle(a) * 42.0
			draw_line(c, tip, SafeDial.BRASS_DARK, 6.0)
			draw_line(c, tip, SafeDial.BRASS, 4.0)
			draw_circle(tip, 6.0, SafeDial.BRASS_DARK)
			draw_circle(tip, 5.0, SafeDial.BRASS)
			draw_circle(tip + Vector2(-1, -2), 2.0, SafeDial.BRASS_LIGHT)
		draw_circle(c, 9.0, SafeDial.BRASS_DARK)
		draw_circle(c, 7.0, SafeDial.BRASS)
		draw_circle(c + Vector2(-2, -2), 2.5, SafeDial.BRASS_LIGHT)
		if glow > 0.0:
			draw_rect(p, Color(1.0, 0.9, 0.6, 0.35 * glow))

	func _rivet(at: Vector2) -> void:
		draw_rect(Rect2(at - Vector2(2, 1), Vector2(4, 4)), Color(0, 0, 0, 0.35))
		draw_rect(Rect2(at - Vector2(2, 2), Vector2(4, 4)), SafeDial.STEEL_LIGHT)
		draw_rect(Rect2(at - Vector2(1, 1), Vector2(2, 2)), Color("a9b2ba"))

	func _triangle(at: Vector2, s: float, up: bool) -> void:
		var d := -1.0 if up else 1.0
		draw_colored_polygon(PackedVector2Array([at + Vector2(-s, -d * s * 0.5), at + Vector2(s, -d * s * 0.5), at + Vector2(0, d * s * 0.7)]), SafeDial.BRASS_LIGHT)
