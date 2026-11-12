extends Node
## Flujo de la partida: splash → título → Prólogo (Lunes) → días jugables de la semana.
## Cada día se compone de uno o más tramos (escenas DayLevel). Entre días se muestra el
## calendario (DayTransition). Al fallar un tramo se reintenta desde su checkpoint.
const BACKDROP := preload("res://scenes/levels/SanPedro.tscn")
const ROOM := preload("res://scenes/levels/Prologo.tscn")
const DIALOGUE := preload("res://scripts/ui/DialogueBox.gd")
const INTERACTION_RANGE := 48.0
## Tramos jugables de cada día, en orden.
var DAY_STAGES := {
	GameManager.Day.MARTES: [
		{"scene": "res://scenes/levels/MartesSanPedro.tscn", "caption": "LÍNEA 131  ·  SAN PEDRO"},
		{"scene": "res://scenes/levels/MartesObelisco.tscn", "caption": "LÍNEA 131  ·  OBELISCO"},
	],
	GameManager.Day.MIERCOLES: [
		{"scene": "res://scenes/levels/MiercolesPerez.tscn", "caption": "PÉREZ VELASCO  ·  SAN FRANCISCO"},
	],
}
enum Stage { TITLE, PROLOGUE, TRANSITION, DAY, DAY_TRANSITION, TO_BE_CONTINUED, SPLASH }

var stage := Stage.TITLE
var world: Node
var player: Player
var ui: Control
var dialogue: DialogueBox
var notebook: Notebook
var paused := false
var data: Dictionary
var conversation := ""
var audio: Node
## Tramo en curso de la semana.
var level: DayLevel
var day_stage_index := 0
var checkpoint: Dictionary = {}

func _ready() -> void:
	data = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogues/inicio.json"))
	audio = preload("res://scripts/core/GameAudio.gd").new()
	add_child(audio)
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	ui = Control.new()
	ui.theme = preload("res://assets/ui/game_theme.tres")
	ui.theme.default_font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ui)
	if DisplayServer.get_name() == "headless" or "--skip-splash" in OS.get_cmdline_args():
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
	get_tree().paused = false
	if is_instance_valid(world):
		remove_child(world)
		world.queue_free()
	world = null
	level = null
	player = null
	for child in ui.get_children():
		if child is VideoStreamPlayer:
			child.stop()
		ui.remove_child(child)
		child.queue_free()
	dialogue = null
	notebook = null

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
	var button := UIKit.button(ui, text, at, bounds, callback)
	button.mouse_entered.connect(func(): if is_instance_valid(audio): audio.play("blip"))
	button.focus_entered.connect(func(): if is_instance_valid(audio): audio.play("blip"))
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
			video_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ui.add_child(video_bg)
			video_bg.play()
	if not ui.has_node("TitleVideo"):
		_mount_backdrop()

	# Sombreado degradado suave en el lado izquierdo para máxima legibilidad sin cortes duros
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(0.02, 0.03, 0.05, 0.88), Color(0.02, 0.03, 0.05, 0.70), Color(0.02, 0.03, 0.05, 0.0)])
	grad.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	var grad_tex := GradientTexture2D.new()
	grad_tex.gradient = grad
	grad_tex.fill_from = Vector2(0, 0)
	grad_tex.fill_to = Vector2(1, 0)
	grad_tex.width = 340
	grad_tex.height = 360

	var grad_rect := TextureRect.new()
	grad_rect.name = "LeftShade"
	grad_rect.texture = grad_tex
	grad_rect.position = Vector2.ZERO
	grad_rect.size = Vector2(340, 360)
	grad_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(grad_rect)

	# 1. Bloque de título y subtítulos desplazados hacia el centro-vertical izquierdo
	var logo := TextureRect.new()
	logo.name = "TitleLogo"
	logo.texture = load("res://assets/images/Contraruta.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	logo.position = Vector2(32, 86)
	logo.size = Vector2(290, 46)
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(logo)

	var subtitle := TextureRect.new()
	subtitle.name = "TitleSubtitle"
	subtitle.texture = load("res://assets/images/al_otro_lado_de_la_ley.png")
	subtitle.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	subtitle.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	subtitle.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	subtitle.position = Vector2(34, 136)
	subtitle.size = Vector2(230, 44)
	subtitle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(subtitle)

	# 2. Botón principal "JUGAR" perfectamente centrado en la parte inferior con borde dinámico
	var play_btn := Button.new()
	play_btn.name = "PlayButton"
	play_btn.text = "JUGAR"
	play_btn.position = Vector2(225, 296)
	play_btn.size = Vector2(190, 44)
	play_btn.add_theme_font_size_override("font_size", 20)
	play_btn.add_theme_color_override("font_color", Color("ffffff"))
	play_btn.add_theme_color_override("font_hover_color", Color("ffffff"))
	play_btn.add_theme_color_override("font_focus_color", Color("ffffff"))
	play_btn.add_theme_color_override("font_pressed_color", Color("ffd685"))

	var play_style_normal := StyleBoxFlat.new()
	play_style_normal.bg_color = Color(0.10, 0.09, 0.13, 0.94)
	play_style_normal.border_color = Color("c5a468")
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

	# Animación sutil de respiración/pulso en el borde de JUGAR
	var tween := play_btn.create_tween().set_loops()
	tween.tween_property(play_style_normal, "border_color", Color("ffe49e"), 0.9).set_trans(Tween.TRANS_SINE)
	tween.tween_property(play_style_normal, "border_color", Color("a88448"), 0.9).set_trans(Tween.TRANS_SINE)

	# 3. Icono minimalista de gamepad en la esquina inferior izquierda absoluta
	var gamepad_btn := Button.new()
	gamepad_btn.name = "GamepadControlsButton"
	gamepad_btn.position = Vector2(24, 298)
	gamepad_btn.size = Vector2(48, 40)
	gamepad_btn.tooltip_text = "Controles"

	var icon_tex := load("res://assets/sprites/ui/icon_gamepad.png")
	var pad_icon := TextureRect.new()
	pad_icon.texture = icon_tex
	pad_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pad_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pad_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pad_icon.size = Vector2(34, 24)
	pad_icon.position = Vector2(7, 8)
	pad_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gamepad_btn.add_child(pad_icon)

	for state in ["normal", "hover", "pressed", "focus"]:
		var style := StyleBoxFlat.new()
		style.set_corner_radius_all(0)
		style.set_border_width_all(2)
		match state:
			"normal":
				style.bg_color = Color(0.08, 0.08, 0.11, 0.90)
				style.border_color = Color("8c734b")
			"hover", "focus":
				style.bg_color = Color(0.24, 0.19, 0.13, 0.98)
				style.border_color = Color("ffd685")
			"pressed":
				style.bg_color = Color(0.12, 0.10, 0.08, 0.98)
				style.border_color = Color("dfba78")
		gamepad_btn.add_theme_stylebox_override(state, style)

	gamepad_btn.pressed.connect(_show_controls)
	gamepad_btn.mouse_entered.connect(func(): if is_instance_valid(audio): audio.play("blip"))
	gamepad_btn.focus_entered.connect(func(): if is_instance_valid(audio): audio.play("blip"))
	ui.add_child(gamepad_btn)

	# 4. Capítulos: entrar directo a un día jugable (la libreta se carga con lo de días anteriores)
	var chapters := _button("DÍAS", Vector2(552, 298), Vector2(64, 40), _show_chapters)
	chapters.name = "ChaptersButton"
	chapters.tooltip_text = "Elegir día"

func _mount_backdrop() -> void:
	world = BACKDROP.instantiate()
	add_child(world)
	world.configure(0)
	world.player.visible = false
	world.player.can_move = false
	world.player.position.y = 250
	world.bus.position.x = 352
	world.process_mode = Node.PROCESS_MODE_DISABLED

func _show_controls() -> void:
	var existing := ui.get_node_or_null("ControlsHelp")
	if existing:
		existing.visible = not existing.visible
		return
	var panel := Panel.new()
	panel.name = "ControlsHelp"
	panel.position = Vector2(24, 186)
	panel.size = Vector2(370, 104)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.08, 0.11, 0.96)
	style.border_color = Color("ffd685")
	style.set_border_width_all(2)
	style.set_corner_radius_all(0)
	panel.add_theme_stylebox_override("panel", style)
	ui.add_child(panel)

	var text := Label.new()
	text.text = "WASD / Flechas: Mover   ·   Shift: Correr\nE / Z: Hablar, pedir paso, subir a la 131\nX / Espacio: Vocear (tapadera)\nEsc / P: Pausa y libreta"
	text.position = Vector2(14, 11)
	text.size = Vector2(342, 82)
	text.add_theme_font_size_override("font_size", 16)
	text.add_theme_color_override("font_color", Color("f6ecd5"))
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(text)

func _show_chapters() -> void:
	var existing := ui.get_node_or_null("ChaptersPanel")
	if existing:
		existing.visible = not existing.visible
		return
	var panel := Panel.new()
	panel.name = "ChaptersPanel"
	panel.position = Vector2(404, 168)
	panel.size = Vector2(212, 122)
	panel.add_theme_stylebox_override("panel", UIKit.panel_style(Color(0.08, 0.08, 0.11, 0.96), Color("ffd685")))
	ui.add_child(panel)
	var title := UIKit.label(panel, "ELEGIR DÍA", Vector2(12, 4), Vector2(190, 20), 16, UIKit.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var martes := UIKit.button(panel, "Martes · Cobradores", Vector2(12, 30), Vector2(188, 36), func(): start_day_from_menu(GameManager.Day.MARTES))
	UIKit.button(panel, "Miércoles · El Choco", Vector2(12, 74), Vector2(188, 36), func(): start_day_from_menu(GameManager.Day.MIERCOLES))
	martes.grab_focus()

func _start_game() -> void:
	_clear()
	GameManager.new_game()
	stage = Stage.PROLOGUE
	world = ROOM.instantiate()
	add_child(world)
	player = world.samuel
	_rect(Vector2.ZERO, Vector2(640, 35), Color(0.04, 0.06, 0.08, 0.9))
	_label("LUNES  /  EL ULTIMÁTUM", Vector2(16, 7), Vector2(600, 22), 16, Color("dfba78"))
	_add_dialogue()
	_build_pause()
	audio.play("alarm")
	_start_conversation("prologo")

func _add_dialogue() -> void:
	dialogue = DIALOGUE.new()
	ui.add_child(dialogue)
	dialogue.finished.connect(_conversation_finished)
	dialogue.line_changed.connect(_line_changed)
	dialogue.letters_revealed.connect(_dialogue_blip)

func _dialogue_blip() -> void:
	audio.play("blip")

func _line_changed(index: int) -> void:
	audio.play("blip")
	if stage == Stage.PROLOGUE:
		if index == 0:
			audio.play("alarm")
		elif index == 2:
			audio.play("knock")
		elif index == 6:
			world.transition_to_room_and_enter_valdivia()

func _start_conversation(key: String, content: Array = []) -> void:
	conversation = key
	if is_instance_valid(player):
		player.can_move = false
		player.velocity = Vector2.ZERO
	dialogue.start(data.get(key, []) if content.is_empty() else content)

func _conversation_finished() -> void:
	match conversation:
		"prologo":
			_after_fiscal_talk()
		"prologo_salida":
			_after_samuel_departure()

func _after_fiscal_talk() -> void:
	stage = Stage.TRANSITION
	# 1. Aparece pantalla en negro mientras suena la puerta abrirse
	var black := _rect(Vector2.ZERO, Vector2(640, 360), Color(0.04, 0.05, 0.07, 1.0))
	audio.play("door")
	if is_instance_valid(world):
		world.dismiss_valdivia()
		world.reveal_badge()
	await get_tree().create_timer(1.0).timeout
	var fade := create_tween()
	fade.tween_property(black, "color:a", 0.0, 0.4)
	await fade.finished
	black.queue_free()
	stage = Stage.PROLOGUE
	# 2. Samuel dice algo
	_start_conversation("prologo_salida")

func _after_samuel_departure() -> void:
	stage = Stage.TRANSITION
	# 3. Samuel se dirige a la puerta y sale
	if is_instance_valid(world):
		await world.samuel_exit()
	audio.play("door")
	# 4. Termina el Lunes: empieza la semana jugable
	start_day(GameManager.Day.MARTES)

# --- Semana del golpe -----------------------------------------------------------

## Entrada desde el menú de días: carga el estado mínimo de los días anteriores.
func start_day_from_menu(day: int) -> void:
	GameManager.load_checkpoint(day)
	start_day(day)

func start_day(day: int) -> void:
	GameManager.set_day(day)
	day_stage_index = 0
	_clear()
	stage = Stage.DAY_TRANSITION
	audio.play("stamp")
	var transition := DayTransition.open(ui, day)
	transition.finished.connect(_on_day_transition_finished.bind(day))

func _on_day_transition_finished(day: int) -> void:
	if DAY_STAGES.has(day):
		_load_stage()
	else:
		_show_to_be_continued(day)

func _load_stage() -> void:
	var stages: Array = DAY_STAGES[GameManager.current_day]
	var spec: Dictionary = stages[day_stage_index]
	_clear()
	stage = Stage.DAY
	checkpoint = GameManager.snapshot()
	GameManager.reset_suspicion()
	level = load(spec["scene"]).instantiate()
	level.audio = audio
	world = level
	add_child(level)
	player = level.player
	level.stage_completed.connect(_on_stage_completed)
	level.retry_requested.connect(_retry_stage)
	level.menu_requested.connect(_show_title)
	_stage_caption(spec["caption"])

## Cartel negro breve al entrar a un tramo ("LÍNEA 131 · OBELISCO").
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
	var stages: Array = DAY_STAGES[GameManager.current_day]
	day_stage_index += 1
	if day_stage_index < stages.size():
		_load_stage()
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
	template.texture = load("res://assets/sprites/items/plantilla_milimetrada.png")
	template.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	template.position = Vector2(520, 130)
	template.size = Vector2(64, 64)
	template.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ui.add_child(template)
	_label("%s  /  %s" % [GameManager.DAY_NAMES[day], GameManager.DAY_TITLES[day].to_upper()], Vector2(66, 57), Vector2(550, 24), 16, Color("dfba78"))
	_label("Continuará...", Vector2(63, 94), Vector2(450, 45), 32)
	_label("Tienes la plantilla de El Choco y %d Bs. ahorrados.\nMañana: El Prado, el quiosco de Doña Julia y el café del Contador." % GameManager.money_bs, Vector2(66, 150), Vector2(440, 60), 16)
	_label("El Prado todavía está en desarrollo.", Vector2(66, 250), Vector2(540, 20), 16, Color("bcb7a8"))
	_button("Volver al inicio", Vector2(66, 296), Vector2(210, 36), _show_title).grab_focus()

# --- Pausa del prólogo --------------------------------------------------------------

func _build_pause() -> void:
	notebook = Notebook.new()
	ui.add_child(notebook)
	notebook.resume_requested.connect(_toggle_pause)
	notebook.menu_requested.connect(_show_title)
	notebook.sound_toggled.connect(_toggle_sound)

func _toggle_sound() -> void:
	audio.enabled = not audio.enabled

func _toggle_pause() -> void:
	paused = not paused
	dialogue.visible = dialogue.active and not paused
	dialogue.set_process(not paused)
	if is_instance_valid(world):
		world.process_mode = Node.PROCESS_MODE_DISABLED if paused else Node.PROCESS_MODE_INHERIT
	if is_instance_valid(player):
		player.can_move = not paused and not dialogue.active
	if paused:
		notebook.open()
	else:
		notebook.close()

func _unhandled_input(event: InputEvent) -> void:
	if stage == Stage.SPLASH:
		if (event is InputEventKey and event.pressed) or (event is InputEventMouseButton and event.pressed) or event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
			_finish_splash()
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("pause") and stage == Stage.PROLOGUE:
		_toggle_pause()
		get_viewport().set_input_as_handled()
