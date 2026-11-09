extends Node2D
## Escena de ejemplo de la vista 3/4 frontal (estilo Pokémon Rojo Fuego):
## suelo con TileMapLayer de 32x32, objetos reutilizables (scenes/props/) y y-sort.


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_tree().reload_current_scene()
