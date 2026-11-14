extends Node2D
## G. Gonzales entre dos cruces y la primera mitad de Plaza Sucre.
## Coordenadas compartidas con la distribución de MartesSanPedro.

const WIDTH := 1696
const HEIGHT := 640
const GARDENS := [
	Rect2(416, 480, 224, 96), Rect2(704, 480, 256, 96), Rect2(1024, 480, 256, 96),
	Rect2(1440, 480, 224, 96),
]

# Tramos de acera interrumpidos por las dos calles transversales (Nicolás Acosta en 256..352 y Colombia en 1312..1408)
const SIDEWALK_SPANS := [
	Vector2(0, 256),
	Vector2(352, 960),
	Vector2(1408, 288),
]


func _draw() -> void:
	# Losas grandes y juntas de la acera de G. Gonzales (solo en los tramos peatonales, respetando las bocacalles)
	for span in SIDEWALK_SPANS:
		_paving(Rect2(span.x, 192, span.y, 64))
		_paving(Rect2(span.x, 384, span.y, 64))
		_paving(Rect2(span.x, 448, span.y, HEIGHT - 448))

	# Bordillos verticales de las bocacalles, con sombra hacia la calzada
	for x in [254, 1310]:
		draw_rect(Rect2(x, 0, 2, 256), Color("b4b3a7"))
		draw_rect(Rect2(x + 2, 0, 1, 256), Color("333a3a"))
		draw_rect(Rect2(x, 352, 2, HEIGHT - 352), Color("b4b3a7"))
		draw_rect(Rect2(x + 2, 352, 1, HEIGHT - 352), Color("333a3a"))
	for x in [352, 1408]:
		draw_rect(Rect2(x, 0, 2, 256), Color("b4b3a7"))
		draw_rect(Rect2(x - 1, 0, 1, 256), Color("333a3a"))
		draw_rect(Rect2(x, 352, 2, HEIGHT - 352), Color("b4b3a7"))
		draw_rect(Rect2(x - 1, 352, 1, HEIGHT - 352), Color("333a3a"))

	# Bordillos horizontales a lo largo de G. Gonzales
	for edge in [Rect2(0, 254, 256, 2), Rect2(352, 254, 960, 2), Rect2(1408, 254, 288, 2)]:
		draw_rect(edge, Color("b4b3a7"))
	for edge in [Rect2(0, 352, 256, 2), Rect2(352, 352, 960, 2), Rect2(1408, 352, 288, 2)]:
		draw_rect(edge, Color("b4b3a7"))

	# Pasos a nivel de las aceras sobre el asfalto de las calles verticales (franjas blancas cebra)
	for x in [264, 1320]:
		for y in range(208, 240, 8):
			draw_rect(Rect2(x, y, 80, 4), Color("bdbdb1"))
		for y in range(368, 400, 8):
			draw_rect(Rect2(x, y, 80, 4), Color("bdbdb1"))

	# Parterres con césped de textura contenida y borde de piedra.
	var rng := RandomNumberGenerator.new()
	rng.seed = 1404
	for garden in GARDENS:
		draw_rect(garden.grow(3), Color("777c69"))
		draw_rect(garden.grow(1), Color("bbb5a0"))
		draw_rect(garden, Color("667953"))
		for i in int(garden.get_area() / 28):
			var point := Vector2(rng.randi_range(int(garden.position.x), int(garden.end.x) - 3),
				rng.randi_range(int(garden.position.y), int(garden.end.y) - 2))
			draw_rect(Rect2(point, Vector2(2, 1)), Color("7c895e") if i % 3 == 0 else Color("586e4b"))


func _paving(area: Rect2) -> void:
	draw_rect(area, Color("a4a59a"))
	for y in range(int(area.position.y), int(area.end.y), 16):
		draw_line(Vector2(area.position.x, y), Vector2(area.end.x, y), Color("868b83"))
		var offset := 16 if (y / 16) % 2 == 0 else 0
		for x in range(int(area.position.x) + offset, int(area.end.x), 32):
			draw_line(Vector2(x, y), Vector2(x, minf(y + 16, area.end.y)), Color("868b83"))
	for y in [area.position.y + 2, area.end.y - 5]:
		draw_rect(Rect2(area.position.x, y, area.size.x, 3), Color("976f5c"))
		for x in range(int(area.position.x), int(area.end.x), 12):
			draw_rect(Rect2(x, y, 1, 3), Color("bbad95"))
