class_name NPCAbuelitoPalomas
extends CharacterBody2D
## NPC Abuelito Alimentando Palomas ("El Don de San Pedro") para Contra-Ruta.
##
## Comportamiento:
## - Permanece sentado en su banca de plaza o camina tranquilamente con su traje antiguo y borsalino.
## - Tira migas de pan marraqueta de su bolsa de papel al suelo.
## - Pequeñas palomas picotean a sus pies.
## - Si Samuel o el perro corren cerca a gran velocidad, las palomas se asustan y salen volando en bandada.
## - Diálogos nostálgicos sobre La Paz de antes.

enum State {
	FEEDING_SEATED, # Sentado en banca arrojando migas
	WATCHING_PIGEONS,# Mirando a las palomas con calma
	WALKING_GENTLE   # Caminando despacito con las manos en la espalda
}

const ROW_WALK_FRONT := 0
const ROW_WALK_UP := 1
const ROW_WALK_SIDE := 2
const ROW_FEEDING := 3
const ROW_IDLE_DOWN := 4
const ROW_WATCHING := 7
const COLUMNS := 4

@export var speed := 18.0
@export var wander_radius := 40.0

@export_group("Diálogos Nostálgicos")
@export var dialogue_lines: Array[String] = [
	"Antes La Paz era más tranquila... ahora puro ruido de motores y bocinazos.",
	"Estas palomitas de la plaza son mis únicas amigas a estas horas.",
	"Con cuidado, hijo... no me asustes a las palomas con tus apuros.",
	"En mis tiempos el tranvía bajaba hasta Obrajes... qué tiempos aquellos, joven.",
	"Toma, palomita... pan marraqueta de ayer. Para ustedes todo es bendición."
]

var state: State = State.FEEDING_SEATED
var spawn_position := Vector2.ZERO
var _state_timer := 0.0
var _anim_time := 0.0
var _move_direction := Vector2.ZERO
var _player_in_range: CharacterBody2D = null
var _is_interacting := false
var pigeons_scared := false
var _scare_cooldown := 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var speech_bubble: Node2D = $Globo
@onready var interaction_area: Area2D = $InteractionArea
@onready var pigeon_scare_area: Area2D = $PigeonScareArea
@onready var pigeons_node: Node2D = $PalomasGroup


func _ready() -> void:
	spawn_position = global_position
	if speech_bubble:
		speech_bubble.hide()
	if interaction_area:
		interaction_area.body_entered.connect(func(b): if b is Player or b.name == "Player": _player_in_range = b as CharacterBody2D)
		interaction_area.body_exited.connect(func(b): if b == _player_in_range: _player_in_range = null)
	if pigeon_scare_area:
		pigeon_scare_area.body_entered.connect(_on_threat_entered)
		
	_enter_feeding(randf_range(6.0, 10.0))


func _unhandled_input(event: InputEvent) -> void:
	if _player_in_range == null or _is_interacting:
		return
	if event.is_action_pressed("interact"):
		interact_with_player(_player_in_range)
		get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	_state_timer -= delta
	_anim_time += delta
	
	if _scare_cooldown > 0.0:
		_scare_cooldown -= delta
		if _scare_cooldown <= 0.0:
			_reset_pigeons()
			
	if _is_interacting:
		velocity = Vector2.ZERO
		if _state_timer <= 0.0:
			_finish_interaction()
	else:
		match state:
			State.FEEDING_SEATED, State.WATCHING_PIGEONS:
				velocity = Vector2.ZERO
				if _state_timer <= 0.0:
					_decide_next_action()
			State.WALKING_GENTLE:
				_process_walking()
				if _state_timer <= 0.0:
					_decide_next_action()
					
	var moving := velocity != Vector2.ZERO
	if moving:
		_update_facing(velocity)
		move_and_slide()
		
	_update_animation()
	_update_pigeons(delta)


func _process_walking() -> void:
	if wander_radius > 0.0:
		var dist := global_position.distance_to(spawn_position)
		if dist > wander_radius:
			_move_direction = (spawn_position - global_position).normalized()
	velocity = _move_direction * speed


func _decide_next_action() -> void:
	var roll := randf()
	if roll < 0.50:
		_enter_feeding(randf_range(6.0, 11.0))
	elif roll < 0.80:
		_enter_watching(randf_range(4.0, 8.0))
	else:
		_enter_walking(randf_range(2.0, 4.0))


func say(line: String, seconds := 2.5) -> void:
	if speech_bubble:
		speech_bubble.text = line
		speech_bubble.show()
		var tw := create_tween()
		tw.tween_interval(seconds)
		tw.tween_callback(speech_bubble.hide)


func set_feeding(duration := 8.0) -> void:
	_enter_feeding(duration)


func _enter_feeding(duration: float) -> void:
	state = State.FEEDING_SEATED
	_state_timer = duration
	velocity = Vector2.ZERO


func _enter_watching(duration: float) -> void:
	state = State.WATCHING_PIGEONS
	_state_timer = duration
	velocity = Vector2.ZERO


func _enter_walking(duration: float) -> void:
	state = State.WALKING_GENTLE
	_state_timer = duration
	var angle := randf() * TAU
	_move_direction = Vector2(cos(angle), sin(angle))


func _update_facing(vel: Vector2) -> void:
	if abs(vel.x) > 1.0 and sprite:
		sprite.flip_h = vel.x < 0.0


func _update_animation() -> void:
	if sprite == null:
		return
	
	var row := ROW_FEEDING
	var fps := 3.0
	
	match state:
		State.WALKING_GENTLE:
			if abs(velocity.x) > abs(velocity.y):
				row = ROW_WALK_SIDE
			elif velocity.y < 0.0:
				row = ROW_WALK_UP
			else:
				row = ROW_WALK_FRONT
			fps = 4.0
		State.FEEDING_SEATED:
			row = ROW_FEEDING
			fps = 3.0
		State.WATCHING_PIGEONS:
			row = ROW_WATCHING
			fps = 2.0
			
	var frame_idx := int(_anim_time * fps) % COLUMNS
	sprite.frame = row * COLUMNS + frame_idx


func _on_threat_entered(body: Node2D) -> void:
	# Si entra corriendo el jugador o el perro, espantar palomas
	if body is CharacterBody2D:
		var spd = (body as CharacterBody2D).velocity.length()
		if spd > 50.0 or body.name == "NPCDog":
			_scare_pigeons()


func _scare_pigeons() -> void:
	if pigeons_scared:
		return
	pigeons_scared = true
	_scare_cooldown = 12.0
	if speech_bubble and randf() < 0.6:
		speech_bubble.text = "¡Cuidado, joven! ¡Las vas a espantar!"
		speech_bubble.show()


func _reset_pigeons() -> void:
	pigeons_scared = false
	if pigeons_node:
		for p in pigeons_node.get_children():
			p.position = p.get_meta("origin_pos", Vector2.ZERO)
			p.modulate.a = 1.0


func _update_pigeons(delta: float) -> void:
	if pigeons_node == null:
		return
	if pigeons_scared:
		# Palomas vuelan hacia arriba y desaparecen
		for p in pigeons_node.get_children():
			p.position += Vector2(randf_range(-10, 10), -70) * delta
			p.modulate.a = maxf(0.0, p.modulate.a - delta * 0.8)


func interact_with_player(player: CharacterBody2D) -> void:
	_is_interacting = true
	_state_timer = 4.0
	velocity = Vector2.ZERO
	
	if player and sprite:
		sprite.flip_h = (player.global_position.x < global_position.x)
		
	if speech_bubble and dialogue_lines.size() > 0:
		var line = dialogue_lines[randi() % dialogue_lines.size()]
		speech_bubble.text = line
		speech_bubble.show()


func _finish_interaction() -> void:
	_is_interacting = false
	if speech_bubble:
		speech_bubble.hide()
	_decide_next_action()
