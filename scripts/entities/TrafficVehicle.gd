class_name TrafficVehicle
extends CharacterBody2D
## Base class para los vehículos de tráfico paceño en Contra-Ruta.
## Soporta Minibuses Hiace, Micros clásicos, Taxis y buses PumaKatari.
##
## Características:
## - Desplazamiento horizontal por calzada (derecha o izquierda).
## - Detección de peatones y obstáculos frontales con frenado suave.
## - Bocinazos auténticos paceños ("¡PIIP-PIIP!") mediante SpeechBubble.
## - Animación de suspensión/ruedas en movimiento.
## - Reaparición (wrap) en los extremos del mapa.
## - Efectos específicos: humo para micro, paradas para PumaKatari.

signal vehicle_honked(text: String)

@export_group("Movimiento y Calzada")
@export var move_direction: Vector2 = Vector2.RIGHT
@export var cruising_speed := 75.0
@export var acceleration := 120.0
@export var deceleration := 240.0
@export var wrap_left_x := -150.0
@export var wrap_right_x := 1150.0

@export_group("Bocina y Diálogos")
@export var horn_sound_text := "¡PIIP-PIIP!"
@export var horn_lines: Array[String] = [
	"¡PIIP-PIIP! ¡Cuidado!",
	"¡Péeeeeeerez! ¡San Pedro!",
	"¡PIIP! ¡Avanza casero!",
	"¡PIII-PIIP! ¡Al fondo hay sitio!"
]

@export_group("Comportamiento Especial")
@export var is_pumakatari := false
@export var is_micro := false
@export var bus_stop_interval := 20.0

var current_speed := 0.0
var _anim_time := 0.0
var _stopped_timer := 0.0
var _horn_cooldown := 0.0
var _bus_stop_timer := 0.0
var _is_at_bus_stop := false

@onready var sprite: Sprite2D = $Sprite2D
@onready var obstacle_detector: Area2D = $FrontDetector
@onready var speech_bubble: Node2D = $Globo
@onready var exhaust_particles: CPUParticles2D = get_node_or_null("ExhaustParticles")


func _ready() -> void:
	current_speed = cruising_speed
	if speech_bubble:
		speech_bubble.hide()
	if obstacle_detector:
		obstacle_detector.body_entered.connect(_on_obstacle_detected)
		obstacle_detector.body_exited.connect(_on_obstacle_cleared)
	
	# Ajustar dirección visual del sprite según move_direction
	if move_direction.x < 0:
		if sprite:
			sprite.flip_h = true
		if obstacle_detector:
			obstacle_detector.scale.x = -1.0
		if exhaust_particles:
			exhaust_particles.position.x = abs(exhaust_particles.position.x)
			exhaust_particles.direction.x = 1.0


func _physics_process(delta: float) -> void:
	_anim_time += delta
	if _horn_cooldown > 0.0:
		_horn_cooldown -= delta
		
	# Lógica PumaKatari (parada periódica de pasajeros)
	if is_pumakatari:
		_process_pumakatari_stops(delta)
		
	var has_obstacle := _check_obstacle()
	var target_speed := cruising_speed
	
	if has_obstacle or _is_at_bus_stop:
		target_speed = 0.0
		_stopped_timer += delta
		if _stopped_timer > 0.8 and _horn_cooldown <= 0.0 and not _is_at_bus_stop:
			_sound_horn()
	else:
		_stopped_timer = 0.0
		
	if current_speed < target_speed:
		current_speed = minf(target_speed, current_speed + acceleration * delta)
	elif current_speed > target_speed:
		current_speed = maxf(target_speed, current_speed - deceleration * delta)
		
	velocity = move_direction.normalized() * current_speed
	move_and_slide()
	
	_handle_wrapping()
	_update_visuals(delta)


func _check_obstacle() -> bool:
	if obstacle_detector == null:
		return false
	var bodies = obstacle_detector.get_overlapping_bodies()
	for b in bodies:
		if b != self and (b is CharacterBody2D or b is Player):
			return true
	return false


func _sound_horn() -> void:
	_horn_cooldown = randf_range(2.5, 4.5)
	var txt = horn_sound_text
	if randf() < 0.4 and horn_lines.size() > 0:
		txt = horn_lines[randi() % horn_lines.size()]
		
	if speech_bubble:
		speech_bubble.text = txt
		speech_bubble.show()
		get_tree().create_timer(1.8).timeout.connect(func(): if speech_bubble: speech_bubble.hide())
	vehicle_honked.emit(txt)


func _process_pumakatari_stops(delta: float) -> void:
	_bus_stop_timer += delta
	if not _is_at_bus_stop and _bus_stop_timer >= bus_stop_interval:
		_is_at_bus_stop = true
		_bus_stop_timer = 0.0
		if speech_bubble:
			speech_bubble.text = "Parada PumaKatari: Subida y bajada"
			speech_bubble.show()
		get_tree().create_timer(4.0).timeout.connect(func():
			_is_at_bus_stop = false
			if speech_bubble:
				speech_bubble.hide()
		)


func _handle_wrapping() -> void:
	if move_direction.x > 0 and global_position.x > wrap_right_x:
		global_position.x = wrap_left_x
	elif move_direction.x < 0 and global_position.x < wrap_left_x:
		global_position.x = wrap_right_x


func _update_visuals(delta: float) -> void:
	if sprite == null:
		return
	# Suspensión ligera en baches de adoquín paceño
	if current_speed > 5.0:
		var bounce := sin(_anim_time * 14.0) * 0.7
		sprite.position.y = bounce
		if sprite.hframes > 1:
			var frame_idx = int(_anim_time * (current_speed / 12.0)) % sprite.hframes
			sprite.frame = frame_idx
	else:
		sprite.position.y = 0.0
		
	if is_micro and exhaust_particles:
		exhaust_particles.emitting = (current_speed > 10.0)


func _on_obstacle_detected(_body: Node2D) -> void:
	pass


func _on_obstacle_cleared(_body: Node2D) -> void:
	pass
