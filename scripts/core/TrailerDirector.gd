class_name TrailerDirector
extends Node
## Controlador para grabación cinematográfica del tráiler.
## Desacopla la cámara para permitir paneos libres suaves con las flechas,
## movimiento libre del personaje con WASD y pantalla 100% limpia sin HUD.

signal request_menu

var level: Node2D
var player: Player
var camera: Camera2D

var following_player := false
var target_pos := Vector2.ZERO
var target_zoom := 1.0
var base_speed := 180.0

var limit_left := 0.0
var limit_right := 1600.0
var limit_top := 0.0
var limit_bottom := 600.0

var osd_layer: CanvasLayer
var osd_panel: PanelContainer
var osd_label: Label
var osd_visible := true
var osd_tween: Tween

var pause_menu: Control = null


static func attach_to(target_level: Node2D) -> Node:
	var script: GDScript = load("res://scripts/core/TrailerDirector.gd")
	var director: Node = script.new()
	director.name = "TrailerDirector"
	target_level.add_child(director)
	director.call("setup", target_level)
	return director


func setup(target_level: Node2D) -> void:
	level = target_level
	GameManager.trailer_mode = true
	GameManager.reset_suspicion()
	GameManager.energy = 100.0

	# Localizar al jugador
	if level.get("player") is Player:
		player = level.get("player") as Player
	elif level.get("samuel") is Player:
		player = level.get("samuel") as Player
	else:
		player = level.find_child("Player", true, false) as Player

	if is_instance_valid(player):
		player.can_move = true
		player.exhausted = false

	_setup_camera()
	_clean_ui()
	_setup_osd()


func _setup_camera() -> void:
	# Localizar o desvincular la cámara existente
	if level.get("camera") is Camera2D:
		camera = level.get("camera") as Camera2D
	else:
		camera = level.find_child("Camera2D", true, false) as Camera2D

	if is_instance_valid(camera):
		# Si la cámara es hija del jugador, desacoplarla para control independiente
		var current_parent = camera.get_parent()
		if current_parent != level:
			var old_pos = camera.global_position
			current_parent.remove_child(camera)
			level.add_child(camera)
			camera.global_position = old_pos
	else:
		# Si el nivel no tiene cámara (ej. Prólogo), crear una dedicada
		camera = Camera2D.new()
		camera.name = "DirectorCamera"
		level.add_child(camera)
		if is_instance_valid(player):
			camera.global_position = player.global_position + Vector2(0, -72)
		else:
			camera.global_position = Vector2(320, 180)

	camera.position_smoothing_enabled = false

	# Establecer límites según el escenario
	if level.get("world_width") != null:
		limit_right = float(level.get("world_width"))
	elif camera.limit_right < 900000:
		limit_right = maxf(camera.limit_right, 640.0)
	else:
		limit_right = 640.0

	if level.get("world_height") != null:
		limit_bottom = float(level.get("world_height"))
	elif camera.limit_bottom < 900000:
		limit_bottom = maxf(camera.limit_bottom, 360.0)
	else:
		limit_bottom = 360.0

	limit_left = float(camera.limit_left)
	limit_top = float(camera.limit_top)

	if is_instance_valid(player):
		target_pos = player.global_position + Vector2(0, -72)
	else:
		target_pos = camera.global_position

	_clamp_camera_target()
	camera.global_position = target_pos


func _clean_ui() -> void:
	# Ocultar todos los elementos de HUD y guías visuales
	for child in level.get_children():
		if child is CanvasLayer:
			child.hide()
	if level.get("ui_layer") is CanvasLayer:
		level.get("ui_layer").hide()
	if level.get("hud") is Control:
		level.get("hud").hide()
	if level.get("objective_guide") is Control:
		level.get("objective_guide").hide()
	if level.get("dialogue") != null:
		level.get("dialogue").set("active", false)
	if level.get("hotspot_indicator") is CanvasItem:
		level.get("hotspot_indicator").hide()


func _setup_osd() -> void:
	osd_layer = CanvasLayer.new()
	osd_layer.layer = 120
	add_child(osd_layer)

	osd_panel = PanelContainer.new()
	osd_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	osd_panel.offset_left = 10
	osd_panel.offset_top = 8
	osd_panel.offset_right = -10
	osd_panel.offset_bottom = 32

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.05, 0.08, 0.88)
	style.border_color = Color("c7a368")
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	osd_panel.add_theme_stylebox_override("panel", style)

	osd_label = Label.new()
	osd_label.text = "[ MODO TRÁILER ]  WASD: Mover Sam  ·  FLECHAS: Paneo Cámara  ·  SHIFT: Rápido  ·  CTRL: Lento  ·  C: Seguir  ·  1/2/0: Zoom  ·  H: Ocultar  ·  ESC: Menú"
	osd_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	osd_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	osd_label.add_theme_font_size_override("font_size", 12)
	osd_label.add_theme_color_override("font_color", Color("f4eccf"))
	osd_panel.add_child(osd_label)

	osd_layer.add_child(osd_panel)

	# Fading automático tras 4.5 segundos para dejar la pantalla limpia
	osd_tween = create_tween()
	osd_tween.tween_interval(4.5)
	osd_tween.tween_property(osd_panel, "modulate:a", 0.0, 0.8)
	osd_tween.tween_callback(func(): osd_visible = false)


func _process(delta: float) -> void:
	# Mantener energía al máximo para no cansar a Samuel durante tomas largas
	GameManager.energy = 100.0
	GameManager.suspicion = 0.0
	if is_instance_valid(player):
		player.exhausted = false

	if level.get("hotspot_indicator") is CanvasItem:
		level.get("hotspot_indicator").hide()

	if is_instance_valid(pause_menu) and pause_menu.visible:
		return

	if not is_instance_valid(camera):
		return

	# Control de cámara libre mediante flechas del teclado
	var cam_dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_LEFT): cam_dir.x -= 1.0
	if Input.is_key_pressed(KEY_RIGHT): cam_dir.x += 1.0
	if Input.is_key_pressed(KEY_UP): cam_dir.y -= 1.0
	if Input.is_key_pressed(KEY_DOWN): cam_dir.y += 1.0

	if cam_dir != Vector2.ZERO:
		following_player = false
		var speed := base_speed
		if Input.is_key_pressed(KEY_SHIFT):
			speed *= 2.2 # Paneo rápido
		elif Input.is_key_pressed(KEY_CTRL):
			speed *= 0.35 # Paneo lento cinematográfico
		target_pos += cam_dir.normalized() * speed * delta
		_clamp_camera_target()
	elif following_player and is_instance_valid(player):
		target_pos = player.global_position + Vector2(0, -72)
		_clamp_camera_target()

	# Interpolación suave (lerp) para inicio y parada cinematográfica
	camera.global_position = camera.global_position.lerp(target_pos, 8.0 * delta)

	# Control de Zoom
	if Input.is_key_pressed(KEY_1):
		target_zoom = clampf(target_zoom - 0.5 * delta, 0.65, 2.0)
	elif Input.is_key_pressed(KEY_2):
		target_zoom = clampf(target_zoom + 0.5 * delta, 0.65, 2.0)
	elif Input.is_key_pressed(KEY_0):
		target_zoom = 1.0

	camera.zoom = camera.zoom.lerp(Vector2(target_zoom, target_zoom), 8.0 * delta)


func _clamp_camera_target() -> void:
	if not is_instance_valid(camera):
		return
	var zoom_factor: float = maxf(camera.zoom.x, 0.1)
	var half_w := 320.0 / zoom_factor
	var half_h := 180.0 / zoom_factor

	var min_x := limit_left + half_w
	var max_x := maxf(min_x, limit_right - half_w)
	var min_y := limit_top + half_h
	var max_y := maxf(min_y, limit_bottom - half_h)

	target_pos.x = clampf(target_pos.x, min_x, max_x)
	target_pos.y = clampf(target_pos.y, min_y, max_y)


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return

	var key_event := event as InputEventKey
	var key: Key = key_event.keycode

	if key == KEY_ESCAPE:
		_toggle_pause_menu()
		get_viewport().set_input_as_handled()
	elif key == KEY_H:
		_toggle_osd()
		get_viewport().set_input_as_handled()
	elif key == KEY_C:
		following_player = not following_player
		if following_player and is_instance_valid(player):
			target_pos = player.global_position + Vector2(0, -72)
		_toast("Cámara centrada en Samuel" if following_player else "Cámara libre (control con flechas)")
		get_viewport().set_input_as_handled()
	elif key == KEY_SPACE:
		if is_instance_valid(player):
			target_pos = player.global_position + Vector2(0, -72)
			camera.global_position = target_pos
		get_viewport().set_input_as_handled()


func _toggle_osd() -> void:
	if is_instance_valid(osd_tween):
		osd_tween.kill()
	osd_visible = not osd_visible
	osd_panel.modulate.a = 1.0 if osd_visible else 0.0


func _toast(msg: String) -> void:
	if is_instance_valid(osd_label):
		osd_label.text = msg
		osd_panel.modulate.a = 1.0
		osd_visible = true
		if is_instance_valid(osd_tween):
			osd_tween.kill()
		osd_tween = create_tween()
		osd_tween.tween_interval(2.5)
		osd_tween.tween_property(osd_panel, "modulate:a", 0.0, 0.6)
		osd_tween.tween_callback(func(): osd_visible = false)


func _toggle_pause_menu() -> void:
	if is_instance_valid(pause_menu) and pause_menu.visible:
		pause_menu.queue_free()
		pause_menu = null
		return

	pause_menu = Control.new()
	pause_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_menu.mouse_filter = Control.MOUSE_FILTER_STOP
	osd_layer.add_child(pause_menu)

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.02, 0.03, 0.05, 0.85)
	pause_menu.add_child(bg)

	var panel := Panel.new()
	panel.size = Vector2(280, 200)
	panel.position = Vector2(180, 80)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.08, 0.09, 0.12, 0.98)
	st.border_color = Color("c7a368")
	st.set_border_width_all(2)
	st.set_corner_radius_all(4)
	panel.add_theme_stylebox_override("panel", st)
	pause_menu.add_child(panel)

	var title := Label.new()
	title.text = "MODO TRÁILER · PAUSA"
	title.position = Vector2(0, 14)
	title.size = Vector2(280, 22)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 16)
	title.add_theme_color_override("font_color", Color("ffd685"))
	panel.add_child(title)

	var btn_continue := Button.new()
	btn_continue.text = "Continuar Grabando"
	btn_continue.position = Vector2(30, 48)
	btn_continue.size = Vector2(220, 32)
	btn_continue.pressed.connect(_toggle_pause_menu)
	panel.add_child(btn_continue)

	var btn_center := Button.new()
	btn_center.text = "Centrar en Samuel"
	btn_center.position = Vector2(30, 86)
	btn_center.size = Vector2(220, 30)
	btn_center.pressed.connect(func():
		if is_instance_valid(player):
			target_pos = player.global_position + Vector2(0, -72)
			camera.global_position = target_pos
		_toggle_pause_menu()
	)
	panel.add_child(btn_center)

	var btn_scenes := Button.new()
	btn_scenes.text = "Cambiar Escenario"
	btn_scenes.position = Vector2(30, 122)
	btn_scenes.size = Vector2(220, 30)
	btn_scenes.pressed.connect(func():
		pause_menu.queue_free()
		pause_menu = null
		request_menu.emit()
	)
	panel.add_child(btn_scenes)

	var btn_exit := Button.new()
	btn_exit.text = "Salir al Menú Principal"
	btn_exit.position = Vector2(30, 158)
	btn_exit.size = Vector2(220, 28)
	btn_exit.pressed.connect(func():
		GameManager.trailer_mode = false
		pause_menu.queue_free()
		pause_menu = null
		if level.has_signal("menu_requested"):
			level.menu_requested.emit()
	)
	panel.add_child(btn_exit)

	btn_continue.grab_focus()
