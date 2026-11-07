extends SceneTree

func _initialize() -> void:
	print("==================================================")
	print("--- INTEGRATION TEST: ALL 14 ENTITIES IN GODOT ---")
	print("==================================================")
	
	var human_npcs = [
		"res://scenes/entities/NPCLustrabotas.tscn",
		"res://scenes/entities/NPCCebraVial.tscn",
		"res://scenes/entities/NPCYatiri.tscn",
		"res://scenes/entities/NPCAnticuchera.tscn",
		"res://scenes/entities/NPCSaltenera.tscn",
		"res://scenes/entities/NPCAbuelitoPalomas.tscn",
		"res://scenes/entities/NPCGuardiaMunicipal.tscn",
		"res://scenes/entities/NPCPoliciaTransito.tscn"
	]
	
	var vehicles = [
		"res://scenes/entities/vehicles/VehicleMinibus1.tscn",
		"res://scenes/entities/vehicles/VehicleMinibus2.tscn",
		"res://scenes/entities/vehicles/VehicleMicro1.tscn",
		"res://scenes/entities/vehicles/VehicleTaxi1.tscn",
		"res://scenes/entities/vehicles/VehicleTaxi2.tscn",
		"res://scenes/entities/vehicles/VehiclePumakatari.tscn"
	]
	
	var count = 0
	
	for path in human_npcs:
		count += 1
		var packed = load(path) as PackedScene
		if not packed:
			print("FAILED: Could not load human NPC ", path)
			quit(1)
			return
		var inst = packed.instantiate()
		root.add_child(inst)
		print("[%d/14] HUMAN NPC OK: %s (%s)" % [count, inst.name, inst.get_class()])
		inst.queue_free()
		
	for path in vehicles:
		count += 1
		var packed = load(path) as PackedScene
		if not packed:
			print("FAILED: Could not load Vehicle ", path)
			quit(1)
			return
		var inst = packed.instantiate()
		root.add_child(inst)
		print("[%d/14] VEHICLE OK: %s (Speed: %.1f)" % [count, inst.name, inst.cruising_speed])
		inst.queue_free()
		
	print("==================================================")
	print("SUCCESS: ALL 14 NPCS AND VEHICLES ARE 100% OPERATIONAL!")
	print("==================================================")
	quit(0)
