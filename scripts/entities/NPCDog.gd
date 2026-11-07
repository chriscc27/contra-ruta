class_name NPCDog
extends CharacterBody2D
## NPC de Perrito Mestizo Callejero ("Choco" / Criollo) para Contra-Ruta.
##
## Comportamiento canino realista:
## - Estados: DORMIR (acostado), LEVANTARSE, QUIETO/SENTADO, OLFATEAR, CAMINAR y CORRER.
## - Transiciones orgánicas entre deambular, correr pequeñas carreras, sentarse y echarse a dormir.
## - Si el jugador se acerca mientras duerme, se despereza y levanta.
## - Interacción con tecla E/Z (ladridos amigables, mover la cola, olfatear).
## - Ordenamiento Y-Sort automático con origen en las patas.

enum State {
	IDLE,        # De pie observando / jadeando
	SITTING,     # Sentado observando la calle
	SNIFFING,    # Olfateando el suelo
	WALKING,     # Caminando a paso tranquilo
	RUNNING,     # Corriendo con energía
	LAYING_DOWN, # Transición para echarse
	SLEEPING,    # Acostado durmiendo / descansando
	GETTING_UP   # Transición para levantarse y desperezarse
}

# --- Filas en la hoja 4x4 (32x32) ---
# Fila 0: Caminar (4 frames)
# Fila 1: Correr (4 frames)
# Fila 2: Idle/Sentado/Olfatear (0: Parado, 1: Sentado, 2: Cabeza ladeada, 3: Olfateando)
# Fila 3: Descanso/Dormir (0: Echándose, 1: Enrollado durmiendo, 2: Cabeza en patas, 3: Desperezarse)
const ROW_WALK := 0
const ROW_RUN := 1
const ROW_BEHAVIORS := 2
const ROW_REST := 3

const COLUMNS := 4

# --- Parámetros exportados configurables ---
@export_group("Movimiento y Velocidades")
@export var walk_speed := 45.0
@export var run_speed := 95.0
@export var sniff_speed := 15.0
@export var wander_radius := 140.0

@export_group("Comportamiento Canino")
## Si es verdadero, el perro puede echarse a dormir en la acera periódicamente.
@export var can_sleep := true
## Si es verdadero, empieza durmiendo al cargar el nivel.
@export var start_asleep := false
## Probabilidad de correr al decidir moverse (0.0 a 1.0).
@export_range(0.0, 1.0) var run_chance := 0.28
## Si se despierta automáticamente si el jugador pasa muy cerca.
@export var wake_on_player_near := true

@export_group("Tiempos de Estados")
@export var sleep_duration_min := 6.0
@export var sleep_duration_max := 14.0
@export var walk_duration_min := 2.0
@export var walk_duration_max := 4.5
@export var run_duration_min := 1.2
@export var run_duration_max := 2.8
@export var idle_duration_min := 1.5
@export var idle_duration_max := 3.5

@export_group("Animación")
@export var walk_fps := 6.0
@export var run_fps := 10.0
@export var sleep_fps := 1.5

@export_group("Interacción y Ladridos")
@export var can_interact := true
@export var dog_lines: Array[String] = [
	"¡Guau!",
	"¡Guau, guau!",
	"*mueve la cola con alegría*",
	"*olfatea tus zapatos con curiosidad*",
	"*se sienta y te mira con cariño*",
	"*bosteza y se despereza*",
	"*mueve la cola esperando comida*"
]

# --- Variables de estado interno ---
var state: State = State.IDLE
var spawn_position := Vector2.ZERO
var facing_left := false

var _state_timer := 0.0
var _anim_time := 0.0
var _move_direction := Vector2.ZERO
var _player_in_range: CharacterBody2D = null
var _is_interacting := false

# --- Nodos hijos ---
@onready var sprite: Sprite2D = $Sprite2D
@onready var speech_bubble: Node2D = $Globo
@onready var interaction_area: Area2D = $InteractionArea
@onready var wake_area: Area2D = $WakeArea


func _ready() -> void:
	spawn_position = global_position
	if speech_bubble:
		speech_bubble.hide()
		
	if interaction_area:
		interaction_area.body_entered.connect(_on_interaction_entered)
		interaction_area.body_exited.connect(_on_interaction_exited)
		
	if wake_area:
		wake_area.body_entered.connect(_on_wake_body_entered)
		
	if start_asleep:
		_enter_sleeping(randf_range(sleep_duration_min * 0.5, sleep_duration_max))
	else:
		_enter_idle(randf_range(1.0, 2.5))


func _unhandled_input(event: InputEvent) -> void:
	if not can_interact or _player_in_range == null or _is_interacting:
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
		_process_state(delta)
		
	var moving := velocity != Vector2.ZERO
	if moving:
		_update_facing(velocity)
		move_and_slide()
		_handle_obstacles()
		
	_update_animation()


## Lógica de estados y toma de decisiones caninas
func _process_state(_delta: float) -> void:
	match state:
		State.SLEEPING:
			velocity = Vector2.ZERO
			if _state_timer <= 0.0:
				_enter_getting_up()
				
		State.LAYING_DOWN:
			velocity = Vector2.ZERO
			if _state_timer <= 0.0:
				_enter_sleeping()
				
		State.GETTING_UP:
			velocity = Vector2.ZERO
			if _state_timer <= 0.0:
				_enter_idle(randf_range(1.0, 2.0))
				
		State.IDLE, State.SITTING:
			velocity = Vector2.ZERO
			if _state_timer <= 0.0:
				_decide_next_activity()
				
		State.SNIFFING:
			# Pequeño avance lento mientras olfatea
			velocity = _move_direction * sniff_speed
			if _state_timer <= 0.0:
				_decide_next_activity()
				
		State.WALKING:
			_apply_wander_movement(walk_speed)
			if _state_timer <= 0.0:
				_decide_next_activity()
				
		State.RUNNING:
			_apply_wander_movement(run_speed)
			if _state_timer <= 0.0:
				# Tras una carrera, suele frenar a olfatear o descansar
				if randf() < 0.6:
					_enter_sniffing()
				else:
					_enter_sitting()


## Aplica dirección y mantiene al perrito dentro de su área
func _apply_wander_movement(target_speed: float) -> void:
	if wander_radius > 0.0:
		var dist := global_position.distance_to(spawn_position)
		if dist > wander_radius:
			# Regresar hacia el punto inicial
			_move_direction = (spawn_position - global_position).normalized()
	velocity = _move_direction * target_speed


## Si choca contra una pared, banco o quiosco, rebota y busca nueva ruta
func _handle_obstacles() -> void:
	if get_slide_collision_count() > 0:
		var collision := get_slide_collision(0)
		var normal := collision.get_normal()
		if _move_direction.dot(normal) < -0.3:
			_move_direction = _move_direction.bounce(normal).normalized()
			if state == State.RUNNING:
				_enter_walking()
			elif randf() < 0.4:
				_enter_sniffing(randf_range(1.0, 2.0))


## Árbol de decisiones probabilístico realista
func _decide_next_activity() -> void:
	var roll := randf()
	
	# Si ya estuvo despierto y tiene permiso de dormir
	if can_sleep and roll < 0.15:
		_enter_laying_down()
	elif roll < 0.40:
		_enter_walking()
	elif roll < 0.40 + run_chance:
		_enter_running()
	elif roll < 0.80:
		_enter_sniffing()
	elif roll < 0.90:
		_enter_sitting()
	else:
		_enter_idle()


# --- Transiciones de estado ---
func _enter_idle(duration: float = -1.0) -> void:
	state = State.IDLE
	velocity = Vector2.ZERO
	_anim_time = 0.0
	_state_timer = duration if duration > 0.0 else randf_range(idle_duration_min, idle_duration_max)


func _enter_sitting(duration: float = -1.0) -> void:
	state = State.SITTING
	velocity = Vector2.ZERO
	_anim_time = 0.0
	_state_timer = duration if duration > 0.0 else randf_range(2.0, 4.0)


func _enter_sniffing(duration: float = -1.0) -> void:
	state = State.SNIFFING
	var angle := randf_range(0.0, TAU)
	_move_direction = Vector2(cos(angle), sin(angle)).normalized()
	_anim_time = 0.0
	_state_timer = duration if duration > 0.0 else randf_range(1.5, 3.0)


func _enter_walking() -> void:
	state = State.WALKING
	var angle := randf_range(0.0, TAU)
	_move_direction = Vector2(cos(angle), sin(angle)).normalized()
	_anim_time = 0.0
	_state_timer = randf_range(walk_duration_min, walk_duration_max)


func _enter_running() -> void:
	state = State.RUNNING
	# En carreras suele mantener una dirección clara
	var angle := randf_range(0.0, TAU)
	_move_direction = Vector2(cos(angle), sin(angle)).normalized()
	_anim_time = 0.0
	_state_timer = randf_range(run_duration_min, run_duration_max)


func _enter_laying_down() -> void:
	state = State.LAYING_DOWN
	velocity = Vector2.ZERO
	_anim_time = 0.0
	_state_timer = 0.6


func _enter_sleeping(duration: float = -1.0) -> void:
	state = State.SLEEPING
	velocity = Vector2.ZERO
	_anim_time = 0.0
	_state_timer = duration if duration > 0.0 else randf_range(sleep_duration_min, sleep_duration_max)


func _enter_getting_up() -> void:
	state = State.GETTING_UP
	velocity = Vector2.ZERO
	_anim_time = 0.0
	_state_timer = 0.8


## Interacción amigable con el jugador (tecla E / Z)
func interact_with_player(player: Node2D) -> void:
	_is_interacting = true
	_state_timer = 2.4
	velocity = Vector2.ZERO
	
	if player:
		_face_node(player)
		
	# Si estaba durmiendo, se despierta
	if state == State.SLEEPING or state == State.LAYING_DOWN:
		state = State.SITTING
	elif state != State.SITTING:
		state = State.SITTING if randf() < 0.5 else State.IDLE
		
	if speech_bubble and not dog_lines.is_empty():
		speech_bubble.text = dog_lines.pick_random()
		speech_bubble.show()


func _finish_interaction() -> void:
	_is_interacting = false
	if speech_bubble:
		speech_bubble.hide()
	_decide_next_activity()


func _face_node(node: Node2D) -> void:
	if node:
		var dir := node.global_position.x - global_position.x
		if absf(dir) > 4.0:
			facing_left = dir < 0.0
			sprite.flip_h = facing_left


func _update_facing(dir: Vector2) -> void:
	if absf(dir.x) > 2.0:
		facing_left = dir.x < 0.0
		sprite.flip_h = facing_left


## Actualiza el fotograma según el estado
func _update_animation() -> void:
	var row := ROW_BEHAVIORS
	var col := 0
	
	match state:
		State.WALKING:
			row = ROW_WALK
			col = int(_anim_time * walk_fps) % COLUMNS
			
		State.RUNNING:
			row = ROW_RUN
			col = int(_anim_time * run_fps) % COLUMNS
			
		State.IDLE:
			row = ROW_BEHAVIORS
			# Alterna entre parado atento (0) y cabeza ladeada/jadeo (2)
			col = 0 if int(_anim_time * 1.5) % 2 == 0 else 2
			
		State.SITTING:
			row = ROW_BEHAVIORS
			col = 1
			
		State.SNIFFING:
			row = ROW_BEHAVIORS
			col = 3
			
		State.LAYING_DOWN:
			row = ROW_REST
			col = 0
			
		State.SLEEPING:
			row = ROW_REST
			# Respiración suave entre pose enrollada (1) y cabeza en patas (2)
			col = 1 if int(_anim_time * sleep_fps) % 2 == 0 else 2
			
		State.GETTING_UP:
			row = ROW_REST
			col = 3
			
	sprite.frame = row * COLUMNS + col


# --- Detección y proximidad del jugador ---
func _on_interaction_entered(body: Node2D) -> void:
	if body is Player or body.name == "Player":
		_player_in_range = body as CharacterBody2D


func _on_interaction_exited(body: Node2D) -> void:
	if body == _player_in_range:
		_player_in_range = null


func _on_wake_body_entered(body: Node2D) -> void:
	# Si está durmiendo y el jugador pasa cerca, se despierta con curiosidad
	if wake_on_player_near and (state == State.SLEEPING or state == State.LAYING_DOWN):
		if body is Player or body.name == "Player":
			_enter_getting_up()
