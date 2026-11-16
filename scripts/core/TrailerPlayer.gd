class_name TrailerPlayer
extends Node2D
## Reproductor cinematográfico automatizado del tráiler de Contra-Ruta.
## Ejecuta la secuencia completa con pantallas negras, intertítulos en gran formato,
## 11 tomas reales in-game por toda la ciudad de La Paz y créditos de desarrolladores.

signal finished
signal exited

const SCRIPT_SEQUENCE: Array[Dictionary] = [
	# ---------------------------------------------------------
	# BLOQUE 1: Presentación y Raíces Paceñas (0:00 - 0:34)
	# ---------------------------------------------------------
	{
		"type": "text",
		"duration": 4.0,
		"title": "PRESENTADO PARA LA\nGUILD GAME JAM 2026",
		"subtitle": "«Al otro lado de la ley»",
		"tag": "",
		"font_size": 28,
	},
	{
		"type": "text",
		"duration": 3.8,
		"title": "«Hay vidas enteras que se construyen en la ruta...»",
		"subtitle": "",
		"tag": "",
		"font_size": 28,
	},
	{
		"type": "scene",
		"scene": "res://scenes/levels/MartesSanPedro.tscn",
		"day": GameManager.Day.MARTES,
		"stg": 0,
		"duration": 5.5,
		"cam_start": Vector2(490, 310),
		"cam_target": Vector2(690, 310),
		"caption": "San Pedro · La Parada del Minibús 131",
	},
	{
		"type": "scene",
		"scene": "res://scenes/levels/MartesObelisco.tscn",
		"day": GameManager.Day.MARTES,
		"stg": 1,
		"duration": 5.5,
		"cam_start": Vector2(1580, 440),
		"cam_target": Vector2(1820, 440),
		"caption": "El Obelisco · Corazón del Tránsito Paceño",
	},
	{
		"type": "text",
		"duration": 3.8,
		"title": "«...madrugada a madrugada,\ncon las manos en el volante.»",
		"subtitle": "",
		"tag": "",
		"font_size": 28,
	},
	{
		"type": "scene",
		"scene": "res://scenes/levels/MiercolesPerez.tscn",
		"day": GameManager.Day.MIERCOLES,
		"stg": 0,
		"duration": 5.5,
		"cam_start": Vector2(1220, 200),
		"cam_target": Vector2(1480, 200),
		"caption": "Plaza San Francisco · Basílica y Calle Sagárnaga",
	},
	{
		"type": "scene",
		"scene": "res://scenes/levels/JuevesPrado.tscn",
		"day": GameManager.Day.JUEVES,
		"stg": 0,
		"duration": 5.5,
		"cam_start": Vector2(1780, 340),
		"cam_target": Vector2(2020, 340),
		"caption": "El Prado · Cafetería tradicional de Doña Julia",
	},

	# ---------------------------------------------------------
	# BLOQUE 2: La Injusticia y la Cuenta Regresiva (0:34 - 0:56)
	# ---------------------------------------------------------
	{
		"type": "text",
		"duration": 4.0,
		"title": "«Pero una sola firma con trampa...\npuede arrebatarlo todo.»",
		"subtitle": "",
		"tag": "",
		"font_size": 28,
	},
	{
		"type": "scene",
		"scene": "res://scenes/levels/Prologo.tscn",
		"day": GameManager.Day.LUNES,
		"stg": 0,
		"duration": 5.0,
		"cam_start": Vector2(320, 180),
		"cam_target": Vector2(320, 180),
		"caption": "San Pedro · Cuarto de Samuel",
		"time_mode": "dusk",
	},
	{
		"type": "text",
		"duration": 3.4,
		"title": "«El remate es en 7 días.»",
		"subtitle": "",
		"tag": "",
		"font_size": 30,
	},
	{
		"type": "scene",
		"scene": "res://scenes/levels/ViernesPrado.tscn",
		"day": GameManager.Day.VIERNES,
		"stg": 0,
		"duration": 5.0,
		"cam_start": Vector2(1640, 310),
		"cam_target": Vector2(1860, 310),
		"caption": "El Prado · Inversiones Valdivia S.A.",
	},

	# ---------------------------------------------------------
	# BLOQUE 3: El Dilema Moral (0:56 - 1:16)
	# ---------------------------------------------------------
	{
		"type": "text",
		"duration": 3.5,
		"title": "«La justicia formal tardará años...»",
		"subtitle": "",
		"tag": "",
		"font_size": 28,
	},
	{
		"type": "text",
		"duration": 3.5,
		"title": "«...tiempo que el barrio no tiene.»",
		"subtitle": "",
		"tag": "",
		"font_size": 28,
	},
	{
		"type": "scene",
		"scene": "res://scenes/levels/Prologo.tscn",
		"day": GameManager.Day.LUNES,
		"stg": 0,
		"duration": 4.5,
		"cam_start": Vector2(320, 180),
		"cam_target": Vector2(320, 180),
		"caption": "San Pedro · Vigilia Nocturna",
		"time_mode": "night",
	},
	{
		"type": "text",
		"duration": 3.2,
		"title": "«Para defender a los tuyos...»",
		"subtitle": "",
		"tag": "",
		"font_size": 28,
	},
	{
		"type": "text",
		"duration": 3.6,
		"title": "«...hay que pasar al otro lado.»",
		"subtitle": "",
		"tag": "",
		"font_size": 28,
	},

	# ---------------------------------------------------------
	# BLOQUE 4: Ráfaga Atmosférica Nocturna (1:16 - 1:28)
	# ---------------------------------------------------------
	{
		"type": "scene",
		"scene": "res://scenes/levels/CalleLinaresNoche.tscn",
		"day": GameManager.Day.VIERNES,
		"stg": 1,
		"duration": 2.8,
		"cam_start": Vector2(460, 240),
		"cam_target": Vector2(620, 240),
		"caption": "Calle Linares · Mercado de las Brujas",
	},
	{
		"type": "scene",
		"scene": "res://scenes/levels/SabadoPatio.tscn",
		"day": GameManager.Day.SABADO,
		"stg": 0,
		"duration": 2.8,
		"cam_start": Vector2(380, 280),
		"cam_target": Vector2(560, 280),
		"caption": "Pura Pura · Patio de Carga Nocturno",
	},
	{
		"type": "scene",
		"scene": "res://scenes/levels/SabadoGalpon.tscn",
		"day": GameManager.Day.SABADO,
		"stg": 1,
		"duration": 2.8,
		"cam_start": Vector2(750, 220),
		"cam_target": Vector2(880, 220),
		"caption": "Pura Pura · La Bóveda de Caudales",
	},
	{
		"type": "scene",
		"scene": "res://scenes/levels/DomingoPorton.tscn",
		"day": GameManager.Day.DOMINGO,
		"stg": 0,
		"duration": 2.8,
		"cam_start": Vector2(320, 240),
		"cam_target": Vector2(440, 240),
		"caption": "Pura Pura · El Portón Exterior",
	},

	# ---------------------------------------------------------
	# BLOQUE 5: Título, Desarrolladores y Cierre Jam (1:28 - 1:46)
	# ---------------------------------------------------------
	{
		"type": "text",
		"duration": 5.0,
		"title": "C O N T R A - R U T A",
		"subtitle": "Una historia de barrio, lealtad y resistencia.",
		"tag": "",
		"is_title_card": true,
	},
	{
		"type": "text",
		"duration": 5.5,
		"title": "CHUÑO.EXE",
		"subtitle": "Alan Franz Flores Campos\nChristian Kevin Coronel Condori",
		"tag": "Equipo Desarrollador",
		"is_dev_card": true,
	},
	{
		"type": "text",
		"duration": 6.0,
		"title": "Desarrollado para la\nGUILD GAME JAM 2026",
		"subtitle": "Tema: «Al otro lado de la ley»",
		"tag": "Godot Engine · Pixel Art 2D · La Paz, Bolivia",
		"font_size": 26,
	},
]

var step_index := 0
var current_level: Node2D = null
var current_camera: Camera2D = null
var scene_container: Node2D

var overlay_layer: CanvasLayer
var black_backdrop: ColorRect
var fade_curtain: ColorRect
var text_container: Control
var title_label: Label
var subtitle_label: Label
var tag_label: Label

var progress_panel: PanelContainer
var progress_label: Label
var progress_visible := false

var music_player: AudioStreamPlayer
var step_tween: Tween
var camera_tween: Tween
var is_playing := false


func _ready() -> void:
	GameManager.trailer_mode = true
	GameManager.reset_suspicion()
	GameManager.energy = 100.0

	scene_container = Node2D.new()
	scene_container.name = "SceneContainer"
	add_child(scene_container)

	_setup_ui()
	_setup_music()
	_start_trailer()


func _setup_ui() -> void:
	overlay_layer = CanvasLayer.new()
	overlay_layer.layer = 125
	add_child(overlay_layer)

	black_backdrop = ColorRect.new()
	black_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	black_backdrop.color = Color(0.02, 0.02, 0.03, 1.0)
	black_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay_layer.add_child(black_backdrop)

	text_container = Control.new()
	text_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	text_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay_layer.add_child(text_container)

	title_label = Label.new()
	title_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	title_label.offset_left = -310
	title_label.offset_top = -80
	title_label.offset_right = 310
	title_label.offset_bottom = 20
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.add_theme_font_size_override("font_size", 28)
	title_label.add_theme_color_override("font_color", Color("f7f1e1"))
	text_container.add_child(title_label)

	subtitle_label = Label.new()
	subtitle_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	subtitle_label.offset_left = -310
	subtitle_label.offset_top = 26
	subtitle_label.offset_right = 310
	subtitle_label.offset_bottom = 90
	subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle_label.add_theme_font_size_override("font_size", 18)
	subtitle_label.add_theme_color_override("font_color", Color("ffd685"))
	text_container.add_child(subtitle_label)

	tag_label = Label.new()
	tag_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	tag_label.offset_left = -310
	tag_label.offset_top = 96
	tag_label.offset_right = 310
	tag_label.offset_bottom = 135
	tag_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tag_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tag_label.add_theme_font_size_override("font_size", 14)
	tag_label.add_theme_color_override("font_color", Color("bcb7a8"))
	text_container.add_child(tag_label)

	fade_curtain = ColorRect.new()
	fade_curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade_curtain.color = Color.BLACK
	fade_curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay_layer.add_child(fade_curtain)

	# Barra de ayuda / estado discreta (activable con H)
	progress_panel = PanelContainer.new()
	progress_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	progress_panel.offset_left = 16
	progress_panel.offset_top = -28
	progress_panel.offset_right = -16
	progress_panel.offset_bottom = -8
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.05, 0.08, 0.85)
	sb.border_color = Color("c7a368")
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(3)
	progress_panel.add_theme_stylebox_override("panel", sb)

	progress_label = Label.new()
	progress_label.text = "[TRÁILER EN VIVO]  ESC: Salir  ·  ENTER / Flecha Der: Siguiente  ·  Flecha Izq: Anterior  ·  H: Ocultar barra"
	progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	progress_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	progress_label.add_theme_font_size_override("font_size", 10)
	progress_label.add_theme_color_override("font_color", Color("dcd6c4"))
	progress_panel.add_child(progress_label)

	overlay_layer.add_child(progress_panel)
	progress_panel.modulate.a = 0.0


func _setup_music() -> void:
	var music_path := "res://assets/audio/music/Illimani Horizon.mp3"
	if ResourceLoader.exists(music_path):
		var stream = load(music_path)
		if stream:
			music_player = AudioStreamPlayer.new()
			music_player.name = "TrailerMusicPlayer"
			music_player.stream = stream
			music_player.volume_db = GameManager.get_music_db(-4.0)
			add_child(music_player)
			music_player.play()


func _start_trailer() -> void:
	step_index = 0
	is_playing = true
	_execute_current_step()


func _execute_current_step() -> void:
	if step_index >= SCRIPT_SEQUENCE.size():
		_finish_trailer()
		return

	if is_instance_valid(step_tween):
		step_tween.kill()
	if is_instance_valid(camera_tween):
		camera_tween.kill()

	var step: Dictionary = SCRIPT_SEQUENCE[step_index]
	var kind: String = step.get("type", "text")

	if progress_panel and progress_label:
		var caption: String = step.get("caption", step.get("title", ""))
		caption = caption.replace("\n", "  ·  ")
		progress_label.text = "[%d/%d] %s  ·  ESC: Salir  ·  ENTER: Siguiente" % [step_index + 1, SCRIPT_SEQUENCE.size(), caption]

	if kind == "text":
		_play_text_card(step)
	else:
		_play_scene_shot(step)


func _play_text_card(step: Dictionary) -> void:
	if is_instance_valid(current_level):
		current_level.queue_free()
		current_level = null
		current_camera = null

	black_backdrop.show()
	black_backdrop.modulate.a = 1.0

	var is_title: bool = step.get("is_title_card", false)
	var is_dev: bool = step.get("is_dev_card", false)

	title_label.text = step.get("title", "")
	subtitle_label.text = step.get("subtitle", "")
	tag_label.text = step.get("tag", "")

	subtitle_label.visible = not subtitle_label.text.is_empty()
	tag_label.visible = not tag_label.text.is_empty()

	if is_title:
		# Pantalla principal CONTRA-RUTA
		title_label.add_theme_font_size_override("font_size", 38)
		title_label.add_theme_color_override("font_color", Color("ffd685"))
		title_label.offset_top = -65
		title_label.offset_bottom = 15

		subtitle_label.add_theme_font_size_override("font_size", 17)
		subtitle_label.add_theme_color_override("font_color", Color("f0ece1"))
		subtitle_label.offset_top = 22
		subtitle_label.offset_bottom = 60

	elif is_dev:
		# Pantalla Chuño.exe y Desarrolladores
		title_label.add_theme_font_size_override("font_size", 34)
		title_label.add_theme_color_override("font_color", Color("ffd685"))
		title_label.offset_top = -78
		title_label.offset_bottom = -25

		subtitle_label.add_theme_font_size_override("font_size", 19)
		subtitle_label.add_theme_color_override("font_color", Color("ffffff"))
		subtitle_label.offset_top = -18
		subtitle_label.offset_bottom = 58

		tag_label.add_theme_font_size_override("font_size", 13)
		tag_label.add_theme_color_override("font_color", Color("c0b8a4"))
		tag_label.offset_top = 66
		tag_label.offset_bottom = 100

	else:
		# Tarjetas narrativas en gran formato
		var has_sub: bool = subtitle_label.visible
		var font_sz: int = step.get("font_size", 28)
		title_label.add_theme_font_size_override("font_size", font_sz)
		title_label.add_theme_color_override("font_color", Color("f7f1e1"))
		
		if has_sub:
			title_label.offset_top = -70
			title_label.offset_bottom = 5
			subtitle_label.add_theme_font_size_override("font_size", 18)
			subtitle_label.add_theme_color_override("font_color", Color("ffd685"))
			subtitle_label.offset_top = 16
			subtitle_label.offset_bottom = 65
			tag_label.add_theme_font_size_override("font_size", 13)
			tag_label.add_theme_color_override("font_color", Color("bcb7a8"))
			tag_label.offset_top = 74
			tag_label.offset_bottom = 110
		else:
			# Frase sola centrada verticalmente con mayor impacto visual
			title_label.offset_top = -50
			title_label.offset_bottom = 50

	text_container.modulate.a = 0.0
	fade_curtain.modulate.a = 0.0

	var dur: float = float(step.get("duration", 3.8))

	step_tween = create_tween()
	# Fade in de texto
	step_tween.tween_property(text_container, "modulate:a", 1.0, 0.45).set_trans(Tween.TRANS_SINE)
	# Espera en pantalla
	step_tween.tween_interval(maxf(0.5, dur - 0.9))
	# Fade out de texto
	step_tween.tween_property(text_container, "modulate:a", 0.0, 0.45).set_trans(Tween.TRANS_SINE)
	step_tween.tween_callback(func():
		step_index += 1
		_execute_current_step()
	)


func _play_scene_shot(step: Dictionary) -> void:
	text_container.modulate.a = 0.0
	fade_curtain.modulate.a = 1.0

	var scene_path: String = step.get("scene", "")
	var day: int = int(step.get("day", 1))

	# Preparar estado
	GameManager.trailer_mode = true
	GameManager.set_day(day as GameManager.Day)
	if day == GameManager.Day.VIERNES:
		GameManager.grant_key_photo()
		GameManager.money_bs = max(GameManager.money_bs, 75)
	elif day >= GameManager.Day.SABADO:
		GameManager.set_item("has_patio_card", true)
		GameManager.set_item("has_office_docs", true)
		GameManager.set_item("has_master_key", true)
		GameManager.set_item("has_wire_cutters", true)
		GameManager.set_item("has_tactical_flashlight", true)

	if is_instance_valid(current_level):
		current_level.queue_free()
		current_level = null
		current_camera = null

	current_level = load(scene_path).instantiate()
	scene_container.add_child(current_level)

	# Limpiar UI del nivel para captura totalmente despejada
	if current_level.get("ui_layer") is CanvasLayer:
		current_level.get("ui_layer").hide()
	if current_level.get("hud") is Control:
		current_level.get("hud").hide()
	if current_level.get("objective_guide") is Control:
		current_level.get("objective_guide").hide()
	if current_level.get("dialogue") != null:
		current_level.get("dialogue").set("active", false)
	if current_level.get("hotspot_indicator") is CanvasItem:
		current_level.get("hotspot_indicator").hide()

	# Configuración de luz/atmósfera para el prólogo
	if step.get("time_mode") == "night" and current_level.has_method("_apply_atmosphere"):
		current_level.call("_apply_atmosphere", 1.0)
		current_level.set("_lights_off", true)
		if is_instance_valid(current_level.get("torrico")):
			current_level.get("torrico").hide()
		if is_instance_valid(current_level.get("julia")):
			current_level.get("julia").hide()
	elif step.get("time_mode") == "dusk" and current_level.has_method("_apply_atmosphere"):
		current_level.call("_apply_atmosphere", 0.0)

	# Configurar cámara
	if current_level.get("camera") is Camera2D:
		current_camera = current_level.get("camera") as Camera2D
	else:
		current_camera = current_level.find_child("Camera2D", true, false) as Camera2D

	if current_camera == null:
		current_camera = Camera2D.new()
		current_level.add_child(current_camera)

	# Desacoplar cámara del jugador
	if current_camera.get_parent() != current_level:
		var old_p = current_camera.global_position
		current_camera.get_parent().remove_child(current_camera)
		current_level.add_child(current_camera)
		current_camera.global_position = old_p

	current_camera.position_smoothing_enabled = false
	var cam_start: Vector2 = step.get("cam_start", Vector2(320, 180))
	var cam_target: Vector2 = step.get("cam_target", cam_start)
	current_camera.global_position = cam_start

	var dur: float = float(step.get("duration", 5.0))

	# Ocultar telón negro para revelar la escena viva
	black_backdrop.hide()

	# Paneo cinemático suave e independiente
	if cam_start != cam_target:
		camera_tween = create_tween()
		camera_tween.tween_property(current_camera, "global_position", cam_target, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# Fundido de entrada y salida con la escena
	step_tween = create_tween()
	step_tween.tween_property(fade_curtain, "modulate:a", 0.0, 0.45).set_trans(Tween.TRANS_SINE)
	step_tween.tween_interval(maxf(0.1, dur - 0.9))
	step_tween.tween_property(fade_curtain, "modulate:a", 1.0, 0.45).set_trans(Tween.TRANS_SINE)
	step_tween.tween_callback(func():
		if is_instance_valid(camera_tween):
			camera_tween.kill()
		step_index += 1
		_execute_current_step()
	)


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return

	var key := (event as InputEventKey).keycode

	if key == KEY_ESCAPE:
		_exit_trailer()
		get_viewport().set_input_as_handled()
	elif key == KEY_RIGHT or key == KEY_ENTER or key == KEY_SPACE:
		# Saltar de inmediato al siguiente paso
		step_index += 1
		_execute_current_step()
		get_viewport().set_input_as_handled()
	elif key == KEY_LEFT:
		# Volver al paso anterior
		step_index = maxi(0, step_index - 1)
		_execute_current_step()
		get_viewport().set_input_as_handled()
	elif key == KEY_H:
		progress_visible = not progress_visible
		progress_panel.modulate.a = 1.0 if progress_visible else 0.0
		get_viewport().set_input_as_handled()


func _exit_trailer() -> void:
	is_playing = false
	if is_instance_valid(step_tween):
		step_tween.kill()
	if is_instance_valid(camera_tween):
		camera_tween.kill()
	if is_instance_valid(music_player):
		music_player.stop()
		music_player.queue_free()
	if is_instance_valid(current_level):
		current_level.queue_free()
	GameManager.trailer_mode = false
	exited.emit()


func _finish_trailer() -> void:
	is_playing = false
	if is_instance_valid(camera_tween):
		camera_tween.kill()
	if is_instance_valid(music_player):
		var tw := create_tween()
		tw.tween_property(music_player, "volume_db", -80.0, 2.0)
		tw.tween_callback(music_player.queue_free)
	await get_tree().create_timer(1.0).timeout
	GameManager.trailer_mode = false
	finished.emit()
