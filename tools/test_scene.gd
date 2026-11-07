extends SceneTree

func _initialize() -> void:
	print("--- TESTING LEVEL SCENE: TestMovimiento.tscn ---")
	var scene_path = "res://scenes/levels/TestMovimiento.tscn"
	var packed = load(scene_path) as PackedScene
	if not packed:
		print("FAILED: Could not load ", scene_path)
		quit(1)
		return
	var inst = packed.instantiate()
	root.add_child(inst)
	print("SUCCESS: Instantiated Level ", inst.name, " with children count: ", inst.get_child_count())
	inst.queue_free()
	quit(0)
