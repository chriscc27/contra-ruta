class_name StreetNPC
extends CharacterNPC
## Peatón con rutina: recorre puntos, se detiene a "hacer algo" (fila de detalle),
## puede huir, abordar un vehículo o salir de escena. Base de sospechosos, cobradores,
## pasajeros y patrullas de la semana.
##
## Filas de la hoja (4×8): 0-2 caminar · 3 DETALLE · 4-6 quieto · 7 CHARLA.

signal arrived(point: Vector2)
signal stop_started(index: int)
signal stop_finished(index: int)

enum Mode { IDLE, ROUTE, GOTO, FLEEING, LEAVING }

const ROW_DETAIL := 3
const ROW_TALK := 7

@export var walk_speed := 42.0
@export var flee_speed := 120.0
## Puntos de la rutina, en coordenadas del padre (Mundo).
var route: Array[Vector2] = []
## Segundos que se queda en cada punto (si la lista es más corta, usa el último valor).
var stop_times: Array[float] = [4.0]
## Fila que reproduce al detenerse en cada punto: -1 = quieto normal.
var stop_rows: Array[int] = [ROW_DETAIL, ROW_TALK]
var mode: Mode = Mode.IDLE
var route_index := 0
var target := Vector2.ZERO
var current_speed := 0.0
var stop_left := 0.0
var row_override := -1
var override_fps := 6.0
## Cono de visión opcional que sigue la dirección en la que mira.
var cone: VisionCone
var look_direction := Vector2.DOWN
## Tiempo que lleva girado mirando hacia atrás (cobradores).
var looking_back := 0.0
## Si está esperando que la Cebra dé paso en un cruce peatonal.
var paused_for_crosswalk := false
var bubble: SpeechBubble
var _bubble_time := 0.0
var _stop_row := -1


func _ready() -> void:
	super._ready()
	add_to_group("pedestrian_crossing")
	bubble = SpeechBubble.new()
	bubble.position = Vector2(0, -52)
	bubble.font_size = 16
	bubble.hide()
	add_child(bubble)


func _physics_process(delta: float) -> void:
	if _bubble_time > 0.0:
		_bubble_time -= delta
		if _bubble_time <= 0.0:
			bubble.hide()
	if looking_back > 0.0:
		looking_back = maxf(0.0, looking_back - delta)
	if paused_for_crosswalk:
		set_moving(false)
		_update_cone()
		return
	
	# Si cruza la calzada por un paso de cebra, activa el PARE para frenar a los autos
	if global_position.y >= 244.0 and global_position.y <= 360.0:
		for cw in get_tree().get_nodes_in_group("crosswalk"):
			if absf(global_position.x - cw.global_position.x) <= cw.half_width + 8.0:
				if not cw.is_active():
					cw.activate(4.5)
				break

	match mode:
		Mode.ROUTE:
			# Al chequear la espalda se detiene y gira (no camina "de espaldas").
			if looking_back > 0.0:
				set_moving(false)
			else:
				_tick_route(delta)
		Mode.GOTO, Mode.FLEEING, Mode.LEAVING:
			_move_towards(target, delta)
		Mode.IDLE:
			set_moving(false)
			if stop_left > 0.0:
				stop_left -= delta
				if stop_left <= 0.0:
					row_override = -1
	_update_cone()


# --- API ----------------------------------------------------------------------

func start_route(points: Array[Vector2], waits: Array[float] = [4.0], from_index := 0) -> void:
	route = points
	stop_times = waits
	route_index = from_index % maxi(points.size(), 1)
	mode = Mode.ROUTE
	stop_left = 0.0
	target = route[route_index]
	current_speed = walk_speed
	row_override = -1


func go_to(point: Vector2, speed := -1.0) -> void:
	mode = Mode.GOTO
	target = point
	current_speed = walk_speed if speed < 0.0 else speed
	stop_left = 0.0
	row_override = -1


func flee_to(point: Vector2) -> void:
	mode = Mode.FLEEING
	target = point
	current_speed = flee_speed
	stop_left = 0.0
	row_override = -1


func leave_to(point: Vector2, speed := -1.0) -> void:
	mode = Mode.LEAVING
	target = point
	current_speed = walk_speed * 1.3 if speed < 0.0 else speed
	row_override = -1


func hold(seconds := 0.0, row := -1, fps := 6.0) -> void:
	mode = Mode.IDLE
	stop_left = seconds
	row_override = row
	override_fps = fps
	set_moving(false)


func resume_route() -> void:
	if route.is_empty():
		hold()
		return
	mode = Mode.ROUTE
	target = route[route_index]
	current_speed = walk_speed
	row_override = -1


func is_stopped_at_point() -> bool:
	return mode == Mode.ROUTE and stop_left > 0.0


func say(text: String, seconds := 2.2) -> void:
	bubble.text = text
	bubble.show()
	_bubble_time = seconds


func look_at_point(point: Vector2) -> void:
	_face_vector(point - position)


## Gira el cono 180° (chequeo de espalda de los cobradores).
func check_back(seconds: float) -> void:
	if seconds > 0.0 and looking_back <= 0.0:
		_face_vector(-look_direction)
	elif seconds <= 0.0 and looking_back > 0.0:
		_face_vector(-look_direction)
	looking_back = seconds


# --- Movimiento ----------------------------------------------------------------

func _tick_route(delta: float) -> void:
	if route.is_empty():
		return
	if stop_left > 0.0:
		stop_left -= delta
		set_moving(false)
		if stop_left <= 0.0:
			row_override = -1
			stop_finished.emit(route_index)
			route_index = (route_index + 1) % route.size()
			target = route[route_index]
		return
	if _move_towards(target, delta):
		var wait: float = stop_times[mini(route_index, stop_times.size() - 1)]
		if wait > 0.0:
			stop_left = wait
			_stop_row = stop_rows[route_index % stop_rows.size()] if not stop_rows.is_empty() else -1
			row_override = _stop_row
			override_fps = 5.0
			set_facing(Facing.DOWN)
			stop_started.emit(route_index)
		else:
			route_index = (route_index + 1) % route.size()
			target = route[route_index]


## Devuelve true al llegar.
func _move_towards(point: Vector2, delta: float) -> bool:
	var offset := point - position
	var step := current_speed * delta
	if offset.length() <= step:
		position = point
		set_moving(false)
		if mode != Mode.ROUTE:
			var finished_mode := mode
			mode = Mode.IDLE
			if finished_mode == Mode.LEAVING:
				hide()
		arrived.emit(point)
		return true
	position += offset.normalized() * step
	_face_vector(offset)
	set_moving(true)
	return false


func _face_vector(v: Vector2) -> void:
	if v == Vector2.ZERO:
		return
	look_direction = v.normalized()
	if absf(v.x) > absf(v.y):
		set_facing(Facing.SIDE, v.x < 0.0)
	else:
		set_facing(Facing.DOWN if v.y > 0.0 else Facing.UP)


func _update_cone() -> void:
	if cone == null:
		return
	cone.direction = look_direction
	cone.queue_redraw()


func _apply_frame() -> void:
	if row_override >= 0 and is_animated and is_instance_valid(sprite):
		sprite.flip_h = (facing == Facing.SIDE and look_direction.x < 0.0)
		var col := int(anim_time * override_fps) % COLUMNS
		sprite.frame = row_override * COLUMNS + col
		return
	super._apply_frame()
