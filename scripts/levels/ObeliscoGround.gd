extends Node2D
## Dos calzadas, paseo central y accesos transversales del Obelisco.

const WIDTH := 1920
const HEIGHT := 736
const JUNCTIONS := [448, 1568]
const GARDENS := [Rect2(32, 456, 384, 40), Rect2(704, 456, 832, 40), Rect2(1680, 424, 224, 80)]

# Tramos peatonales separados por los dos corredores viales transversales (448..544 y 1568..1664)
const SIDEWALK_SPANS := [
	Vector2(0, 448),
	Vector2(544, 1568),
	Vector2(1664, WIDTH),
]


func _draw() -> void:
	# Losas grandes del paseo central y aceras (solo en los tramos peatonales, sin tapar las bocacalles)
	for span: Vector2 in SIDEWALK_SPANS:
		var w: float = span.y - span.x
		_paving(Rect2(span.x, 192, w, 64))
		_paving(Rect2(span.x, 384, w, 128))
		_paving(Rect2(span.x, 608, w, 128))

	# Bordillos verticales y sombras de las bocacalles transversales
	for x: int in JUNCTIONS:
		# Lado izquierdo del cruce (x)
		for y_span: Vector2 in [Vector2(0, 256), Vector2(352, 160), Vector2(608, 128)]:
			draw_rect(Rect2(x - 2, y_span.x, 2, y_span.y), Color("b6b6a8"))
			draw_rect(Rect2(x, y_span.x, 1, y_span.y), Color("333a3a"))
		# Lado derecho del cruce (x + 96)
		var rx: int = x + 96
		for y_span: Vector2 in [Vector2(0, 256), Vector2(352, 160), Vector2(608, 128)]:
			draw_rect(Rect2(rx, y_span.x, 2, y_span.y), Color("b6b6a8"))
			draw_rect(Rect2(rx - 1, y_span.x, 1, y_span.y), Color("333a3a"))

		# Franjas peatonales blancas pintadas directamente sobre el asfalto texturado
		for y in [212, 392, 624]:
			for stripe in range(y, y + 28, 7):
				draw_rect(Rect2(x + 8, stripe, 80, 3), Color("c8c5b6"))

	# Bordillos horizontales del separador y aceras. Los vanos quedan abiertos en las esquinas.
	for span in SIDEWALK_SPANS:
		for y in [254, 384, 510, 608]:
			draw_rect(Rect2(span.x, y, span.y - span.x, 2), Color("b6b6a8"))
			draw_rect(Rect2(span.x, y + 2, span.y - span.x, 1), Color("555b54"))

	var rng := RandomNumberGenerator.new()
	rng.seed = 1086
	for garden in GARDENS:
		draw_rect(garden.grow(3), Color("547866"))
		draw_rect(garden.grow(1), Color("9da991"))
		draw_rect(garden, Color("6d8455"))
		for i in int(garden.get_area() / 35):
			var at := Vector2(rng.randi_range(int(garden.position.x), int(garden.end.x) - 2),
				rng.randi_range(int(garden.position.y), int(garden.end.y) - 2))
			draw_rect(Rect2(at, Vector2(2, 1)), Color("879561") if i % 3 == 0 else Color("5b754f"))


func _paving(area: Rect2) -> void:
	draw_rect(area, Color("a5a69b"))
	for y in range(int(area.position.y), int(area.end.y), 16):
		draw_line(Vector2(area.position.x, y), Vector2(area.end.x, y), Color("898e85"))
		for x in range(int(area.position.x), int(area.end.x), 32):
			draw_line(Vector2(x, y), Vector2(x, minf(y + 16, area.end.y)), Color("898e85"))
	for y in [area.position.y + 4, area.end.y - 7]:
		draw_rect(Rect2(area.position.x, y, area.size.x, 3), Color("9a7968"))
