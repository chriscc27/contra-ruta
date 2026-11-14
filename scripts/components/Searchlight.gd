class_name Searchlight
extends Node2D
## Reflector giratorio de Pura Pura (Sábado). Barre el suelo con un haz cónico (~160 px)
## desde el pie de su torre. Si el haz alumbra a Samuel, el nivel sube la sospecha rápido.
## Pertenece a un SECTOR eléctrico: al cortar la caja de fusibles del sector, se apaga.
##
## Va como "overlay de suelo" (debajo de personajes); la torre es un prop aparte en el Mundo.

## Sector eléctrico (lo usa SabadoBase.set_sector_power).
var sector := ""
var reach := 160.0
## Medio ancho del haz (radianes).
var half_angle := 0.3
## Dirección central del barrido y amplitud a cada lado (radianes).
var center_angle := PI / 2.0
var sweep := 1.0
## Segundos de una ida y vuelta completa.
var period := 6.0
var powered := true
## true mientras alumbra a Samuel (lo pone el nivel): el haz se pinta rojo.
var alerted := false
var light: PointLight2D
## Posición del foco en lo alto de la torre (relativa al pie). ZERO = sin haz en el aire.
var head_offset := Vector2.ZERO
var _t := 0.0
var _angle := 0.0
var _shaft: Shaft


func _ready() -> void:
	material = NightFX.unshaded()
	_angle = center_angle
	light = NightFX.make_cone_light(reach * 1.05, half_angle + 0.06, Color("fff1c8"), 1.5)
	add_child(light)
	if head_offset != Vector2.ZERO:
		_shaft = Shaft.new()
		_shaft.light_owner = self
		_shaft.material = NightFX.additive()
		_shaft.z_index = 11
		add_child(_shaft)
	_update()


func _process(delta: float) -> void:
	if powered:
		_t += delta
		_angle = center_angle + sin(_t * TAU / period) * sweep
	_update()


## Dirección actual del haz.
func beam_direction() -> Vector2:
	return Vector2.from_angle(_angle)


## true si el haz encendido alumbra ese punto (con muros/props tapando).
func covers(point: Vector2) -> bool:
	if not powered or not is_inside_tree():
		return false
	var offset := point - global_position
	var min_dist := 20.0 if head_offset != Vector2.ZERO else 0.0
	var dist := offset.length()
	if dist < min_dist or dist > reach or absf(beam_direction().angle_to(offset)) > half_angle:
		return false
	var query := PhysicsRayQueryParameters2D.create(global_position, point - Vector2(0, 4), NightFX.OCCLUDER_LAYER)
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func set_powered(on: bool) -> void:
	powered = on
	alerted = alerted and on
	_update()


func _update() -> void:
	if light:
		light.enabled = powered
		light.rotation = _angle
		light.color = Color("fff1c8") if not alerted else Color("ffb4a0")
		if head_offset != Vector2.ZERO:
			light.position = beam_direction() * 16.0
		else:
			light.position = Vector2.ZERO
	if _shaft:
		_shaft.visible = powered
		_shaft.queue_redraw()
	queue_redraw()


func _draw() -> void:
	if not powered:
		# Foco muerto: puntito rojo apagado en el pie de la torre.
		draw_rect(Rect2(-1, -2, 2, 2), Color(0.5, 0.15, 0.12, 0.8))
		return
	var steps := 16
	var space := get_world_2d().direct_space_state
	var start_origin := beam_direction() * (14.0 if head_offset != Vector2.ZERO else 0.0)
	var pts := PackedVector2Array()
	pts.append(start_origin)

	for i in steps + 1:
		var frac := float(i) / steps
		var a := _angle - half_angle + half_angle * 2.0 * frac
		var dir := Vector2.from_angle(a)
		var r := reach
		var q := PhysicsRayQueryParameters2D.create(global_position + start_origin, global_position + start_origin + dir * reach, NightFX.OCCLUDER_LAYER)
		var hit := space.intersect_ray(q)
		if not hit.is_empty():
			r = (hit["position"] - (global_position + start_origin)).length()
		pts.append(start_origin + dir * r)

	var c := Color(1.0, 0.95, 0.72) if not alerted else Color(1.0, 0.32, 0.25)
	draw_colored_polygon(pts, Color(c.r, c.g, c.b, 0.13 if not alerted else 0.24))
	draw_polyline(pts, Color(c.r, c.g, c.b, 0.5), 1.0)
	# Mancha más intensa donde el haz toca el suelo.
	var center_dist := (pts[1 + floori(steps / 2.0)] - start_origin).length() * 0.78
	var tip := start_origin + Vector2.from_angle(_angle) * center_dist
	var spot := PackedVector2Array()
	for i in 20:
		var a := TAU * i / 20.0
		spot.append(tip + Vector2(cos(a) * 22.0, sin(a) * 14.0))
	draw_colored_polygon(spot, Color(c.r, c.g, c.b, 0.12))


## Haz en el aire: del foco (arriba de la torre) a la mancha en el suelo. Aditivo y tenue.
class Shaft extends Node2D:
	var light_owner: Searchlight

	func _draw() -> void:
		var s := light_owner
		if not s.powered:
			return
		var head := s.head_offset
		var dir := s.beam_direction()
		var side := dir.orthogonal()
		var reach_eff := s.reach * 0.82
		var w := reach_eff * tan(s.half_angle)
		var ground_center := dir * reach_eff
		var c := Color(1.0, 0.94, 0.72) if not s.alerted else Color(1.0, 0.45, 0.35)

		# Haz volumétrico continuo que desciende desde el foco de la torre hasta el suelo
		var outer := PackedVector2Array([
			head + side * 4.0,
			ground_center + side * w,
			ground_center - side * w,
			head - side * 4.0
		])
		draw_colored_polygon(outer, Color(c.r, c.g, c.b, 0.08 if not s.alerted else 0.16))

		var inner := PackedVector2Array([
			head + side * 2.0,
			ground_center + side * (w * 0.45),
			ground_center - side * (w * 0.45),
			head - side * 2.0
		])
		draw_colored_polygon(inner, Color(c.r, c.g, c.b, 0.07 if not s.alerted else 0.14))

		# Foco brillante en la copa de la torre
		draw_circle(head, 6.0, Color(1.0, 0.98, 0.85, 0.92))
		draw_circle(head, 11.0, Color(c.r, c.g, c.b, 0.35))