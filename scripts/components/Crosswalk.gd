class_name Crosswalk
extends Node2D
## Paso peatonal pintado sobre la avenida. Una Cebra lo activa con su cartel de PARE
## y todos los TrafficVehicle del grupo "traffic" frenan antes de pisarlo.
## El origen es el centro del paso (x central, y a media calzada).

static var all_crosswalks: Array[Crosswalk] = []

signal halt_started(duration: float)
signal halt_finished

@export var half_width := 32.0
## Mitad del alto de la calzada que cubre (para filtrar vehículos por carril).
@export var half_height := 56.0

var _halt_time := 0.0
var _pedestrians_on_crosswalk := 0


func _enter_tree() -> void:
	if not all_crosswalks.has(self):
		all_crosswalks.append(self)


func _exit_tree() -> void:
	all_crosswalks.erase(self)


func _ready() -> void:
	add_to_group("crosswalk")


func register_pedestrian() -> void:
	_pedestrians_on_crosswalk += 1


func unregister_pedestrian() -> void:
	_pedestrians_on_crosswalk = maxi(0, _pedestrians_on_crosswalk - 1)


func has_pedestrian() -> bool:
	return _pedestrians_on_crosswalk > 0


func activate(duration: float) -> void:
	var was_active := is_active()
	_halt_time = maxf(_halt_time, duration)
	if not was_active:
		halt_started.emit(duration)
	queue_redraw()


func is_active() -> bool:
	return _halt_time > 0.0


func time_left() -> float:
	return _halt_time


## true si el punto (en coordenadas globales) pisa la franja pintada.
func covers(point: Vector2) -> bool:
	var local := point - global_position
	return absf(local.x) <= half_width + 4.0 and absf(local.y) <= half_height


func _process(delta: float) -> void:
	if _halt_time <= 0.0:
		return
	_halt_time -= delta
	queue_redraw()
	if _halt_time <= 0.0:
		_halt_time = 0.0
		halt_finished.emit()


func _draw() -> void:
	if not is_active():
		return
	# Líneas rojas de detención a ambos lados del paso mientras dura el PARE.
	var blink := int(_halt_time * 4.0) % 2 == 0 or _halt_time > 2.0
	var color := Color(0.86, 0.22, 0.18, 0.85 if blink else 0.45)
	draw_rect(Rect2(-half_width - 6, -half_height, 3, half_height * 2.0), color)
	draw_rect(Rect2(half_width + 3, -half_height, 3, half_height * 2.0), color)
