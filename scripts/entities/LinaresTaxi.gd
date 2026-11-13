class_name LinaresTaxi
extends CharacterBody2D
## Taxi paceño tradicional que transita lentamente por Calle Linares.
## Respeta a los peatones en la calzada estrecha: frena, toca la bocina cortésmente
## pidiendo permiso ("¡Permiso, joven!", "¡Cuidado la llanta, casero!") y agradece al pasar.

signal exited_street

const CRUISING_SPEED := 34.0
const BRAKING_DECEL := 120.0
const ACCEL := 50.0
const LANE_MIN_Y := 244.0
const LANE_MAX_Y := 294.0
const DETECT_DIST := 72.0

var speed := 0.0
var target_speed := CRUISING_SPEED
var is_waiting := false
var wait_timer := 0.0
var honk_timer := 0.0
var had_blocked_wait := false

var player_ref: Node2D = null
var walkers_ref: Array = []
var audio_ref: Node = null

var sprite: Sprite2D
var headlight_left: PointLight2D
var headlight_right: PointLight2D
var bubble_panel: PanelContainer
var bubble_label: Label
var bubble_time := 0.0

const HORN_LINES: Array[String] = [
	"¡Permiso, joven! ¡Paso por favor!",
	"¡Cuidado la llanta, casero!",
	"¡A la acera un cachito, hermano!",
	"¡Permisito, permisito!"
]

const THANKS_LINES: Array[String] = [
	"¡Gracias, joven!",
	"¡Vale, casero!",
	"¡Que le vaya bien, paisano!"
]


func _ready() -> void:
	motion_mode = MOTION_MODE_FLOATING
	collision_layer = 0
	collision_mask = 0
	z_index = 3 # Y-sort o capa de vehículos
	
	_build_visuals()


func _build_visuals() -> void:
	# 1. Sprite del Taxi Paceño
	sprite = Sprite2D.new()
	sprite.name = "Sprite"
	var tex := load("res://assets/sprites/vehicles/taxi_1.png") as Texture2D
	if tex:
		sprite.texture = tex
	add_child(sprite)
	
	# 2. Faroles delanteros nocturnos iluminando los adoquines
	var light_tex := load("res://assets/sprites/lights/light_radial_128.png") as Texture2D
	if light_tex:
		headlight_left = PointLight2D.new()
		headlight_left.name = "FarolIzquierdo"
		headlight_left.texture = light_tex
		headlight_left.texture_scale = 0.85
		headlight_left.color = Color(1.0, 0.92, 0.65, 0.9)
		headlight_left.energy = 0.85
		headlight_left.position = Vector2(52, -4)
		add_child(headlight_left)
		
		headlight_right = PointLight2D.new()
		headlight_right.name = "FarolDerecho"
		headlight_right.texture = light_tex
		headlight_right.texture_scale = 0.85
		headlight_right.color = Color(1.0, 0.92, 0.65, 0.9)
		headlight_right.energy = 0.85
		headlight_right.position = Vector2(52, 6)
		add_child(headlight_right)
	
	# 3. Bocadillo de diálogo sobre el techo del taxi
	bubble_panel = PanelContainer.new()
	bubble_panel.name = "Bocadillo"
	bubble_panel.position = Vector2(-70, -42)
	bubble_panel.custom_minimum_size = Vector2(140, 20)
	
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.12, 0.18, 0.92)
	style.border_color = Color(0.95, 0.75, 0.25, 0.9) # Borde dorado paceño
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.set_content_margin_all(3)
	bubble_panel.add_theme_stylebox_override("panel", style)
	
	bubble_label = Label.new()
	bubble_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bubble_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bubble_label.add_theme_font_size_override("font_size", 9)
	bubble_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.85, 1.0))
	bubble_panel.add_child(bubble_label)
	
	add_child(bubble_panel)
	bubble_panel.hide()


func show_bubble(msg: String, duration := 2.5) -> void:
	bubble_label.text = msg
	bubble_panel.show()
	bubble_time = duration


func _physics_process(delta: float) -> void:
	if bubble_time > 0.0:
		bubble_time -= delta
		if bubble_time <= 0.0:
			bubble_panel.hide()
	
	var blocked := _check_blocked_ahead()
	
	if blocked:
		target_speed = 0.0
		speed = move_toward(speed, 0.0, BRAKING_DECEL * delta)
		
		if speed <= 2.0:
			is_waiting = true
			had_blocked_wait = true
			wait_timer += delta
			honk_timer -= delta
			
			if wait_timer >= 0.4 and honk_timer <= 0.0:
				honk_timer = 3.5
				if audio_ref and audio_ref.has_method("play"):
					audio_ref.play("horn")
				show_bubble(HORN_LINES.pick_random(), 2.8)
	else:
		if is_waiting and had_blocked_wait:
			is_waiting = false
			had_blocked_wait = false
			wait_timer = 0.0
			show_bubble(THANKS_LINES.pick_random(), 2.2)
		
		target_speed = CRUISING_SPEED
		speed = move_toward(speed, target_speed, ACCEL * delta)
	
	velocity = Vector2(speed, 0)
	move_and_slide()
	
	# Salida del nivel por el extremo este
	if position.x > 2480.0:
		exited_street.emit()
		queue_free()


func _check_blocked_ahead() -> bool:
	# 1. Comprobar posición del jugador Samuel
	if is_instance_valid(player_ref):
		var py: float = player_ref.global_position.y
		if py >= LANE_MIN_Y and py <= LANE_MAX_Y:
			var dx: float = player_ref.global_position.x - global_position.x
			if dx > 0.0 and dx < DETECT_DIST:
				return true
	
	# 2. Comprobar peatones caminantes en la calzada
	for w in walkers_ref:
		if is_instance_valid(w):
			var wy: float = w.global_position.y
			if wy >= LANE_MIN_Y and wy <= LANE_MAX_Y:
				var dx: float = w.global_position.x - global_position.x
				if dx > 0.0 and dx < (DETECT_DIST - 12.0):
					return true
	
	return false
