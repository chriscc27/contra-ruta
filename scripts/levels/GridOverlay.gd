@tool
extends Node2D
## Dibuja la cuadrícula de 32 px sobre el mapa (para alinear tiles y objetos).
## En el juego se muestra u oculta con F2.

@export var map_size_tiles := Vector2i(30, 18):
	set(value):
		map_size_tiles = value
		queue_redraw()
@export var tile_size := 32
@export var color := Color(1, 1, 1, 0.18)


func _draw() -> void:
	var size := map_size_tiles * tile_size
	for x in range(0, size.x + 1, tile_size):
		draw_line(Vector2(x, 0), Vector2(x, size.y), color)
	for y in range(0, size.y + 1, tile_size):
		draw_line(Vector2(0, y), Vector2(size.x, y), color)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F2:
		visible = not visible
