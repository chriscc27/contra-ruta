class_name TrafficVehicle
extends CharacterBody2D
## Vehículo de tráfico paceño (minibuses, taxis, autos, micros, PumaKatari).

static var all_vehicles: Array[TrafficVehicle] = []
##
## - Avanza por su carril; el origen del nodo está en la línea de las ruedas (y-sort correcto).
## - Frena detrás de otros vehículos y peatones NPC que cruzan (FrontDetector).
## - NO frena por Samuel: si se le cruza, bocinazo y señal hit_player. Para cruzar seguro
##   está la Cebra: con su PARE todos frenan antes del paso peatonal (grupo "crosswalk").
## - Rebasa obstáculos estacionados (grupo "traffic_obstacle", p. ej. la 131) usando alt_lane_y.
## - Con despawn_on_exit, desaparece al salir por el otro extremo (lo usa el TrafficSpawner).

signal vehicle_honked(text: String)
## Samuel quedó delante del vehículo en movimiento (casi atropello).
signal hit_player(vehicle: TrafficVehicle)

const CROSSWALK_STOP_GAP := 10.0

@export_group("Movimiento y Calzada")
@export var move_direction: Vector2 = Vector2.RIGHT
@export var cruising_speed := 75.0
@export var acceleration := 120.0
@export var deceleration := 380.0
@export var wrap_left_x := -150.0
@export var wrap_right_x := 1150.0
## Si se define, al ir hacia la izquierda "dobla en la esquina" (se desvanece) en esta x.
@export var exit_left_x := -INF
## Carril alternativo para rebasar un vehículo estacionado (NAN = no rebasa).
@export var alt_lane_y := NAN
## Desaparece al salir del tramo en vez de reaparecer por el otro lado.
@export var despawn_on_exit := false

@export_group("Bocina y Diálogos")
@export var horn_sound_text := "¡PIIP-PIIP!"
@export var horn_lines: Array[String] = [
	"¡PIIP-PIIP! ¡Cuidado!",
	"¡Avanza, maestrito!",
	"¡PIIP! ¡Muévete!",
	"¡Pérez, Pérez!",
]

@export_group("Comportamiento Especial")
@export var is_pumakatari := false
@export var is_micro := false
@export var bus_stop_interval := 20.0

static var night_mode_enabled := false

var current_speed := 0.0
## true mientras espera detenido por una cebra.
var halted_by_crosswalk := false
var _anim_time := 0.0
var _stopped_timer := 0.0
var _horn_cooldown := 0.0
var _hit_cooldown := 0.0
var _bus_stop_timer := 0.0
var _is_at_bus_stop := false
var _changing_lane := false
var _bubble_time := 0.0
var _overtaking := false
var _home_lane_y := 0.0
var _pass_x := 0.0
var _night_lights_node: Node2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var obstacle_detector: Area2D = $FrontDetector
@onready var speech_bubble: Node2D = $Globo
@onready var exhaust_particles: CPUParticles2D = get_node_or_null("ExhaustParticles")


func _enter_tree() -> void:
	if not all_vehicles.has(self):
		all_vehicles.append(self)


func _exit_tree() -> void:
	all_vehicles.erase(self)


func _ready() -> void:
	add_to_group("traffic")
	current_speed = cruising_speed
	if speech_bubble:
		speech_bubble.hide()
	if move_direction.x < 0:
		if sprite and not sprite.has_meta("prebaked_left"):
			sprite.flip_h = true
		if obstacle_detector:
			obstacle_detector.scale.x = -1.0
		if exhaust_particles:
			exhaust_particles.position.x = abs(exhaust_particles.position.x)
			exhaust_particles.direction.x = 1.0


func _physics_process(delta: float) -> void:
	var p := Player.instance
	var is_far := false
	if not GameManager.trailer_mode and is_instance_valid(p):
		var dist_x := absf(global_position.x - p.global_position.x)
		if dist_x > 600.0:
			if dist_x > 900.0 and despawn_on_exit:
				queue_free()
				return
			is_far = true

	halted_by_crosswalk = _must_stop_for_crosswalk()

	# Si está lejos pero debe frenar por paso de cebra o parada, frenar sin consultar detector de colisión
	if is_far:
		if halted_by_crosswalk or _is_at_bus_stop:
			current_speed = maxf(0.0, current_speed - deceleration * delta)
			if current_speed > 0.0:
				position.x += move_direction.x * current_speed * delta
			_handle_wrapping()
			return
		else:
			_anim_time += delta
			current_speed = cruising_speed
			position.x += move_direction.x * current_speed * delta
			_handle_wrapping()
			return

	_anim_time += delta
	_horn_cooldown = maxf(0.0, _horn_cooldown - delta)
	_hit_cooldown = maxf(0.0, _hit_cooldown - delta)
	if _bubble_time > 0.0:
		_bubble_time -= delta
		if _bubble_time <= 0.0 and speech_bubble:
			speech_bubble.hide()
	if is_pumakatari:
		_process_pumakatari_stops(delta)

	var blocker := _front_blocker()
	var target_speed := cruising_speed
	if blocker != null or _is_at_bus_stop or halted_by_crosswalk:
		target_speed = 0.0
		_stopped_timer += delta
		if blocker != null and blocker.is_in_group("traffic_obstacle"):
			_try_overtake(blocker)
		if _stopped_timer > 1.2 and _horn_cooldown <= 0.0 and not _is_at_bus_stop and not halted_by_crosswalk:
			_sound_horn()
		# Anti-deadlock: si lleva más de 3.5s detenido sin cruce ni parada de bus, destrabar avance
		if _stopped_timer > 3.5 and not _is_at_bus_stop and not halted_by_crosswalk:
			if blocker is TrafficVehicle:
				target_speed = 28.0
	else:
		_stopped_timer = 0.0
	if current_speed > 25.0 and _player_in_front() and _hit_cooldown <= 0.0:
		_hit_cooldown = 1.5
		_horn_cooldown = 0.0
		_sound_horn("¡PIIIP! ¡Fíjate, joven!")
		hit_player.emit(self)

	if current_speed < target_speed:
		current_speed = minf(target_speed, current_speed + acceleration * delta)
	elif current_speed > target_speed:
		current_speed = maxf(target_speed, current_speed - deceleration * delta)
	velocity = move_direction.normalized() * current_speed
	move_and_slide()
	if _overtaking and not _changing_lane and (global_position.x - _pass_x) * signf(move_direction.x) > 0.0:
		_return_to_lane()
	_handle_wrapping()
	_update_visuals()


## Primer cuerpo que bloquea el carril: otro vehículo, un peatón NPC cruzando o un obstáculo
## estacionado. Samuel no cuenta (los choferes no frenan por él).
func _front_blocker() -> Node2D:
	if obstacle_detector == null:
		return null
	var dir := signf(move_direction.x)
	for b in obstacle_detector.get_overlapping_bodies():
		if b == self or b is Player:
			continue
		# Rebasando tiene prioridad: los que vienen de frente le ceden el paso.
		if _overtaking and b is TrafficVehicle and signf(b.move_direction.x) != dir:
			continue
		# Comprobación direccional estricta: sólo cuerpos que estén estrictamente ADELANTE
		var rel_x := (b.global_position.x - global_position.x) * dir
		if rel_x <= 0.0:
			continue
		# Si es un vehículo que va en nuestro mismo sentido y está casi a la par o detrás, no frenar
		if b is TrafficVehicle:
			var b_veh := b as TrafficVehicle
			if signf(b_veh.move_direction.x) == dir and rel_x < 2.0:
				continue
		if b is CharacterBody2D or b.is_in_group("traffic_obstacle"):
			return b
	return null


func _player_in_front() -> bool:
	if obstacle_detector == null:
		return false
	for b in obstacle_detector.get_overlapping_bodies():
		if b is Player:
			return true
	return false


## Rebasa un obstáculo estacionado por el carril alternativo si está libre en una ventana amplia.
func _try_overtake(obstacle: Node2D) -> void:
	if _changing_lane or _overtaking or is_nan(alt_lane_y) or _stopped_timer < 0.35:
		return
	var dir := signf(move_direction.x)
	for v in all_vehicles:
		if v == self or not is_instance_valid(v):
			continue
		var ahead: float = (v.global_position.x - global_position.x) * dir
		if absf(v.global_position.y - alt_lane_y) < 14.0 and ahead > -60.0 and ahead < 250.0:
			return
	var obstacle_half: float = obstacle.get_meta("half_length", 64.0)
	_home_lane_y = global_position.y
	_pass_x = obstacle.global_position.x + dir * (obstacle_half + half_length() + 30.0)
	_overtaking = true
	_changing_lane = true
	var tween := create_tween()
	tween.tween_property(self, "position:y", alt_lane_y, 0.5).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func(): _changing_lane = false)


func _return_to_lane() -> void:
	_changing_lane = true
	var tween := create_tween()
	tween.tween_property(self, "position:y", _home_lane_y, 0.5).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func():
		_changing_lane = false
		_overtaking = false)


## Mitad del largo visible del vehículo (para saber dónde está su parachoques).
func half_length() -> float:
	if sprite and sprite.texture:
		return sprite.texture.get_width() / float(maxi(sprite.hframes, 1)) * 0.5
	return 32.0


## Frena antes de un paso peatonal cuando su cebra sostiene el cartel de PARE.
## Si el parachoques ya pisa la cebra, sigue de largo para despejarla.
func _must_stop_for_crosswalk() -> bool:
	var dir := signf(move_direction.x)
	if dir == 0.0:
		return false
	var front := global_position.x + dir * half_length()
	var braking := current_speed * current_speed / (2.0 * maxf(deceleration, 1.0)) + 4.0
	for node in Crosswalk.all_crosswalks:
		if not is_instance_valid(node):
			continue
		# Si la cebra no está activa ni tiene peatones cruzando, no frenamos
		if not node.is_active() and not node.has_pedestrian():
			continue
		if absf(global_position.y - node.global_position.y) > node.half_height:
			continue
		var near_edge: float = node.global_position.x - dir * node.half_width
		var gap := (near_edge - front) * dir
		var threshold := (CROSSWALK_STOP_GAP + 26.0) if halted_by_crosswalk else (CROSSWALK_STOP_GAP + braking)
		if gap > -14.0 and gap < threshold:
			return true
	return false


func _sound_horn(forced := "") -> void:
	_horn_cooldown = randf_range(2.5, 4.5)
	var txt := forced
	if txt.is_empty():
		txt = horn_sound_text
		if randf() < 0.45 and horn_lines.size() > 0:
			txt = horn_lines[randi() % horn_lines.size()]
	if speech_bubble:
		speech_bubble.text = txt
		speech_bubble.show()
		_bubble_time = 1.6
	vehicle_honked.emit(txt)


func _process_pumakatari_stops(delta: float) -> void:
	_bus_stop_timer += delta
	if _is_at_bus_stop:
		if _bus_stop_timer >= 3.0:
			_is_at_bus_stop = false
			_bus_stop_timer = 0.0
			if speech_bubble:
				speech_bubble.hide()
	elif _bus_stop_timer >= bus_stop_interval:
		_is_at_bus_stop = true
		_bus_stop_timer = 0.0
		if speech_bubble:
			speech_bubble.text = "Parada PumaKatari"
			speech_bubble.show()


func _handle_wrapping() -> void:
	if despawn_on_exit:
		if (move_direction.x > 0 and global_position.x > wrap_right_x) or (move_direction.x < 0 and global_position.x < wrap_left_x):
			queue_free()
		return
	if move_direction.x > 0 and global_position.x > wrap_right_x:
		global_position.x = wrap_left_x
	elif move_direction.x < 0 and global_position.x < wrap_left_x:
		global_position.x = wrap_right_x
	elif move_direction.x < 0 and exit_left_x > -INF:
		var to_exit := global_position.x - exit_left_x
		modulate.a = clampf(to_exit / 48.0, 0.0, 1.0)
		if to_exit <= 0.0:
			global_position.x = wrap_right_x
			modulate.a = 1.0


func _update_visuals() -> void:
	if sprite == null:
		return
	if current_speed > 5.0:
		# Suspensión ligera sobre el adoquín y ruedas girando
		sprite.position.y = roundf(sin(_anim_time * 14.0) * 0.6)
		if sprite.hframes > 1:
			sprite.frame = int(_anim_time * (current_speed / 10.0)) % sprite.hframes
	else:
		sprite.position.y = 0.0
	if is_micro and exhaust_particles:
		exhaust_particles.emitting = current_speed > 10.0


# --- Fábrica ----------------------------------------------------------------------------

const KINDS := {
	"minibus_131": {"tex": "minibus_131", "speed": Vector2(92, 104)},
	"minibus_verde": {"tex": "minibus_verde", "speed": Vector2(96, 112)},
	"minibus_celeste": {"tex": "minibus_celeste", "speed": Vector2(96, 112)},
	"minibus_rojo": {"tex": "minibus_rojo", "speed": Vector2(94, 110)},
	"taxi_blanco": {"tex": "taxi_blanco", "speed": Vector2(112, 130)},
	"taxi_radio": {"tex": "taxi_radio", "speed": Vector2(112, 130)},
	"auto_rojo": {"tex": "auto_rojo", "speed": Vector2(102, 122)},
	"auto_gris": {"tex": "auto_gris", "speed": Vector2(102, 122)},
	"auto_verde": {"tex": "auto_verde", "speed": Vector2(102, 122)},
	"auto_beige": {"tex": "auto_beige", "speed": Vector2(102, 122)},
	"vagoneta_plata": {"tex": "vagoneta_plata", "speed": Vector2(104, 120)},
	"vagoneta_valdivia": {"tex": "vagoneta_valdivia", "speed": Vector2(100, 116)},
	"micro_azul": {"tex": "micro_azul", "speed": Vector2(80, 92), "micro": true},
	"micro_rojo": {"tex": "micro_rojo", "speed": Vector2(80, 92), "micro": true},
	"pumakatari": {"tex": "pumakatari", "speed": Vector2(72, 82), "puma": true},
}


## Crea un vehículo listo para añadir al árbol. El origen queda en la línea de las ruedas.
static func create(kind: String, direction: int) -> TrafficVehicle:
	var spec: Dictionary = KINDS.get(kind, KINDS["taxi_blanco"])
	# Hacia la izquierda se usa la hoja "_izq" (dibujada mirando a la izquierda, letreros legibles).
	var tex: Texture2D = load("res://assets/sprites/vehicles/v2/%s%s.png" % [spec["tex"], "_izq" if direction < 0 else ""])
	var v := TrafficVehicle.new()
	v.name = kind
	v.collision_layer = 2
	# Sin choques físicos: los detectores frontales manejan las distancias.
	v.collision_mask = 0
	v.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	v.move_direction = Vector2(direction, 0)
	v.cruising_speed = randf_range(spec["speed"].x, spec["speed"].y)
	v.is_micro = spec.get("micro", false)
	v.is_pumakatari = spec.get("puma", false)
	if kind.begins_with("minibus"):
		v.horn_lines.assign(["¡Pérez, Pérez, sube!", "¡Al fondo hay asiento!", "¡Avanza, maestrito!", "¡PIIP-PIIP!"])
	elif kind.begins_with("taxi"):
		v.horn_lines.assign(["¡Taxi, taxi!", "¡BEEP-BEEP!", "¡Apura, maestrito!"])
	elif v.is_micro:
		v.horn_sound_text = "¡MHOOOO-PIIP!"
		v.horn_lines.assign(["¡MHOOO! ¡Abran paso!", "¡Bajan en la Pérez!"])
	elif v.is_pumakatari:
		v.horn_sound_text = "¡HONK-HONK!"
		v.horn_lines.assign(["¡HONK-HONK!", "Próxima parada: Pérez"])
	var w := tex.get_width() / 2.0
	var h := float(tex.get_height())
	var s := Sprite2D.new()
	s.name = "Sprite2D"
	s.texture = tex
	s.hframes = 2
	s.offset = Vector2(0, -h / 2.0 + 1.0)
	if direction < 0:
		s.set_meta("prebaked_left", true)
	v.add_child(s)
	var body := CollisionShape2D.new()
	var body_rect := RectangleShape2D.new()
	# Cuerpo con profundidad: Samuel choca contra el vehículo (no lo atraviesa).
	body_rect.size = Vector2(w - 8.0, 18)
	body.shape = body_rect
	body.position = Vector2(0, -9)
	v.add_child(body)
	var det := Area2D.new()
	det.name = "FrontDetector"
	det.collision_layer = 0
	det.collision_mask = 3
	var det_shape := CollisionShape2D.new()
	var det_rect := RectangleShape2D.new()
	det_rect.size = Vector2(46, 26)
	det_shape.shape = det_rect
	det_shape.position = Vector2(w / 2.0 + 20.0, -9)
	det.add_child(det_shape)
	v.add_child(det)
	var bubble := SpeechBubble.new()
	bubble.name = "Globo"
	bubble.position = Vector2(0, -h - 2.0)
	v.add_child(bubble)

	v._setup_night_lights(w, direction)
	if night_mode_enabled:
		v.set_night_lights(true)

	return v


func _setup_night_lights(vehicle_width: float, direction: int) -> void:
	_night_lights_node = Node2D.new()
	_night_lights_node.name = "NightLights"
	_night_lights_node.visible = false
	add_child(_night_lights_node)

	var dir_sign := 1.0 if direction >= 0 else -1.0
	var front_x := (vehicle_width * 0.5) * dir_sign
	var rear_x := (-vehicle_width * 0.5) * dir_sign

	# 1. Haz de luz visible (Polígono cono aditivo)
	var cone := Polygon2D.new()
	cone.name = "HeadlightCone"
	var cone_length := 90.0 * dir_sign
	var p0 := Vector2(front_x, -7.0)
	var p1 := Vector2(front_x + cone_length, -22.0)
	var p2 := Vector2(front_x + cone_length, 8.0)
	cone.polygon = PackedVector2Array([p0, p1, p2])
	cone.color = Color(1.0, 0.96, 0.75, 0.22)
	_night_lights_node.add_child(cone)

	# 2. Luz real sobre el asfalto (PointLight2D)
	var light_tex := load("res://assets/sprites/lights/light_radial_128.png") as Texture2D
	if light_tex:
		var headlight := PointLight2D.new()
		headlight.name = "HeadlightPoint"
		headlight.texture = light_tex
		headlight.texture_scale = 1.3
		headlight.color = Color(1.0, 0.95, 0.72, 0.9)
		headlight.energy = 1.2
		headlight.position = Vector2(front_x + 40.0 * dir_sign, -4.0)
		_night_lights_node.add_child(headlight)

		# 3. Luz trasera roja (PointLight2D pequeña)
		var taillight := PointLight2D.new()
		taillight.name = "TaillightPoint"
		taillight.texture = light_tex
		taillight.texture_scale = 0.4
		taillight.color = Color(1.0, 0.15, 0.1, 0.85)
		taillight.energy = 0.9
		taillight.position = Vector2(rear_x - 4.0 * dir_sign, -7.0)
		_night_lights_node.add_child(taillight)

	# 4. Puntos rojos visibles en la carrocería trasera
	var red_dots := Polygon2D.new()
	red_dots.name = "TailDots"
	red_dots.polygon = PackedVector2Array([
		Vector2(rear_x, -11.0), Vector2(rear_x, -5.0),
		Vector2(rear_x - 3.0 * dir_sign, -5.0), Vector2(rear_x - 3.0 * dir_sign, -11.0)
	])
	red_dots.color = Color(1.0, 0.15, 0.1, 0.95)
	_night_lights_node.add_child(red_dots)


func set_night_lights(enabled: bool) -> void:
	if is_instance_valid(_night_lights_node):
		_night_lights_node.visible = enabled


static func set_global_night_lights(_tree: SceneTree, enabled: bool) -> void:
	night_mode_enabled = enabled
	for node in all_vehicles:
		if is_instance_valid(node):
			node.set_night_lights(enabled)

