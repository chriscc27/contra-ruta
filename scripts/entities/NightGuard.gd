class_name NightGuard
extends StreetNPC
## Guardia privado de Inversiones Valdivia (Sábado, Pura Pura). Sin armas: linterna y radio.
##
## Patrulla por puntos (con rutas por la rejilla del nivel: no atraviesa muros), cono de
## visión con su propia linterna y alertas escalonadas visibles:
##   AMARILLO  PATROL / RETURN       → ronda normal.
##   NARANJA   NOTICE «?»            → te entrevió: se detiene y te mira (aviso justo).
##             INVESTIGATE / LOOK_AROUND «?» → camina al origen de un ruido o a tu última
##             posición, mira alrededor y vuelve a su ruta.
##   ROJO      ALERT «!»             → te está viendo: la sospecha sube rápido y te sigue.
##             Si te pierde, pasa a NARANJA y busca tu última posición.
##
## El nivel (SabadoBase) decide si te ve (alcance efectivo según linterna/luz) y llama a
## update_sight() cada frame; el guardia devuelve cuánta sospecha por segundo genera.

signal alert_changed(level: int)

enum State { PATROL, NOTICE, ALERT, INVESTIGATE, LOOK_AROUND, RETURN }

const SHEET := "res://assets/sprites/characters/guardia_privado_32x48.png"
const FALLBACK_SHEET := "res://assets/sprites/characters/cobrador_32x48.png"
## Sospecha por segundo mientras te entrevé (NARANJA) y mientras te ve (ROJO).
const NOTICE_RATE := 9.0
const ALERT_RATE := 34.0
## Si te alcanza estando en ROJO, te retiene.
const GRAB_DISTANCE := 18.0
const COLORS := [Color(0.98, 0.84, 0.42), Color(1.0, 0.58, 0.2), Color(0.95, 0.24, 0.2)]

## Nivel dueño (SabadoBase). Lo asigna add_guard().
var level: Node
## Alcance de su linterna/cono y medio ángulo de visión (radianes).
var view_reach := 140.0
var view_half_angle := 0.55
var patrol_speed := 34.0
var investigate_speed := 50.0
var chase_speed := 66.0
## Segundos de «?» antes de pasar a «!» si te sigue viendo.
var notice_time := 0.8
var state: State = State.PATROL
var waypoints: Array[Vector2] = []
var waits: Array[float] = [3.0]
## Dirección a la que mira en cada parada (Vector2.ZERO = la de llegada).
var looks: Array[Vector2] = []
var waypoint_index := 0
var path: PackedVector2Array = PackedVector2Array()
var path_index := 0
var wait_left := 0.0
var interest := Vector2.ZERO
var look_left := 0.0
var notice_left := 0.0
var lost_left := 0.0
var last_seen := Vector2.ZERO
var sees_player := false
## Alcance efectivo con el que el nivel lo está evaluando (se dibuja como zona fuerte).
var detect_range := 65.0
var light: PointLight2D
var rim_light: PointLight2D
var icon: Label
var guard_cone: GuardCone
var _base_look := Vector2.DOWN
var _sweep_t := 0.0
var _repath_t := 0.0
var _alert_level := 0


func _ready() -> void:
	var sheet := NightFX.load_texture(SHEET)
	texture_path = "" if sheet != null else FALLBACK_SHEET
	super._ready()
	if sheet != null:
		sprite.texture = sheet
		sprite.hframes = COLUMNS
		sprite.vframes = 8
		is_animated = true
	else:
		# Respaldo: cobrador de Valdivia con uniforme más oscuro.
		sprite.modulate = Color(0.62, 0.64, 0.74)
	walk_speed = patrol_speed
	stop_rows.assign([-1])
	guard_cone = GuardCone.new()
	guard_cone.reach = view_reach
	guard_cone.half_angle = view_half_angle
	guard_cone.show_behind_parent = true
	guard_cone.material = NightFX.unshaded()
	cone = guard_cone
	add_child(guard_cone)
	light = NightFX.make_cone_light(view_reach * 1.05, view_half_angle + 0.08, Color("ffe7b0"), 1.15)
	light.position = Vector2(0, -6)
	add_child(light)
	rim_light = NightFX.make_point_light(30.0, Color("c8d4ff"), 0.45)
	rim_light.position = Vector2(0, -20)
	add_child(rim_light)
	icon = Label.new()
	icon.position = Vector2(-8, -72)
	icon.size = Vector2(16, 16)
	icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	icon.add_theme_font_size_override("font_size", 32)
	icon.add_theme_color_override("font_outline_color", Color("10131c"))
	icon.add_theme_constant_override("outline_size", 6)
	icon.material = NightFX.unshaded()
	icon.z_index = 20
	icon.hide()
	add_child(icon)
	bubble.material = NightFX.unshaded()
	bubble.z_index = 20
	indicator.material = NightFX.unshaded()
	if not waypoints.is_empty():
		position = waypoints[0]
		_arrive_at_waypoint()


# --- API ----------------------------------------------------------------------

## Ruta de patrulla (coordenadas del Mundo). Un solo punto = guardia fijo que barre.
func set_route(points: Array[Vector2], stop_waits: Array[float], stop_looks: Array[Vector2] = []) -> void:
	waypoints = points
	waits = stop_waits if not stop_waits.is_empty() else ([3.0] as Array[float])
	looks = stop_looks
	waypoint_index = 0
	state = State.PATROL
	if is_inside_tree() and not waypoints.is_empty():
		position = waypoints[0]
		_arrive_at_waypoint()


## 0 = amarillo (patrulla), 1 = naranja («?»), 2 = rojo («!»).
func alert_level() -> int:
	match state:
		State.ALERT:
			return 2
		State.NOTICE, State.INVESTIGATE, State.LOOK_AROUND:
			return 1
	return 0


## Oye un ruido (señuelo, carrera, zumbido, ladrido). Va a investigar si no te persigue ya.
func hear(point: Vector2, seconds := 3.0) -> void:
	if state == State.ALERT or state == State.NOTICE:
		return
	investigate(point, maxf(2.5, seconds))


## Va a mirar un punto (NARANJA) y luego vuelve a su ruta.
func investigate(point: Vector2, look_seconds := 3.0) -> void:
	interest = point
	look_left = look_seconds
	state = State.INVESTIGATE
	_set_path_to(point)
	_refresh_alert()


## El nivel le dice si te ve este frame. Devuelve la sospecha por segundo que genera.
func update_sight(sees: bool, target: Vector2, delta: float) -> float:
	sees_player = sees
	if sees:
		last_seen = target
	match state:
		State.PATROL, State.RETURN, State.INVESTIGATE, State.LOOK_AROUND:
			if sees:
				state = State.NOTICE
				notice_left = notice_time
				look_at_point(target)
				_refresh_alert()
				return NOTICE_RATE
		State.NOTICE:
			if sees:
				look_at_point(target)
				notice_left -= delta
				if notice_left <= 0.0:
					state = State.ALERT
					lost_left = 0.5
					_repath_t = 0.0
					_refresh_alert()
					return ALERT_RATE
				return NOTICE_RATE
			investigate(last_seen, 3.0)
		State.ALERT:
			if sees:
				lost_left = 0.5
				if position.distance_to(target) < GRAB_DISTANCE:
					return 1000.0
				return ALERT_RATE
			lost_left -= delta
			if lost_left <= 0.0:
				investigate(last_seen, 4.0)
	return 0.0


func say(text: String, seconds := 2.2) -> void:
	super.say(text, seconds)
	_place_icon()


func _place_icon() -> void:
	icon.position = Vector2(-8.0, -96.0 if bubble.visible else -72.0)


## Vuelve a la ronda sin alertas (p. ej. tras un diálogo o al reintentar).
func calm_down() -> void:
	state = State.RETURN
	_set_path_to(_current_waypoint())
	_refresh_alert()


# --- Bucle --------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if _bubble_time > 0.0:
		_bubble_time -= delta
		if _bubble_time <= 0.0:
			bubble.hide()
	# El «?»/«!» sube cuando hay globo de diálogo para no taparlo.
	_place_icon()
	_sweep_t += delta
	match state:
		State.PATROL:
			_tick_patrol(delta)
		State.NOTICE:
			set_moving(false)
		State.ALERT:
			_repath_t -= delta
			if _repath_t <= 0.0:
				_repath_t = 0.3
				_set_path_to(last_seen)
			if position.distance_to(last_seen) > 10.0:
				_follow_path(delta, chase_speed)
			else:
				set_moving(false)
		State.INVESTIGATE:
			if _follow_path(delta, investigate_speed):
				state = State.LOOK_AROUND
				_base_look = look_direction
				_sweep_t = 0.0
		State.LOOK_AROUND:
			set_moving(false)
			look_left -= delta
			# Gira la linterna alrededor buscando.
			_set_look(_base_look.rotated(sin(_sweep_t * 1.7) * 1.6))
			if look_left <= 0.0:
				calm_down()
		State.RETURN:
			if _follow_path(delta, patrol_speed):
				state = State.PATROL
				_arrive_at_waypoint()
				_refresh_alert()
	_update_visuals()


func _tick_patrol(delta: float) -> void:
	if waypoints.is_empty():
		set_moving(false)
		return
	if wait_left > 0.0:
		wait_left -= delta
		set_moving(false)
		_set_look(_base_look.rotated(sin(_sweep_t * 1.3) * 0.7))
		if wait_left <= 0.0:
			if waypoints.size() > 1:
				waypoint_index = (waypoint_index + 1) % waypoints.size()
				_set_path_to(waypoints[waypoint_index])
			else:
				wait_left = 2.0
		return
	if _follow_path(delta, patrol_speed):
		_arrive_at_waypoint()


func _arrive_at_waypoint() -> void:
	var wait: float = waits[mini(waypoint_index, waits.size() - 1)]
	var look: Vector2 = looks[waypoint_index] if waypoint_index < looks.size() else Vector2.ZERO
	if look != Vector2.ZERO:
		_base_look = look.normalized()
		_set_look(_base_look)
	else:
		_base_look = look_direction
	_sweep_t = 0.0
	if wait > 0.0 or waypoints.size() <= 1:
		wait_left = maxf(wait, 0.01)
	else:
		waypoint_index = (waypoint_index + 1) % waypoints.size()
		_set_path_to(waypoints[waypoint_index])


func _current_waypoint() -> Vector2:
	if waypoints.is_empty():
		return position
	return waypoints[waypoint_index]


func _set_path_to(point: Vector2) -> void:
	if level != null and level.has_method("find_path"):
		path = level.find_path(position, point)
	else:
		path = PackedVector2Array([point])
	if path.is_empty():
		path = PackedVector2Array([point])
	path_index = 0


## Avanza por el camino. Devuelve true al llegar al final.
func _follow_path(delta: float, speed: float) -> bool:
	if path_index >= path.size():
		set_moving(false)
		return true
	var step := speed * delta
	while step > 0.0 and path_index < path.size():
		var to := path[path_index] - position
		var dist := to.length()
		if dist <= step:
			position = path[path_index]
			step -= dist
			path_index += 1
		else:
			position += to / dist * step
			step = 0.0
			_set_look(to)
	set_moving(path_index < path.size())
	return path_index >= path.size()


func _set_look(v: Vector2) -> void:
	if v == Vector2.ZERO:
		return
	_face_vector(v)


func _refresh_alert() -> void:
	var lvl := alert_level()
	if lvl == _alert_level:
		return
	_alert_level = lvl
	if lvl == 0:
		icon.hide()
	else:
		icon.text = "!" if lvl == 2 else "?"
		icon.add_theme_color_override("font_color", COLORS[lvl])
		icon.show()
		icon.scale = Vector2(1.6, 1.6)
		icon.pivot_offset = Vector2(8, 16)
		var t := icon.create_tween()
		t.tween_property(icon, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	alert_changed.emit(lvl)


func _update_visuals() -> void:
	guard_cone.reach = view_reach
	guard_cone.half_angle = view_half_angle
	guard_cone.detect_range = minf(detect_range, view_reach)
	guard_cone.level_color = COLORS[alert_level()]
	guard_cone.strong = alert_level() == 2
	guard_cone.direction = look_direction
	guard_cone.queue_redraw()
	light.rotation = look_direction.angle()
	light.color = Color("ffe7b0") if alert_level() < 2 else Color("ffc0a8")


func _update_cone() -> void:
	pass


## Cono del guardia: haz exterior tenue (su linterna) y zona fuerte hasta el alcance con el
## que te detecta ahora mismo. Se recorta contra muros para no "atravesar" paredes.
class GuardCone extends VisionCone:
	var detect_range := 65.0
	var level_color := Color(0.98, 0.84, 0.42)
	var strong := false

	func _draw() -> void:
		var space := get_world_2d().direct_space_state
		if space == null:
			return
		var steps := 18
		var outer_pts: Array[Vector2] = []
		var inner_pts: Array[Vector2] = []
		var exclude: Array[RID] = []
		if get_parent() is CollisionObject2D:
			exclude.append(get_parent().get_rid())

		for i in steps + 1:
			var angle := direction.angle() - half_angle + half_angle * 2.0 * i / steps
			var dir := Vector2.from_angle(angle)
			var r := reach
			var query := PhysicsRayQueryParameters2D.create(global_position, global_position + dir * reach, NightFX.OCCLUDER_LAYER)
			query.exclude = exclude
			var hit := space.intersect_ray(query)
			if not hit.is_empty():
				r = maxf(0.0, (hit["position"] - global_position).length())
			outer_pts.append(dir * r)
			inner_pts.append(dir * minf(r, detect_range))

		var c := level_color
		var col_outer := Color(c.r, c.g, c.b, 0.10 if not strong else 0.16)
		var col_inner := Color(c.r, c.g, c.b, 0.24 if not strong else 0.34)

		# Dibujar como abanico de triángulos individuales (Triangle Fan) para evitar que
		# el algoritmo de triangulación de Godot falle si rayos intermedios colapsan contra
		# obstáculos u oclusores cercanos (polígonos auto-intersecados o auto-tangentes).
		for i in steps:
			var o1 := outer_pts[i]
			var o2 := outer_pts[i + 1]
			if o1.length_squared() > 1.0 and o2.length_squared() > 1.0:
				draw_colored_polygon(PackedVector2Array([Vector2.ZERO, o1, o2]), col_outer)
				draw_line(o1, o2, Color(c.r, c.g, c.b, 0.42), 1.0)

			var i1 := inner_pts[i]
			var i2 := inner_pts[i + 1]
			if i1.length_squared() > 1.0 and i2.length_squared() > 1.0:
				draw_colored_polygon(PackedVector2Array([Vector2.ZERO, i1, i2]), col_inner)
				draw_line(i1, i2, Color(c.r, c.g, c.b, 0.85), 1.0)

		# Rayos laterales del borde exterior del cono
		if outer_pts[0].length_squared() > 1.0:
			draw_line(Vector2.ZERO, outer_pts[0], Color(c.r, c.g, c.b, 0.42), 1.0)
		if outer_pts[steps].length_squared() > 1.0:
			draw_line(Vector2.ZERO, outer_pts[steps], Color(c.r, c.g, c.b, 0.42), 1.0)
