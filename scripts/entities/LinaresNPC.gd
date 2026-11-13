class_name LinaresNPC
extends CharacterBody2D
## Base de NPCs para el corredor cultural de Calle Linares (Contra-Ruta).
##
## Compatible con el estándar 32x48 en cuadrícula 4x8:
## - motion_mode = 1 (Top-down)
## - Origen (0, 0) en los pies para Y-Sort
## - Deambulación suave opcional (turistas) o posición fija de taller (artesanos)
## - Globo de diálogo contextual al interactuar (tecla E / Z)

enum Facing { DOWN, UP, SIDE }
enum State { IDLE, WANDERING, TALKING }

const ROW_WALK := { Facing.DOWN: 0, Facing.UP: 1, Facing.SIDE: 2 }
const ROW_ACTION := 3
const ROW_IDLE := { Facing.DOWN: 4, Facing.UP: 5, Facing.SIDE: 6 }
const ROW_ACTION_2 := 7
const COLUMNS := 4

@export var character_name := "Vecino"
@export var speed := 36.0
@export var can_wander := false
@export var wander_radius := 60.0
@export var idle_time_min := 2.0
@export var idle_time_max := 5.0
@export var walk_time_min := 1.5
@export var walk_time_max := 3.5

@export_group("Diálogos")
@export var dialogue_lines: Array[String] = []
@export var ambient_barks: Array[String] = []
@export var bark_interval := 12.0

var facing: Facing = Facing.DOWN
var state: State = State.IDLE
var spawn_pos := Vector2.ZERO
var _state_timer := 0.0
var _bark_timer := 0.0
var _anim_time := 0.0
var _move_dir := Vector2.ZERO
var _player_in_range: Node2D = null

@onready var sprite: Sprite2D = $Sprite2D
@onready var globo: Node2D = $Globo
@onready var area: Area2D = $InteractionArea


func _ready() -> void:
	spawn_pos = global_position
	_state_timer = randf_range(idle_time_min, idle_time_max)
	_bark_timer = randf_range(3.0, bark_interval)
	
	var shadow_tex := load("res://assets/sprites/lights/shadow_character_22x9.png") as Texture2D
	if shadow_tex:
		var shadow := Sprite2D.new()
		shadow.name = "SombraPies"
		shadow.texture = shadow_tex
		shadow.position = Vector2(0, -1)
		shadow.z_index = -1
		add_child(shadow)
	
	if globo:
		globo.hide()
	
	if area:
		area.body_entered.connect(_on_body_entered)
		area.body_exited.connect(_on_body_exited)


func _on_body_entered(b: Node2D) -> void:
	if b.name == "Player" or b is CharacterBody2D:
		_player_in_range = b


func _on_body_exited(b: Node2D) -> void:
	if b == _player_in_range:
		_player_in_range = null


func _unhandled_input(event: InputEvent) -> void:
	if _player_in_range and event.is_action_pressed("interact"):
		speak()
		get_viewport().set_input_as_handled()


func speak() -> void:
	if dialogue_lines.is_empty():
		return
	
	state = State.TALKING
	_state_timer = 4.0
	velocity = Vector2.ZERO
	
	# Mirar hacia el jugador
	if _player_in_range:
		var diff = _player_in_range.global_position - global_position
		if abs(diff.x) > abs(diff.y):
			facing = Facing.SIDE
			sprite.flip_h = diff.x < 0
		else:
			facing = Facing.UP if diff.y < 0 else Facing.DOWN
			sprite.flip_h = false

	var line = dialogue_lines[randi() % dialogue_lines.size()]
	if globo and globo.has_method("say"):
		globo.say(line, 3.5)
	elif globo and globo.has_method("show_text"):
		globo.show_text(line, 3.5)


func _physics_process(delta: float) -> void:
	_anim_time += delta
	_state_timer -= delta
	_bark_timer -= delta
	
	# Barks ambientales
	if _bark_timer <= 0.0 and not ambient_barks.is_empty() and state != State.TALKING:
		_bark_timer = randf_range(bark_interval * 0.8, bark_interval * 1.4)
		if globo and globo.has_method("say"):
			globo.say(ambient_barks[randi() % ambient_barks.size()], 2.5)
	
	if state == State.TALKING:
		if _state_timer <= 0.0:
			state = State.IDLE
			_state_timer = randf_range(idle_time_min, idle_time_max)
		_update_animation(false)
		return

	if can_wander:
		if state == State.IDLE:
			velocity = Vector2.ZERO
			if _state_timer <= 0.0:
				_pick_wander_target()
		elif state == State.WANDERING:
			velocity = _move_dir * speed
			move_and_slide()
			# Si se aleja mucho del spawn, regresar
			if global_position.distance_to(spawn_pos) > wander_radius:
				_move_dir = (spawn_pos - global_position).normalized()
			if _state_timer <= 0.0:
				state = State.IDLE
				_state_timer = randf_range(idle_time_min, idle_time_max)
	else:
		velocity = Vector2.ZERO

	_update_animation(velocity.length() > 5.0)


func _pick_wander_target() -> void:
	state = State.WANDERING
	_state_timer = randf_range(walk_time_min, walk_time_max)
	var angle = randf() * TAU
	_move_dir = Vector2(cos(angle), sin(angle)).normalized()
	
	if abs(_move_dir.x) > abs(_move_dir.y):
		facing = Facing.SIDE
		sprite.flip_h = _move_dir.x < 0
	else:
		facing = Facing.UP if _move_dir.y < 0 else Facing.DOWN
		sprite.flip_h = false


func _update_animation(is_moving: bool) -> void:
	if not sprite:
		return
	
	var row = ROW_WALK[facing] if is_moving else ROW_IDLE[facing]
	var fps = 6.0 if is_moving else 2.5
	var frame_idx = int(_anim_time * fps) % COLUMNS
	sprite.frame = row * COLUMNS + frame_idx
