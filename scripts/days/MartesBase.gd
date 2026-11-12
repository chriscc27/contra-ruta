class_name MartesBase
extends DayLevel
## Mecánicas compartidas del Martes: la 131 estacionada, Don Torrico en la puerta,
## el voceo (VoceoWave) que atrae pasajeros reales al minibús (+5 Bs.) y la coartada
## de trabajador (4 s de tapadera cerca de la 131 o de la gente que sube).

const PASSENGER_SHEETS := ["pasajero", "vendedora", "cholita", "pasajero", "saltenera"]
const PASSENGER_TINTS := [Color("ffffff"), Color("e6dccf"), Color("cfd8de"), Color("f0e2d0")]
const FARE := 5
const VOICE_COOLDOWN := 1.2
const COVER_TIME := 4.0
const COVER_RADIUS := 140.0
const BUS_CALL_RADIUS := 260.0

var bus: Node2D
var bus_door := Vector2.ZERO
var torrico: StreetNPC
var passengers: Array[StreetNPC] = []
var passenger_spots: Array[Vector2] = []
var max_waiting := 4
var boarded := 0
var cover_time := 0.0
var voice_cooldown := 0.0
var spawn_timer := 0.0
var spawn_interval := 3.2
var route_bubble: SpeechBubble
var _voice_bubble_time := 0.0
var _passenger_serial := 0


## La 131 de Torrico (Toyota Hiace blanca con franjas azul y roja) estacionada en una bahía
## de parada pegada a la acera sur: queda fuera de los carriles y el tráfico pasa sin trancarse.
func setup_bus(x: float) -> void:
	var at := Vector2(x, add_bus_bay(x - 96.0, x + 96.0))
	bus = StaticBody2D.new()
	bus.name = "Minibus131"
	var tex: Texture2D = load("res://assets/sprites/vehicles/v2/minibus_131_izq.png")
	var half := tex.get_width() / 4.0
	bus.set_meta("half_length", half)
	var s := Sprite2D.new()
	s.name = "Sprite2D"
	s.texture = tex
	s.hframes = 2
	s.offset = Vector2(0, -tex.get_height() / 2.0 + 1.0)
	bus.add_child(s)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(half * 2.0 - 10.0, 10)
	shape.shape = rect
	shape.position = Vector2(0, -6)
	bus.add_child(shape)
	bus.position = at
	world.add_child(bus)
	# Puerta corrediza (al centro del costado), con la pisadera hacia la acera sur.
	bus_door = at + Vector2(2, 20)
	# Llega frenando desde la derecha, con las ruedas girando
	bus.position.x = world_width + 140.0
	var arrival := create_tween()
	arrival.tween_property(bus, "position:x", at.x, 1.1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	arrival.parallel().tween_method(func(t: float): s.frame = int(t * 14.0) % 2, 0.0, 1.0, 1.1)
	torrico = add_street_npc("torrico", "Don Torrico", "torrico", at + Vector2(-82, 24))
	torrico.set_facing(CharacterNPC.Facing.DOWN)
	route_bubble = SpeechBubble.new()
	route_bubble.text = "¡Centro, Obelisco, Pérez!"
	route_bubble.position = Vector2(0, -50)
	route_bubble.hide()
	player.add_child(route_bubble)
	audio.play("bus")


func near_bus(point: Vector2, radius := COVER_RADIUS) -> bool:
	return is_instance_valid(bus) and point.distance_to(bus_door) < radius


## Tapadera de voceador: activa si voceaste hace poco y sigues cerca de la 131
## o de pasajeros que van subiendo.
func has_cover() -> bool:
	if cover_time <= 0.0:
		return false
	if near_bus(player.position):
		return true
	for p in passengers:
		if p.visible and p.get_meta("boarding", false) and p.position.distance_to(player.position) < 70.0:
			return true
	return false


func on_secondary_action() -> bool:
	if voice_cooldown > 0.0:
		return false
	voice_cooldown = VOICE_COOLDOWN
	_voice_bubble_time = 2.0
	route_bubble.text = ["¡Centro, Obelisco, Pérez!", "¡Pérez, Pérez, sube, sube!", "¡Al fondo hay asiento!"].pick_random()
	route_bubble.show()
	audio.play("voice")
	VoceoWave.emit_at(world, player.position)
	cover_time = COVER_TIME
	var called := 0
	if near_bus(player.position, BUS_CALL_RADIUS):
		for p in passengers:
			if not p.visible or p.get_meta("boarding", false) or not p.get_meta("waiting", false):
				continue
			var d := p.position - player.position
			if Vector2(d.x, d.y / 0.55).length() <= VoceoWave.RADIUS:
				_call_passenger(p)
				called += 1
		# Los transeúntes de la acera sur que van "al centro" también se animan a subir.
		for w: StreetNPC in walkers.duplicate():
			if not is_instance_valid(w) or w.position.y < ROAD_BOTTOM or randf() > 0.6:
				continue
			var d: Vector2 = w.position - player.position
			if Vector2(d.x, d.y / 0.55).length() <= VoceoWave.RADIUS:
				walkers.erase(w)
				w.set_meta("walker", false)
				w.set_meta("spot", Vector2.INF)
				w.arrived.connect(_on_passenger_arrived.bind(w))
				passengers.append(w)
				_call_passenger(w)
				called += 1
	on_voiced(called)
	return true


## Gancho: tras cada voceo (called = pasajeros atraídos).
func on_voiced(_called: int) -> void:
	pass


func _call_passenger(p: StreetNPC) -> void:
	p.set_meta("boarding", true)
	p.set_meta("waiting", false)
	p.look_at_point(bus_door)
	p.say(["¡Espere, maestrito!", "¡Yo voy!", "¿Pérez? ¡Subo!", "¡Al Obelisco, maestrito!"].pick_random(), 1.4)
	var delay := randf_range(0.15, 0.5)
	get_tree().create_timer(delay, false).timeout.connect(_walk_to_door.bind(p.get_instance_id()))


func _walk_to_door(id: int) -> void:
	var p := instance_from_id(id) as StreetNPC
	if p and p.is_inside_tree():
		p.go_to(bus_door + Vector2(randf_range(-6, 6), 0), 72.0)


func _on_passenger_arrived(_point: Vector2, p: StreetNPC) -> void:
	if p.get_meta("boarding", false):
		p.hide()
		p.set_meta("boarding", false)
		passengers.erase(p)
		p.queue_free()
		boarded += 1
		GameManager.add_money(FARE)
		audio.play("coin")
		on_passenger_boarded()
	elif p.get_meta("walking_in", false):
		p.set_meta("walking_in", false)
		p.set_meta("waiting", true)
		p.set_facing(CharacterNPC.Facing.DOWN)


## Gancho: cada pasajero que sube a la 131.
func on_passenger_boarded() -> void:
	pass


func spawn_passenger(spot: Vector2, from_edge := true) -> StreetNPC:
	_passenger_serial += 1
	var sheet: String = PASSENGER_SHEETS[_passenger_serial % PASSENGER_SHEETS.size()]
	var start := spot
	if from_edge:
		# Llegan caminando desde la plaza (borde inferior), a pocos segundos de la parada.
		start = Vector2(clampf(spot.x + randf_range(-140, 140), 24.0, world_width - 24.0), world_height + 24.0)
	var p := add_street_npc("pasajero_%d" % _passenger_serial, "Pasajero", sheet, start)
	p.modulate = PASSENGER_TINTS[_passenger_serial % PASSENGER_TINTS.size()]
	p.walk_speed = randf_range(36.0, 48.0)
	p.set_meta("spot", spot)
	p.arrived.connect(_on_passenger_arrived.bind(p))
	passengers.append(p)
	if from_edge:
		p.set_meta("walking_in", true)
		p.go_to(spot)
	else:
		p.set_meta("waiting", true)
	return p


func _free_spot() -> Variant:
	var used: Array[Vector2] = []
	for p in passengers:
		used.append(p.get_meta("spot", Vector2.INF))
	var free: Array[Vector2] = []
	for s in passenger_spots:
		if not used.has(s):
			free.append(s)
	if free.is_empty():
		return null
	return free.pick_random()


func _waiting_count() -> int:
	var n := 0
	for p in passengers:
		if not p.get_meta("boarding", false):
			n += 1
	return n


func tick_martes(delta: float) -> void:
	cover_time = maxf(0.0, cover_time - delta)
	voice_cooldown = maxf(0.0, voice_cooldown - delta)
	if _voice_bubble_time > 0.0:
		_voice_bubble_time -= delta
		if _voice_bubble_time <= 0.0:
			route_bubble.hide()
	spawn_timer -= delta
	if spawn_timer <= 0.0 and _waiting_count() < max_waiting:
		spawn_timer = spawn_interval
		var spot = _free_spot()
		if spot != null:
			spawn_passenger(spot)


func cover_status() -> String:
	return "TAPADERA %0.1f s" % cover_time if has_cover() else "TAPADERA —"
