extends SceneTree

func _initialize() -> void:
	print("--- TESTING ALL 6 VEHICLES ---")
	var vehicle_scenes = [
		"res://scenes/entities/vehicles/VehicleMinibus1.tscn",
		"res://scenes/entities/vehicles/VehicleMinibus2.tscn",
		"res://scenes/entities/vehicles/VehicleMicro1.tscn",
		"res://scenes/entities/vehicles/VehicleTaxi1.tscn",
		"res://scenes/entities/vehicles/VehicleTaxi2.tscn",
		"res://scenes/entities/vehicles/VehiclePumakatari.tscn"
	]
	
	for v_path in vehicle_scenes:
		var packed = load(v_path) as PackedScene
		if not packed:
			print("FAILED: Could not load ", v_path)
			quit(1)
			return
		var inst = packed.instantiate()
		root.add_child(inst)
		print("SUCCESS: Instantiated ", inst.name, " Class: ", inst.get_class(), " Speed: ", inst.cruising_speed)
		inst.queue_free()
		
	print("ALL 6 VEHICLES TESTED AND PASSED SUCCESSFULLY!")
	quit(0)
