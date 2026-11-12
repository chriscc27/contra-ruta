extends Node

var failures := 0


func _ready() -> void:
	_run.call_deferred()


func check(ok: bool, message: String) -> void:
	print("%s · %s" % ["ok" if ok else "FALLO", message])
	if not ok:
		failures += 1
		push_error(message)


func open_level(scene: String) -> DayLevel:
	var level: DayLevel = load("res://scenes/levels/%s.tscn" % scene).instantiate()
	add_child(level)
	while level.dialogue.active:
		level.dialogue.advance()
		level.dialogue.advance()
		await get_tree().process_frame
	return level


func _run() -> void:
	GameManager.load_checkpoint(GameManager.Day.MARTES)
	var sp := await open_level("MartesSanPedro")
	for crossing in sp.crosswalks:
		var stripe := Vector2(crossing.position.x - crossing.half_width, crossing.position.x + crossing.half_width)
		for street in [Vector2(256, 352), Vector2(1312, 1408)]:
			check(stripe.y <= street.x or stripe.x >= street.y, "El paso de San Pedro queda fuera de la intersección")
		var pair: Array = sp.cebras.filter(func(z): return z.crosswalk == crossing)
		check(pair.size() == 2 and pair[0].position.x == pair[1].position.x, "Las cebras están enfrentadas junto al mismo paso")
	await get_tree().create_timer(2.0).timeout
	for zebra in sp.cebras:
		check(zebra.position.distance_to(zebra.spawn_position) < 1.0, "La Cebra conserva su esquina")
	sp.queue_free()
	await get_tree().process_frame
	var ob := await open_level("MartesObelisco")
	ob.clock_running = false
	check(not ob.is_on_road(Vector2(800, 432)), "El paseo central es espacio peatonal")
	check(ob.is_on_road(Vector2(800, 300)) and ob.is_on_road(Vector2(800, 556)), "Las dos calzadas detectan cruces imprudentes")
	for lane in ob.traffic_lanes:
		check(lane["dir"] == (-1 if lane["y"] < 512 else 1), "Los sentidos están separados por el paseo")
	ob.traffic_lanes.clear()
	for vehicle in get_tree().get_nodes_in_group("traffic"):
		vehicle.queue_free()
	await get_tree().process_frame
	var top: Crosswalk = ob.crosswalks[0]
	var bottom: Crosswalk = ob.crosswalks[1]
	var top_zebra: NPCCebraVial = ob.cebras[0]
	top_zebra.call_for_crossing()
	var downhill := ob.add_vehicle("taxi_blanco", 344, top.position.x + 250, -1)
	var uphill := ob.add_vehicle("taxi_blanco", 556, bottom.position.x - 250, 1)
	await get_tree().create_timer(3.0).timeout
	check(downhill.halted_by_crosswalk and downhill.position.x > top.position.x + top.half_width,
		"El PARE frena los vehículos antes del paso de la calzada superior")
	check(uphill.position.x > bottom.position.x + bottom.half_width,
		"La calzada opuesta sigue circulando con su paso libre")
	uphill.queue_free()
	await get_tree().process_frame
	bottom.activate(7.0)
	uphill = ob.add_vehicle("taxi_blanco", 556, bottom.position.x - 250, 1)
	await get_tree().create_timer(3.0).timeout
	check(uphill.halted_by_crosswalk and uphill.position.x < bottom.position.x - bottom.half_width,
		"El paso inferior también detiene los vehículos antes de las franjas")
	ob.player.position = Vector2(900, 550)
	ob._on_vehicle_hit(uphill)
	await get_tree().create_timer(0.3).timeout
	check(not ob.is_on_road(ob.player.position) and ob.player.position.y > 384 and ob.player.position.y < 512
		and ob.player.stumble_time > 0.0, "Un casi atropello devuelve al paseo de la calzada correspondiente")
	ob.queue_free()
	await get_tree().process_frame
	print("CRUCES: %d fallos" % failures)
	get_tree().quit(1 if failures else 0)
