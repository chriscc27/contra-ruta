class_name FuseBox
extends StaticBody2D
## Caja de fusibles de un sector eléctrico de Pura Pura (Sábado).
## - Con alicate aislado (has_wire_cutters): E corta al instante y en silencio.
## - Sin alicate: forzarla tarda FORCE_TIME s (barra de progreso; se cancela si Samuel se
##   mueve) y zumba: el guardia más cercano viene a ver («?»).
## Al cortarla, el nivel apaga los reflectores y lámparas de su sector.
##
## Origen = centro del borde inferior (como Prop). Sprites: caja_fusibles / caja_fusibles_off.

signal cut

const FORCE_TIME := 3.0
const SPRITE_ON := "res://assets/sprites/props/purapura/caja_fusibles.png"
const SPRITE_OFF := "res://assets/sprites/props/purapura/caja_fusibles_off.png"

var sector := ""
var is_cut := false
## Progreso de forzado (0..1). Lo maneja SabadoBase.
var progress := 0.0
var forcing := false
var sprite: Sprite2D
var led: PointLight2D
var bar: ForceBar
var _blink := 0.0


func _ready() -> void:
	collision_layer = 1 | NightFX.OCCLUDER_LAYER
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(14, 8)
	shape.shape = rect
	shape.position = Vector2(0, -4)
	add_child(shape)
	sprite = Sprite2D.new()
	sprite.centered = false
	add_child(sprite)
	led = NightFX.make_point_light(18.0, Color("7dff8a"), 0.9)
	led.position = Vector2(0, -40)
	add_child(led)
	bar = ForceBar.new()
	bar.box = self
	bar.material = NightFX.unshaded()
	bar.z_index = 20
	add_child(bar)
	_refresh()


func _process(delta: float) -> void:
	_blink += delta
	bar.visible = forcing
	if forcing:
		bar.queue_redraw()
	elif not is_cut:
		led.energy = 0.7 + 0.3 * sin(_blink * 3.0)


## Corta la caja (el nivel apaga el sector). Devuelve false si ya estaba cortada.
func cut_power() -> bool:
	if is_cut:
		return false
	is_cut = true
	forcing = false
	progress = 1.0
	_refresh()
	cut.emit()
	return true


func _refresh() -> void:
	var tex := NightFX.load_texture(SPRITE_OFF if is_cut else SPRITE_ON)
	if tex == null and is_cut:
		tex = NightFX.load_texture(SPRITE_ON)
	sprite.texture = tex
	if tex:
		sprite.position = Vector2(-floorf(tex.get_width() / 2.0), -tex.get_height())
		sprite.modulate = Color(0.75, 0.7, 0.7) if is_cut and not NightFX.has_texture(SPRITE_OFF) else Color.WHITE
	led.enabled = not is_cut
	queue_redraw()


func _draw() -> void:
	if sprite.texture == null:
		# Respaldo: poste con caja metálica y luz verde/roja.
		draw_rect(Rect2(-2, -24, 4, 24), Color("3a3d42"))
		draw_rect(Rect2(-11, -52, 22, 28), Color("1c1e22"))
		draw_rect(Rect2(-10, -51, 20, 26), Color("5c646c") if not is_cut else Color("4a4f55"))
		draw_rect(Rect2(-10, -51, 20, 3), Color("7e8890"))
		draw_rect(Rect2(-6, -44, 12, 2), Color("e0c040"))
		draw_rect(Rect2(-6, -38, 12, 6), Color("2a2d32") if not is_cut else Color("17181b"))
		draw_rect(Rect2(-1, -46, 3, 3), Color("7dff8a") if not is_cut else Color("6a1f1a"))
		if is_cut:
			draw_line(Vector2(-8, -36), Vector2(8, -30), Color("d76a52"), 1.0)


## Barra de progreso del forzado (no se oscurece de noche).
class ForceBar extends Node2D:
	var box: FuseBox

	func _draw() -> void:
		draw_rect(Rect2(-17, -66, 34, 6), Color("10131c"))
		draw_rect(Rect2(-16, -65, 32 * box.progress, 4), Color("e0b85a"))
