class_name VoceoWave
extends Node2D
## Anillo sonoro del voceo de la 131: se expande hasta RADIUS en 0.5 s y se desvanece.
## Se crea con VoceoWave.emit_at(parent, position).

const RADIUS := 150.0
const GROW_TIME := 0.5
const FADE_TIME := 0.35

var _t := 0.0


static func emit_at(parent: Node, at: Vector2) -> VoceoWave:
	var wave := VoceoWave.new()
	wave.position = at
	wave.z_index = -1
	parent.add_child(wave)
	return wave


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()
	if _t >= GROW_TIME + FADE_TIME:
		queue_free()


func current_radius() -> float:
	return RADIUS * clampf(_t / GROW_TIME, 0.0, 1.0)


func _draw() -> void:
	var r := current_radius()
	var alpha := 1.0 if _t < GROW_TIME else 1.0 - (_t - GROW_TIME) / FADE_TIME
	# Anillo pixel art achatado (perspectiva 3/4): dos trazos concéntricos.
	_ring(r, Color(1.0, 0.86, 0.5, 0.75 * alpha), 2.0)
	if r > 18.0:
		_ring(r - 10.0, Color(1.0, 0.94, 0.75, 0.35 * alpha), 1.0)


func _ring(r: float, color: Color, width: float) -> void:
	var pts := PackedVector2Array()
	var steps := 40
	for i in steps + 1:
		var a := TAU * i / steps
		pts.append(Vector2(roundf(cos(a) * r), roundf(sin(a) * r * 0.55)))
	draw_polyline(pts, color, width)
