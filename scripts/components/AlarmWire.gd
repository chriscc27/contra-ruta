class_name AlarmWire
extends Node2D
## Chatarra ruidosa y calaminas oxidadas en el suelo de Pura Pura (Sábado).
## En la penumbra se confunde con el balasto y la tierra; la linterna encendida o estar pegado
## revela las planchas de calamina acanalada, latas aplastadas (Paceña), fierros y destellos.
## Pisarla: +35 de sospecha, estruendo metálico "clang" y ruido que alerta a guardias y perros.
## Se esquiva rodeándola con la linterna como guía.

signal tripped

const TRIP_SUSPICION := 35.0
const NEAR_REVEAL := 18.0

var a := Vector2.ZERO
var b := Vector2(64, 0)
## "auto", "pile_a", "pile_b", "strip_h", "strip_v"
var hazard_type := "auto"
var trigger_radius := 6.0

## 0 = oculto, 1 = visible. El nivel fija `reveal_target` y aquí se suaviza.
var reveal := 0.0
var reveal_target := 0.0
var cooldown := 0.0
var trip_count := 0
var _flash := 0.0
var _cached_tex: Texture2D = null


func _ready() -> void:
	material = NightFX.unshaded()


func _process(delta: float) -> void:
	reveal = move_toward(reveal, reveal_target, delta * 4.0)
	cooldown = maxf(0.0, cooldown - delta)
	_flash = maxf(0.0, _flash - delta)
	queue_redraw()


## Distancia de un punto al centro/eje de la chatarra.
func distance_to_point(p: Vector2) -> float:
	return p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b))


## true si el paso de `from` a `to` cruza o pisa la chatarra.
func crossed_by(from: Vector2, to: Vector2) -> bool:
	if cooldown > 0.0:
		return false
	if Geometry2D.segment_intersects_segment(from, to, a, b) != null:
		return true
	return distance_to_point(to) < trigger_radius


func trip() -> void:
	trip_count += 1
	cooldown = 2.5
	_flash = 1.2
	reveal = 1.0
	tripped.emit()


## Puntos de muestra a lo largo del cúmulo (para comprobar si el haz de la linterna lo alumbra).
func sample_points(step := 10.0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var dist := a.distance_to(b)
	var n := maxi(1, int(dist / step))
	for i in n + 1:
		pts.append(a.lerp(b, float(i) / n))
	# Si es un montículo compacto, también incluir puntos laterales para detección amplia
	if dist <= 24.0:
		var center := (a + b) * 0.5
		pts.append(center + Vector2(0, -8))
		pts.append(center + Vector2(0, 8))
		pts.append(center + Vector2(-8, 0))
		pts.append(center + Vector2(8, 0))
	return pts


func _get_texture() -> Texture2D:
	if _cached_tex != null:
		return _cached_tex
	var path := ""
	var t := hazard_type
	if t == "auto":
		var dist := a.distance_to(b)
		if dist <= 28.0:
			t = "pile_a" if int(a.x + a.y) % 2 == 0 else "pile_b"
		elif abs(b.x - a.x) >= abs(b.y - a.y):
			t = "strip_h"
		else:
			t = "strip_v"
	match t:
		"pile_a":
			path = "res://assets/sprites/props/purapura/chatarra_pile_a.png"
		"pile_b":
			path = "res://assets/sprites/props/purapura/chatarra_pile_b.png"
		"strip_h":
			path = "res://assets/sprites/props/purapura/chatarra_strip_h.png"
		"strip_v":
			path = "res://assets/sprites/props/purapura/chatarra_strip_v.png"
		_:
			path = "res://assets/sprites/props/purapura/chatarra_pile_a.png"
	_cached_tex = NightFX.load_texture(path)
	return _cached_tex


func _draw() -> void:
	var vis := maxf(reveal, 1.0 if _flash > 0.0 else 0.0)
	var center := (a + b) * 0.5
	var tex := _get_texture()

	var shake := Vector2.ZERO
	if _flash > 0.0:
		shake = Vector2(sin(_flash * 35.0) * 2.0, cos(_flash * 25.0) * 1.5)

	# 1. Dibujo de sprite de alta fidelidad pixel art
	if tex != null:
		var tw := float(tex.get_width())
		var th := float(tex.get_height())
		var draw_pos := center - Vector2(tw, th) * 0.5 + shake
		
		# Modulación de iluminación:
		# En penumbra nocturna total (vis <= 0.02): silueta muy sutil mimetizada con el balasto
		# Al alumbrar con linterna (vis -> 1.0): se revela brillante, con colores vivos de calamina y latas
		var mod_color: Color
		if vis <= 0.02:
			mod_color = Color(0.28, 0.32, 0.42, 0.16)
		else:
			var alpha := lerpf(0.16, 1.0, vis)
			var lum := lerpf(0.42, 1.0, vis)
			mod_color = Color(lum, lum, lum, alpha)
		
		var dist := a.distance_to(b)
		var max_dim := maxf(tw, th)
		if dist > max_dim * 1.2:
			var steps := maxi(2, int(dist / (max_dim * 0.75)))
			for i in steps:
				var p := a.lerp(b, float(i) / (steps - 1)) + shake
				var p_pos := p - Vector2(tw, th) * 0.5
				draw_texture(tex, p_pos, mod_color)
		else:
			draw_texture(tex, draw_pos, mod_color)
	else:
		_draw_fallback(vis, shake)

	# 2. Destellos metálicos especulares (glints) cuando la linterna alumbra
	if vis > 0.25:
		var ticks := Time.get_ticks_msec()
		var glint_alpha := (sin(ticks / 160.0) * 0.5 + 0.5) * vis
		var glint_col := Color(1.0, 0.98, 0.88, glint_alpha * 0.9)
		var glint_offsets: Array[Vector2] = [
			Vector2(-6, -4),
			Vector2(8, -2),
			Vector2(2, 3),
			Vector2(-10, 4),
		]
		for off: Vector2 in glint_offsets:
			var gp: Vector2 = center + off + shake
			draw_rect(Rect2(gp.x - 1, gp.y, 3, 1), glint_col)
			draw_rect(Rect2(gp.x, gp.y - 1, 1, 3), glint_col)

	# 3. Esquirlas de óxido y polvo al ser pisada
	if _flash > 0.0:
		for k in 6:
			var ang := k * (PI / 3.0) + _flash * 8.0
			var dist_spk := (1.2 - _flash) * 14.0
			var sp := center + Vector2(cos(ang), sin(ang)) * dist_spk
			var c_spk := Color("f59e42") if k % 2 == 0 else Color("ffd27d")
			c_spk.a = _flash
			draw_rect(Rect2(sp.x - 1, sp.y - 1, 2, 2), c_spk)


## Respaldo vectorial por si no carga la textura
func _draw_fallback(vis: float, shake: Vector2) -> void:
	if vis <= 0.01:
		return
	var len := a.distance_to(b)
	if len < 2.0:
		return
	var dir := (b - a).normalized()
	var perp := Vector2(-dir.y, dir.x)
	var col_base := Color("5a4332", 0.9 * vis)
	var col_mid := Color("7c624d", 0.9 * vis)
	var col_ridge := Color("b0937a", 0.95 * vis)
	var col_tin := Color("858c94", 0.9 * vis)

	draw_line(a + shake, b + shake, col_mid, 12.0)
	draw_line(a - perp * 3.0 + shake, b - perp * 3.0 + shake, col_base, 4.0)
	for i in int(len / 6.0):
		var p := a + dir * (i * 6.0) + shake
		draw_line(p - perp * 5.0, p + perp * 5.0, col_ridge, 1.5)
	draw_rect(Rect2(a.x - 3 + shake.x, a.y - 3 + shake.y, 6, 4), col_tin)
	draw_rect(Rect2(b.x - 3 + shake.x, b.y - 3 + shake.y, 6, 4), Color("c43232", vis))
