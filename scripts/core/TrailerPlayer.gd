class_name TrailerPlayer
extends Node2D
## Reproductor cinematográfico automatizado del tráiler de Contra-Ruta.
## Ejecuta la secuencia completa con pantallas negras, intertítulos en gran formato,
## 11 tomas reales in-game por toda la ciudad de La Paz y créditos de desarrolladores.

signal finished
signal exited

const SCRIPT_SEQUENCE: Array[Dictionary] = [
	# ---------------------------------------------------------
	# BLOQUE 1: El Golpe y la Amenaza (0:00 - 0:34)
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
		"title": "«Trabajaste toda la vida...»",
		"subtitle": "",
		"tag": "",
		"font_size": 30,
	},
	{
		"type": "scene",
		"scene": "res://scenes/levels/MartesSanPedro.tscn",
		"day": GameManager.Day.MARTES,
		"stg": 0,
		"duration": 5.5,
		"cam_start": Vector2(400, 360),
		"cam_target": Vector2(580, 360),
		"caption": "San Pedro · La Parada del Minibús 131",
		"actor_name": "torrico",
		"actor_bubble": "¡Nos quieren rematar la sede, Samuel!",
		"bubble_delay": 0.8,
		"bubble_duration": 3.4,
	},
	{
		"type": "scene",
		"scene": "res://scenes/levels/MartesObelisco.tscn",
		"day": GameManager.Day.MARTES,
		"stg": 1,
		"duration": 5.5,
		"cam_start": Vector2(1480, 440),
		"cam_target": Vector2(1600, 440),
		"caption": "El Obelisco · Corazón del Tránsito Paceño",
		"actor_name": "lustrabotas",
		"actor_bubble": "¡Lustre, jefe! Pomada negra y café.",
		"bubble_delay": 0.8,
		"bubble_duration": 3.2,
	},
	{
		"type": "text",
		"duration": 4.0,
		"title": "«...y de un día para otro,\nte lo quieren quitar todo.»",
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
		"cam_start": Vector2(1280, 200),
		"cam_target": Vector2(1460, 200),
		"caption": "Plaza San Francisco · Basílica y Calle Sagárnaga",
		"actor_name": "yatiri_npc",
		"actor_bubble": "La coca no miente: la suerte está echada.",
		"bubble_delay": 0.8,
		"bubble_duration": 3.4,
	},
	{
		"type": "scene",
		"scene": "res://scenes/levels/JuevesPrado.tscn",
		"day": GameManager.Day.JUEVES,
		"stg": 0,
		"duration": 5.5,
		"cam_start": Vector2(1100, 490),
		"cam_target": Vector2(1280, 490),
		"caption": "El Prado · La Alameda y Tradición Paceña",
		"actor_name": "abuelo",
		"actor_bubble": "Vengan, palomitas... coman tranquilas.",
		"bubble_delay": 0.8,
		"bubble_duration": 3.4,
	},

	# ---------------------------------------------------------
	# BLOQUE 2: La Trampa y la Cuenta Regresiva (0:34 - 0:56)
	# ---------------------------------------------------------
	{
		"type": "text",
		"duration": 4.0,
		"title": "«Una trampa legal.\nNadie te va a defender.»",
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
		"duration": 3.5,
		"title": "«Quedan 7 días.»",
		"subtitle": "",
		"tag": "",
		"font_size": 32,
	},
	{
		"type": "scene",
		"scene": "res://scenes/levels/ViernesPrado.tscn",
		"day": GameManager.Day.VIERNES,
		"stg": 0,
		"duration": 5.0,
		"cam_start": Vector2(1600, 260),
		"cam_target": Vector2(1750, 260),
		"caption": "El Prado · Inversiones Valdivia S.A.",
		"actor_name": "escolta_viernes",
		"actor_bubble": "Propiedad privada. Prohibido acercarse.",
		"bubble_delay": 0.8,
		"bubble_duration": 3.2,
	},

	# ---------------------------------------------------------
	# BLOQUE 3: El Dilema Moral (0:56 - 1:16)
	# ---------------------------------------------------------
	{
		"type": "text",
		"duration": 3.8,
		"title": "«Si las reglas están hechas\npara que pierdas...»",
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
		"duration": 3.8,
		"title": "«...es momento de cruzar\nal otro lado.»",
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
		"duration": 3.0,
		"cam_start": Vector2(460, 180),
		"cam_target": Vector2(640, 180),
		"caption": "Calle Linares · Lluvia y Sombrillas",
	},
	{
		"type": "scene",
		"scene": "res://scenes/levels/SabadoPatio.tscn",
		"day": GameManager.Day.SABADO,
		"stg": 0,
		"duration": 3.0,
		"cam_start": Vector2(380, 280),
		"cam_target": Vector2(560, 280),
		"caption": "Pura Pura · Infiltración y Reflectores",
	},
	{
		"type": "scene",
		"scene": "res://scenes/levels/SabadoGalpon.tscn",
		"day": GameManager.Day.SABADO,
		"stg": 1,
		"duration": 3.0,
		"cam_start": Vector2(580, 270),
		"cam_target": Vector2(704, 270),
		"caption": "Pura Pura · La Bóveda de Caudales",
	},
	{
		"type": "scene",
		"scene": "res://scenes/levels/DomingoPorton.tscn",
		"day": GameManager.Day.DOMINGO,
		"stg": 0,
		"duration": 3.5,
		"cam_start": Vector2(320, 180),
		"cam_target": Vector2(320, 180),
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
	for child in current_level.get_children():
		if child is CanvasLayer:
			child.hide()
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

	# Inmovilizar al jugador en la escena del tráiler
	var pl = current_level.get("player")
	if pl == null and current_level.get("samuel") is Node2D:
		pl = current_level.get("samuel")
	if is_instance_valid(pl) and "can_move" in pl:
		pl.can_move = false

	# Preparar actores y globos de diálogo temáticos
	_setup_shot_actors(step)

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


func _setup_shot_actors(step: Dictionary) -> void:
	if not is_instance_valid(current_level):
		return

	var scene_path: String = step.get("scene", "")

	# 1. San Pedro: Posicionar a Samuel junto a Don Torrico y la 131
	if scene_path.ends_with("MartesSanPedro.tscn"):
		var torrico = current_level.get("torrico")
		if is_instance_valid(torrico):
			torrico.set_facing(CharacterNPC.Facing.DOWN)
		var pl = current_level.get("player")
		if is_instance_valid(pl):
			pl.position = Vector2(436, 424)
			pl.face(Vector2.RIGHT)
			pl.can_move = false

	# 2. El Obelisco: Lustrabotas con su cajón en plena acción
	elif scene_path.ends_with("MartesObelisco.tscn"):
		var lb = current_level.get("lustrabotas")
		if is_instance_valid(lb):
			lb.position = Vector2(1820, 448)
			if lb.has_method("enter_shining"):
				lb.enter_shining(7.0)

	# 3. San Francisco: Yatiri en lectura de coca ceremonial con sahumerio
	elif scene_path.ends_with("MiercolesPerez.tscn"):
		var yt = current_level.get("yatiri_npc")
		if is_instance_valid(yt) and yt.has_method("set_coca_reading"):
			yt.set_coca_reading(8.0)

	# 4. El Prado: Abuelito y bandadas de palomas en el camellón
	elif scene_path.ends_with("JuevesPrado.tscn"):
		var abuelo = current_level.get("abuelo")
		if is_instance_valid(abuelo) and abuelo.has_method("set_feeding"):
			abuelo.set_feeding(8.0)

	# 5. Viernes Prado: Escolta armado custodiando la vagoneta de Valdivia
	elif scene_path.ends_with("ViernesPrado.tscn"):
		var esc = current_level.get("escolta_viernes")
		if is_instance_valid(esc):
			esc.set_facing(CharacterNPC.Facing.DOWN)

	# Disparo de globo de diálogo si está definido
	var actor_key: String = step.get("actor_name", "")
	var bubble_text: String = step.get("actor_bubble", "")
	var delay: float = float(step.get("bubble_delay", 0.8))
	var duration: float = float(step.get("bubble_duration", 3.0))

	if not actor_key.is_empty() and not bubble_text.is_empty():
		var actor_node: Node = current_level.get(actor_key)
		if actor_node == null:
			actor_node = current_level.find_child(actor_key, true, false)
		if is_instance_valid(actor_node):
			get_tree().create_timer(delay).timeout.connect(func():
				if is_instance_valid(actor_node) and actor_node.has_method("say"):
					actor_node.say(bubble_text, duration)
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
