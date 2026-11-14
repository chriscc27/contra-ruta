class_name NPCSaltenera
extends CharacterBody2D
## NPC Casera de las Salteñas para Contra-Ruta.
##
## Comportamiento:
## - Deambula cerca de las paradas de minibús y plazas con su canasta térmica.
## - Abre la canasta con mantel a cuadros, saca salteñas humeantes con pinzas
##   y pregona a viva voz.
## - Al interactuar (E / Z), ofrece salteñas de carne y pollo bien jugosas.

enum State {
	IDLE_OFFERING,   # De pie ofreciendo con la canasta
	SERVING_SALTENA, # Abriendo canasta y sacando salteña con pinzas
	WALKING_BASKET,  # Caminando con la canasta en el brazo
	WANDERING        # Recorriendo la parada
}

const ROW_WALK_FRONT := 0
const ROW_WALK_UP := 1
const ROW_WALK_SIDE := 2
const ROW_SERVING := 3
const ROW_IDLE_DOWN := 4
const ROW_CALLING := 7
const COLUMNS := 4

@export var speed := 32.0
@export var wander_radius := 75.0

@export_group("Diálogos Paceños")
@export var dialogue_lines: Array[String] = [
	"¡Salteñas de carne y pollo, bien jugositas! Cuidado con mancharse la camisa, joven.",
	"¡Calientitas recién salidas del horno! ¿Carne o pollo con picante casero?",
	"¡A ver joven, tómese una salteña antes de subir al minibús!",
	"Come despacito, de la puntita... que el caldo no perdona la ropa.",
	"¡Salteñas, salteñas! ¡Para empezar bien la jornada!"
]

var state: State = State.IDLE_OFFERING
var spawn_position := Vector2.ZERO
var _state_timer := 0.0
var _anim_time := 0.0
var _move_direction := Vector2.ZERO
var _player_in_range: CharacterBody2D = null
var _is_interacting := false
var _pregon_timer := 1.5
var _bubble_time := 0.0

const PREGONES: Array[String] = [
	"¡Salteñas, salteñas!",
	"¡Salteñitas calientes de carne y pollo!",
	"¡Salteñas, salteñas! ¡Bien jugosas!",
	"¡Salteñita caliente, casero!",
	"¡Salteñas, salteñas!"
]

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
		
	_enter_calling(randf_range(3.0, 5.0))


func _unhandled_input(event: InputEvent) -> void:
	if _player_in_range == null or _is_interacting:
		return
	if event.is_action_pressed("interact"):
		interact_with_player(_player_in_range)
		get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	_state_timer -= delta
	_anim_time += delta

	if _bubble_time > 0.0:
		_bubble_time -= delta
		if _bubble_time <= 0.0 and speech_bubble and not _is_interacting:
			speech_bubble.hide()

	if not _is_interacting:
		_pregon_timer -= delta
		if _pregon_timer <= 0.0:
			_pregon_timer = randf_range(4.0, 6.5)
			if speech_bubble:
				speech_bubble.text = PREGONES.pick_random()
				speech_bubble.show()
				_bubble_time = 2.8

	if _is_interacting:
		velocity = Vector2.ZERO
		if _state_timer <= 0.0:
			_finish_interaction()
	else:
		match state:
			State.IDLE_OFFERING, State.SERVING_SALTENA:
				velocity = Vector2.ZERO
				if _state_timer <= 0.0:
					_decide_next_action()
			State.WALKING_BASKET, State.WANDERING:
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
	if roll < 0.35:
		_enter_walking(randf_range(2.5, 5.0))
	elif roll < 0.70:
		_enter_calling(randf_range(3.0, 6.0))
	else:
		_enter_serving(randf_range(3.0, 5.0))


func _enter_walking(duration: float) -> void:
	state = State.WALKING_BASKET
	_state_timer = duration
	var angle := randf() * TAU
	_move_direction = Vector2(cos(angle), sin(angle))


func _enter_calling(duration: float) -> void:
	state = State.IDLE_OFFERING
	_state_timer = duration
	velocity = Vector2.ZERO


func _enter_serving(duration: float) -> void:
	state = State.SERVING_SALTENA
	_state_timer = duration
	velocity = Vector2.ZERO


func _update_facing(vel: Vector2) -> void:
	if abs(vel.x) > 2.0 and sprite:
		sprite.flip_h = vel.x < 0.0


func _update_animation() -> void:
	if sprite == null:
		return
	
	var row := ROW_WALK_FRONT
	var fps := 4.0
	
	match state:
		State.WALKING_BASKET, State.WANDERING:
			if abs(velocity.x) > abs(velocity.y):
				row = ROW_WALK_SIDE
			elif velocity.y < 0.0:
				row = ROW_WALK_UP
			else:
				row = ROW_WALK_FRONT
			fps = 6.0
		State.IDLE_OFFERING:
			row = ROW_CALLING
			fps = 3.0
		State.SERVING_SALTENA:
			row = ROW_SERVING
			fps = 4.0
			
	var frame_idx := int(_anim_time * fps) % COLUMNS
	sprite.frame = row * COLUMNS + frame_idx


func interact_with_player(player: CharacterBody2D) -> void:
	_is_interacting = true
	_state_timer = 3.5
	velocity = Vector2.ZERO
	state = State.SERVING_SALTENA
	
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
	_bubble_time = 0.0
	_pregon_timer = randf_range(3.0, 5.0)
	_decide_next_action()
