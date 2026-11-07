class_name NPCCholita
extends CharacterBody2D
## NPC de una Cholita Paceña para Contra-Ruta.
##
## Diseñada bajo el mismo estándar técnico y visual que Samuel:
## - motion_mode = 1 (Floating / Top-Down 2D)
## - Origen (0, 0) en los pies para ordenamiento Y-Sort automático con el escenario
## - Hoja de sprites de 32x48 en cuadrícula de 4x8 (caminar y quieto en 3 direcciones)
## - Movimiento autónomo (deambular, patrullar o quieta) con evasión de obstáculos
## - Diálogos contextuales con globo estilo cómic al interactuar (tecla E / Z)

enum Facing { DOWN, UP, SIDE }
enum MovementMode { WANDER, PATROL, IDLE }
enum State { IDLE, MOVING, TALKING }

const COLUMNS := 4
const ROW_WALK := { Facing.DOWN: 0, Facing.UP: 1, Facing.SIDE: 2 }
const ROW_IDLE := { Facing.DOWN: 4, Facing.UP: 5, Facing.SIDE: 6 }

# --- Propiedades exportadas configurables por nivel ---
@export_group("Comportamiento")
## Modo de movimiento: WANDER (deambular), PATROL (patrulla), IDLE (quieta).
@export var mode: MovementMode = MovementMode.WANDER
## Velocidad de caminata natural del NPC (en px/s).
@export var speed := 55.0
## Radio máximo de deambulación desde el punto de inicio. Si es <= 0, no tiene límite.
@export var wander_radius := 130.0
## Tiempo mínimo y máximo que permanece quieta antes de volver a caminar.
@export var idle_duration_min := 1.5
@export var idle_duration_max := 3.5
## Tiempo mínimo y máximo que camina antes de detenerse a descansar.
@export var walk_duration_min := 1.2
@export var walk_duration_max := 2.8

@export_group("Patrulla (Solo para modo PATROL)")
## Puntos de patrulla (en coordenadas globales o relativas).
@export var patrol_points: Array[Vector2] = []
## Margen de distancia para considerar que llegó a un punto de patrulla.
@export var waypoint_reach_distance := 10.0

@export_group("Animación")
@export var walk_fps := 7.0
@export var idle_fps := 3.0
@export var side_sprite_faces_left := false

@export_group("Interacción y Diálogos")
## Si es verdadero, reacciona a la tecla interact (E/Z) cuando el jugador se acerca.
@export var can_interact := true
## Frases que puede decir la cholita al hablar con ella.
@export var dialogue_lines: Array[String] = [
	"¡Buenas tardes, joven!",
	"¿Va a llevar naranjita dulce, caserito?",
	"¡A 5 pesitos la docena!",
	"Paso, paso... con permiso.",
	"Cuidado con la batida más arriba, joven.",
	"¿A cuánto el pasaje hasta la Pérez?",
	"¡Soberbio día en San Pedro!"
]
## Duración del globo de diálogo en pantalla.
@export var speech_duration := 2.5

# --- Variables de estado interno ---
var state: State = State.IDLE
var facing: Facing = Facing.DOWN
var spawn_position := Vector2.ZERO

var _state_timer := 0.0
var _anim_time := 0.0
var _was_moving := false
var _move_direction := Vector2.ZERO
var _current_patrol_index := 0
var _player_in_range: CharacterBody2D = null

# --- Nodos hijos ---
@onready var sprite: Sprite2D = $Sprite2D
@onready var speech_bubble: Node2D = $Globo
@onready var interaction_area: Area2D = $InteractionArea


func _ready() -> void:
	spawn_position = global_position
	if speech_bubble:
		speech_bubble.hide()
	
	if interaction_area:
		interaction_area.body_entered.connect(_on_interaction_body_entered)
		interaction_area.body_exited.connect(_on_interaction_body_exited)
	
	# Iniciar primer estado con un pequeño desfase aleatorio para no sincronizarse si hay varias
	_enter_idle(randf_range(0.5, idle_duration_min))


func _unhandled_input(event: InputEvent) -> void:
	if not can_interact or _player_in_range == null or state == State.TALKING:
		return
	
	if event.is_action_pressed("interact"):
		interact_with_player(_player_in_range)
		get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	_state_timer -= delta
	
	match state:
		State.TALKING:
			velocity = Vector2.ZERO
			if _state_timer <= 0.0:
				_finish_talking()
				
		State.IDLE:
			velocity = Vector2.ZERO
			if _state_timer <= 0.0:
				_pick_next_action()
				
		State.MOVING:
			_process_movement(delta)
			
	var moving := velocity != Vector2.ZERO
	if moving:
		_update_facing(velocity)
	_update_animation(delta, moving)
	
	if moving:
		move_and_slide()
		_handle_collisions()


## Controla la dirección y lógica de desplazamiento según el modo
func _process_movement(delta: float) -> void:
	match mode:
		MovementMode.WANDER:
			# Si se acaba el tiempo de caminata, pasa a descansar
			if _state_timer <= 0.0:
				_enter_idle()
				return
				
			# Si excede el radio permitido de deambulación, regresar hacia el origen
			if wander_radius > 0.0:
				var dist_from_spawn := global_position.distance_to(spawn_position)
				if dist_from_spawn > wander_radius:
					_move_direction = (spawn_position - global_position).normalized()
					
			velocity = _move_direction * speed
			
		MovementMode.PATROL:
			if patrol_points.is_empty():
				_enter_idle()
				return
			
			var target := patrol_points[_current_patrol_index]
			var to_target := target - global_position
			var dist := to_target.length()
			
			if dist <= waypoint_reach_distance:
				_current_patrol_index = (_current_patrol_index + 1) % patrol_points.size()
				_enter_idle(randf_range(1.0, 2.0))
			else:
				_move_direction = to_target.normalized()
				velocity = _move_direction * speed
				
		MovementMode.IDLE:
			_enter_idle()


## Detección inteligente de obstáculos: si choca contra una pared o prop, evita quedarse atascada
func _handle_collisions() -> void:
	if get_slide_collision_count() > 0:
		var collision := get_slide_collision(0)
		var normal := collision.get_normal()
		
		# Si se mueve directamente contra el obstáculo, pausa y busca nueva dirección
		if _move_direction.dot(normal) < -0.4:
			_move_direction = _move_direction.bounce(normal).normalized()
			# Pausa breve para evitar temblores
			_enter_idle(randf_range(0.8, 1.8))


func _pick_next_action() -> void:
	match mode:
		MovementMode.WANDER:
			_start_wander()
		MovementMode.PATROL:
			if patrol_points.is_empty():
				_enter_idle()
			else:
				state = State.MOVING
		MovementMode.IDLE:
			_enter_idle()


func _start_wander() -> void:
	state = State.MOVING
	_state_timer = randf_range(walk_duration_min, walk_duration_max)
	
	# Elegir un ángulo aleatorio en 8 o 16 direcciones naturales
	var angle := randf_range(0.0, TAU)
	_move_direction = Vector2(cos(angle), sin(angle)).normalized()
	
	# Si ya está cerca del límite del radio, forzar dirección hacia el centro
	if wander_radius > 0.0:
		var offset := global_position - spawn_position
		if offset.length() > wander_radius * 0.7:
			# Sesgo hacia el spawn
			var to_center := -offset.normalized()
			_move_direction = (_move_direction + to_center * 1.5).normalized()


func _enter_idle(custom_duration: float = -1.0) -> void:
	state = State.IDLE
	velocity = Vector2.ZERO
	if custom_duration > 0.0:
		_state_timer = custom_duration
	else:
		_state_timer = randf_range(idle_duration_min, idle_duration_max)


## Hace que la cholita hable y mire al jugador
func interact_with_player(player_node: Node2D) -> void:
	state = State.TALKING
	_state_timer = speech_duration
	velocity = Vector2.ZERO
	
	# Mirar al jugador
	if player_node:
		var dir := player_node.global_position - global_position
		face(dir)
		
	# Mostrar diálogo en globo
	if speech_bubble and not dialogue_lines.is_empty():
		var line = dialogue_lines.pick_random()
		if speech_bubble.has_method("set"):
			speech_bubble.text = line
		speech_bubble.show()


func _finish_talking() -> void:
	if speech_bubble:
		speech_bubble.hide()
	_enter_idle(1.0)


## Ajusta hacia dónde mira el personaje
func _update_facing(dir: Vector2) -> void:
	var use_side := absf(dir.x) > absf(dir.y)
	if is_equal_approx(absf(dir.x), absf(dir.y)):
		var same_vertical := (facing == Facing.UP and dir.y < 0) or (facing == Facing.DOWN and dir.y > 0)
		if same_vertical:
			return
		use_side = true

	if use_side:
		facing = Facing.SIDE
		sprite.flip_h = (dir.x > 0) == side_sprite_faces_left
	else:
		facing = Facing.DOWN if dir.y > 0 else Facing.UP
		sprite.flip_h = false


func _update_animation(delta: float, moving: bool) -> void:
	if moving != _was_moving:
		_anim_time = 0.0
		_was_moving = moving
	_anim_time += delta

	var row: int = ROW_WALK[facing] if moving else ROW_IDLE[facing]
	var fps := walk_fps if moving else idle_fps
	var column := int(_anim_time * fps) % COLUMNS
	sprite.frame = row * COLUMNS + column


## Permite forzar una dirección de vista desde cinemáticas o eventos
func face(direction: Vector2) -> void:
	if direction != Vector2.ZERO:
		_update_facing(direction)


# --- Señales de área de interacción ---
func _on_interaction_body_entered(body: Node2D) -> void:
	if body is Player or body.name == "Player":
		_player_in_range = body as CharacterBody2D


func _on_interaction_body_exited(body: Node2D) -> void:
	if body == _player_in_range:
		_player_in_range = null
