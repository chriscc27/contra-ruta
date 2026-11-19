class_name OrderBubble
extends Node2D
## Bocadillo visual flotante sobre la cabeza de los clientes en la tienda.
## Muestra la comanda con iconos en pixel art (salteña, llaucha, café, diario).

const BASE_TEX := preload("res://assets/sprites/ui/order_bubble_base.png")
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

var _base_sprite: Sprite2D
var _icon_sprites: Array[Sprite2D] = []
var _time := 0.0
var _initial_y := 0.0


func _ready() -> void:
	z_index = 20
	_initial_y = position.y
	_base_sprite = Sprite2D.new()
	_base_sprite.texture = BASE_TEX
	_base_sprite.centered = true
	add_child(_base_sprite)


func _process(delta: float) -> void:
	_time += delta
	# Flotación suave
	position.y = _initial_y + sin(_time * 4.0) * 2.0


## Configura los ítems que pide el cliente (hasta 2 en la burbuja).
func set_items(items: Array[String]) -> void:
	for s in _icon_sprites:
		s.queue_free()
	_icon_sprites.clear()

	var count := items.size()
	for i in range(mini(count, 2)):
		var item_id := items[i]
		if not ICONS.has(item_id):
			continue
		var spr := Sprite2D.new()
		spr.texture = ICONS[item_id]
		spr.centered = true
		if count == 1:
			spr.position = Vector2(0, -4)
		else:
			# Dos iconos lado a lado
			spr.position = Vector2(-11 + i * 22, -4)
		add_child(spr)
		_icon_sprites.append(spr)


func show_served_feedback() -> void:
	for s in _icon_sprites:
		s.visible = false
	var lbl := Label.new()
	lbl.text = "OK"
	lbl.add_theme_font_size_override("font_size", 14)
	lbl.add_theme_color_override("font_color", Color(0.15, 0.95, 0.25))
	lbl.position = Vector2(-6, -12)
	add_child(lbl)
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2(1.25, 1.25), 0.15)
	tw.tween_property(self, "modulate:a", 0.0, 0.4).set_delay(0.2)
	tw.tween_callback(queue_free)
