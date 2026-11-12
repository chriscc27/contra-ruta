extends SceneTree
## Render panoramas of the playable streets for art review.

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(1344, 576)
	DirAccess.make_dir_recursive_absolute("res://export/districts")
	for district in ["SanPedro", "Obelisco", "PerezVelasco"]:
		var street: Node2D = load("res://scenes/levels/%s.tscn" % district).instantiate()
		root.add_child(street)
		street.player.can_move = false
		street.player.get_node("Camera2D").enabled = false
		var camera := Camera2D.new()
		camera.position = Vector2(672, 288)
		street.add_child(camera)
		await create_timer(1.0).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://export/districts/%s.png" % district)
		root.remove_child(street)
		street.queue_free()
	quit()
