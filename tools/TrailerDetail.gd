extends SceneTree
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	var ui = load("res://scripts/ui/KeyPhotoMinigame.gd").new()
	root.add_child(ui)
	await create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://export/trailer_v2/llave_actual.png")
	quit()
