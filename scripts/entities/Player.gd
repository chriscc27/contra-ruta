class_name Player
extends CharacterBody2D
## Samuel Villca. Movimiento libre en 8 direcciones con animación desde una hoja de sprites.

static var instance: Player = null
##
## Hoja esperada (4 columnas x 8 filas de 32x48):
##   filas 0-3: caminar (abajo, arriba, lado, lado)
##   filas 4-7: quieto  (abajo, arriba, lado, lado)
## El lado se dibuja mirando a la derecha; a la izquierda se voltea con flip_h.
## Los pies están en la fila 45 de cada celda (el nodo se coloca en los pies).

signal step_taken

enum Facing { DOWN, UP, SIDE }

const COLUMNS := 4
const ROW_WALK := { Facing.DOWN: 0, Facing.UP: 1, Facing.SIDE: 2 }
const ROW_IDLE := { Facing.DOWN: 4, Facing.UP: 5, Facing.SIDE: 6 }

@export var speed := 110.0
## Velocidad corriendo (Shift). Llama la atención de sospechosos y policías.
@export var sprint_speed := 168.0
## Velocidad al cargar la tarima (Acto 2).
@export var carry_speed := 65.0
@export var walk_fps := 8.0
@export var idle_fps := 3.0
## true si la fila "lado" de la hoja mira a la izquierda.
@export var side_sprite_faces_left := false

## Los niveles lo ponen en false durante diálogos y cinemáticas.
var can_move := true
var carrying := false
var scripted_moving := false
var facing: Facing = Facing.DOWN
## Segundos de tropiezo restantes (bocinazo al cruzar entre autos): no puede moverse.
var stumble_time := 0.0
var sprinting := false
var exhausted := false
## Sentado en una banca (fila 7 de la hoja "sentado"). Cualquier movimiento lo levanta.
var sitting := false
const SIT_SHEET := "res://assets/sprites/characters/samuel_villca_sentado_32x48.png"
const ROW_SIT := 7
var _stand_texture: Texture2D
var _stand_position := Vector2.ZERO

var _anim_time := 0.0
var _was_moving := false
var _last_step_col := -1
const SIX_SEVEN_WINDOW := 0.8
const SIX_SEVEN_DURATION := 1.4
var _six_window := 0.0
var _six_seven_remaining := 0.0
var bubble: SpeechBubble
var _bubble_time := 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var six_seven: Node2D = $SixSeven


func _ready() -> void:
	instance = self
	add_to_group("player")
	var shadow_tex := load("res://assets/sprites/lights/shadow_character_22x9.png") as Texture2D
	if shadow_tex:
		var shadow := Sprite2D.new()
		shadow.name = "SombraPies"
		shadow.texture = shadow_tex
		shadow.position = Vector2(0, -1)
		shadow.z_index = -1
		add_child(shadow)


func _exit_tree() -> void:
	if instance == self:
		instance = null



func _unhandled_input(event: InputEvent) -> void:
	if not can_move or carrying or _six_seven_remaining > 0.0:
		_six_window = 0.0
		return
	if event.is_action_pressed("meme_six"):
		_six_window = SIX_SEVEN_WINDOW
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("meme_seven"):
		if _six_window > 0.0:
			_six_seven_remaining = SIX_SEVEN_DURATION
			velocity = Vector2.ZERO
			sprite.hide()
			six_seven.show()
			six_seven.set_progress(0.0)
			get_viewport().set_input_as_handled()
		_six_window = 0.0


func _physics_process(delta: float) -> void:
	if _bubble_time > 0.0:
		_bubble_time -= delta
		if _bubble_time <= 0.0 and bubble != null:
			bubble.hide()
	_six_window = maxf(0.0, _six_window - delta)
	if not can_move or carrying:
		_six_window = 0.0
		if _six_seven_remaining > 0.0:
			_finish_six_seven()
	if _six_seven_remaining > 0.0:
		_six_seven_remaining = maxf(0.0, _six_seven_remaining - delta)
		velocity = Vector2.ZERO
		if _six_seven_remaining > 0.0:
			var progress := 1.0 - _six_seven_remaining / SIX_SEVEN_DURATION
			six_seven.set_progress(progress)
			return
		_finish_six_seven()
	if sitting:
		velocity = Vector2.ZERO
		var wants := Input.get_vector("move_left", "move_right", "move_up", "move_down") if can_move else Vector2.ZERO
		if wants != Vector2.ZERO:
			stand_up()
		else:
			_anim_time += delta
			var base_col: int = 2 if facing == Facing.SIDE else 0
			var breathe_col: int = int(_anim_time * 1.5) % 2
			sprite.frame = ROW_SIT * COLUMNS + base_col + breathe_col
			return
	var input := Vector2.ZERO
	if stumble_time > 0.0:
		stumble_time = maxf(0.0, stumble_time - delta)
		sprite.position.x = sin(stumble_time * 60.0) * 1.0 if stumble_time > 0.0 else 0.0
	if can_move and stumble_time <= 0.0:
		input = Input.get_vector("move_left", "move_right", "move_up", "move_down")

	# Control de agotamiento de energía
	if GameManager.energy <= 0.0:
		exhausted = true
	elif GameManager.energy >= 15.0:
		exhausted = false

	var wants_sprint := input != Vector2.ZERO and not carrying and InputMap.has_action("sprint") and Input.is_action_pressed("sprint")
	sprinting = wants_sprint and not exhausted and GameManager.energy > 0.0

	# Drenaje y regeneración de energía durante el control activo
	if can_move and stumble_time <= 0.0:
		if input != Vector2.ZERO:
			if sprinting:
				GameManager.add_energy(-12.0 * delta)
			else:
				GameManager.add_energy(-1.5 * delta)
		else:
			var regen: float = 8.0 if sitting else 2.0
			GameManager.add_energy(regen * delta)

	velocity = input * (carry_speed if carrying else (sprint_speed if sprinting else speed))
	move_and_slide()

	var moving := input != Vector2.ZERO or scripted_moving
	if input != Vector2.ZERO:
		_update_facing(input)
	var displaced := scripted_moving or (input != Vector2.ZERO and get_real_velocity().length() > 8.0)
	_update_animation(delta, moving, displaced)


func _finish_six_seven() -> void:
	_six_seven_remaining = 0.0
	_anim_time = 0.0
	six_seven.hide()
	sprite.show()


func _update_facing(input: Vector2) -> void:
	var use_side := absf(input.x) > absf(input.y)
	if is_equal_approx(absf(input.x), absf(input.y)):
		# Diagonal: si ya mira arriba/abajo en el mismo sentido, se queda así (evita parpadeo).
		var same_vertical := (facing == Facing.UP and input.y < 0) or (facing == Facing.DOWN and input.y > 0)
		if same_vertical:
			return
		use_side = true

	if use_side:
		facing = Facing.SIDE
		sprite.flip_h = (input.x > 0) == side_sprite_faces_left
	else:
		facing = Facing.DOWN if input.y > 0 else Facing.UP
		sprite.flip_h = false


func _update_animation(delta: float, moving: bool, displaced: bool = true) -> void:
	if moving != _was_moving:
		_anim_time = 0.0
		_was_moving = moving
		_last_step_col = -1
	_anim_time += delta

	var row: int = ROW_WALK[facing] if moving else ROW_IDLE[facing]
	var fps := (walk_fps * 1.5 if sprinting else walk_fps) if moving else idle_fps
	var column := int(_anim_time * fps) % COLUMNS
	sprite.frame = row * COLUMNS + column
	if moving and displaced and (column == 1 or column == 3) and column != _last_step_col:
		_last_step_col = column
		step_taken.emit()
	elif not moving:
		_last_step_col = -1


## Se sienta en el punto dado (pies delante de la banca), mirando hacia abajo o a un lado.
func sit_at(seat: Vector2, sit_facing: Facing = Facing.DOWN, flip_side: bool = false) -> void:
	if sitting:
		return
	_stand_position = position
	_stand_texture = sprite.texture
	sitting = true
	velocity = Vector2.ZERO
	position = seat
	facing = sit_facing
	sprite.flip_h = flip_side
	sprite.texture = load(SIT_SHEET)
	_anim_time = 0.0


func stand_up() -> void:
	if not sitting:
		return
	sitting = false
	z_index = 0
	sprite.texture = _stand_texture
	if _stand_position != Vector2.ZERO:
		position = _stand_position
	else:
		position.y += 12.0
	_stand_position = Vector2.ZERO
	_anim_time = 0.0


## Tropieza (no puede moverse) durante unos segundos.
func stumble(seconds: float) -> void:
	stumble_time = maxf(stumble_time, seconds)
	velocity = Vector2.ZERO


## Para cinemáticas: mira en una dirección sin moverse.
func face(direction: Vector2) -> void:
	if direction != Vector2.ZERO:
		_update_facing(direction)


## Muestra un pensamiento o línea de diálogo flotante sobre Samuel sin pausar el juego.
func say(text: String, seconds := 3.2) -> void:
	if bubble == null:
		bubble = SpeechBubble.new()
		bubble.position = Vector2(0, -52)
		bubble.font_size = 14
		bubble.z_index = 35
		bubble.z_as_relative = false
		add_child(bubble)
	bubble.text = text
	bubble.show()
	_bubble_time = seconds
