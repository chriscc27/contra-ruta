@tool
class_name SpeechBubble
extends Node2D
## Globo de diálogo estilo cómic en pixel art.
## El origen (0, 0) es la punta de la cola: colócalo justo encima de la cabeza de quien habla.

const TAIL_H := 4

@export var text := "67!":
	set(value):
		text = value
		_layout()
@export var font_size := 16:
	set(value):
		font_size = value
		_layout()
@export var padding := Vector2i(5, 1)
@export var fill_color := Color("f6f2e8")
@export var outline_color := Color("10131c")
@export var text_color := Color("10131c")

var _label: Label


func _ready() -> void:
	z_index = 30
	z_as_relative = false
	_layout()


func _ensure_label() -> void:
	if _label:
		return
	_label = Label.new()
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_label, false, Node.INTERNAL_MODE_FRONT)


func _layout() -> void:
	if not is_inside_tree():
		return
	_ensure_label()
	_label.text = text
	_label.add_theme_color_override("font_color", text_color)
	_label.add_theme_font_size_override("font_size", font_size)
	var box := _box()
	_label.position = Vector2(box.position + padding)
	_label.size = Vector2(box.size - padding * 2)
	queue_redraw()


func _box() -> Rect2i:
	var size := Vector2i(_label.get_minimum_size().ceil()) + padding * 2
	size.x = maxi(size.x, 12)
	# Ancho par para que el globo quede centrado sobre el píxel.
	size.x += size.x % 2
	return Rect2i(Vector2i(-size.x / 2, -TAIL_H - size.y), size)


func _draw() -> void:
	if not _label:
		return
	var b := _box()
	var x := b.position.x
	var y := b.position.y
	var w := b.size.x
	var h := b.size.y
	# Cuerpo con esquinas redondeadas: contorno y relleno en dos rectángulos cruzados.
	draw_rect(Rect2(x + 1, y, w - 2, h), outline_color)
	draw_rect(Rect2(x, y + 1, w, h - 2), outline_color)
	draw_rect(Rect2(x + 2, y + 1, w - 4, h - 2), fill_color)
	draw_rect(Rect2(x + 1, y + 2, w - 2, h - 4), fill_color)
	# Cola en diagonal hacia abajo; la primera fila abre el contorno inferior del globo.
	for i in TAIL_H + 1:
		var row := -TAIL_H - 1 + i
		var left := -2 + i
		var right := 1
		if left <= right:
			draw_rect(Rect2(left, row, right - left + 1, 1), fill_color)
			draw_rect(Rect2(left - 1, row, 1, 1), outline_color)
			draw_rect(Rect2(right + 1, row, 1, 1), outline_color)
		else:
			draw_rect(Rect2(right, row, 2, 1), outline_color)
