class_name SemaforoIntersection
extends Node2D
## Cruce transversal real sobre El Prado (Av. 16 de Julio) en Calle Bueno.
## Sincroniza 4 postes de semáforo animado, 2 pasos peatonales (3 carriles Norte + 3 carriles Sur),
## líneas visuales de detención y control de cruce seguro para el jugador.

signal phase_changed(ped_green: bool)

enum Phase { AV_GREEN, AV_AMBER, PED_GREEN }

const SEMAFORO_TEX := preload("res://assets/sprites/props/city/semaforo_hoja.png")
const AV_GREEN_DUR := 10.0
const AV_AMBER_DUR := 2.0
const PED_GREEN_DUR := 8.0

var street_name := "C. BUENO"
var center_x := 1536.0
var half_width := 64.0
var north_road_y := 352.0
var south_road_y := 704.0
var road_half_h := 64.0

var phase: Phase = Phase.AV_GREEN
var _timer := AV_GREEN_DUR
var north_cw: Crosswalk
var south_cw: Crosswalk
var _poles: Array[Sprite2D] = []
var _audio: Node
var player_ref: Player


static func create_intersection(x_center: float, title: String, offset_sec: float, custom_half_w: float, world_parent: Node2D, overlay_parent: DayLevel, audio_node: Node) -> SemaforoIntersection:
	var s := SemaforoIntersection.new()
	s.name = "Cruce_" + title.replace(" ", "_").replace(".", "")
	s.center_x = x_center
	s.street_name = title
	s.half_width = custom_half_w
	s._audio = audio_node
	s.setup(world_parent, overlay_parent, offset_sec)
	return s


func setup(world_parent: Node2D, overlay_parent: DayLevel, offset_sec: float) -> void:
	north_cw = Crosswalk.new()
	north_cw.position = Vector2(center_x, north_road_y)
	north_cw.half_width = half_width
	north_cw.half_height = road_half_h
	overlay_parent.add_ground_overlay(north_cw)
	overlay_parent.crosswalks.append(north_cw)

	south_cw = Crosswalk.new()
	south_cw.position = Vector2(center_x, south_road_y)
	south_cw.half_width = half_width
	south_cw.half_height = road_half_h
	overlay_parent.add_ground_overlay(south_cw)
	overlay_parent.crosswalks.append(south_cw)

	# 4 postes de semáforo en las 4 esquinas del cruce (dentro de los límites de la cebra, sin tapar letreros)
	var pole_positions := [
		Vector2(center_x - half_width + 12.0, 278),
		Vector2(center_x + half_width - 12.0, 428),
		Vector2(center_x - half_width + 12.0, 628),
		Vector2(center_x + half_width - 12.0, 780),
	]
	for p_pos in pole_positions:
		var sp := Sprite2D.new()
		sp.texture = SEMAFORO_TEX
		sp.hframes = 4
		sp.frame = 0
		sp.position = p_pos
		sp.offset = Vector2(0, -34)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		world_parent.add_child(sp)
		_poles.append(sp)

	var total := AV_GREEN_DUR + AV_AMBER_DUR + PED_GREEN_DUR
	var t := fmod(maxf(0.0, offset_sec), total)
	if t < AV_GREEN_DUR:
		_enter_phase(Phase.AV_GREEN, AV_GREEN_DUR - t)
	elif t < AV_GREEN_DUR + AV_AMBER_DUR:
		_enter_phase(Phase.AV_AMBER, AV_GREEN_DUR + AV_AMBER_DUR - t)
	else:
		_enter_phase(Phase.PED_GREEN, total - t)


func request_pedestrian_phase() -> void:
	if phase == Phase.PED_GREEN:
		_timer = maxf(_timer, PED_GREEN_DUR)
		north_cw.activate(_timer)
		south_cw.activate(_timer)
	elif phase == Phase.AV_GREEN:
		_enter_phase(Phase.AV_AMBER, 1.0)
	if _audio and _audio.has_method("play"):
		_audio.play("blip")


func pedestrian_walk_allowed() -> bool:
	return phase == Phase.PED_GREEN or north_cw.is_active()


func _enter_phase(next_phase: Phase, custom_dur := -1.0) -> void:
	phase = next_phase
	match phase:
		Phase.AV_GREEN:
			_timer = AV_GREEN_DUR if custom_dur < 0.0 else custom_dur
			north_cw._halt_time = 0.0
			south_cw._halt_time = 0.0
		Phase.AV_AMBER:
			_timer = AV_AMBER_DUR if custom_dur < 0.0 else custom_dur
		Phase.PED_GREEN:
			_timer = PED_GREEN_DUR if custom_dur < 0.0 else custom_dur
			north_cw.activate(_timer + 0.3)
			south_cw.activate(_timer + 0.3)
	_sync_poles()
	phase_changed.emit(phase == Phase.PED_GREEN)


func _sync_poles() -> void:
	var f := 0
	if phase == Phase.AV_AMBER:
		f = 1
	elif phase == Phase.PED_GREEN:
		f = 3 if (_timer < 2.2 and int(_timer * 5.0) % 2 == 0) else 2
	for sp in _poles:
		if is_instance_valid(sp):
			sp.frame = f


func _process(delta: float) -> void:
	_timer -= delta
	if _timer <= 0.0:
		match phase:
			Phase.AV_GREEN:
				_enter_phase(Phase.AV_AMBER)
			Phase.AV_AMBER:
				_enter_phase(Phase.PED_GREEN)
			Phase.PED_GREEN:
				_enter_phase(Phase.AV_GREEN)
	elif phase == Phase.PED_GREEN and _timer < 2.4:
		_sync_poles()
