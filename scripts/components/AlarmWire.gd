class_name AlarmWire
extends Node2D
## Cable de alarma tendido en el piso (Sábado). Invisible en la oscuridad: se revela cuando
## el haz de la linterna encendida lo alumbra o cuando Samuel está muy cerca.
## Pisarlo: +35 de sospecha, timbre corto y ruido que atrae guardias (lo resuelve el nivel).
## Se evita rodeándolo. Va como overlay de suelo; a y b en coordenadas del nivel.

signal tripped

const TRIP_SUSPICION := 35.0
const NEAR_REVEAL := 18.0

var a := Vector2.ZERO
var b := Vector2(64, 0)
## 0 = oculto, 1 = visible. El nivel fija `reveal_target` y aquí se suaviza.
var reveal := 0.0
var reveal_target := 0.0
var cooldown := 0.0
var trip_count := 0
var _flash := 0.0


func _ready() -> void:
	material = NightFX.unshaded()


func _process(delta: float) -> void:
	reveal = move_toward(reveal, reveal_target, delta * 4.0)
	cooldown = maxf(0.0, cooldown - delta)
	_flash = maxf(0.0, _flash - delta)
	queue_redraw()


## Distancia de un punto al cable.
func distance_to_point(p: Vector2) -> float:
	return p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b))


## true si el paso de `from` a `to` cruza (o pisa) el cable.
func crossed_by(from: Vector2, to: Vector2) -> bool:
	if cooldown > 0.0:
		return false
	if Geometry2D.segment_intersects_segment(from, to, a, b) != null:
		return true
	return distance_to_point(to) < 3.0


func trip() -> void:
	trip_count += 1
	cooldown = 2.5
	_flash = 1.2
	reveal = 1.0
	tripped.emit()


## Puntos de muestra a lo largo del cable (para ver si el haz lo alumbra).
func sample_points(step := 10.0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var n := maxi(1, int(a.distance_to(b) / step))
	for i in n + 1:
		pts.append(a.lerp(b, float(i) / n))
	return pts


func _draw() -> void:
	var vis := maxf(reveal, 1.0 if _flash > 0.0 else 0.0)
	if vis <= 0.01:
		return
	var hot := _flash > 0.0 and int(_flash * 10.0) % 2 == 0
	var wire := Color(0.95, 0.3, 0.25, vis) if hot else Color(0.86, 0.9, 0.95, 0.85 * vis)
	# Postecitos en los extremos y cable con brillo intermitente.
	for p in [a, b]:
		draw_rect(Rect2(p.x - 1, p.y - 7, 3, 7), Color(0.55, 0.58, 0.62, vis))
		draw_rect(Rect2(p.x - 1, p.y - 8, 3, 2), Color(0.95, 0.35, 0.3, vis))
	draw_line(a + Vector2(0, -3), b + Vector2(0, -3), Color(0, 0, 0, 0.35 * vis), 1.0)
	draw_line(a + Vector2(0, -4), b + Vector2(0, -4), wire, 1.0)
	var glint := fmod(Time.get_ticks_msec() / 900.0, 1.0)
	var g := a.lerp(b, glint) + Vector2(0, -4)
	draw_rect(Rect2(g.x - 1, g.y - 0.5, 3, 1), Color(1, 1, 1, 0.8 * vis))
