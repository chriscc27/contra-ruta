extends SceneTree

func _initialize() -> void:
	root.add_child.call_deferred(Runner.new())


class Runner extends Node2D:
	func _ready() -> void:
		call_deferred("_capture")

	func _finish_dialogue(level: Node) -> void:
		for i in 120:
			if not is_instance_valid(level):
				return
			var box: DialogueBox = level.get("dialogue")
			if not is_instance_valid(box) or not box.active:
				return
			box.advance()
			box.advance()
			await get_tree().process_frame

	func _capture() -> void:
		var gm: Node = get_tree().root.get_node("GameManager")
		gm.load_checkpoint(gm.Day.SABADO)

		# 1. SabadoPatio
		var patio = load("res://scripts/days/SabadoPatio.gd").new()
		get_tree().root.add_child(patio)
		await get_tree().process_frame
		await _finish_dialogue(patio)
		patio.player.position = Vector2(698, 270)
		patio.player.velocity = Vector2.ZERO
		patio.aim = Vector2.UP
		patio.camera.position = Vector2(0, -20)
		patio.camera.reset_smoothing()
		for i in 15:
			patio.player.position = Vector2(698, 270)
			patio.player.velocity = Vector2.ZERO
			await get_tree().process_frame

		await RenderingServer.frame_post_draw
		var img_patio := get_viewport().get_texture().get_image()
		img_patio.save_png("C:/Users/CHRIS/.gemini/antigravity/brain/3a67414b-56b3-4455-82d3-2d55e7176524/preview_sabado_patio_ventilacion.png")
		patio.queue_free()
		await get_tree().process_frame

		# 2. SabadoDespacho (Pasillo con Shroud oscuro)
		var despacho = load("res://scripts/days/SabadoDespacho.gd").new()
		get_tree().root.add_child(despacho)
		await get_tree().process_frame
		await _finish_dialogue(despacho)
		despacho.player.position = Vector2(80, 544)
		despacho.player.velocity = Vector2.ZERO
		despacho.aim = Vector2.RIGHT
		despacho.camera.position = Vector2(160, -30)
		despacho.camera.reset_smoothing()
		for i in 15:
			despacho.player.position = Vector2(80, 544)
			despacho.player.velocity = Vector2.ZERO
			await get_tree().process_frame

		await RenderingServer.frame_post_draw
		var img_despacho_shroud := get_viewport().get_texture().get_image()
		img_despacho_shroud.save_png("C:/Users/CHRIS/.gemini/antigravity/brain/3a67414b-56b3-4455-82d3-2d55e7176524/preview_sabado_despacho_shroud.png")

		# 3. SabadoDespacho (Puerta abierta y despacho revelado)
		despacho.office_door.open()
		for i in 60:
			await get_tree().process_frame
		despacho.player.position = Vector2(400, 260)
		despacho.player.velocity = Vector2.ZERO
		despacho.camera.position = Vector2(0, -20)
		despacho.camera.reset_smoothing()
		for i in 15:
			despacho.player.position = Vector2(400, 260)
			despacho.player.velocity = Vector2.ZERO
			await get_tree().process_frame

		await RenderingServer.frame_post_draw
		var img_despacho_open := get_viewport().get_texture().get_image()
		img_despacho_open.save_png("C:/Users/CHRIS/.gemini/antigravity/brain/3a67414b-56b3-4455-82d3-2d55e7176524/preview_sabado_despacho_revelado.png")
		despacho.queue_free()

		print("PREVIEWS GENERADAS EXITOSAMENTE")
		get_tree().quit(0)
