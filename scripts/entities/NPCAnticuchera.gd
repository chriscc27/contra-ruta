class_name NPCAnticuchera
extends CharacterBody2D
## NPC Doña Anticuchera para Contra-Ruta.
##
## Comportamiento:
## - Permanece en su puesto nocturno callejero junto a su brasero de carbón.
## - Alterna entre atizar el carbón con un cartón para mantener las brasas vivas,
##   pasar la brocha con adobo de maní a las brochetas humeantes,
##   y ofrecer su comida a los transeúntes.
## - Al interactuar (E / Z), ofrece anticuchos calientes con papa a Samuel.

enum State {
	ATIZANDO_CARBON, # Abanicando el fuego con cartón
	UNTANDO_MANI,    # Pasando brocha de adobo de maní
	PREGONAR,        # Llamando a los comensales
	WALKING          # Ajustando su posición en el puesto
}

const ROW_WALK_FRONT := 0
const ROW_WALK_UP := 1
const ROW_WALK_SIDE := 2
const ROW_FANNING := 3
const ROW_IDLE_DOWN := 4
const ROW_BRUSHING := 7
const COLUMNS := 4

@export var speed := 25.0
@export var wander_radius := 30.0

@export_group("Diálogos Paceños")
@export var dialogue_lines: Array[String] = [
	"¡Sírvase anticuchito caliente con su papita, joven! ¡Para el frío!",
	"Con harto llajwa y maní caserito, ¡te va a calentar el alma!",
	"Cuidado te quemes la lengua, recién salidito del carbón.",
	"¡A diez pesitos no más! Bien doradito y suave el corazón.",
	"Para esa cara de cansado que tienes... un anticucho te va a revivir."
]

var state: State = State.ATIZANDO_CARBON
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
		
	# Iniciar atendiendo la parrilla
	if randf() < 0.5:
		_enter_atizar(randf_range(4.0, 7.0))
	else:
		_enter_untar(randf_range(3.5, 6.0))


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
			State.ATIZANDO_CARBON, State.UNTANDO_MANI, State.PREGONAR:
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
	if roll < 0.40:
		_enter_atizar(randf_range(4.0, 7.0))
	elif roll < 0.75:
		_enter_untar(randf_range(3.5, 6.5))
	elif roll < 0.90:
		_enter_pregonar(randf_range(2.5, 4.0))
	else:
		_enter_walking(randf_range(1.5, 3.0))


func _enter_atizar(duration: float) -> void:
	state = State.ATIZANDO_CARBON
	_state_timer = duration
	velocity = Vector2.ZERO


func _enter_untar(duration: float) -> void:
	state = State.UNTANDO_MANI
	_state_timer = duration
	velocity = Vector2.ZERO


func _enter_pregonar(duration: float) -> void:
	state = State.PREGONAR
	_state_timer = duration
	velocity = Vector2.ZERO
	if speech_bubble and randf() < 0.7:
		speech_bubble.text = "¡Anticuchitos calientes, casero!"
		speech_bubble.show()


func _enter_walking(duration: float) -> void:
	state = State.WALKING
	_state_timer = duration
	var angle := randf() * TAU
	_move_direction = Vector2(cos(angle), sin(angle))


func _update_facing(vel: Vector2) -> void:
	if abs(vel.x) > 2.0 and sprite:
		sprite.flip_h = vel.x < 0.0


func _update_animation() -> void:
	if sprite == null:
		return
	
	var row := ROW_ATIZANDO()
	var fps := 4.0
	
	match state:
		State.WALKING:
			if abs(velocity.x) > abs(velocity.y):
				row = ROW_WALK_SIDE
			elif velocity.y < 0.0:
				row = ROW_WALK_UP
			else:
				row = ROW_WALK_FRONT
			fps = 6.0
		State.ATIZANDO_CARBON:
			row = ROW_FANNING
			fps = 5.0
		State.UNTANDO_MANI:
			row = ROW_BRUSHING
			fps = 4.0
		State.PREGONAR:
			row = ROW_IDLE_DOWN
			fps = 3.0
			
	var frame_idx := int(_anim_time * fps) % COLUMNS
	sprite.frame = row * COLUMNS + frame_idx


func ROW_ATIZANDO() -> int:
	return ROW_FANNING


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
