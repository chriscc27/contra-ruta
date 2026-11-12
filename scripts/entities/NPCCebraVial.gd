class_name NPCCebraVial
extends CharacterBody2D
## NPC Cebra Vial Paceña para Contra-Ruta.
##
## Comportamiento:
## - Se ubica en cruces peatonales o cerca de la calzada.
## - Alterna entre bailar dirigiendo el tráfico, mostrar el cartel de PARE,
##   y caminar saltando alegremente.
## - Habilidad especial: Si Samuel tiene sospecha y se acerca a la cebra,
##   ésta hace gestos de calma y reduce su nivel de sospecha.

enum State {
	DANCING,     # Bailando / dirigiendo tráfico
	WALKING,     # Caminar saltando alegre
	HOLD_SIGN,   # Sosteniendo cartel de PARE / señal de calma
	IDLE         # Atenta mirando el cruce
}

const ROW_WALK_FRONT := 0
const ROW_WALK_UP := 1
const ROW_WALK_SIDE := 2
const ROW_DANCE := 3
const ROW_IDLE_DOWN := 4
const ROW_SIGN := 7
const COLUMNS := 4

signal traffic_halt(duration: float)

const HALT_DURATION := 7.0

@export var speed := 50.0
@export var wander_radius := 80.0
@export var calm_radius := 45.0
## Sospecha que calma cada vez que Samuel se le acerca (0 lo desactiva).
@export var calm_amount := 12.0
## Paso peatonal que controla. Si existe, al pedirle paso detiene el tráfico.
var crosswalk: Crosswalk:
	set(value):
		if crosswalk and is_instance_valid(crosswalk) and crosswalk.halt_started.is_connected(_on_crosswalk_halt_started):
			crosswalk.halt_started.disconnect(_on_crosswalk_halt_started)
		crosswalk = value
		if crosswalk and is_instance_valid(crosswalk) and not crosswalk.halt_started.is_connected(_on_crosswalk_halt_started):
			crosswalk.halt_started.connect(_on_crosswalk_halt_started)
var _halt_time := 0.0

@export_group("Diálogos")
@export var dialogue_lines: Array[String] = [
	"¡Pise la línea de cebra, caserito!",
	"¡Tranquilo joven, respire hondo y cruce con calma!",
	"¡La prisa es enemiga de la vida!",
	"¡Sonría, que La Paz es una maravilla!",
	"¡Paso a los peatones primero, maestro chofer!"
]

var state: State = State.DANCING
var spawn_position := Vector2.ZERO
var _state_timer := 0.0
var _anim_time := 0.0
var _calm_cooldown := 0.0
var _move_direction := Vector2.ZERO
var _player_in_range: CharacterBody2D = null
var _is_interacting := false

@onready var sprite: Sprite2D = $Sprite2D
@onready var speech_bubble: Node2D = $Globo
@onready var interaction_area: Area2D = $InteractionArea


func _ready() -> void:
	spawn_position = global_position
	if speech_bubble:
		speech_bubble.hide()
	if interaction_area:
		interaction_area.body_entered.connect(func(b): if b is Player or b.name == "Player": _player_in_range = b as CharacterBody2D)
		interaction_area.body_exited.connect(func(b): if b == _player_in_range: _player_in_range = null)
		
	_enter_dancing(randf_range(3.0, 6.0))


func _unhandled_input(event: InputEvent) -> void:
	if _player_in_range == null or _is_interacting:
		return
	if event.is_action_pressed("interact"):
		interact_with_player(_player_in_range)
		get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	_state_timer -= delta
	_anim_time += delta
	_calm_cooldown -= delta

	# Efecto pasivo de calma
	if _player_in_range and _calm_cooldown <= 0.0 and calm_amount > 0.0:
		_check_calm_player()

	if _halt_time > 0.0:
		# Sostiene el PARE quieta en la esquina hasta que se acabe el tiempo.
		_halt_time -= delta
		state = State.HOLD_SIGN
		velocity = Vector2.ZERO
		if _halt_time <= 0.0:
			_halt_time = 0.0
			if speech_bubble:
				speech_bubble.hide()
			_enter_dancing(randf_range(2.0, 4.0))
	elif _is_interacting:
		velocity = Vector2.ZERO
		if _state_timer <= 0.0:
			_finish_interaction()
	else:
		match state:
			State.DANCING, State.HOLD_SIGN, State.IDLE:
				velocity = Vector2.ZERO
				if _state_timer <= 0.0:
					_decide_next_action()
			State.WALKING:
				_process_walking()
				if _state_timer <= 0.0:
					_decide_next_action()
					
	var moving := velocity != Vector2.ZERO
	if moving:
		_update_facing(velocity)
		move_and_slide()
		
	_update_animation()


func _process_walking() -> void:
	if wander_radius > 0.0:
		var dist := global_position.distance_to(spawn_position)
		if dist > wander_radius:
			_move_direction = (spawn_position - global_position).normalized()
	velocity = _move_direction * speed


func _decide_next_action() -> void:
	var roll := randf()
	if roll < 0.45:
		_enter_dancing()
	elif roll < 0.70:
		_enter_holding_sign()
	elif roll < 0.90:
		_enter_walking()
	else:
		_enter_idle()


func _enter_dancing(dur: float = -1.0) -> void:
	state = State.DANCING
	velocity = Vector2.ZERO
	_anim_time = 0.0
	_state_timer = dur if dur > 0.0 else randf_range(4.0, 7.0)


func _enter_holding_sign(dur: float = -1.0) -> void:
	state = State.HOLD_SIGN
	velocity = Vector2.ZERO
	_anim_time = 0.0
	_state_timer = dur if dur > 0.0 else randf_range(3.0, 5.0)


func _enter_walking() -> void:
	state = State.WALKING
	var angle := randf_range(0.0, TAU)
	_move_direction = Vector2(cos(angle), sin(angle)).normalized()
	_anim_time = 0.0
	_state_timer = randf_range(2.0, 4.0)


func _enter_idle(dur: float = -1.0) -> void:
	state = State.IDLE
	velocity = Vector2.ZERO
	_anim_time = 0.0
	_state_timer = dur if dur > 0.0 else randf_range(1.5, 3.0)


func _check_calm_player() -> void:
	var gm = Engine.get_singleton("GameManager") if Engine.has_singleton("GameManager") else null
	if not gm:
		gm = get_node_or_null("/root/GameManager")
	if gm and "suspicion" in gm and gm.suspicion > 0.0:
		gm.add_suspicion(-calm_amount)
		_calm_cooldown = 1.8
		if _halt_time <= 0.0:
			_enter_holding_sign(2.5)


## Samuel le pide paso (E): levanta el cartel de PARE y frena el tráfico del cruce.
func call_for_crossing(duration: float = HALT_DURATION) -> void:
	_halt_time = duration
	_is_interacting = false
	state = State.HOLD_SIGN
	_anim_time = 0.0
	velocity = Vector2.ZERO
	if speech_bubble:
		speech_bubble.text = "¡PARE! ¡Pase, vecino!"
		speech_bubble.show()
	if crosswalk:
		crosswalk.activate(duration)
	traffic_halt.emit(duration)


func _on_crosswalk_halt_started(duration: float) -> void:
	if _halt_time > 0.0:
		return
	_halt_time = duration
	_is_interacting = false
	state = State.HOLD_SIGN
	_anim_time = 0.0
	velocity = Vector2.ZERO
	if speech_bubble:
		speech_bubble.text = "¡PARE! ¡Pase, vecino!"
		speech_bubble.show()


func is_holding_traffic() -> bool:
	return _halt_time > 0.0


func interact_with_player(player: Node2D) -> void:
	_is_interacting = true
	_state_timer = 2.6
	velocity = Vector2.ZERO
	if player:
		sprite.flip_h = (player.global_position.x < global_position.x)
	if speech_bubble and not dialogue_lines.is_empty():
		speech_bubble.text = dialogue_lines.pick_random()
		speech_bubble.show()


func _finish_interaction() -> void:
	_is_interacting = false
	if speech_bubble:
		speech_bubble.hide()
	_decide_next_action()


func _update_facing(dir: Vector2) -> void:
	if absf(dir.x) > 2.0:
		sprite.flip_h = dir.x < 0.0


func _update_animation() -> void:
	var row := ROW_DANCE
	var fps := 6.0
	
	match state:
		State.WALKING:
			if absf(velocity.x) > absf(velocity.y):
				row = ROW_WALK_SIDE
			elif velocity.y < 0.0:
				row = ROW_WALK_UP
			else:
				row = ROW_WALK_FRONT
			fps = 7.0
		State.DANCING:
			row = ROW_DANCE
			fps = 6.0
		State.HOLD_SIGN:
			row = ROW_SIGN
			fps = 4.0
		State.IDLE:
			row = ROW_IDLE_DOWN
			fps = 3.0
			
	var col := int(_anim_time * fps) % COLUMNS
	sprite.frame = row * COLUMNS + col
