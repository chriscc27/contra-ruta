class_name SmokeZone
extends Node2D
## Humo de brasero (anticuchera) o vapor de olla. Mientras Samuel está dentro,
## los conos de visión externos no lo detectan. El origen es la fuente del humo.

@export var radius := Vector2(46.0, 26.0)
## Desplazamiento del área respecto a la fuente: el humo sube y se abre hacia arriba.
@export var area_offset := Vector2(0, -18)

var particles: CPUParticles2D


func _ready() -> void:
	add_to_group("smoke_zone")
	particles = CPUParticles2D.new()
	particles.amount = 60
	particles.lifetime = 3.0
	particles.preprocess = 3.0
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	particles.emission_rect_extents = Vector2(12, 3)
	particles.direction = Vector2(0.35, -1)
	particles.spread = 40.0
	particles.gravity = Vector2(10, -4)
	particles.initial_velocity_min = 10.0
	particles.initial_velocity_max = 22.0
	particles.scale_amount_min = 5.0
	particles.scale_amount_max = 9.0
	var curve := Curve.new()
	curve.add_point(Vector2(0, 0.4))
	curve.add_point(Vector2(0.4, 1.0))
	curve.add_point(Vector2(1, 1.6))
	particles.scale_amount_curve = curve
	var ramp := Gradient.new()
	ramp.colors = PackedColorArray([Color(0.95, 0.93, 0.88, 0.0), Color(0.93, 0.91, 0.87, 0.72), Color(0.8, 0.8, 0.8, 0.0)])
	ramp.offsets = PackedFloat32Array([0.0, 0.25, 1.0])
	particles.color_ramp = ramp
	particles.z_index = 2
	add_child(particles)


## true si el punto global queda dentro de la nube de humo.
func covers(point: Vector2) -> bool:
	var local := point - (global_position + area_offset)
	return (local.x * local.x) / (radius.x * radius.x) + (local.y * local.y) / (radius.y * radius.y) <= 1.0


func _draw() -> void:
	# Bruma tenue para que el jugador lea el área segura.
	var pts := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		pts.append(area_offset + Vector2(cos(a) * radius.x, sin(a) * radius.y))
	draw_colored_polygon(pts, Color(0.92, 0.9, 0.86, 0.22))


static func any_covers(tree: SceneTree, point: Vector2) -> bool:
	for zone in tree.get_nodes_in_group("smoke_zone"):
		if zone.covers(point):
			return true
	return false
