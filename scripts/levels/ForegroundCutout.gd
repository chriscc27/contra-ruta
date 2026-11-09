@tool
extends Polygon2D
## Recorte alineado con el fondo original. Editar el polígono en la vista 2D.
## El padre fija la profundidad con su posición Y; este nodo delimita la silueta.
@export var background: Sprite2D

func _ready() -> void:
	_update_cutout()
	set_process(Engine.is_editor_hint())

func _process(_delta: float) -> void:
	_update_cutout()

func _update_cutout() -> void:
	if not is_instance_valid(background):
		return
	texture = background.texture
	var coordinates := PackedVector2Array()
	for point in polygon:
		coordinates.append(background.to_local(to_global(point)))
	if uv != coordinates:
		uv = coordinates
