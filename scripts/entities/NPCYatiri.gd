class_name NPCYatiri
extends CharacterBody2D
## NPC Yatiri (Sabio Andino) para Contra-Ruta.
##
## Comportamiento:
## - Alterna entre realizar la ch'alla ritual (rociar alcohol a la tierra),
##   sentarse a consultar las hojas de coca con sahumerio humeante,
##   y caminar lentamente con su poncho y lluch'u.
## - Si Samuel le habla (E / Z), profetiza o bendice su viaje contra la ley.

enum State {
	READING_COCA,  # Sentado en aguayo ordenando hojas de coca
	PRAYING_CHALLA,# De pie rociando alcohol y orando
	WALKING,       # Caminata pausada con poncho
	IDLE           # De pie observando el Illimani
}

const ROW_WALK_FRONT := 0
const ROW_WALK_UP := 1
const ROW_WALK_SIDE := 2
const ROW_CHALLA := 3
const ROW_IDLE_DOWN := 4
const ROW_COCA := 7
const COLUMNS := 4

@export var speed := 35.0
@export var wander_radius := 60.0
@export var can_interact := true

@export_group("Profecías y Diálogos")
@export var dialogue_lines: Array[String] = [
	"Que la Pachamama cuide tu camino en esta noche fría, joven.",
	"La coca no miente: veo dos caminos frente a ti, pero solo uno tiene retorno.",
	"Ch'allaremos para que la suerte no te abandone en la 131.",
	"El alcohol limpia las malas intenciones, joven... pero no borra la culpa.",
	"El Illimani vigila todo lo que se oculta bajo la sombra."
]

var state: State = State.READING_COCA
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
	spawn_position = global_position
	if speech_bubble:
		speech_bubble.hide()
	if interaction_area:
		interaction_area.body_entered.connect(func(b): if b is Player or b.name == "Player": _player_in_range = b as CharacterBody2D)
		interaction_area.body_exited.connect(func(b): if b == _player_in_range: _player_in_range = null)
		
	# El Yatiri permanece en su mesa ceremonial del atrio
	_enter_reading_coca(randf_range(8.0, 14.0))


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
		match state:
			State.READING_COCA, State.PRAYING_CHALLA, State.IDLE:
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
	# Alterna principalmente entre leer la sagrada hoja de coca en su aguayo
	# y realizar la ch'alla ritual con alcohol a la Pachamama
	var roll := randf()
	if roll < 0.75:
		_enter_reading_coca(randf_range(8.0, 16.0))
	elif roll < 0.95:
		_enter_challa(randf_range(4.0, 7.0))
	else:
		_enter_idle(randf_range(3.0, 5.0))


func _enter_reading_coca(dur: float = -1.0) -> void:
	state = State.READING_COCA
	velocity = Vector2.ZERO
	_anim_time = 0.0
	_state_timer = dur if dur > 0.0 else randf_range(6.0, 10.0)


func _enter_challa(dur: float = -1.0) -> void:
	state = State.PRAYING_CHALLA
	velocity = Vector2.ZERO
	_anim_time = 0.0
	_state_timer = dur if dur > 0.0 else randf_range(4.0, 7.0)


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
	_state_timer = dur if dur > 0.0 else randf_range(2.0, 3.5)


func say(line: String, seconds := 2.5) -> void:
	if speech_bubble:
		speech_bubble.text = line
		speech_bubble.show()
		var tw := create_tween()
		tw.tween_interval(seconds)
		tw.tween_callback(speech_bubble.hide)


func set_coca_reading(dur: float = 8.0) -> void:
	_enter_reading_coca(dur)


func interact_with_player(_player: Node2D) -> void:
	_is_interacting = true
	_state_timer = 3.2
	velocity = Vector2.ZERO
	# Durante la consulta espiritual mantiene el aguayo ceremonial
	if state != State.PRAYING_CHALLA:
		state = State.READING_COCA
	sprite.flip_h = false
	if speech_bubble and not dialogue_lines.is_empty():
		speech_bubble.text = dialogue_lines.pick_random()
		speech_bubble.show()


func _finish_interaction() -> void:
	_is_interacting = false
	if speech_bubble:
		speech_bubble.hide()
	_decide_next_action()


func _update_facing(dir: Vector2) -> void:
	if state == State.READING_COCA or state == State.PRAYING_CHALLA:
		sprite.flip_h = false
	elif absf(dir.x) > 2.0:
		sprite.flip_h = dir.x < 0.0


func _update_animation() -> void:
	var row := ROW_COCA
	var fps := 3.0
	
	match state:
		State.WALKING:
			if absf(velocity.x) > absf(velocity.y):
				row = ROW_WALK_SIDE
			elif velocity.y < 0.0:
				row = ROW_WALK_UP
			else:
				row = ROW_WALK_FRONT
			fps = 5.0
		State.PRAYING_CHALLA:
			row = ROW_CHALLA
			fps = 4.0
		State.READING_COCA:
			row = ROW_COCA
			fps = 2.5
		State.IDLE:
			row = ROW_IDLE_DOWN
			fps = 3.0
			
	var col := int(_anim_time * fps) % COLUMNS
	sprite.frame = row * COLUMNS + col
