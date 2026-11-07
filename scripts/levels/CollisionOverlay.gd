extends Node2D
## Superposición de las huellas de los objetos (F3).
func _draw() -> void:
	for collider in get_parent().find_children("*", "CollisionPolygon2D", true, false):
		if collider.disabled or collider.polygon.size() < 3:
			continue
		var points := PackedVector2Array()
		for point in collider.polygon:
			points.append(to_local(collider.to_global(point)))
		draw_colored_polygon(points, Color(0.1, 0.9, 0.8, 0.22))
		points.append(points[0])
		draw_polyline(points, Color(0.4, 1.0, 0.8, 0.9), 1.0)
