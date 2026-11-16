extends Node
## Flujo de la partida: splash → título → Prólogo (Lunes) → días jugables de la semana.
## Cada día se compone de uno o más tramos (escenas DayLevel). Entre días se muestra el
## calendario (DayTransition). Al fallar un tramo se reintenta desde su checkpoint.

const BACKDROP := preload("res://scenes/levels/SanPedro.tscn")
const ROOM := preload("res://scenes/levels/Prologo.tscn")
const DIALOGUE := preload("res://scripts/ui/DialogueBox.gd")
const DOC_VIEWER := preload("res://scripts/ui/DocumentViewer.gd")
const DAY_TRANSITION := preload("res://scripts/ui/DayTransition.gd")
const TRAILER_DIRECTOR := preload("res://scripts/core/TrailerDirector.gd")
const TRAILER_PLAYER := preload("res://scripts/core/TrailerPlayer.gd")
const DIALOGUES_LUNES := "res://data/dialogues/lunes.json"
const STREETS := [preload("res://scenes/levels/SanPedro.tscn"), preload("res://scenes/levels/Obelisco.tscn"), preload("res://scenes/levels/PerezVelasco.tscn")]
const STOP_NAMES := ["SAN PEDRO", "OBELISCO", "PÉREZ VELASCO"]
const INTERACTION_RANGE := 48.0
const STREET_WIDTH := 1344.0

## Tramos jugables de cada día, en orden.
var DAY_STAGES := {
	GameManager.Day.MARTES: [
		{"scene": "res://scenes/levels/MartesSanPedro.tscn", "caption": "LÍNEA 131  ·  SAN PEDRO"},
		{"scene": "res://scenes/levels/MartesObelisco.tscn", "caption": "LÍNEA 131  ·  OBELISCO"},
	],
	GameManager.Day.MIERCOLES: [
		{"scene": "res://scenes/levels/MiercolesPerez.tscn", "caption": "PÉREZ VELASCO  ·  SAN FRANCISCO"},
	],
	GameManager.Day.JUEVES: [
		{"scene": "res://scenes/levels/JuevesPrado.tscn", "caption": "EL PRADO  ·  AV. 16 DE JULIO"},
	],
	GameManager.Day.VIERNES: [
		{"scene": "res://scenes/levels/ViernesPrado.tscn", "caption": "EL PRADO  ·  AV. 16 DE JULIO  ·  16:45"},
		{"scene": "res://scenes/levels/CalleLinaresNoche.tscn", "caption": "CALLE LINARES  ·  MERCADO DE LAS BRUJAS  ·  20:30"},
	],
	GameManager.Day.SABADO: [
		{"scene": "res://scenes/levels/SabadoPatio.tscn", "caption": "PURA PURA  ·  PATIO DE CARGA"},
		{"scene": "res://scenes/levels/SabadoDespacho.tscn", "caption": "PURA PURA  ·  DESPACHO DE VALDIVIA"},
		{"scene": "res://scenes/levels/SabadoGalpon.tscn", "caption": "PURA PURA  ·  GALPÓN Y BÓVEDA"},
	],
	# "ending": el tramo solo se juega si GameManager.ending coincide (los dos finales).
	GameManager.Day.DOMINGO: [
		{"scene": "res://scenes/levels/DomingoPorton.tscn", "caption": "PURA PURA  ·  EL PORTÓN  ·  06:00"},
		{"scene": "res://scenes/levels/DomingoFinalA.tscn", "caption": "FINAL A  ·  PONER LA CARA", "ending": GameManager.Ending.A_PONER_LA_CARA},
		{"scene": "res://scenes/levels/DomingoFuga.tscn", "caption": "FINAL B  ·  ¡A CONTRA-RUTA!", "ending": GameManager.Ending.B_CONTRARUTA},
		{"scene": "res://scenes/levels/DomingoFinalB.tscn", "caption": "RADIO COMUNITARIA  ·  06:52", "ending": GameManager.Ending.B_CONTRARUTA},
	],
}

enum Stage { TITLE, PROLOGUE, STREET, TRANSITION, CHOICE, CAUGHT, DEPARTURE, DAY, DAY_TRANSITION, TO_BE_CONTINUED, SPLASH, CREDITS }

var stage := Stage.TITLE
var world: Node
var level: Node
var player: Player
var ui: Control
var dialogue: DialogueBox
var doc_viewer: DocumentViewer
var notebook: Notebook
var objective: Label
var lunes_day_lbl: Label
var lunes_countdown_lbl: Label
var prompt: Label
var status: Label
var notes: Label
var suspicion_bar: ProgressBar
var pause_panel: ColorRect
var pause_notes: Label
var day_transition: DayTransition
var checkpoint: Dictionary = {}
var paused := false
var data: Dictionary
var conversation := ""
var stop_index := 0
var met_torrico := false
var called_route := false
var heard_tip := false
var talked: Dictionary = {}
var traits: Array[String] = []
var voice_time := 0.0
var cover_time := 0.0
var voice_cooldown := 0.0
var stop_time := 90.0
var warned := false
var selected: CharacterNPC
var choice_nodes: Array[Control] = []
var wrong_guesses := 0
var chat_exposed := false
var route_bubble: SpeechBubble
var audio: Node
var title_music_player: AudioStreamPlayer
var credits_roll_node: Control = null
var credits_max_scroll: float = 0.0
var credits_scroll_speed: float = 36.0
var credits_end_timer: float = 0.0
var radio_announced := false
var radio_station_index := 0
var radio_tuesday_count := 0
var caldera_visit_count := 0
var ventana_visit_count := 0
var croquis_visit_count := 0
var periodicos_visit_count := 0
var foto_visit_count := 0

var current_day_enum: GameManager.Day = GameManager.Day.MARTES
var day_stage_index := 0


func _ready() -> void:
	data = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogues/inicio.json"))
	audio = preload("res://scripts/core/GameAudio.gd").new()
	add_child(audio)
	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	ui = Control.new()
	ui.theme = preload("res://assets/ui/game_theme.tres")
	ui.theme.default_font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ui)
	GameManager.caught.connect(_caught)
	if DisplayServer.get_name() == "headless" or "--skip-splash" in OS.get_cmdline_args() or "--skip-splash" in OS.get_cmdline_user_args():
		_show_title()
	else:
		_show_splash()


func _show_splash() -> void:
	_clear()
	stage = Stage.SPLASH
	var bg := _rect(Vector2.ZERO, Vector2(640, 360), Color.BLACK)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	var splash_path := "res://assets/videos/chuno-exe.ogv"
	if ResourceLoader.exists(splash_path):
		var splash_stream = load(splash_path)
		if splash_stream:
			var video := VideoStreamPlayer.new()
			video.name = "SplashPlayer"
			video.stream = splash_stream
			video.expand = true
			video.size = Vector2(640, 360)
			video.position = Vector2.ZERO
			video.mouse_filter = Control.MOUSE_FILTER_IGNORE
			video.finished.connect(_finish_splash)
			ui.add_child(video)
			video.play()
			return
	_finish_splash()


func _finish_splash() -> void:
	if stage != Stage.SPLASH:
		return
	_show_title()


func _clear() -> void:
	paused = false
	if is_instance_valid(audio):
		if audio.has_method("stop_alarm_morning"):
			audio.stop_alarm_morning()
		if audio.has_method("stop_activity_audio"):
			audio.stop_activity_audio(0.0)
	if is_instance_valid(world):
		remove_child(world)
		world.queue_free()
	world = null
	level = null
	player = null
	selected = null
	if is_instance_valid(day_transition):
		day_transition.queue_free()
	day_transition = null
	doc_viewer = null
	lunes_day_lbl = null
	lunes_countdown_lbl = null
	objective = null
	for child in ui.get_children():
		if child is VideoStreamPlayer:
			child.stop()
		ui.remove_child(child)
		child.queue_free()
	dialogue = null
	choice_nodes.clear()
	if stage != Stage.TITLE:
		_stop_title_music()


func _stop_title_music() -> void:
	if is_instance_valid(title_music_player):
		title_music_player.stop()
		title_music_player.queue_free()
		title_music_player = null


func _label(text: String, at: Vector2, bounds: Vector2, font_size: int = 16, color: Color = Color("eee4d1")) -> Label:
	var label := Label.new()
	label.text = text
	label.position = at
	label.size = bounds
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(label)
	return label


func _rect(at: Vector2, bounds: Vector2, color: Color) -> ColorRect:
	var rect := ColorRect.new()
	rect.position = at
	rect.size = bounds
	rect.color = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(rect)
	return rect


func _button(text: String, at: Vector2, bounds: Vector2, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.position = at
	button.size = bounds
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_color", Color("f6ecd5"))
	button.add_theme_color_override("font_hover_color", Color("ffffff"))
	button.add_theme_color_override("font_focus_color", Color("ffffff"))
	button.add_theme_color_override("font_pressed_color", Color("ffd685"))
	for st in ["normal", "hover", "pressed", "focus"]:
		var style := StyleBoxFlat.new()
		style.set_corner_radius_all(0)
		style.set_border_width_all(2)
		match st:
			"normal":
				style.bg_color = Color(0.08, 0.08, 0.11, 0.92)
				style.border_color = Color("b89354")
			"hover", "focus":
				style.bg_color = Color(0.24, 0.19, 0.13, 0.98)
				style.border_color = Color("ffd685")
			"pressed":
				style.bg_color = Color(0.14, 0.11, 0.08, 0.98)
				style.border_color = Color("dfba78")
		button.add_theme_stylebox_override(st, style)
	button.pressed.connect(callback)
	button.mouse_entered.connect(func(): if is_instance_valid(audio): audio.play("blip"))
	button.focus_entered.connect(func(): if is_instance_valid(audio): audio.play("blip"))
	ui.add_child(button)
	return button


func _show_title() -> void:
	_clear()
	stage = Stage.TITLE
	var video_path := "res://assets/videos/video-inicio.ogv"
	if ResourceLoader.exists(video_path):
		var title_stream = load(video_path)
		if title_stream:
			var video_bg := VideoStreamPlayer.new()
			video_bg.name = "TitleVideo"
			video_bg.stream = title_stream
			video_bg.expand = true
			video_bg.size = Vector2(640, 360)
			video_bg.loop = true
			video_bg.volume_db = -80.0
			video_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ui.add_child(video_bg)
			video_bg.play()
	if not ui.has_node("TitleVideo"):
		_mount_street(0, true)

	var music_path := "res://assets/audio/music/Illimani Horizon.mp3"
	if not is_instance_valid(title_music_player) or not title_music_player.playing:
		if ResourceLoader.exists(music_path):
			var stream: AudioStream = load(music_path)
			if stream:
				if not is_instance_valid(title_music_player):
					title_music_player = AudioStreamPlayer.new()
					title_music_player.name = "TitleMusicPlayer"
					add_child(title_music_player)
					title_music_player.finished.connect(func():
						if is_instance_valid(title_music_player) and stage == Stage.TITLE:
							title_music_player.play()
					)
				title_music_player.stream = stream
				title_music_player.volume_db = GameManager.get_music_db(-6.0)
				title_music_player.play()
	elif is_instance_valid(title_music_player):
		title_music_player.volume_db = GameManager.get_music_db(-6.0)

	# Fondo degradado horizontal suave para la columna interactiva izquierda
	var vignette_left := TextureRect.new()
	vignette_left.name = "TitleVignette"
	vignette_left.position = Vector2.ZERO
	vignette_left.size = Vector2(340, 360)
	vignette_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(0.02, 0.03, 0.05, 0.70), Color(0.02, 0.03, 0.05, 0.0)])
	grad.offsets = PackedFloat32Array([0.55, 1.0])
	var grad_tex := GradientTexture2D.new()
	grad_tex.gradient = grad
	grad_tex.width = 340
	grad_tex.height = 360
	grad_tex.fill_from = Vector2(0.0, 0.5)
	grad_tex.fill_to = Vector2(1.0, 0.5)
	vignette_left.texture = grad_tex
	ui.add_child(vignette_left)

	# Barra de acento dorada enmarcando el bloque de control
	var bar := ColorRect.new()
	bar.position = Vector2(24, 46)
	bar.size = Vector2(3, 260)
	bar.color = Color("c7a368")
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(bar)

	var logo_path := "res://assets/images/Contraruta.png"
	if ResourceLoader.exists(logo_path):
		var logo_tex = load(logo_path)
		if logo_tex:
			var logo_rect := TextureRect.new()
			logo_rect.texture = logo_tex
			logo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			logo_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			logo_rect.position = Vector2(36, 48)
			logo_rect.size = Vector2(285, 78)
			logo_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ui.add_child(logo_rect)

	var sub_path := "res://assets/images/al_otro_lado_de_la_ley.png"
	if ResourceLoader.exists(sub_path):
		var sub_tex = load(sub_path)
		if sub_tex:
			var sub_rect := TextureRect.new()
			sub_rect.texture = sub_tex
			sub_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			sub_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			sub_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			sub_rect.position = Vector2(38, 130)
			sub_rect.size = Vector2(250, 42)
			sub_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ui.add_child(sub_rect)

	# Fila 1: Botón Principal JUGAR y Botón DÍAS
	var play_btn := Button.new()
	play_btn.name = "PlayButton"
	play_btn.text = "JUGAR"
	play_btn.position = Vector2(38, 218)
	play_btn.size = Vector2(148, 44)
	play_btn.add_theme_font_size_override("font_size", 32)
	play_btn.add_theme_color_override("font_color", Color("ffffff"))
	play_btn.add_theme_color_override("font_hover_color", Color("fff2c4"))
	play_btn.add_theme_color_override("font_focus_color", Color("fff2c4"))
	play_btn.add_theme_color_override("font_pressed_color", Color("ffd685"))

	var play_style_normal := StyleBoxFlat.new()
	play_style_normal.bg_color = Color(0.08, 0.08, 0.11, 0.95)
	play_style_normal.border_color = Color("c7a368")
	play_style_normal.set_border_width_all(2)
	play_style_normal.set_corner_radius_all(0)

	var play_style_hover := StyleBoxFlat.new()
	play_style_hover.bg_color = Color(0.25, 0.19, 0.12, 0.98)
	play_style_hover.border_color = Color("ffe599")
	play_style_hover.set_border_width_all(3)
	play_style_hover.set_corner_radius_all(0)

	var play_style_pressed := StyleBoxFlat.new()
	play_style_pressed.bg_color = Color(0.14, 0.11, 0.08, 0.98)
	play_style_pressed.border_color = Color("dfba78")
	play_style_pressed.set_border_width_all(2)
	play_style_pressed.set_corner_radius_all(0)

	play_btn.add_theme_stylebox_override("normal", play_style_normal)
	play_btn.add_theme_stylebox_override("hover", play_style_hover)
	play_btn.add_theme_stylebox_override("focus", play_style_hover)
	play_btn.add_theme_stylebox_override("pressed", play_style_pressed)

	play_btn.pressed.connect(_start_game)
	play_btn.mouse_entered.connect(func(): if is_instance_valid(audio): audio.play("blip"))
	play_btn.focus_entered.connect(func(): if is_instance_valid(audio): audio.play("blip"))
	ui.add_child(play_btn)
	play_btn.grab_focus()

	# Botón DÍAS para entrar directo a cualquier día jugable
	var chap_btn := _button("DÍAS", Vector2(196, 218), Vector2(92, 44), _show_chapters)
	chap_btn.name = "ChaptersButton"

	# Botón DEMO para grabación cinematográfica del tráiler (cámara libre sin HUD)
	var demo_btn := _button("DEMO", Vector2(298, 218), Vector2(84, 44), _show_trailer_director_menu)
	demo_btn.name = "DemoButton"
	demo_btn.add_theme_color_override("font_color", Color("ffd685"))
	demo_btn.add_theme_color_override("font_hover_color", Color("ffffff"))

	# Fila 2: Botonera complementaria (OPCIONES, CONTROLES, CRÉDITOS)
	var opt_btn := _button("OPCIONES", Vector2(38, 272), Vector2(100, 32), _show_options)
	opt_btn.name = "OptionsButton"

	var ctrl_btn := _button("CONTROLES", Vector2(144, 272), Vector2(100, 32), _show_controls)
	ctrl_btn.name = "ControlsButton"

	var cred_btn := _button("CRÉDITOS", Vector2(250, 272), Vector2(80, 32), _show_credits)
	cred_btn.name = "CreditsButton"

	# Conexión de vecinos de foco para navegación perfecta con teclado/gamepad
	play_btn.focus_neighbor_right = chap_btn.get_path()
	play_btn.focus_neighbor_bottom = opt_btn.get_path()
	chap_btn.focus_neighbor_left = play_btn.get_path()
	chap_btn.focus_neighbor_right = demo_btn.get_path()
	chap_btn.focus_neighbor_bottom = ctrl_btn.get_path()
	demo_btn.focus_neighbor_left = chap_btn.get_path()
	demo_btn.focus_neighbor_bottom = cred_btn.get_path()

	opt_btn.focus_neighbor_top = play_btn.get_path()
	opt_btn.focus_neighbor_right = ctrl_btn.get_path()
	ctrl_btn.focus_neighbor_top = chap_btn.get_path()
	ctrl_btn.focus_neighbor_left = opt_btn.get_path()
	ctrl_btn.focus_neighbor_right = cred_btn.get_path()
	cred_btn.focus_neighbor_top = demo_btn.get_path()
	cred_btn.focus_neighbor_left = ctrl_btn.get_path()


func _ui_button(parent: Node, text: String, at: Vector2, bounds: Vector2, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.position = at
	button.size = bounds
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_color", Color("f6ecd5"))
	button.add_theme_color_override("font_hover_color", Color("ffffff"))
	button.add_theme_color_override("font_focus_color", Color("ffffff"))
	button.add_theme_color_override("font_pressed_color", Color("ffd685"))
	for st in ["normal", "hover", "pressed", "focus"]:
		var style := StyleBoxFlat.new()
		style.set_corner_radius_all(0)
		style.set_border_width_all(2)
		match st:
			"normal":
				style.bg_color = Color(0.08, 0.08, 0.11, 0.94)
				style.border_color = Color("b89354")
			"hover", "focus":
				style.bg_color = Color(0.24, 0.19, 0.13, 0.98)
				style.border_color = Color("ffd685")
			"pressed":
				style.bg_color = Color(0.14, 0.11, 0.08, 0.98)
				style.border_color = Color("dfba78")
		button.add_theme_stylebox_override(st, style)
	button.pressed.connect(callback)
	button.mouse_entered.connect(func(): if is_instance_valid(audio): audio.play("blip"))
	button.focus_entered.connect(func(): if is_instance_valid(audio): audio.play("blip"))
	parent.add_child(button)
	return button


func _show_toast_notification(text: String, is_alert: bool = false) -> void:
	if not is_instance_valid(ui):
		return
	var old := ui.get_node_or_null("ScreenToast")
	if is_instance_valid(old):
		old.queue_free()

	var toast := Panel.new()
	toast.name = "ScreenToast"
	toast.size = Vector2(280, 36)
	toast.position = Vector2(180, 24)
	toast.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.08, 0.12, 0.96)
	style.border_color = Color("d9534f") if is_alert else Color("dfba78")
	style.set_border_width_all(2)
	style.set_corner_radius_all(3)
	toast.add_theme_stylebox_override("panel", style)

	var lbl := Label.new()
	lbl.text = text
	lbl.size = Vector2(280, 36)
	lbl.position = Vector2.ZERO
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 15)
	lbl.add_theme_color_override("font_color", Color("ff8b80") if is_alert else Color("ffd685"))
	toast.add_child(lbl)

	ui.add_child(toast)

	toast.modulate.a = 0.0
	var tw := toast.create_tween()
	tw.tween_property(toast, "modulate:a", 1.0, 0.12)
	tw.tween_interval(1.4)
	tw.tween_property(toast, "modulate:a", 0.0, 0.35)
	tw.tween_callback(toast.queue_free)


func _show_options() -> void:
	var existing := ui.get_node_or_null("OptionsFullScreen")
	if existing:
		existing.queue_free()
		return
	var ch_pan := ui.get_node_or_null("ChaptersPanel")
	if is_instance_valid(ch_pan): ch_pan.queue_free()
	var co := ui.get_node_or_null("ControlsFullScreen")
	if is_instance_valid(co): co.queue_free()
	var cr := ui.get_node_or_null("CreditsFullScreen")
	if is_instance_valid(cr): cr.queue_free()

	var root := Control.new()
	root.name = "OptionsFullScreen"
	root.size = Vector2(640, 360)
	root.position = Vector2.ZERO
	ui.add_child(root)

	# Capa completa semitransparente que cubre exactamente toda la pantalla sobre el video
	var bg := ColorRect.new()
	bg.size = Vector2(640, 360)
	bg.position = Vector2.ZERO
	bg.color = Color(0.05, 0.06, 0.09, 0.88)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(bg)

	# Borde perimetral elegante a pantalla completa
	var frame := ReferenceRect.new()
	frame.position = Vector2(16, 12)
	frame.size = Vector2(608, 336)
	frame.border_color = Color("c7a368")
	frame.border_width = 2.0
	frame.editor_only = false
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(frame)

	var title := UIKit.label(root, "AJUSTES Y OPCIONES", Vector2(40, 22), Vector2(560, 24), 22, UIKit.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var dbar := ColorRect.new()
	dbar.position = Vector2(40, 50)
	dbar.size = Vector2(560, 2)
	dbar.color = Color("8c734b")
	root.add_child(dbar)

	# Slider Volumen General
	UIKit.label(root, "Volumen General", Vector2(60, 68), Vector2(180, 22), 16, UIKit.INK)
	var master_slider := HSlider.new()
	master_slider.position = Vector2(250, 70)
	master_slider.size = Vector2(330, 18)
	master_slider.min_value = 0.0
	master_slider.max_value = 1.0
	master_slider.step = 0.05
	master_slider.value = GameManager.master_volume
	master_slider.value_changed.connect(func(val: float):
		GameManager.set_master_volume(val)
		if is_instance_valid(title_music_player):
			title_music_player.volume_db = GameManager.get_music_db(-6.0)
	)
	root.add_child(master_slider)

	# Slider Música
	UIKit.label(root, "Música de fondo", Vector2(60, 106), Vector2(180, 22), 16, UIKit.INK)
	var music_slider := HSlider.new()
	music_slider.position = Vector2(250, 108)
	music_slider.size = Vector2(330, 18)
	music_slider.min_value = 0.0
	music_slider.max_value = 1.0
	music_slider.step = 0.05
	music_slider.value = GameManager.music_volume
	music_slider.value_changed.connect(func(val: float):
		GameManager.set_music_volume(val)
		if is_instance_valid(title_music_player):
			title_music_player.volume_db = GameManager.get_music_db(-6.0)
	)
	root.add_child(music_slider)

	# Slider Efectos SFX
	UIKit.label(root, "Efectos de sonido (SFX)", Vector2(60, 144), Vector2(180, 22), 16, UIKit.INK)
	var sfx_slider := HSlider.new()
	sfx_slider.position = Vector2(250, 146)
	sfx_slider.size = Vector2(330, 18)
	sfx_slider.min_value = 0.0
	sfx_slider.max_value = 1.0
	sfx_slider.step = 0.05
	sfx_slider.value = GameManager.sfx_volume
	sfx_slider.value_changed.connect(func(val: float):
		GameManager.set_sfx_volume(val)
	)
	sfx_slider.drag_ended.connect(func(_val: bool):
		if is_instance_valid(audio): audio.play("blip")
	)
	root.add_child(sfx_slider)

	# Botón Sonido Mute
	var mute_btn: Button
	var update_mute = func():
		if is_instance_valid(mute_btn):
			var muted := GameManager.audio_muted
			mute_btn.text = "Sonido: DESACTIVADO" if muted else "Sonido: ACTIVADO"
			var b_style := StyleBoxFlat.new()
			b_style.set_corner_radius_all(0)
			b_style.set_border_width_all(2)
			if muted:
				b_style.bg_color = Color(0.18, 0.08, 0.08, 0.95)
				b_style.border_color = Color("c94a4a")
				mute_btn.add_theme_color_override("font_color", Color("fca5a5"))
			else:
				b_style.bg_color = Color(0.08, 0.08, 0.11, 0.94)
				b_style.border_color = Color("b89354")
				mute_btn.add_theme_color_override("font_color", Color("f6ecd5"))
			mute_btn.add_theme_stylebox_override("normal", b_style)

			var slider_alpha := 0.45 if muted else 1.0
			master_slider.modulate.a = slider_alpha
			music_slider.modulate.a = slider_alpha
			sfx_slider.modulate.a = slider_alpha

	mute_btn = _ui_button(root, "Sonido: ACTIVADO", Vector2(60, 186), Vector2(250, 38), func():
		GameManager.toggle_audio_mute()
		if is_instance_valid(title_music_player):
			title_music_player.volume_db = GameManager.get_music_db(-6.0)
		update_mute.call()
		var msg := "🔇 SONIDO: DESACTIVADO" if GameManager.audio_muted else "🔊 SONIDO: ACTIVADO"
		_show_toast_notification(msg, GameManager.audio_muted)
	)
	update_mute.call()

	# Botón Pantalla Completa
	var screen_btn: Button
	var update_screen = func():
		if is_instance_valid(screen_btn):
			screen_btn.text = "Pantalla: COMPLETA" if GameManager.fullscreen_enabled else "Pantalla: VENTANA"
	screen_btn = _ui_button(root, "Pantalla: VENTANA", Vector2(330, 186), Vector2(250, 38), func():
		GameManager.toggle_fullscreen()
		update_screen.call()
		var s_msg := "⛶ PANTALLA: COMPLETA" if GameManager.fullscreen_enabled else "🗖 PANTALLA: VENTANA"
		_show_toast_notification(s_msg, false)
	)
	update_screen.call()

	# Botón Ver Controles
	_ui_button(root, "Ver Guía Completa de Controles", Vector2(60, 236), Vector2(520, 38), func():
		root.queue_free()
		_show_controls()
	)

	# Botón Volver al Menú
	var close_btn := _ui_button(root, "VOLVER AL MENÚ", Vector2(60, 286), Vector2(520, 40), func():
		root.queue_free()
	)
	close_btn.grab_focus()


func _create_key_badge(parent: Node, key_text: String, at: Vector2, size: Vector2) -> Panel:
	var p := Panel.new()
	p.position = at
	p.size = size
	var b_style := StyleBoxFlat.new()
	b_style.bg_color = Color(0.18, 0.20, 0.26, 0.98)
	b_style.border_color = Color("dfba78")
	b_style.set_border_width_all(2)
	b_style.set_corner_radius_all(3)
	p.add_theme_stylebox_override("panel", b_style)
	parent.add_child(p)

	var lbl := Label.new()
	lbl.text = key_text
	lbl.position = Vector2.ZERO
	lbl.size = size
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 14)
	lbl.add_theme_color_override("font_color", Color("ffffff"))
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(lbl)
	return p


func _show_controls() -> void:
	var existing := ui.get_node_or_null("ControlsFullScreen")
	if existing:
		existing.queue_free()
		return
	var op := ui.get_node_or_null("OptionsFullScreen")
	if is_instance_valid(op): op.queue_free()
	var ch_pan := ui.get_node_or_null("ChaptersPanel")
	if is_instance_valid(ch_pan): ch_pan.queue_free()
	var cr := ui.get_node_or_null("CreditsFullScreen")
	if is_instance_valid(cr): cr.queue_free()

	var root := Control.new()
	root.name = "ControlsFullScreen"
	root.size = Vector2(640, 360)
	root.position = Vector2.ZERO
	ui.add_child(root)

	var bg := ColorRect.new()
	bg.size = Vector2(640, 360)
	bg.position = Vector2.ZERO
	bg.color = Color(0.04, 0.05, 0.08, 0.88)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(bg)

	var frame := ReferenceRect.new()
	frame.position = Vector2(16, 12)
	frame.size = Vector2(608, 336)
	frame.border_color = Color("c7a368")
	frame.border_width = 2.0
	frame.editor_only = false
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(frame)

	var title := UIKit.label(root, "CONTROLES DEL JUEGO · TECLADO Y RATÓN", Vector2(20, 16), Vector2(600, 22), 22, UIKit.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var dbar := ColorRect.new()
	dbar.position = Vector2(30, 42)
	dbar.size = Vector2(580, 2)
	dbar.color = Color("8c734b")
	root.add_child(dbar)

	# --- Tarjeta Izquierda: Movimiento y Acción ---
	var p_left := Panel.new()
	p_left.position = Vector2(36, 52)
	p_left.size = Vector2(276, 228)
	var sb_left := StyleBoxFlat.new()
	sb_left.bg_color = Color(0.07, 0.09, 0.13, 0.78)
	sb_left.border_color = Color("8c734b")
	sb_left.set_border_width_all(1)
	sb_left.set_corner_radius_all(4)
	p_left.add_theme_stylebox_override("panel", sb_left)
	p_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(p_left)

	var h_mov := UIKit.label(root, "MOVIMIENTO Y ACCIÓN", Vector2(46, 58), Vector2(256, 18), 15, UIKit.GOLD_BRIGHT)
	h_mov.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var div_l := ColorRect.new()
	div_l.position = Vector2(46, 78)
	div_l.size = Vector2(256, 1)
	div_l.color = Color(0.55, 0.45, 0.30, 0.6)
	root.add_child(div_l)

	# WASD
	_create_key_badge(root, "W", Vector2(74, 88), Vector2(24, 22))
	_create_key_badge(root, "A", Vector2(48, 112), Vector2(24, 22))
	_create_key_badge(root, "S", Vector2(74, 112), Vector2(24, 22))
	_create_key_badge(root, "D", Vector2(100, 112), Vector2(24, 22))
	UIKit.label(root, "Moverse por La Paz", Vector2(132, 100), Vector2(165, 20), 14, UIKit.INK)

	# Shift
	_create_key_badge(root, "SHIFT", Vector2(48, 146), Vector2(72, 24))
	UIKit.label(root, "Correr / Acelerar", Vector2(130, 148), Vector2(170, 20), 14, UIKit.INK)

	# Espacio
	_create_key_badge(root, "ESPACIO", Vector2(48, 182), Vector2(86, 24))
	UIKit.label(root, "Vocear ruta (L-131)", Vector2(142, 184), Vector2(160, 20), 14, UIKit.INK)

	# Q
	_create_key_badge(root, "Q", Vector2(48, 218), Vector2(32, 24))
	UIKit.label(root, "Lanzar señuelo nocturno", Vector2(90, 220), Vector2(210, 20), 14, UIKit.INK)

	# --- Tarjeta Derecha: Interacción y Sistema ---
	var p_right := Panel.new()
	p_right.position = Vector2(328, 52)
	p_right.size = Vector2(276, 228)
	var sb_right := StyleBoxFlat.new()
	sb_right.bg_color = Color(0.07, 0.09, 0.13, 0.78)
	sb_right.border_color = Color("8c734b")
	sb_right.set_border_width_all(1)
	sb_right.set_corner_radius_all(4)
	p_right.add_theme_stylebox_override("panel", sb_right)
	p_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(p_right)

	var h_sys := UIKit.label(root, "INTERACCIÓN Y SISTEMA", Vector2(338, 58), Vector2(256, 18), 15, UIKit.GOLD_BRIGHT)
	h_sys.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var div_r := ColorRect.new()
	div_r.position = Vector2(338, 78)
	div_r.size = Vector2(256, 1)
	div_r.color = Color(0.55, 0.45, 0.30, 0.6)
	root.add_child(div_r)

	# E / Enter
	_create_key_badge(root, "E", Vector2(342, 98), Vector2(26, 24))
	_create_key_badge(root, "ENTER", Vector2(374, 98), Vector2(58, 24))
	UIKit.label(root, "Interactuar / Hablar", Vector2(440, 100), Vector2(154, 20), 14, UIKit.INK)

	# Click Izquierdo
	_create_key_badge(root, "CLIC IZQ", Vector2(342, 134), Vector2(80, 24))
	UIKit.label(root, "Seleccionar opciones", Vector2(430, 136), Vector2(164, 20), 14, UIKit.INK)

	# Esc
	_create_key_badge(root, "ESC", Vector2(342, 172), Vector2(52, 24))
	UIKit.label(root, "Pausa y libreta de notas", Vector2(404, 174), Vector2(190, 20), 14, UIKit.INK)

	# Flechas
	_create_key_badge(root, "FLECHAS", Vector2(342, 210), Vector2(76, 24))
	UIKit.label(root, "Navegar menús y listas", Vector2(426, 212), Vector2(168, 20), 14, UIKit.INK)

	var close_btn := _ui_button(root, "VOLVER AL MENÚ", Vector2(40, 292), Vector2(560, 38), func():
		root.queue_free()
	)
	close_btn.grab_focus()


func _show_interactive_credits() -> void:
	var existing := ui.get_node_or_null("CreditsFullScreen")
	if existing:
		existing.queue_free()
		return
	var op := ui.get_node_or_null("OptionsFullScreen")
	if is_instance_valid(op): op.queue_free()
	var co := ui.get_node_or_null("ControlsFullScreen")
	if is_instance_valid(co): co.queue_free()
	var ch_pan := ui.get_node_or_null("ChaptersPanel")
	if is_instance_valid(ch_pan): ch_pan.queue_free()

	var root := Control.new()
	root.name = "CreditsFullScreen"
	root.size = Vector2(640, 360)
	root.position = Vector2.ZERO
	ui.add_child(root)

	var bg := ColorRect.new()
	bg.size = Vector2(640, 360)
	bg.position = Vector2.ZERO
	bg.color = Color(0.04, 0.05, 0.08, 0.88)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(bg)

	var frame := ReferenceRect.new()
	frame.position = Vector2(16, 12)
	frame.size = Vector2(608, 336)
	frame.border_color = Color("c7a368")
	frame.border_width = 2.0
	frame.editor_only = false
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(frame)

	var title := UIKit.label(root, "CONTRA-RUTA · CRÉDITOS", Vector2(20, 16), Vector2(600, 22), 22, UIKit.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var dbar := ColorRect.new()
	dbar.position = Vector2(30, 42)
	dbar.size = Vector2(580, 2)
	dbar.color = Color("8c734b")
	root.add_child(dbar)

	# Ventana de recorte para el desplazamiento continuo
	var viewport := Control.new()
	viewport.position = Vector2(24, 48)
	viewport.size = Vector2(592, 244)
	viewport.clip_contents = true
	viewport.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(viewport)

	var roll := Control.new()
	roll.name = "Roll"
	roll.position = Vector2(0, 100.0)
	roll.size = Vector2(592, 100)
	viewport.add_child(roll)

	# Secciones con atribución compartida a ambos desarrolladores en cada una
	var sections := [
		{
			"category": "DIRECCIÓN Y PRODUCCIÓN GENERAL",
			"items": [
				{
					"role": "Dirección Creativa y Producción General",
					"names": "Alan Franz Flores Campos   ·   Christian Kevin Coronel Condori"
				},
				{
					"role": "Concepto Original y Diseño de Experiencia",
					"names": "Christian Kevin Coronel Condori   ·   Alan Franz Flores Campos"
				}
			]
		},
		{
			"category": "HISTORIA, GUIÓN Y NARRATIVA",
			"items": [
				{
					"role": "Dirección Narrativa, Guión y Lore Paceño",
					"names": "Alan Franz Flores Campos   ·   Christian Kevin Coronel Condori"
				},
				{
					"role": "Diseño de Misiones, Diálogos y Ramas Argumentales",
					"names": "Christian Kevin Coronel Condori   ·   Alan Franz Flores Campos"
				}
			]
		},
		{
			"category": "DIRECCIÓN DE ARTE Y PIXEL ART",
			"items": [
				{
					"role": "Concept Art y Diseño Visual de La Paz",
					"names": "Alan Franz Flores Campos   ·   Christian Kevin Coronel Condori"
				},
				{
					"role": "Sprites de Personajes, Animación y Minibuses",
					"names": "Christian Kevin Coronel Condori   ·   Alan Franz Flores Campos"
				},
				{
					"role": "Iluminación de Escenarios y Props Urbanos",
					"names": "Alan Franz Flores Campos   ·   Christian Kevin Coronel Condori"
				}
			]
		},
		{
			"category": "PROGRAMACIÓN Y DISEÑO DE SISTEMAS",
			"items": [
				{
					"role": "Lógica de Juego, Misiones y Minijuegos",
					"names": "Christian Kevin Coronel Condori   ·   Alan Franz Flores Campos"
				},
				{
					"role": "Arquitectura en Godot 4, Cinemáticas y UI/UX",
					"names": "Alan Franz Flores Campos   ·   Christian Kevin Coronel Condori"
				},
				{
					"role": "Mecánicas de Sigilo, Persecución y Calle",
					"names": "Christian Kevin Coronel Condori   ·   Alan Franz Flores Campos"
				}
			]
		},
		{
			"category": "DISEÑO SONORO Y AMBIENTACIÓN",
			"items": [
				{
					"role": "Tema Musical Principal",
					"names": "\"Illimani Horizon\" · Original Soundtrack"
				},
				{
					"role": "Montaje Sonoro, Efectos SFX y Foley Paceño",
					"names": "Alan Franz Flores Campos   ·   Christian Kevin Coronel Condori"
				},
				{
					"role": "Mezcla e Integración de Audio en Tiempo Real",
					"names": "Christian Kevin Coronel Condori   ·   Alan Franz Flores Campos"
				}
			]
		},
		{
			"category": "AGRADECIMIENTOS ESPECIALES",
			"items": [
				{
					"role": "Inspiración Cultural y Urbana",
					"names": "Nuestra ciudad de La Paz, Chuquiago Marka"
				},
				{
					"role": "Transporte Tradicional",
					"names": "Sindicato de Choferes de Minibuses y Línea 131"
				},
				{
					"role": "Game Jam 2026",
					"names": "Tema: \"Al otro lado de la ley\" (Noviembre 2026)"
				}
			]
		},
		{
			"category": "CONTRA-RUTA",
			"items": [
				{
					"role": "Desarrollado con orgullo y pasión por",
					"names": "Alan Franz Flores Campos   ·   Christian Kevin Coronel Condori"
				},
				{
					"role": "¡Gracias por jugar!",
					"names": "La Paz, Bolivia · 2026"
				}
			]
		}
	]

	var cur_y := 0.0
	for sec in sections:
		var cat_lbl := UIKit.label(roll, sec["category"], Vector2(10, cur_y), Vector2(572, 22), 16, UIKit.GOLD_BRIGHT)
		cat_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cur_y += 24.0

		var bar := ColorRect.new()
		bar.position = Vector2(176, cur_y)
		bar.size = Vector2(240, 1)
		bar.color = Color(0.55, 0.45, 0.30, 0.6)
		roll.add_child(bar)
		cur_y += 14.0

		var items: Array = sec["items"]
		for item in items:
			var r_lbl := UIKit.label(roll, item["role"], Vector2(10, cur_y), Vector2(572, 18), 13, Color("d2ba8e"))
			r_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			cur_y += 18.0

			var n_lbl := UIKit.label(roll, item["names"], Vector2(10, cur_y), Vector2(572, 20), 14, Color("ffffff"))
			n_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			cur_y += 28.0

		cur_y += 26.0

	var total_height := cur_y
	credits_roll_node = roll
	credits_max_scroll = total_height - 120.0
	credits_scroll_speed = 36.0
	credits_end_timer = 0.0
	root.tree_exited.connect(func():
		credits_roll_node = null
	)

	# Control manual con rueda de ratón o Escape
	root.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.is_pressed():
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				roll.position.y = minf(244.0, roll.position.y + 45.0)
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				roll.position.y = maxf(-credits_max_scroll, roll.position.y - 45.0)
		elif event is InputEventKey and event.is_pressed() and event.keycode == KEY_ESCAPE:
			root.queue_free()
	)

	var close_btn := _ui_button(root, "VOLVER AL MENÚ", Vector2(210, 298), Vector2(220, 38), func():
		root.queue_free()
	)
	close_btn.grab_focus()


func _show_chapters() -> void:
	# Lista completa de todas las etapas para salto directo
	var col_left: Array = [
		[GameManager.Day.LUNES, 0, "Lunes · San Pedro (El Ultimátum)"],
		[GameManager.Day.MARTES, 0, "Martes (1) · San Pedro (Voceo 131)"],
		[GameManager.Day.MARTES, 1, "Martes (2) · El Obelisco (Cobradores)"],
		[GameManager.Day.MIERCOLES, 0, "Miércoles · Pérez Velasco (El Choco)"],
		[GameManager.Day.JUEVES, 0, "Jueves · El Prado (Cafetería)"],
		[GameManager.Day.VIERNES, 0, "Viernes (1) · El Prado (La Foto)"],
	]
	var col_right: Array = [
		[GameManager.Day.VIERNES, 1, "★ Viernes (2) · Calle Linares (Las Brujas)"],
		[GameManager.Day.SABADO, 0, "Sábado (1) · Pura Pura (Patio)"],
		[GameManager.Day.SABADO, 1, "Sábado (2) · Pura Pura (Despacho)"],
		[GameManager.Day.SABADO, 2, "Sábado (3) · Pura Pura (Bóveda)"],
		[GameManager.Day.DOMINGO, 0, "Domingo (1) · Pura Pura (El Portón)"],
		[GameManager.Day.DOMINGO, 2, "Domingo (2) · Final B (A Contra-Ruta)"],
	]

	var panel := Panel.new()
	panel.name = "ChaptersPanel"
	panel.size = Vector2(590, 240)
	panel.position = Vector2(25, 45)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.07, 0.10, 0.98)
	style.border_color = Color("ffd685")
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	panel.add_theme_stylebox_override("panel", style)
	ui.add_child(panel)

	var title := UIKit.label(panel, "SELECCIONAR DÍA Y ETAPA (SALTO DIRECTO)", Vector2(16, 6), Vector2(558, 20), 16, UIKit.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var btn_w := 270
	var btn_h := 24
	var btn_gap := 27
	var buttons: Array[Button] = []
	var left_buttons: Array[Button] = []
	var right_buttons: Array[Button] = []

	# Columna Izquierda (Lunes a Viernes 1)
	for i in col_left.size():
		var day: int = col_left[i][0]
		var stg: int = col_left[i][1]
		var text: String = col_left[i][2]
		var btn = UIKit.button(panel, text, Vector2(16, 30 + i * btn_gap), Vector2(btn_w, btn_h), func():
			panel.queue_free()
			start_day_from_menu(day, stg)
		)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		buttons.append(btn)
		left_buttons.append(btn)

	# Columna Derecha (Viernes 2 · Calle Linares a Domingo)
	for i in col_right.size():
		var day: int = col_right[i][0]
		var stg: int = col_right[i][1]
		var text: String = col_right[i][2]
		var btn = UIKit.button(panel, text, Vector2(304, 30 + i * btn_gap), Vector2(btn_w, btn_h), func():
			panel.queue_free()
			start_day_from_menu(day, stg)
		)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if day == GameManager.Day.VIERNES and stg == 1:
			btn.add_theme_color_override("font_color", Color("ffd685"))
			btn.add_theme_color_override("font_hover_color", Color("ffffff"))
		buttons.append(btn)
		right_buttons.append(btn)

	# Botón Cerrar
	var close_btn = UIKit.button(panel, "Cerrar", Vector2(215, 200), Vector2(160, 24), func(): panel.queue_free())
	buttons.append(close_btn)

	# Navegación por teclado
	for i in left_buttons.size():
		var lb := left_buttons[i]
		lb.focus_neighbor_top = left_buttons[(i - 1 + left_buttons.size()) % left_buttons.size()].get_path()
		lb.focus_neighbor_bottom = close_btn.get_path() if i == left_buttons.size() - 1 else left_buttons[i + 1].get_path()
		if i < right_buttons.size():
			lb.focus_neighbor_right = right_buttons[i].get_path()

	for i in right_buttons.size():
		var rb := right_buttons[i]
		rb.focus_neighbor_top = right_buttons[(i - 1 + right_buttons.size()) % right_buttons.size()].get_path()
		rb.focus_neighbor_bottom = close_btn.get_path() if i == right_buttons.size() - 1 else right_buttons[i + 1].get_path()
		if i < left_buttons.size():
			rb.focus_neighbor_left = left_buttons[i].get_path()

	close_btn.focus_neighbor_top = left_buttons[left_buttons.size() - 1].get_path()
	close_btn.focus_neighbor_bottom = left_buttons[0].get_path()

	if not buttons.is_empty():
		buttons[0].grab_focus()


func _show_trailer_director_menu() -> void:
	var col_left: Array = [
		["res://scenes/levels/Prologo.tscn", GameManager.Day.LUNES, 0, "1. San Pedro · Cuarto de Samuel (Prólogo)"],
		["res://scenes/levels/MartesSanPedro.tscn", GameManager.Day.MARTES, 0, "2. San Pedro · Parada 131 y Don Torrico"],
		["res://scenes/levels/MartesObelisco.tscn", GameManager.Day.MARTES, 1, "3. El Obelisco · Tráfico y Anticuchera"],
		["res://scenes/levels/MiercolesPerez.tscn", GameManager.Day.MIERCOLES, 0, "4. Pérez Velasco · Cebras y Multitud"],
		["res://scenes/levels/JuevesPrado.tscn", GameManager.Day.JUEVES, 0, "5. El Prado · Cafetería y Camellón"],
		["res://scenes/levels/ViernesPrado.tscn", GameManager.Day.VIERNES, 0, "6. El Prado · Tarde (Oficinas Valdivia)"],
	]
	var col_right: Array = [
		["res://scenes/levels/CalleLinaresNoche.tscn", GameManager.Day.VIERNES, 1, "★ 7. Calle Linares · Sombrillas y Noche"],
		["res://scenes/levels/SabadoPatio.tscn", GameManager.Day.SABADO, 0, "8. Pura Pura · Patio y Reflectores"],
		["res://scenes/levels/SabadoGalpon.tscn", GameManager.Day.SABADO, 2, "9. Pura Pura · Galpón y Bóveda"],
		["res://scenes/levels/SabadoDespacho.tscn", GameManager.Day.SABADO, 1, "10. Pura Pura · Despacho de Valdivia"],
		["res://scenes/levels/DomingoPorton.tscn", GameManager.Day.DOMINGO, 0, "11. Pura Pura · El Portón (Amanecer)"],
		["res://scenes/levels/DomingoFuga.tscn", GameManager.Day.DOMINGO, 2, "12. Persecución · ¡A Contra-Ruta!"],
	]

	var panel := Panel.new()
	panel.name = "TrailerDirectorPanel"
	panel.size = Vector2(600, 292)
	panel.position = Vector2(20, 24)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.07, 0.10, 0.98)
	style.border_color = Color("c7a368")
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	panel.add_theme_stylebox_override("panel", style)
	ui.add_child(panel)

	var title := UIKit.label(panel, "MODO DEMO / TRÁILER · CÁMARA LIBRE Y SECUENCIA", Vector2(16, 5), Vector2(568, 18), 16, UIKit.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var subtitle := UIKit.label(panel, "WASD: Samuel  ·  FLECHAS: Paneo cámara  ·  SHIFT: Rápido  ·  C: Seguir/Libre  ·  ESC: Pausa", Vector2(16, 23), Vector2(568, 14), 11, Color("bcb7a8"))
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	# Botón Todo en Uno: Reproductor automático de tráiler
	var auto_btn = UIKit.button(panel, "▶ REPRODUCIR TRÁILER COMPLETO (TODO EN UNO · SECUENCIA OFICIAL)", Vector2(16, 40), Vector2(568, 26), func():
		panel.queue_free()
		_start_full_automated_trailer()
	)
	auto_btn.add_theme_color_override("font_color", Color("ffd685"))
	auto_btn.add_theme_color_override("font_hover_color", Color("ffffff"))

	var btn_w := 274
	var btn_h := 23
	var btn_gap := 25
	var buttons: Array[Button] = [auto_btn]
	var left_buttons: Array[Button] = []
	var right_buttons: Array[Button] = []

	for i in col_left.size():
		var scene_path: String = col_left[i][0]
		var day: int = col_left[i][1]
		var stg: int = col_left[i][2]
		var text: String = col_left[i][3]
		var btn = UIKit.button(panel, text, Vector2(16, 72 + i * btn_gap), Vector2(btn_w, btn_h), func():
			panel.queue_free()
			start_trailer_demo_stage(scene_path, day, stg)
		)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		buttons.append(btn)
		left_buttons.append(btn)

	for i in col_right.size():
		var scene_path: String = col_right[i][0]
		var day: int = col_right[i][1]
		var stg: int = col_right[i][2]
		var text: String = col_right[i][3]
		var btn = UIKit.button(panel, text, Vector2(308, 72 + i * btn_gap), Vector2(btn_w, btn_h), func():
			panel.queue_free()
			start_trailer_demo_stage(scene_path, day, stg)
		)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if day == GameManager.Day.VIERNES and stg == 1:
			btn.add_theme_color_override("font_color", Color("ffd685"))
			btn.add_theme_color_override("font_hover_color", Color("ffffff"))
		buttons.append(btn)
		right_buttons.append(btn)

	var close_btn = UIKit.button(panel, "Volver al Menú", Vector2(220, 260), Vector2(160, 22), func(): panel.queue_free())
	buttons.append(close_btn)

	# Foco de navegación de teclado
	auto_btn.focus_neighbor_bottom = left_buttons[0].get_path()
	for i in left_buttons.size():
		var lb := left_buttons[i]
		lb.focus_neighbor_top = auto_btn.get_path() if i == 0 else left_buttons[i - 1].get_path()
		lb.focus_neighbor_bottom = close_btn.get_path() if i == left_buttons.size() - 1 else left_buttons[i + 1].get_path()
		if i < right_buttons.size():
			lb.focus_neighbor_right = right_buttons[i].get_path()

	for i in right_buttons.size():
		var rb := right_buttons[i]
		rb.focus_neighbor_top = auto_btn.get_path() if i == 0 else right_buttons[i - 1].get_path()
		rb.focus_neighbor_bottom = close_btn.get_path() if i == right_buttons.size() - 1 else right_buttons[i + 1].get_path()
		if i < left_buttons.size():
			rb.focus_neighbor_left = left_buttons[i].get_path()

	close_btn.focus_neighbor_top = left_buttons[left_buttons.size() - 1].get_path()
	close_btn.focus_neighbor_bottom = auto_btn.get_path()
	auto_btn.grab_focus()


func _start_full_automated_trailer() -> void:
	_stop_title_music()
	_clear()
	stage = Stage.DAY

	var player_node: Node = TRAILER_PLAYER.new()
	player_node.name = "TrailerPlayer"
	add_child(player_node)
	player_node.connect("finished", func():
		_show_title()
		_show_trailer_director_menu()
	)
	player_node.connect("exited", func():
		_show_title()
		_show_trailer_director_menu()
	)


func start_trailer_demo_stage(scene_path: String, day: int, stage_idx: int) -> void:
	_stop_title_music()
	GameManager.trailer_mode = true
	GameManager.set_day(day as GameManager.Day)
	day_stage_index = stage_idx
	GameManager.reset_suspicion()
	GameManager.energy = 100.0

	# Otorgar items adecuados para que no falten referencias
	if day == GameManager.Day.MARTES and stage_idx == 1:
		GameManager.money_bs = max(GameManager.money_bs, 15)
	elif day == GameManager.Day.VIERNES:
		GameManager.grant_key_photo()
		GameManager.money_bs = max(GameManager.money_bs, 75)
	elif day >= GameManager.Day.SABADO:
		GameManager.set_item("has_patio_card", true)
		GameManager.set_item("has_office_docs", true)
		GameManager.set_item("has_master_key", true)
		GameManager.set_item("has_wire_cutters", true)
		GameManager.set_item("has_tactical_flashlight", true)
		GameManager.money_bs = max(GameManager.money_bs, 90)

	_clear()
	stage = Stage.DAY

	if not ResourceLoader.exists(scene_path):
		push_error("No existe la escena: " + scene_path)
		_show_title()
		return

	level = load(scene_path).instantiate()
	level.set("audio", audio)
	world = level
	add_child(level)
	player = level.get("player") as Player
	if player == null and level.get("samuel") is Player:
		player = level.get("samuel") as Player

	if level.has_signal("menu_requested"):
		level.connect("menu_requested", func():
			GameManager.trailer_mode = false
			_show_title()
		)

	var director := TRAILER_DIRECTOR.attach_to(level)
	director.request_menu.connect(func():
		GameManager.trailer_mode = false
		_show_title()
		_show_trailer_director_menu()
	)


func _start_game() -> void:
	_stop_title_music()
	_clear()
	GameManager.new_game()
	data = JSON.parse_string(FileAccess.get_file_as_string(DIALOGUES_LUNES))
	stop_index = 0
	met_torrico = false
	called_route = false
	heard_tip = false
	traits.assign(["Gorra amarilla y negra", "Bolsa de yute"])
	radio_announced = false
	radio_station_index = 0
	radio_tuesday_count = 0
	caldera_visit_count = 0
	ventana_visit_count = 0
	croquis_visit_count = 0
	periodicos_visit_count = 0
	foto_visit_count = 0
	stage = Stage.PROLOGUE
	world = ROOM.instantiate()
	add_child(world)
	player = world.samuel
	player.step_taken.connect(func():
		if (stage == Stage.PROLOGUE or stage == Stage.TRANSITION) and is_instance_valid(audio):
			audio.play("footstep", 0.10)
	)
	var lunes_hud := Control.new()
	lunes_hud.name = "LunesHUD"
	lunes_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(lunes_hud)
	var hud_bg := _rect(Vector2.ZERO, Vector2(640, 50), Color(0.04, 0.06, 0.08, 0.90))
	hud_bg.reparent(lunes_hud)
	var day_lbl := _label("DÍA 1 · LUNES · 18:00  /  CUARTO DE SAM", Vector2(14, 5), Vector2(360, 20), 16, Color("dfba78"))
	day_lbl.reparent(lunes_hud)
	lunes_day_lbl = day_lbl
	world.clock_changed.connect(func(clock_str: String):
		if is_instance_valid(lunes_day_lbl):
			var day_prefix := "DÍA 2 · MARTES" if (is_instance_valid(world) and world.get("_is_tuesday_morning") == true) else "DÍA 1 · LUNES"
			lunes_day_lbl.text = "%s · %s  /  CUARTO DE SAM" % [day_prefix, clock_str]
	)
	var countdown := _label("FALTAN 6 DÍAS PARA EL REMATE", Vector2(376, 5), Vector2(250, 20), 16, Color("d7a582"))
	countdown.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	countdown.reparent(lunes_hud)
	lunes_countdown_lbl = countdown
	objective = _label("Tarde en casa · 18:00 PM", Vector2(14, 25), Vector2(612, 20), 16, Color("eee4d1"))
	objective.reparent(lunes_hud)

	var prompt_bg := _rect(Vector2(62, 301), Vector2(516, 25), Color(0.06, 0.09, 0.12, 0.94))
	prompt_bg.name = "PromptBackground"
	prompt = _label("", Vector2(66, 303), Vector2(508, 23), 16, Color("ffe1a1"))
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_bg.hide()

	_add_dialogue()
	doc_viewer = DOC_VIEWER.new()
	doc_viewer.hide()
	doc_viewer.closed.connect(_on_document_closed)
	ui.add_child(doc_viewer)
	_build_pause()
	_start_conversation("intro_tarde")


func _add_dialogue() -> void:
	dialogue = DIALOGUE.new()
	dialogue.theme = preload("res://assets/ui/game_theme.tres")
	dialogue.theme.default_font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	dialogue.character_revealed.connect(_dialogue_blip)
	dialogue.line_changed.connect(_line_changed)
	dialogue.finished.connect(_conversation_finished)
	ui.add_child(dialogue)


func _dialogue_blip() -> void:
	audio.play("blip")


func _line_changed(index: int) -> void:
	audio.play("blip")
	if stage == Stage.PROLOGUE and is_instance_valid(world):
		if conversation == "intro_tarde":
			if index == 1:
				if is_instance_valid(audio) and audio.has_method("play_door_knock_lunes"):
					audio.play_door_knock_lunes()
				elif is_instance_valid(audio):
					audio.play("knock")
				world.shake_room_knock()
				_update_lunes_objective()
			elif index >= 2:
				if is_instance_valid(audio) and audio.has_method("stop_activity_audio"):
					audio.stop_activity_audio(0.2)
		elif conversation == "visita_ultimatum":
			if index < dialogue.lines.size():
				world.focus_speaker(str(dialogue.lines[index].get("speaker", "")))
			if index == 2:
				world.place_embargo_on_desk(audio)


func _start_conversation(key: String, content: Array = []) -> void:
	conversation = key
	if is_instance_valid(player):
		player.can_move = false
		player.velocity = Vector2.ZERO
	if is_instance_valid(world) and world.get("exploration_active") != null:
		world.exploration_active = false
	var prompt_bg := ui.get_node_or_null("PromptBackground")
	if prompt_bg:
		prompt_bg.hide()
	if is_instance_valid(prompt):
		prompt.text = ""
	chat_exposed = stage == Stage.STREET and is_instance_valid(world.get("cone")) and world.cone.sees(player)
	if stage == Stage.STREET:
		world.process_mode = Node.PROCESS_MODE_DISABLED
	dialogue.start(data.get(key, []) if content.is_empty() else content)


func _conversation_finished() -> void:
	if is_instance_valid(audio) and audio.has_method("stop_activity_audio"):
		audio.stop_activity_audio(0.3)
	chat_exposed = false
	match conversation:
		"intro_tarde":
			_after_intro_knock()
			return
		"visita_ultimatum":
			_after_visitors_talk()
			return
		"despedida_lunes", "chamarra_recogida", "perchero_inspeccion_lunes", "perchero_equipar_martes", "radio_noticias", "radio_panamericana", "radio_fides", "radio_folclore", "radio_san_gabriel", "radio_estatica", "radio_martes_manana", "radio_martes_manana_2", "ventana_reflexion", "ventana_reflexion_2", "ventana_reflexion_3", "ventana_martes_manana", "croquis_plan", "croquis_plan_2", "croquis_plan_3", "croquis_martes_manana", "caldera_beber", "caldera_beber_2", "caldera_beber_3", "caldera_lore", "caldera_sultana_martes", "caldera_sultana_martes_repetir", "foto_lore", "foto_lore_2", "foto_lore_3", "periodicos_lore", "periodicos_lore_2", "periodicos_lore_3", "lavamanos_fresco", "puerta_bloqueada_falta", "puerta_bloqueada_lista", "puerta_martes_bloqueada_sin_chamarra", "puerta_martes_bloqueada_sin_te", "cama_demasiado_temprano", "cama_incompleta_chamarra", "cama_incompleta_embargo", "cama_incompleta_ambos", "martes_despertar":
			if stage == Stage.PROLOGUE and is_instance_valid(world):
				world.exploration_active = true
				player.can_move = true
				_update_lunes_objective()
			return
		"cama_dormir":
			_finish_sleep_and_show_tuesday()
			return
		"prologo_salida":
			_after_samuel_departure()
			return
		"torrico":
			met_torrico = true
		"api":
			heard_tip = true
			_add_trait("Siempre toma api antes de subir")
		"pasajero":
			pass
		"sospechoso":
			_show_identification()
			return
		"choco":
			_depart()
			return
		"subir":
			_travel(stop_index + 1)
			return
	if stage == Stage.STREET:
		player.can_move = true
		world.process_mode = Node.PROCESS_MODE_INHERIT
		_update_objective()


func _after_intro_knock() -> void:
	stage = Stage.TRANSITION
	if is_instance_valid(world):
		world.advance_time_of_day(0.32, 3.2)
		await world.transition_to_room_and_welcome_visitors(audio)
	if not is_instance_valid(world):
		return
	stage = Stage.PROLOGUE
	_start_conversation("visita_ultimatum")
	_update_lunes_objective()


func _after_visitors_talk() -> void:
	stage = Stage.TRANSITION
	if is_instance_valid(world):
		world.advance_time_of_day(0.58, 3.0)
		await world.visitors_depart(audio)
	if not is_instance_valid(world):
		return
	GameManager.add_notebook_entry("cita_martes", "Cita Martes 06:00 AM", "Encontrarme con Don Torrico y la 131 en Plaza San Pedro.")
	stage = Stage.PROLOGUE
	_start_conversation("despedida_lunes")
	_update_lunes_objective()


func _sync_lunes_evening_progress() -> void:
	if stage != Stage.PROLOGUE or not is_instance_valid(world) or not world.has_method("advance_time_minutes"):
		return
	world.advance_time_minutes(20.0)


func _update_lunes_objective() -> void:
	if not is_instance_valid(objective):
		return
	if not is_instance_valid(world) or world.get("in_intro") == true:
		if conversation == "intro_tarde" and is_instance_valid(dialogue) and dialogue.line_index >= 1:
			objective.text = "Alguien llama a la puerta..."
		else:
			objective.text = "Tarde en casa · 18:00 PM"
		return
	if not bool(world.get("exploration_active")) and conversation == "visita_ultimatum":
		objective.text = "Escucha a Don Torrico y Doña Julia"
		return
	if world.get("_is_tuesday_morning") == true:
		var has_chamarra: bool = GameManager.has_item("chamarra")
		var drank_tea: bool = bool(world.get("drank_morning_tea"))
		var c_mark := "[x]" if has_chamarra else "[ ]"
		var t_mark := "[x]" if drank_tea else "[ ]"
		if not has_chamarra or not drank_tea:
			objective.text = "Alístate para salir: %s Ponerte la chamarra   ·   %s Tomar tecito de sultana (E)" % [c_mark, t_mark]
		else:
			objective.text = "¡Listo y abrigado! Sal a la Plaza San Pedro por la puerta (E) · 06:00 AM"
		return
	var e_mark := "[x]" if GameManager.has_item("aviso_embargo") else "[ ]"
	var clock_str: String = world.get_clock_text() if world.has_method("get_clock_text") else "18:00"
	if GameManager.has_item("aviso_embargo") and world.has_method("is_bedtime") and bool(world.call("is_bedtime")):
		objective.text = "Todo listo (%s) · Acuéstate en tu cama (E) para descansar" % clock_str
	else:
		objective.text = "Alístate: %s Aviso de embargo   ·   Prepárate para mañana (Son las %s)" % [e_mark, clock_str]


func _interact_lunes_hotspot(spot: Dictionary) -> void:
	if spot.is_empty():
		return
	if is_instance_valid(audio) and audio.has_method("stop_activity_audio"):
		audio.stop_activity_audio(0.1)
	player.face(spot["face"])
	match spot["id"]:
		"perchero", "chamarra":
			if world.get("_is_tuesday_morning") == true:
				world.equip_chamarra(audio)
				_update_lunes_objective()
				_start_conversation("perchero_equipar_martes")
			else:
				world.inspect_chamarra_on_rack(audio)
				world.advance_time_minutes(5.0)
				_update_lunes_objective()
				_start_conversation("perchero_inspeccion_lunes")
		"aviso_embargo":
			audio.play("paper")
			world.advance_time_minutes(25.0)
			world.exploration_active = false
			player.can_move = false
			var pbg := ui.get_node_or_null("PromptBackground")
			if pbg:
				pbg.hide()
			prompt.text = ""
			var lines: Array[String] = [
				"ACREEDOR: Inversiones Valdivia S.A.",
				"DEUDORES: E. Torrico (Línea 131), J. Mamani y vecinos del pasaje San Pedro.",
				"BIENES AFECTADOS: Vehículo Minibús Línea 131, ahorros familiares y títulos hipotecarios del barrio.",
				"MOTIVO: Ejecución automática por cláusula 14-B de mora técnica sin prórroga ni apelación previa.",
				"FECHA Y HORA FATAL DEL REMATE JUDICIAL: DOMINGO · 07:00 AM.",
			]
			doc_viewer.show_document("NOTIFICACIÓN DE REMATE", "VALDIVIA S.A.", lines, "E / Esc / clic · guardar en libreta")
		"puerta":
			if world.get("_is_tuesday_morning") == true:
				if not GameManager.has_item("chamarra"):
					audio.play("door_locked", 0.05)
					_start_conversation("puerta_martes_bloqueada_sin_chamarra")
				elif not bool(world.get("drank_morning_tea")):
					audio.play("door_locked", 0.05)
					_start_conversation("puerta_martes_bloqueada_sin_te")
				else:
					audio.play("door")
					_finish_tuesday_morning_departure()
			else:
				audio.play("door_locked", 0.05)
				var ready: bool = GameManager.has_item("aviso_embargo") and bool(world.call("is_bedtime"))
				_start_conversation("puerta_bloqueada_lista" if ready else "puerta_bloqueada_falta")
		"cama":
			if world.get("_is_tuesday_morning") == true:
				return
			if not GameManager.has_item("aviso_embargo"):
				_start_conversation("cama_incompleta_embargo")
			elif not bool(world.call("is_bedtime")):
				_start_conversation("cama_demasiado_temprano")
			else:
				audio.play("blip")
				_show_sleep_choice()
		"caldera":
			if is_instance_valid(audio) and audio.has_method("play_tea_drinking"):
				audio.play_tea_drinking()
			elif is_instance_valid(audio):
				audio.play("tea_sip", 0.05)
			if world.get("_is_tuesday_morning") == true:
				if not bool(world.get("drank_morning_tea")):
					world.set("drank_morning_tea", true)
					world.advance_time_minutes(5.0)
					if world.has_method("on_morning_tea_drunk"):
						world.on_morning_tea_drunk()
					_update_lunes_objective()
					_start_conversation("caldera_sultana_martes")
				else:
					_start_conversation("caldera_sultana_martes_repetir")
			else:
				var cal_conv := "caldera_beber"
				var cal_time := 20.0
				if caldera_visit_count == 1:
					cal_conv = "caldera_beber_2"
					cal_time = 10.0
				elif caldera_visit_count >= 2:
					cal_conv = "caldera_beber_3"
					cal_time = 5.0
				caldera_visit_count += 1
				world.advance_time_minutes(cal_time)
				_update_lunes_objective()
				_start_conversation(cal_conv)
		"radio":
			audio.play("radio_tune")
			if world.get("_is_tuesday_morning") == true:
				var rad_conv := "radio_martes_manana" if radio_tuesday_count == 0 else "radio_martes_manana_2"
				radio_tuesday_count += 1
				world.advance_time_minutes(2.0)
				_update_lunes_objective()
				_start_conversation(rad_conv)
			else:
				var stations := [
					"radio_panamericana",
					"radio_fides",
					"radio_folclore",
					"radio_san_gabriel",
					"radio_estatica",
				]
				var rad_conv: String = stations[radio_station_index % stations.size()]
				var rad_time := 15.0 if rad_conv != "radio_estatica" else 5.0
				radio_station_index += 1
				world.advance_time_minutes(rad_time)
				_update_lunes_objective()
				_start_conversation(rad_conv)
		"ventana":
			if is_instance_valid(audio) and audio.has_method("play_window_wind"):
				audio.play_window_wind()
			elif is_instance_valid(audio):
				audio.play("night_breeze", 0.0, -2.0)
			if world.get("_is_tuesday_morning") == true:
				world.advance_time_minutes(2.0)
				_update_lunes_objective()
				_start_conversation("ventana_martes_manana")
			else:
				var ven_conv := "ventana_reflexion"
				var ven_time := 20.0
				if ventana_visit_count == 1:
					ven_conv = "ventana_reflexion_2"
					ven_time = 10.0
				elif ventana_visit_count >= 2:
					ven_conv = "ventana_reflexion_3"
					ven_time = 5.0
				ventana_visit_count += 1
				world.advance_time_minutes(ven_time)
				_update_lunes_objective()
				_start_conversation(ven_conv)
		"croquis":
			audio.play("paper", 0.08, -1.0)
			player.face(Vector2.UP)
			if world.get("_is_tuesday_morning") == true:
				world.advance_time_minutes(2.0)
				_update_lunes_objective()
				_start_conversation("croquis_martes_manana")
			else:
				var croq_conv := "croquis_plan"
				var croq_time := 25.0
				if croquis_visit_count == 1:
					croq_conv = "croquis_plan_2"
					croq_time = 15.0
				elif croquis_visit_count >= 2:
					croq_conv = "croquis_plan_3"
					croq_time = 5.0
				croquis_visit_count += 1
				world.advance_time_minutes(croq_time)
				_update_lunes_objective()
				_start_conversation(croq_conv)
		"lavamanos":
			audio.play("water_splash")
			world.advance_time_minutes(15.0)
			_update_lunes_objective()
			_start_conversation("lavamanos_fresco")
		"periodicos":
			audio.play("paper", 0.08, -2.0)
			var per_conv := "periodicos_lore"
			var per_time := 15.0
			if periodicos_visit_count == 1:
				per_conv = "periodicos_lore_2"
				per_time = 10.0
			elif periodicos_visit_count >= 2:
				per_conv = "periodicos_lore_3"
				per_time = 5.0
			periodicos_visit_count += 1
			world.advance_time_minutes(per_time)
			_update_lunes_objective()
			_start_conversation(per_conv)
		"foto":
			audio.play("wood_tap", 0.05)
			var fot_conv := "foto_lore"
			var fot_time := 10.0
			if foto_visit_count == 1:
				fot_conv = "foto_lore_2"
				fot_time = 5.0
			elif foto_visit_count >= 2:
				fot_conv = "foto_lore_3"
				fot_time = 5.0
			foto_visit_count += 1
			world.advance_time_minutes(fot_time)
			_update_lunes_objective()
			_start_conversation(fot_conv)


func _on_document_closed() -> void:
	audio.play("paper")
	GameManager.set_item("aviso_embargo", true)
	GameManager.add_notebook_entry("embargo_valdivia", "Aviso de Embargo", "Valdivia S.A. remata la 131 y casas de San Pedro el Domingo 07:00 AM.")
	if is_instance_valid(world) and stage == Stage.PROLOGUE:
		world.advance_time_minutes(20.0)
		world.exploration_active = true
		player.can_move = true
		_update_lunes_objective()
	GameManager.add_notebook_entry("embargo_valdivia", "Aviso de Embargo", "Valdivia S.A. remata la 131 y casas de San Pedro el Domingo 07:00 AM.")
	if is_instance_valid(world) and stage == Stage.PROLOGUE:
		_sync_lunes_evening_progress()
		world.exploration_active = true
		player.can_move = true
		_update_lunes_objective()


func _clear_sleep_choice_nodes() -> void:
	for node in choice_nodes:
		if is_instance_valid(node):
			node.queue_free()
	choice_nodes.clear()
	get_viewport().gui_release_focus()


func _show_sleep_choice() -> void:
	_clear_sleep_choice_nodes()
	stage = Stage.CHOICE
	if is_instance_valid(world):
		world.exploration_active = false
	if is_instance_valid(player):
		player.can_move = false
		player.velocity = Vector2.ZERO
	var pbg := ui.get_node_or_null("PromptBackground")
	if pbg:
		pbg.hide()
	if is_instance_valid(prompt):
		prompt.text = ""

	var shade := _rect(Vector2.ZERO, Vector2(640, 360), Color(0.03, 0.04, 0.06, 0.86))
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	var card_border := _rect(Vector2(94, 84), Vector2(452, 192), Color("c7a368"))
	var card_bg := _rect(Vector2(96, 86), Vector2(448, 188), Color("121821"))
	var title := _label("HORA DE DESCANSAR", Vector2(116, 98), Vector2(408, 34), 32, Color("dfba78"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var detail := _label("Aviso revisado y preparativos listos.\n¿Acostarse a descansar hasta el martes 05:30 AM?", Vector2(116, 140), Vector2(408, 46), 16, Color("eee4d1"))
	detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var sleep_btn := _button("Dormir hasta el martes", Vector2(118, 212), Vector2(198, 38), _confirm_sleep)
	var stay_btn := _button("Seguir en el cuarto", Vector2(330, 212), Vector2(192, 38), _cancel_sleep_choice)
	choice_nodes.assign([shade, card_border, card_bg, title, detail, sleep_btn, stay_btn])
	sleep_btn.grab_focus()


func _cancel_sleep_choice() -> void:
	if stage != Stage.CHOICE:
		return
	audio.play("blip")
	_clear_sleep_choice_nodes()
	stage = Stage.PROLOGUE
	if is_instance_valid(world):
		world.exploration_active = true
	if is_instance_valid(player):
		player.can_move = true


func _confirm_sleep() -> void:
	if stage != Stage.CHOICE:
		return
	audio.play("blip")
	_clear_sleep_choice_nodes()
	_start_sleep_sequence()


func _start_sleep_sequence() -> void:
	stage = Stage.TRANSITION
	if is_instance_valid(world):
		world.exploration_active = false
	if is_instance_valid(player):
		player.can_move = false
		player.velocity = Vector2.ZERO
	var pbg := ui.get_node_or_null("PromptBackground")
	if pbg:
		pbg.hide()
	if is_instance_valid(prompt):
		prompt.text = ""
	if is_instance_valid(world):
		await world.walk_samuel_to_bed()
	if not is_instance_valid(world):
		return
	await world.tuck_samuel_into_bed(audio)
	if not is_instance_valid(world):
		return
	var lunes_hud := ui.get_node_or_null("LunesHUD")
	if is_instance_valid(lunes_hud):
		var hud_tw := create_tween()
		hud_tw.tween_property(lunes_hud, "modulate:a", 0.0, 0.35)
	await world.turn_off_lights_for_night(audio)
	if not is_instance_valid(world):
		return
	if is_instance_valid(lunes_hud):
		lunes_hud.hide()
		lunes_hud.modulate.a = 1.0
	stage = Stage.PROLOGUE
	_start_conversation("cama_dormir")


func _finish_sleep_and_show_tuesday() -> void:
	stage = Stage.TRANSITION
	var lunes_hud := ui.get_node_or_null("LunesHUD")
	if lunes_hud:
		lunes_hud.hide()
	var pbg := ui.get_node_or_null("PromptBackground")
	if pbg:
		pbg.hide()
	if is_instance_valid(prompt):
		prompt.text = ""
	audio.play("sleep_chime")
	if is_instance_valid(world):
		await world.close_eyelids_to_sleep()
	if not is_instance_valid(world):
		return
	day_transition = DAY_TRANSITION.new()
	ui.add_child(day_transition)
	await day_transition.show_day("DÍA 2 · MARTES", "FALTAN 5 DÍAS PARA EL REMATE", "CUARTO DE SAM · 05:30 AM", false)
	day_transition = null
	if not is_instance_valid(self) or not is_instance_valid(world):
		return
	GameManager.set_day(GameManager.Day.MARTES)
	if is_instance_valid(lunes_hud):
		lunes_hud.show()
	if is_instance_valid(lunes_day_lbl):
		lunes_day_lbl.text = "DÍA 2 · MARTES · 05:30  /  CUARTO DE SAM"
	if is_instance_valid(lunes_countdown_lbl):
		lunes_countdown_lbl.text = "FALTAN 5 DÍAS PARA EL REMATE"
	stage = Stage.PROLOGUE
	await world.wake_up_tuesday_morning(audio)
	_start_conversation("martes_despertar")
	_update_lunes_objective()


func _finish_tuesday_morning_departure() -> void:
	stage = Stage.TRANSITION
	var lunes_hud := ui.get_node_or_null("LunesHUD")
	if lunes_hud:
		lunes_hud.hide()
	GameManager.set_day(GameManager.Day.MARTES)
	_show_lunes_complete()


func _show_lunes_complete() -> void:
	_clear()
	stage = Stage.DEPARTURE
	_rect(Vector2.ZERO, Vector2(640, 360), Color("121821"))
	_rect(Vector2(46, 56), Vector2(3, 247), Color("c7a368"))
	_label("DÍA 1 COMPLETADO  /  EL ULTIMÁTUM", Vector2(66, 57), Vector2(540, 24), 16, Color("dfba78"))
	_label("Rumbo a San Pedro", Vector2(63, 96), Vector2(540, 44), 32, Color("f6ecd5"))
	_label("Sam revisó el aviso, descansó y se abrigó a las 05:30 AM para salir\na la fría madrugada paceña rumbo a la Plaza San Pedro.", Vector2(66, 156), Vector2(520, 56), 16, Color("eee4d1"))
	_label("Día 2 (Martes) · La 131 espera en Plaza San Pedro a las 06:00 AM.", Vector2(66, 232), Vector2(520, 24), 16, Color("d7a582"))
	_button("Continuar al Martes (06:00 AM)", Vector2(66, 286), Vector2(230, 38), func(): start_day(GameManager.Day.MARTES)).grab_focus()
	_button("Repetir Día Lunes", Vector2(310, 286), Vector2(150, 38), _start_game)
	_button("Menú Principal", Vector2(474, 286), Vector2(130, 38), _show_title)


func _after_samuel_departure() -> void:
	start_day(GameManager.Day.MARTES)


func _build_pause() -> void:
	pause_panel = _rect(Vector2(20, 20), Vector2(600, 320), Color(0.04, 0.05, 0.07, 0.96))
	var border := _rect(Vector2(18, 18), Vector2(604, 324), Color("c7a368"))
	border.reparent(pause_panel)
	border.show_behind_parent = true
	var title := _label("PAUSA", Vector2(48, 36), Vector2(540, 35), 32, Color("dfba78"))
	title.reparent(pause_panel)
	pause_notes = _label("", Vector2(52, 78), Vector2(536, 192), 16)
	pause_notes.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pause_notes.reparent(pause_panel)
	_button("Continuar", Vector2(50, 286), Vector2(170, 38), _toggle_pause).reparent(pause_panel)
	_button("Menú", Vector2(232, 286), Vector2(120, 38), _show_title).reparent(pause_panel)
	_button("Sonido: activar / silenciar", Vector2(364, 286), Vector2(226, 38), _toggle_sound).reparent(pause_panel)
	pause_panel.hide()


func _toggle_sound() -> void:
	audio.enabled = not audio.enabled


func _toggle_pause() -> void:
	paused = not paused
	if is_instance_valid(audio):
		audio.play("notebook", 0.06)
	pause_panel.visible = paused
	var lunes_hud := ui.get_node_or_null("LunesHUD")
	if lunes_hud:
		lunes_hud.visible = not paused
	var pbg := ui.get_node_or_null("PromptBackground")
	if pbg and paused:
		pbg.hide()
	if is_instance_valid(prompt):
		prompt.visible = not paused
	if is_instance_valid(dialogue):
		dialogue.visible = dialogue.active and not paused
		dialogue.set_process(not paused)
	var exploring_lunes: bool = stage == Stage.PROLOGUE and is_instance_valid(world) and bool(world.get("exploration_active"))
	if is_instance_valid(world):
		world.process_mode = Node.PROCESS_MODE_DISABLED if paused or (stage == Stage.STREET and dialogue.active) else Node.PROCESS_MODE_INHERIT
	if is_instance_valid(player):
		player.can_move = not paused and (not is_instance_valid(dialogue) or not dialogue.active) and (stage == Stage.STREET or exploring_lunes)
	if GameManager.current_day == GameManager.Day.LUNES:
		var lines := "DÍA 1 · LUNES  /  OBJETIVO\n"
		lines += "  [%s] Leer aviso de embargo en el escritorio\n" % ("x" if GameManager.has_item("aviso_embargo") else " ")
		lines += "  [%s] Acostarse a descansar pasadas las 22:00\n" % ("x" if world.has_method("is_bedtime") and bool(world.call("is_bedtime")) else " ")
		if not GameManager.notebook_entries.is_empty():
			lines += "\nANOTACIONES\n"
			for entry in GameManager.notebook_entries:
				lines += "  - %s: %s\n" % [entry.get("title", ""), entry.get("detail", "")]
		pause_notes.text = lines
	else:
		pause_notes.text = "EL CHOCO\n"
		for clue_text in traits:
			pause_notes.text += "  - " + clue_text + "\n"
		if GameManager.clues.has(&"radio_131"):
			pause_notes.text += "\nRADIO · Valdivia ordenó que no paren a la 131."
	if paused:
		if pause_panel.get_child_count() > 3 and pause_panel.get_child(3) is Control:
			(pause_panel.get_child(3) as Control).grab_focus()
	else:
		get_viewport().gui_release_focus()


func _process(delta: float) -> void:
	if is_instance_valid(credits_roll_node):
		if credits_roll_node.position.y > -credits_max_scroll:
			credits_roll_node.position.y -= credits_scroll_speed * delta
			credits_end_timer = 0.0
		else:
			credits_end_timer += delta
			if credits_end_timer > 3.5:
				credits_roll_node.position.y = 244.0
				credits_end_timer = 0.0
	if paused:
		return
	if stage == Stage.PROLOGUE:
		_process_lunes_prompt()
		return
	if stage != Stage.STREET:
		return
	if is_instance_valid(dialogue) and dialogue.active:
		if chat_exposed:
			GameManager.add_suspicion(delta * 25.0)
			if is_instance_valid(suspicion_bar):
				suspicion_bar.value = GameManager.suspicion
		return
	stop_time = maxf(0.0, stop_time - delta)
	voice_time = maxf(0.0, voice_time - delta)
	cover_time = maxf(0.0, cover_time - delta)
	voice_cooldown = maxf(0.0, voice_cooldown - delta)
	if is_instance_valid(route_bubble):
		route_bubble.visible = voice_time > 0.0
	if is_instance_valid(world) and world.has_method("tick"):
		world.tick(delta, cover_time > 0.0)
	if stage != Stage.STREET:
		return
	if is_instance_valid(suspicion_bar):
		suspicion_bar.value = GameManager.suspicion
	if is_instance_valid(status):
		status.text = "E · hablar   Espacio · vocear   Esc · libreta    %02d s   FACHADA %s" % [int(ceil(stop_time)), ("%0.1f s" % cover_time) if cover_time > 0 else "INACTIVA"]
	if is_instance_valid(world) and world.has_method("nearest"):
		var target: CharacterNPC = world.nearest()
		prompt.text = ""
		if player.position.distance_to(world.bus_door) < 42.0:
			prompt.text = "E · Subir a la 131" if _can_board() else "Completa el tutorial antes de subir."
		elif target:
			prompt.text = "E · " + ("Observar al hombre de gorra" if target.character_id.begins_with("sospechoso") else "Hablar con " + target.display_name)
		var pbg := ui.get_node_or_null("PromptBackground")
		if pbg:
			pbg.visible = not prompt.text.is_empty()
	if GameManager.clues.has(&"radio_131") and not radio_announced:
		radio_announced = true
		_start_conversation("radio")
	if stop_time <= 10.0 and not warned and is_instance_valid(route_bubble):
		warned = true
		route_bubble.text = "¡Ya, ya, vamos! — Torrico"
		voice_time = 2.4
	if stop_time <= 0.0:
		if stop_index < 2:
			_travel(stop_index + 1)
		else:
			_caught("La 131 no puede esperar. Vuelve a buscar al mensajero.")


func _process_lunes_prompt() -> void:
	var prompt_bg := ui.get_node_or_null("PromptBackground")
	if not is_instance_valid(world) or not is_instance_valid(prompt):
		return
	var doc_open: bool = is_instance_valid(doc_viewer) and doc_viewer.visible
	if bool(world.get("exploration_active")) and (not is_instance_valid(dialogue) or not dialogue.active) and not doc_open and is_instance_valid(player) and player.can_move:
		var spot: Dictionary = world.nearest_hotspot()
		prompt.text = str(spot.get("prompt", ""))
		if prompt_bg:
			prompt_bg.visible = not prompt.text.is_empty()
	else:
		prompt.text = ""
		if prompt_bg:
			prompt_bg.hide()


func _can_board() -> bool:
	return stop_index == 1 or (stop_index == 0 and met_torrico and called_route and heard_tip)


func _unhandled_input(event: InputEvent) -> void:
	# Cerrar paneles secundarios o volver atrás en menús con Escape
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause") or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE):
		var cp := ui.get_node_or_null("ChaptersPanel")
		if is_instance_valid(cp):
			cp.queue_free()
			var chap_btn := ui.get_node_or_null("ChaptersButton") as Button
			if is_instance_valid(chap_btn):
				chap_btn.grab_focus()
			if is_instance_valid(audio):
				audio.play("blip")
			get_viewport().set_input_as_handled()
			return
		var ch := ui.get_node_or_null("ControlsHelp")
		if is_instance_valid(ch) and ch.visible:
			ch.queue_free()
			var pad_btn := ui.get_node_or_null("GamepadControlsButton") as Button
			if is_instance_valid(pad_btn):
				pad_btn.grab_focus()
			if is_instance_valid(audio):
				audio.play("blip")
			get_viewport().set_input_as_handled()
			return

	# Atajo para pruebas: al pulsar 2 al ingresar o jugar el Martes va directo a Obelisco
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_2 or event.keycode == KEY_KP_2:
			if stage == Stage.DAY_TRANSITION and GameManager.current_day == GameManager.Day.MARTES:
				day_stage_index = 1
				GameManager.money_bs = max(GameManager.money_bs, 7)
				if is_instance_valid(day_transition):
					day_transition.close()
				get_viewport().set_input_as_handled()
				return
			if stage == Stage.DAY and is_instance_valid(level) and level.name == "MartesSanPedro":
				day_stage_index = 1
				GameManager.money_bs = max(GameManager.money_bs, 7)
				_load_stage()
				get_viewport().set_input_as_handled()
				return
			if ui.has_node("ChaptersPanel"):
				var cp := ui.get_node_or_null("ChaptersPanel")
				if is_instance_valid(cp):
					cp.queue_free()
				start_day_from_menu(GameManager.Day.MARTES, 1)
				get_viewport().set_input_as_handled()
				return
			if stage == Stage.TITLE:
				start_day_from_menu(GameManager.Day.MARTES, 1)
				get_viewport().set_input_as_handled()
				return
		elif event.keycode == KEY_1 or event.keycode == KEY_KP_1:
			if ui.has_node("ChaptersPanel"):
				var cp := ui.get_node_or_null("ChaptersPanel")
				if is_instance_valid(cp):
					cp.queue_free()
				start_day_from_menu(GameManager.Day.MARTES, 0)
				get_viewport().set_input_as_handled()
				return

	if stage == Stage.SPLASH:
		if (event is InputEventKey and event.pressed) or (event is InputEventMouseButton and event.pressed) or event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
			_finish_splash()
			get_viewport().set_input_as_handled()
			return
	if stage == Stage.CHOICE:
		if event.is_action_pressed("ui_cancel"):
			_cancel_sleep_choice()
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("interact"):
			var focus_owner := get_viewport().gui_get_focus_owner()
			if focus_owner is Button and focus_owner in choice_nodes:
				(focus_owner as Button).pressed.emit()
				get_viewport().set_input_as_handled()
				return
	var doc_open: bool = is_instance_valid(doc_viewer) and doc_viewer.visible
	var tucked_in_bed: bool = stage == Stage.PROLOGUE and is_instance_valid(world) and world.get("sleeping_sprite") != null and world.sleeping_sprite.visible
	if (event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE)) and stage in [Stage.PROLOGUE, Stage.STREET] and not doc_open and not tucked_in_bed:
		_toggle_pause()
		get_viewport().set_input_as_handled()
		return
	if stage == Stage.PROLOGUE:
		if not paused and not doc_open and is_instance_valid(dialogue) and not dialogue.active and is_instance_valid(world) and bool(world.get("exploration_active")):
			if event.is_action_pressed("interact"):
				var spot: Dictionary = world.nearest_hotspot()
				if not spot.is_empty():
					get_viewport().set_input_as_handled()
					_interact_lunes_hotspot(spot)
		return
	if stage != Stage.STREET or paused or (is_instance_valid(dialogue) and dialogue.active):
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		if player.position.distance_to(world.bus_door) < 42.0 and _can_board():
			_start_conversation("subir")
			return
		var npc: CharacterNPC = world.nearest()
		if npc:
			_interact(npc)
	elif event.is_action_pressed("action_secondary") and voice_cooldown <= 0.0:
		get_viewport().set_input_as_handled()
		voice_time = 2.4
		cover_time = 4.0
		voice_cooldown = 1.5
		if is_instance_valid(route_bubble):
			route_bubble.text = "¡Centro, Obelisco, Pérez!"
		audio.play("voice")
		if met_torrico and player.position.distance_to(world.bus.position) < 120.0:
			called_route = true
			_update_objective()


func _interact(npc: CharacterNPC) -> void:
	selected = npc
	var id := npc.character_id
	if id == "torrico":
		_start_conversation("torrico" if stop_index == 0 else "torrico_ruta")
	elif id == "api":
		_start_conversation("api")
	elif id == "guardia":
		_start_conversation("guardia")
	elif id.begins_with("cebra"):
		_start_conversation("cebra")
	elif id.begins_with("pasajero"):
		talked[id] = true
		var n := int(id.get_slice("_", 1))
		var key := "pasajeros_%d" % stop_index
		var entries: Array = data[key]
		var line: Dictionary = entries[n % entries.size()]
		if line.has("trait"):
			_add_trait(line["trait"])
		_start_conversation("pasajero", [line])
		_update_objective()
	elif id.begins_with("sospechoso"):
		var observation := "Gorra amarilla y negra. Bolsa de yute."
		observation += " Tiene un vaso de api en la mano." if npc.cup else " No lleva vaso."
		observation += " Al sonreír se le ve un diente de oro." if npc.gold_tooth else " No se le ve ningún diente de oro."
		_start_conversation("sospechoso", [{"speaker": "SAMUEL · OBSERVACIÓN", "text": observation}])


func _show_identification() -> void:
	stage = Stage.CHOICE
	var shade := _rect(Vector2.ZERO, Vector2(640, 360), Color(0.03, 0.04, 0.06, 0.85))
	var title := _label("¿ES EL CHOCO?", Vector2(100, 100), Vector2(440, 30), 32, Color("dfba78"))
	var detail := _label("Revisa los rasgos. Acusar al equivocado sube la sospecha.", Vector2(55, 151), Vector2(540, 25), 16)
	var yes := _button("Es él · acercarse", Vector2(100, 208), Vector2(210, 40), _identify)
	var no := _button("Seguir buscando", Vector2(328, 208), Vector2(210, 40), _close_choice)
	choice_nodes.assign([shade, title, detail, yes, no])
	no.grab_focus()


func _close_choice() -> void:
	for node in choice_nodes:
		node.queue_free()
	choice_nodes.clear()
	stage = Stage.STREET
	world.process_mode = Node.PROCESS_MODE_INHERIT
	player.can_move = true
	get_viewport().gui_release_focus()


func _identify() -> void:
	for node in choice_nodes:
		node.queue_free()
	choice_nodes.clear()
	if selected and selected.gold_tooth and selected.cup:
		_start_conversation("choco")
	else:
		wrong_guesses += 1
		GameManager.add_suspicion(40.0)
		if selected:
			selected.hide()
			selected.position = Vector2(-200, -200)
		if wrong_guesses >= 3 or GameManager.suspicion >= 100.0:
			_caught("Tres errores al señalar al cerrajero llamaron la atención de toda la parada.")
		else:
			_start_conversation("sospechoso_fallo", [{"speaker": "SAMUEL", "text": "No es él... las señas no coinciden. La gente ya me está mirando raro."}])


func _add_trait(value: String) -> void:
	if not traits.has(value):
		traits.append(value)


func _mount_street(index: int, backdrop: bool = false) -> void:
	world = STREETS[index].instantiate()
	add_child(world)
	world.configure(index)
	player = world.player
	player.visible = not backdrop
	player.can_move = not backdrop
	if backdrop:
		player.position.y = 250
		world.bus.position.x = 352
	world.process_mode = Node.PROCESS_MODE_DISABLED if backdrop else Node.PROCESS_MODE_INHERIT


func _enter_street(index: int = 0) -> void:
	_clear()
	stop_index = index
	stage = Stage.STREET
	GameManager.current_act = GameManager.Act.ACTO_1
	GameManager.reset_suspicion()
	_mount_street(index)
	talked.clear()
	wrong_guesses = 0
	stop_time = 90.0
	warned = false
	voice_time = 0.0
	cover_time = 0.0
	voice_cooldown = 0.0
	_rect(Vector2.ZERO, Vector2(640, 57), Color(0.04, 0.06, 0.08, 0.93))
	_label("ACTO 1  /  " + STOP_NAMES[index], Vector2(12, 4), Vector2(440, 20), 16, Color("dfba78"))
	objective = _label("", Vector2(12, 27), Vector2(620, 23), 16)
	_rect(Vector2(8, 62), Vector2(320, 37), Color(0.06, 0.09, 0.12, 0.86))
	notes = _label("", Vector2(16, 66), Vector2(310, 30), 16)
	suspicion_bar = ProgressBar.new()
	suspicion_bar.position = Vector2(530, 10)
	suspicion_bar.size = Vector2(98, 12)
	suspicion_bar.show_percentage = false
	var track := StyleBoxFlat.new()
	track.bg_color = Color("1a2028")
	track.border_color = Color("9c886b")
	track.set_border_width_all(1)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("c97951")
	suspicion_bar.add_theme_stylebox_override("background", track)
	suspicion_bar.add_theme_stylebox_override("fill", fill)
	ui.add_child(suspicion_bar)
	_label("SOSPECHA", Vector2(463, 7), Vector2(70, 18), 16, Color("c9bda7"))
	_rect(Vector2(0, 332), Vector2(640, 28), Color(0.04, 0.06, 0.08, 0.93))
	status = _label("", Vector2(12, 337), Vector2(620, 20), 16)
	var prompt_bg := _rect(Vector2(62, 301), Vector2(516, 25), Color(0.06, 0.09, 0.12, 0.94))
	prompt_bg.name = "PromptBackground"
	prompt = _label("", Vector2(66, 303), Vector2(508, 23), 16, Color("ffe1a1"))
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	route_bubble = SpeechBubble.new()
	route_bubble.text = "¡Centro, Obelisco, Pérez!"
	route_bubble.font_size = 16
	route_bubble.position = Vector2(0, -50)
	route_bubble.hide()
	player.add_child(route_bubble)
	_add_dialogue()
	_build_pause()
	_update_objective()
	audio.play("bus")


func _update_objective() -> void:
	if not is_instance_valid(objective):
		return
	if stop_index == 0:
		if not met_torrico:
			objective.text = "Habla con Torrico, junto a la puerta de la 131."
		elif not called_route:
			objective.text = "Espacio: vocea junto al minibús para practicar."
		elif not heard_tip:
			objective.text = "Pregunta por El Choco en el puesto de api, a la izquierda."
		else:
			objective.text = "Vuelve a la puerta de la 131 para ir al Obelisco."
	elif stop_index == 1:
		objective.text = "Habla con los pasajeros. Si te ve el guardia, mantén la fachada."
	else:
		objective.text = "Compara los cuatro hombres de gorra con los rasgos de tu libreta."
	if is_instance_valid(notes):
		notes.text = "EL CHOCO · %d rasgos anotados\nEsc · abrir libreta" % traits.size()


func _travel(index: int) -> void:
	if stage == Stage.TRANSITION:
		return
	stage = Stage.TRANSITION
	world.process_mode = Node.PROCESS_MODE_DISABLED
	var fade := _rect(Vector2.ZERO, Vector2(640, 360), Color(0.03, 0.04, 0.06, 0))
	var tween := create_tween()
	tween.tween_property(fade, "color:a", 1.0, 0.4)
	await tween.finished
	_enter_street(index)
	stage = Stage.TRANSITION
	player.can_move = false
	fade = _rect(Vector2.ZERO, Vector2(640, 360), Color(0.03, 0.04, 0.06, 1))
	var caption := _label("LÍNEA 131  /  " + STOP_NAMES[index], Vector2(110, 164), Vector2(510, 35), 32, Color("dfba78"))
	await get_tree().create_timer(0.7).timeout
	caption.queue_free()
	tween = create_tween()
	tween.tween_property(fade, "color:a", 0.0, 0.4)
	await tween.finished
	fade.queue_free()
	stage = Stage.STREET
	world.process_mode = Node.PROCESS_MODE_INHERIT
	player.can_move = true


func _caught(reason: String = "El guardia reconoció que no eras un voceador más.") -> void:
	if stage != Stage.STREET:
		return
	stage = Stage.CAUGHT
	world.process_mode = Node.PROCESS_MODE_DISABLED
	player.can_move = false
	dialogue.hide()
	_rect(Vector2.ZERO, Vector2(640, 360), Color(0.04, 0.05, 0.07, 0.94))
	_label("FACHADA DESCUBIERTA", Vector2(62, 85), Vector2(550, 45), 32, Color("d7a582"))
	_label(reason, Vector2(62, 150), Vector2(550, 55), 16)
	_label("Reintenta esta parada. Tu libreta conserva lo que averiguaste.", Vector2(62, 208), Vector2(550, 30), 16)
	_button("Reintentar parada", Vector2(62, 265), Vector2(230, 40), _retry).grab_focus()
	audio.play("whistle")


func _retry() -> void:
	_enter_street(stop_index)


func _depart() -> void:
	_clear()
	stage = Stage.DEPARTURE
	_rect(Vector2.ZERO, Vector2(640, 360), Color("151e27"))
	_rect(Vector2(46, 56), Vector2(3, 247), Color("c7a368"))
	var bottle := TextureRect.new()
	bottle.texture = load("res://assets/sprites/props/botella_caiman.png")
	bottle.position = Vector2(550, 154)
	bottle.scale = Vector2(2, 2)
	ui.add_child(bottle)
	_label("ACTO 1 COMPLETADO  /  LA BOTELLA", Vector2(66, 57), Vector2(550, 24), 16, Color("dfba78"))
	_label("El sello de\nlas jardineras", Vector2(63, 94), Vector2(550, 105), 32)
	_label("«Busca a doña Julia en El Prado.»\nLa botella ya está contigo. ¿Contrabando… o algo más?", Vector2(66, 211), Vector2(540, 55), 16)
	_label("El Acto 2 todavía está en desarrollo.", Vector2(66, 270), Vector2(540, 20), 16, Color("bcb7a8"))
	_button("Volver al inicio", Vector2(66, 306), Vector2(210, 36), _show_title).grab_focus()


# --- Flujo de días de la semana ----------------------------------------------

func start_day_from_menu(day: int, initial_stage: int = 0) -> void:
	if day == GameManager.Day.LUNES:
		_start_game()
		return
	GameManager.load_checkpoint(day as GameManager.Day)
	if day == GameManager.Day.MARTES and initial_stage == 1:
		GameManager.money_bs = max(GameManager.money_bs, 7)
	if day == GameManager.Day.VIERNES and initial_stage == 1:
		GameManager.grant_key_photo()
		GameManager.money_bs = max(GameManager.money_bs, 70)
	if day == GameManager.Day.SABADO:
		if initial_stage == 1:
			GameManager.set_item("has_patio_card", true)
		elif initial_stage == 2:
			GameManager.set_item("has_patio_card", true)
			GameManager.set_item("has_office_docs", true)
	if day == GameManager.Day.DOMINGO:
		if initial_stage == 1:
			GameManager.ending = GameManager.Ending.A_PONER_LA_CARA
		elif initial_stage >= 2:
			GameManager.ending = GameManager.Ending.B_CONTRARUTA
	start_day(day, initial_stage)


func start_day(day: int, initial_stage: int = 0) -> void:
	_stop_title_music()
	GameManager.set_day(day as GameManager.Day)
	day_stage_index = initial_stage
	if day == GameManager.Day.MARTES and initial_stage == 1:
		GameManager.money_bs = max(GameManager.money_bs, 7)
	if day == GameManager.Day.VIERNES and initial_stage == 1:
		GameManager.grant_key_photo()
		GameManager.money_bs = max(GameManager.money_bs, 70)
	if day == GameManager.Day.SABADO:
		if initial_stage == 1:
			GameManager.set_item("has_patio_card", true)
		elif initial_stage == 2:
			GameManager.set_item("has_patio_card", true)
			GameManager.set_item("has_office_docs", true)
	if day == GameManager.Day.DOMINGO:
		if initial_stage == 1:
			GameManager.ending = GameManager.Ending.A_PONER_LA_CARA
		elif initial_stage >= 2:
			GameManager.ending = GameManager.Ending.B_CONTRARUTA
	_clear()
	stage = Stage.DAY_TRANSITION
	audio.play("stamp")
	day_transition = DayTransition.open(ui, day)
	if day_transition.has_signal("jump_stage_requested"):
		day_transition.connect("jump_stage_requested", func(stg: int):
			day_stage_index = stg
			if day == GameManager.Day.MARTES and stg == 1:
				GameManager.money_bs = max(GameManager.money_bs, 7)
		)
	day_transition.finished.connect(_on_day_transition_finished.bind(day))


func _on_day_transition_finished(day: int) -> void:
	if _day_playable(day):
		_load_stage()
	else:
		_show_to_be_continued(day)


## Un día es jugable si tiene tramos y la escena del primero ya existe en el proyecto.
func _day_playable(day: int) -> bool:
	if day == GameManager.Day.LUNES:
		return true
	if not DAY_STAGES.has(day):
		return false
	var stages: Array = DAY_STAGES[day]
	return not stages.is_empty() and ResourceLoader.exists(stages[0]["scene"])


## ¿Se juega este tramo? Los tramos con "ending" solo valen para ese final.
func _stage_applies(spec: Dictionary) -> bool:
	if spec.has("ending") and spec["ending"] != GameManager.ending:
		return false
	return ResourceLoader.exists(spec["scene"])


func _load_stage() -> void:
	var stages: Array = DAY_STAGES[GameManager.current_day]
	while day_stage_index < stages.size() and not _stage_applies(stages[day_stage_index]):
		day_stage_index += 1
	if day_stage_index >= stages.size():
		_finish_day()
		return
	var spec: Dictionary = stages[day_stage_index]
	_clear()
	stage = Stage.DAY
	checkpoint = GameManager.snapshot()
	GameManager.reset_suspicion()
	level = load(spec["scene"]).instantiate()
	level.set("audio", audio)
	world = level
	add_child(level)
	player = level.get("player") as Player
	level.stage_completed.connect(_on_stage_completed)
	level.retry_requested.connect(_retry_stage)
	level.menu_requested.connect(_show_title)
	if level.has_signal("checkpoint_requested"):
		level.connect("checkpoint_requested", func(): checkpoint = GameManager.snapshot())
	_stage_caption(spec["caption"])


func _stage_caption(text: String) -> void:
	var shade := _rect(Vector2.ZERO, Vector2(640, 360), Color(0.03, 0.04, 0.06, 1.0))
	var caption := _label(text, Vector2(40, 162), Vector2(560, 36), 32, Color("dfba78"))
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var tween := shade.create_tween()
	tween.tween_interval(0.8)
	tween.tween_property(caption, "modulate:a", 0.0, 0.25)
	tween.tween_property(shade, "color:a", 0.0, 0.35)
	tween.tween_callback(func():
		shade.queue_free()
		caption.queue_free())


func _on_stage_completed() -> void:
	day_stage_index += 1
	_load_stage()


## Se acabaron los tramos del día: calendario del siguiente o créditos tras el Domingo.
func _finish_day() -> void:
	if GameManager.current_day >= GameManager.Day.DOMINGO:
		_show_credits()
	else:
		start_day(GameManager.current_day + 1)


func _retry_stage() -> void:
	GameManager.restore(checkpoint)
	_load_stage()


func _show_to_be_continued(day: int) -> void:
	_clear()
	stage = Stage.TO_BE_CONTINUED
	_rect(Vector2.ZERO, Vector2(640, 360), Color("151e27"))
	_rect(Vector2(46, 56), Vector2(3, 247), Color("c7a368"))
	var template := TextureRect.new()
	var is_viernes := day >= GameManager.Day.VIERNES
	template.texture = load("res://assets/sprites/items/llavero_dorado.png" if is_viernes else "res://assets/sprites/items/plantilla_milimetrada.png")
	template.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	template.position = Vector2(520, 130)
	template.size = Vector2(64, 64)
	template.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ui.add_child(template)
	_label("%s  /  %s" % [GameManager.DAY_NAMES[day], GameManager.DAY_TITLES[day].to_upper()], Vector2(66, 57), Vector2(550, 24), 16, Color("dfba78"))
	_label("Continuará...", Vector2(63, 94), Vector2(450, 45), 32)
	var teaser := "Tienes la plantilla de El Choco y %s ahorrados.\nMañana: El Prado, la cafetería de Doña Julia y el café del Contador." % GameManager.format_money()
	var place := "El Prado · Próximamente"
	if day == GameManager.Day.VIERNES:
		teaser = "Tienes memorizado el llavero dorado del Contador y %s ahorrados.\nMañana viernes 17:00: la foto en el mostrador antes de Pura Pura." % GameManager.format_money()
		place = "La Foto en el Mostrador · Próximamente"
	elif day >= GameManager.Day.SABADO:
		teaser = "La llave maestra y el equipo están listos.\nEsta noche: el depósito de Pura Pura."
		place = "Pura Pura · Próximamente"
	_label(teaser, Vector2(66, 150), Vector2(440, 60), 16)
	_label(place, Vector2(66, 235), Vector2(440, 24), 16, Color("bcb7a8"))
	_button("Menú principal", Vector2(66, 280), Vector2(180, 38), _show_title).grab_focus()


# --- Cierre de la semana --------------------------------------------------------

## Pantalla final tras el Domingo: nombre del final logrado, epílogo y créditos.
func _show_credits() -> void:
	if stage == Stage.TITLE:
		_show_interactive_credits()
		return
	_clear()
	stage = Stage.CREDITS
	var final_b := GameManager.ending == GameManager.Ending.B_CONTRARUTA
	_rect(Vector2.ZERO, Vector2(640, 360), Color("11161e"))
	var art_path := "res://assets/sprites/cutscenes/final_b_pisadera.png" if final_b else "res://assets/sprites/cutscenes/final_a_3_frente_en_alto.png"
	if ResourceLoader.exists(art_path):
		var art := TextureRect.new()
		art.texture = load(art_path)
		art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		art.size = Vector2(640, 360)
		art.modulate = Color(1, 1, 1, 0.34)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui.add_child(art)
	_rect(Vector2.ZERO, Vector2(640, 360), Color(0.03, 0.04, 0.06, 0.45))
	_rect(Vector2(46, 40), Vector2(3, 268), Color("c7a368"))
	_label("DOMINGO  ·  07:00  ·  NO HUBO REMATE", Vector2(66, 38), Vector2(550, 24), 16, Color("dfba78"))
	_label("FINAL B  ·  ¡A CONTRA-RUTA!" if final_b else "FINAL A  ·  PONER LA CARA", Vector2(63, 62), Vector2(560, 45), 32)
	var epilogue := "Las copias de los contratos salieron al aire antes de las siete. El remate cayó por escándalo y Valdivia dejó la ciudad. De Samuel no quedó registro: dicen que todavía vocea, colgado de alguna pisadera, rumbo a las laderas."
	if not final_b:
		epilogue = "La Carpeta Roja frenó el remate por fraude documentario y Valdivia fue intervenido. Samuel declaró por el allanamiento nocturno: cruzó la línea y dio la cara. San Pedro lo esperó con las escrituras en la mano."
	var body := _label(epilogue, Vector2(66, 114), Vector2(520, 80), 16)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label("CONTRA-RUTA", Vector2(66, 202), Vector2(520, 24), 16, Color("ffe1a1"))
	var credits := _label("Una historia paceña al otro lado de la ley.\nHecho en La Paz para la game jam · Godot 4 · Pixel art y sonido originales.", Vector2(66, 222), Vector2(520, 44), 16, Color("bcb7a8"))
	credits.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label("¿Y si elegías el otro camino? Vuelve al Domingo desde DÍAS.", Vector2(66, 270), Vector2(540, 22), 16, Color("8fc27a"))
	if is_instance_valid(audio):
		audio.play("sleep_chime")
	_button("Menú principal", Vector2(66, 302), Vector2(180, 38), _show_title).grab_focus()
