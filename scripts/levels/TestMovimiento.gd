extends Node2D
## Prueba de movimiento en San Pedro con los assets de Alan.

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_tree().reload_current_scene()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F3:
		$CollisionOverlay.visible = not $CollisionOverlay.visible
		$CollisionOverlay.queue_redraw()
