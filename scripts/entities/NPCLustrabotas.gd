class_name NPCLustrabotas
extends CharacterBody2D
## NPC Lustrabotas Paceño para Contra-Ruta.
##
## Comportamiento:
## - Alterna entre caminar buscando clientes con su cajón de lustrar,
##   quedarse parado llamando ("¡Lustre, jefe!"), y agacharse a lustrar
##   vigorosamente con su trapo y cepillos.
## - Si Samuel le habla (E / Z), se detiene, mira al jugador y ofrece información o lustrado.

enum State {
	IDLE,       # Parado llamando clientes con el trapo
	WALKING,    # Caminando con su cajón de madera
	SHINING     # Agachado lustrando vigorosamente sobre el cajón
}

const ROW_WALK_FRONT := 0
const ROW_WALK_UP := 1
const ROW_WALK_SIDE := 2
const ROW_SHINE := 3
const ROW_IDLE := 7
const COLUMNS := 4

@export var speed := 40.0
@export var wander_radius := 110.0
@export var can_shine_spot := true

@export_group("Diálogos")
@export var dialogue_lines: Array[String] = [
	"¿Lustre, jefe? Se lo dejo como espejo.",
	"Cuidado por la Pérez, jefe... andan de batida los pacos.",
	"¡Lustre, lustre! Pomada negra y café de primera.",
	"A dos pesitos nomás, caserito.",
	"Dicen que anoche pararon a un minibús en la autopista..."
]

var state: State = State.IDLE
var spawn_position := Vector2.ZERO
var _state_timer := 0.0
var _anim_time := 0.0
var _move_direction := Vector2.ZERO
var _player_in_range: CharacterBody2D = null
var _is_interacting := false

@onready var sprite: Sprite2D = $Sprite2D
@onready var speech_bubble: Node2D = $Globo
@onready var interaction_area: Area2D = $InteractionArea


func _ready() -> void:
	set_process_unhandled_input(false)
	spawn_position = global_position
	if speech_bubble:
		speech_bubble.hide()
	if interaction_area:
		interaction_area.body_entered.connect(func(b): if b is Player or b.name == "Player": _player_in_range = b as CharacterBody2D)
		interaction_area.body_exited.connect(func(b): if b == _player_in_range: _player_in_range = null)
		
	# Iniciar parado o lustrando
	if randf() < 0.5:
		_enter_shining(randf_range(3.0, 6.0))
	else:
		_enter_idle(randf_range(1.5, 3.0))


func _unhandled_input(event: InputEvent) -> void:
	if _player_in_range == null or _is_interacting:
		return
	if event.is_action_pressed("interact"):
		interact_with_player(_player_in_range)
		get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	_state_timer -= delta
	_anim_time += delta
	
	if _is_interacting:
		velocity = Vector2.ZERO
		if _state_timer <= 0.0:
			_finish_interaction()
	else:
		match state:
			State.IDLE, State.SHINING:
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
		_handle_collisions()
		
	_update_animation()


func _process_walking() -> void:
	if wander_radius > 0.0:
		var dist := global_position.distance_to(spawn_position)
		if dist > wander_radius:
			_move_direction = (spawn_position - global_position).normalized()
	velocity = _move_direction * speed


func _handle_collisions() -> void:
	if get_slide_collision_count() > 0:
		var col := get_slide_collision(0)
		_move_direction = _move_direction.bounce(col.get_normal()).normalized()
		_enter_shining(randf_range(2.0, 4.0))


func _decide_next_action() -> void:
	var roll := randf()
	if roll < 0.40:
		_enter_walking()
	elif roll < 0.75:
		_enter_shining()
	else:
		_enter_idle()


func _enter_idle(dur: float = -1.0) -> void:
	state = State.IDLE
	velocity = Vector2.ZERO
	_anim_time = 0.0
	_state_timer = dur if dur > 0.0 else randf_range(2.0, 4.0)


func enter_shining(dur: float = -1.0) -> void:
	_enter_shining(dur)


func say(line: String, seconds := 2.5) -> void:
	if speech_bubble:
		speech_bubble.text = line
		speech_bubble.show()
		var tw := create_tween()
		tw.tween_interval(seconds)
		tw.tween_callback(speech_bubble.hide)


func _enter_shining(dur: float = -1.0) -> void:
	state = State.SHINING
	velocity = Vector2.ZERO
	_anim_time = 0.0
	_state_timer = dur if dur > 0.0 else randf_range(4.0, 8.0)


func _enter_walking() -> void:
	state = State.WALKING
	var angle := randf_range(0.0, TAU)
	_move_direction = Vector2(cos(angle), sin(angle)).normalized()
	_anim_time = 0.0
	_state_timer = randf_range(2.0, 4.5)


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
	var row := ROW_IDLE
	var fps := 4.0
	
	match state:
		State.WALKING:
			if absf(velocity.x) > absf(velocity.y):
				row = ROW_WALK_SIDE
			elif velocity.y < 0.0:
				row = ROW_WALK_UP
			else:
				row = ROW_WALK_FRONT
			fps = 6.0
		State.IDLE:
			row = ROW_IDLE
			fps = 3.0
		State.SHINING:
			row = ROW_SHINE
			fps = 7.0 # Movimiento rápido del trapo/cepillo
			
	var col := int(_anim_time * fps) % COLUMNS
	sprite.frame = row * COLUMNS + col
