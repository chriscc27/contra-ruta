class_name VisionCone
extends Node2D
## Campo visible y comprobación de oclusión por física, reutilizable entre actos.

@export var reach := 120.0
@export var half_angle := 0.6
var direction := Vector2.DOWN
var alerted := false
## Cuerpos que no tapan la vista (p. ej. el compañero de patrulla).
var extra_exclusions: Array[RID] = []
## Color base del cono (amarillo patrulla). Naranja/rojo se usan al alertarse.
var tint := Color(0.86, 0.71, 0.35, 0.18)

func sees(target: Node2D) -> bool:
	var offset := target.global_position - global_position
	if offset.length() > reach or absf(direction.angle_to(offset)) > half_angle:
		return false
	var exclusions: Array[RID] = extra_exclusions.duplicate()
	if get_parent() is CollisionObject2D:
		exclusions.append(get_parent().get_rid())
	var query := PhysicsRayQueryParameters2D.create(global_position, target.global_position - Vector2(0, 5))
	query.exclude = exclusions
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or hit.get("collider") == target

func _draw() -> void:
	var points := PackedVector2Array([Vector2.ZERO])
	for index in 17:
		var angle := direction.angle() - half_angle + half_angle * 2.0 * index / 16.0
		points.append(Vector2.from_angle(angle) * reach)
	draw_colored_polygon(points, Color(0.85, 0.28, 0.19, 0.24) if alerted else tint)
	draw_polyline(points, Color(0.85, 0.65, 0.33, 0.55), 1)
