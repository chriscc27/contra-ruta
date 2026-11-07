@tool
extends StaticBody2D
## Origen en el suelo; sólo se escala el dibujo, no la colisión.
@export var texture: Texture2D:
	set(value):
		texture = value
		_update_visual()
@export var display_width := 64.0:
	set(value):
		display_width = value
		_update_visual()
@export var source_region := Rect2():
	set(value):
		source_region = value
		_update_visual()
@export var footprint := PackedVector2Array():
	set(value):
		footprint = value
		if is_node_ready():
			$CollisionPolygon2D.polygon = footprint

func _ready() -> void:
	_update_visual()
	$CollisionPolygon2D.polygon = footprint

func _update_visual() -> void:
	if not is_node_ready() or texture == null:
		return
	var sprite: Sprite2D = $Sprite2D
	sprite.texture = texture
	sprite.region_enabled = source_region.has_area()
	sprite.region_rect = source_region
	var dimensions := source_region.size if source_region.has_area() else texture.get_size()
	var ratio := display_width / dimensions.x
	sprite.scale = Vector2.ONE * ratio
	sprite.position = Vector2(0, -dimensions.y * ratio * 0.5)
