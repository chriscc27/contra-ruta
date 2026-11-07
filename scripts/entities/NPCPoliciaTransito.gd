class_name NPCPoliciaTransito
extends CharacterBody2D
## NPC Policía de Tránsito ("El Paco de Tránsito") para Contra-Ruta.
##
## Comportamiento:
## - Permanece en intersecciones o pasos peatonales regulando el tráfico vehicular.
## - Alterna entre dar paso con los brazos, ordenar alto con las palmas de guante blanco alzadas,
##   y sonar su silbato reglamentario.
## - Si Samuel cruza corriendo frente a él de forma imprudente o con alta sospecha,
##   el policía toca el silbato y aumenta la sospecha en GameManager.

enum State {
	DIRECTING_GO,   # Brazos señalando paso a los vehículos
	DIRECTING_STOP, # Palma al frente ordenando alto
	WHISTLE_ALERT,  # Sonando silbato de advertencia
	IDLE_WATCH      # Vigilancia con manos en el correaje
}

const ROW_DIRECTING_GO := 0
const ROW_DIRECTING_STOP := 1
const ROW_WHISTLE := 2
const ROW_IDLE_STAND := 3
const COLUMNS := 4

@export var whistle_interval := 8.0

@export_group("Diálogos de Autoridad")
@export var dialogue_lines: Array[String] = [
	"¡Respete el semáforo y las señales, chofer!",
	"¡Cuidado con cruzar a media calzada, joven! Use el paso de cebra.",
	"¡FIII-FIIII! ¡Deténgase en la línea de parada!",
	"Buenas noches. Circule con precaución, la calzada está húmeda.",
	"A ver su licencia y SOAT... ¡Ah, usted es peatón, avance nomás!"
]

var state: State = State.DIRECTING_GO
var spawn_position := Vector2.ZERO
var _state_timer := 0.0
var _anim_time := 0.0
var _whistle_timer := 0.0
var _player_in_range: CharacterBody2D = null
var _is_interacting := false

@onready var sprite: Sprite2D = $Sprite2D
@onready var speech_bubble: Node2D = $Globo
@onready var interaction_area: Area2D = $InteractionArea
@onready var traffic_area: Area2D = $TrafficControlArea


func _ready() -> void:
	spawn_position = global_position
	if speech_bubble:
		speech_bubble.hide()
	if interaction_area:
		interaction_area.body_entered.connect(func(b): if b is Player or b.name == "Player": _player_in_range = b as CharacterBody2D)
		interaction_area.body_exited.connect(func(b): if b == _player_in_range: _player_in_range = null)
	if traffic_area:
		traffic_area.body_entered.connect(_on_traffic_or_player_entered)
		
	_enter_directing_go(randf_range(4.0, 7.0))


func _unhandled_input(event: InputEvent) -> void:
	if _player_in_range == null or _is_interacting:
		return
	if event.is_action_pressed("interact"):
		interact_with_player(_player_in_range)
		get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	_state_timer -= delta
	_anim_time += delta
	_whistle_timer += delta
	velocity = Vector2.ZERO
	
	if _whistle_timer >= whistle_interval:
		_whistle_timer = 0.0
		if state != State.WHISTLE_ALERT and randf() < 0.6:
			_enter_whistle(2.5)
			
	if _is_interacting:
		if _state_timer <= 0.0:
			_finish_interaction()
	else:
		if _state_timer <= 0.0:
			_decide_next_action()
			
	_update_animation()


func _decide_next_action() -> void:
	var roll := randf()
	if roll < 0.45:
		_enter_directing_go(randf_range(5.0, 8.0))
	elif roll < 0.80:
		_enter_directing_stop(randf_range(4.0, 7.0))
	elif roll < 0.92:
		_enter_whistle(randf_range(2.0, 3.5))
	else:
		_enter_idle_watch(randf_range(3.0, 5.0))


func _enter_directing_go(duration: float) -> void:
	state = State.DIRECTING_GO
	_state_timer = duration


func _enter_directing_stop(duration: float) -> void:
	state = State.DIRECTING_STOP
	_state_timer = duration


func _enter_whistle(duration: float) -> void:
	state = State.WHISTLE_ALERT
	_state_timer = duration
	if speech_bubble:
		speech_bubble.text = "¡PIIIIP! ¡ALTO!"
		speech_bubble.show()


func _enter_idle_watch(duration: float) -> void:
	state = State.IDLE_WATCH
	_state_timer = duration


func _on_traffic_or_player_entered(body: Node2D) -> void:
	if body is Player or body.name == "Player":
		var player_speed = (body as CharacterBody2D).velocity.length()
		# Si cruza corriendo a alta velocidad, sospecha
		if player_speed > 80.0:
			_enter_whistle(3.0)
			# Si GameManager existe, aumentar sospecha ligeramente
			var gm = get_node_or_null("/root/GameManager")
			if gm and gm.has_method("add_suspicion"):
				gm.add_suspicion(6.0)


func _update_animation() -> void:
	if sprite == null:
		return
	
	var row := ROW_DIRECTING_GO
	var fps := 3.0
	
	match state:
		State.DIRECTING_GO:
			row = ROW_DIRECTING_GO
			fps = 4.0
		State.DIRECTING_STOP:
			row = ROW_DIRECTING_STOP
			fps = 2.0
		State.WHISTLE_ALERT:
			row = ROW_WHISTLE
			fps = 5.0
		State.IDLE_WATCH:
			row = ROW_IDLE_STAND
			fps = 2.0
			
	var frame_idx := int(_anim_time * fps) % COLUMNS
	sprite.frame = row * COLUMNS + frame_idx


func interact_with_player(player: CharacterBody2D) -> void:
	_is_interacting = true
	_state_timer = 3.5
	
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
