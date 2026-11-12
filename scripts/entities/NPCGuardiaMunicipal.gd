class_name NPCGuardiaMunicipal
extends CharacterBody2D
## NPC Guardia Municipal ("El Inspector de la Batida") para Contra-Ruta.
##
## Comportamiento:
## - Patrulla las aceras y calzadas paceñas con su chaleco reflectante verde neón.
## - Se detiene a anotar infracciones en su libreta con gesto severo.
## - Si detecta vendedores ambulantes o comercio informal en su radio de visión,
##   sopla el silbato ("¡FIIIII!") y exige despejar la vía pública.
## - Si Samuel corre cerca o se interpone, le llama la atención.

enum State {
	PATROLLING,      # Caminata de patrullaje con paso firme
	WRITING_NOTES,   # Detenido anotando en libreta de actas
	BLOWING_WHISTLE, # Mano alzada soplando el silbato
	IDLE_OBSERVING   # Mirando alrededor con pose de autoridad
}

const ROW_WALK_FRONT := 0
const ROW_WALK_UP := 1
const ROW_WALK_SIDE := 2
const ROW_WRITING := 3
const ROW_IDLE_DOWN := 4
const ROW_WHISTLE := 7
const COLUMNS := 4

@export var speed := 38.0
@export var patrol_distance := 90.0

@export_group("Diálogos de Control")
@export var dialogue_lines: Array[String] = [
	"¡Circule, circule! Despeje la vía pública, casera.",
	"Aquí no se puede asentarse, está prohibida la venta en esta esquina.",
	"¡FIIIII! ¡Paso libre para los peatones, no obstruyan el paso!",
	"Documentación y boleta de patente al día, por favor.",
	"Joven, circule rápido... no se amontone en la calzada."
]

var state: State = State.PATROLLING
var spawn_position := Vector2.ZERO
var _patrol_direction := 1.0 # 1.0 derecha, -1.0 izquierda
var _state_timer := 0.0
var _anim_time := 0.0
var _player_in_range: CharacterBody2D = null
var _is_interacting := false

@onready var sprite: Sprite2D = $Sprite2D
@onready var speech_bubble: Node2D = $Globo
@onready var interaction_area: Area2D = $InteractionArea
@onready var detection_zone: Area2D = $DetectionZone


func _ready() -> void:
	spawn_position = global_position
	if speech_bubble:
		speech_bubble.hide()
	if interaction_area:
		interaction_area.body_entered.connect(func(b): if b is Player or b.name == "Player": _player_in_range = b as CharacterBody2D)
		interaction_area.body_exited.connect(func(b): if b == _player_in_range: _player_in_range = null)
	if detection_zone:
		detection_zone.body_entered.connect(_on_suspicious_presence)
		
	_enter_patrol(randf_range(3.0, 6.0))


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
			State.PATROLLING:
				_process_patrol()
				if _state_timer <= 0.0:
					_decide_next_action()
			State.WRITING_NOTES, State.BLOWING_WHISTLE, State.IDLE_OBSERVING:
				velocity = Vector2.ZERO
				if _state_timer <= 0.0:
					_decide_next_action()
					
	var moving := velocity != Vector2.ZERO
	if moving:
		_update_facing(velocity)
		move_and_slide()
		
	_update_animation()


func _process_patrol() -> void:
	var offset_x = global_position.x - spawn_position.x
	if abs(offset_x) > patrol_distance:
		_patrol_direction = -sign(offset_x)
	velocity = Vector2(_patrol_direction * speed, 0.0)


func _decide_next_action() -> void:
	var roll := randf()
	if roll < 0.45:
		_enter_patrol(randf_range(4.0, 7.0))
	elif roll < 0.70:
		_enter_writing(randf_range(3.0, 5.0))
	elif roll < 0.85:
		_enter_whistle(randf_range(2.0, 3.5))
	else:
		_enter_observing(randf_range(2.5, 4.5))


func _enter_patrol(duration: float) -> void:
	state = State.PATROLLING
	_state_timer = duration
	if randf() < 0.5:
		_patrol_direction *= -1.0


func _enter_writing(duration: float) -> void:
	state = State.WRITING_NOTES
	_state_timer = duration
	velocity = Vector2.ZERO


func _enter_whistle(duration: float) -> void:
	state = State.BLOWING_WHISTLE
	_state_timer = duration
	velocity = Vector2.ZERO
	if speech_bubble:
		speech_bubble.text = "¡FIIIII! ¡Circulen!"
		speech_bubble.show()


func _enter_observing(duration: float) -> void:
	state = State.IDLE_OBSERVING
	_state_timer = duration
	velocity = Vector2.ZERO


func _on_suspicious_presence(body: Node2D) -> void:
	# Si detecta a Samuel corriendo cerca o un perro
	if body is CharacterBody2D and body != self:
		if randf() < 0.4 and state != State.BLOWING_WHISTLE:
			_enter_whistle(2.5)


func _update_facing(vel: Vector2) -> void:
	if abs(vel.x) > 1.0 and sprite:
		sprite.flip_h = vel.x < 0.0


func _update_animation() -> void:
	if sprite == null:
		return
	
	var row := ROW_WALK_SIDE
	var fps := 5.0
	
	match state:
		State.PATROLLING:
			row = ROW_WALK_SIDE
			fps = 5.0
		State.WRITING_NOTES:
			row = ROW_WRITING
			fps = 3.0
		State.BLOWING_WHISTLE:
			row = ROW_WHISTLE
			fps = 4.0
		State.IDLE_OBSERVING:
			row = ROW_IDLE_DOWN
			fps = 3.0
			
	var frame_idx := int(_anim_time * fps) % COLUMNS
	sprite.frame = row * COLUMNS + frame_idx


func interact_with_player(player: CharacterBody2D) -> void:
	_is_interacting = true
	_state_timer = 3.5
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
