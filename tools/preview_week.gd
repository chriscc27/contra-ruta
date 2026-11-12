extends SceneTree
## Panorámicas completas de los escenarios de la semana para revisión de arte.
## Uso: godot --path . --script res://tools/preview_week.gd  → export/semana/panorama_*.png

func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(1600, 576)
	DirAccess.make_dir_recursive_absolute("res://export/semana")
	for stage in ["MartesSanPedro", "MartesObelisco", "MiercolesPerez"]:
		var level: Node2D = load("res://scenes/levels/%s.tscn" % stage).instantiate()
		root.size = Vector2i(level.world_width, level.world_height)
		root.add_child(level)
		await create_timer(0.1).timeout
		level.dialogue.advance()
		level.dialogue.active = false
		level.dialogue.hide()
		level.ui_layer.visible = false
		level.world.process_mode = Node.PROCESS_MODE_INHERIT
		level.camera.enabled = false
		var camera := Camera2D.new()
		camera.position = Vector2(level.world_width, level.world_height) / 2.0
		level.add_child(camera)
		camera.make_current()
		await create_timer(2.5).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://export/semana/panorama_%s.png" % stage)
		root.remove_child(level)
		level.queue_free()
	quit()
