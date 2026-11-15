extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var scenes := ["MartesSanPedro", "MartesObelisco", "MiercolesPerez", "JuevesPrado", "ViernesPrado", "CalleLinaresNoche", "SabadoPatio", "SabadoDespacho", "SabadoGalpon", "DomingoFuga"]
	DirAccess.make_dir_recursive_absolute("res://export/trailer_v2/frames")
	for scene_name in scenes:
		var level = load("res://scenes/levels/" + scene_name + ".tscn").instantiate()
		root.add_child(level)
		await process_frame
		await create_timer(1.0).timeout
		if level.get("camera") != null:
			level.ui_layer.hide()
			level.dialogue.active = false
			level.paused = false
			level.camera.position_smoothing_enabled = false
			level.player.set_physics_process(false)
		for i in range(96):
			if level.get("camera") != null:
				level.player.position = Vector2(lerpf(360, minf(level.world_width - 350, 1600), float(i) / 95.0), 390)
				level.camera.reset_smoothing()
			await create_timer(1.0 / 12.0).timeout
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://export/trailer_v2/frames/%s_%03d.png" % [scene_name, i])
		level.queue_free()
		await process_frame
		print("CAPTURED ", scene_name)
	quit()
