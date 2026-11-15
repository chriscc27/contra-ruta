class_name TrailerAutoPlay
extends Node2D
## Modo de reproducción automática cinemática del tráiler para grabación de pantalla.
## Ejecuta los 5 actos con cortes sincronizados, efectos de sonido reales,
## movimientos de cámara y cartelas cinematográficas en 60 FPS.

signal finished

var main: Node
var audio: Node

var _canvas: CanvasLayer
var _view: TextureRect
var _overlay_color: ColorRect
var _letterbox_top: ColorRect
var _letterbox_bot: ColorRect
var _caption_lbl: Label
var _dialogue_panel: Panel
var _dialogue_lbl: Label
var _dialogue_name: Label
var _exit_hint: Label

var _cur_tween: Tween
var _running := true
var _flash_rect: ColorRect

const SHOTS := [
	# Acto 1: La Herida (0:00 - 0:18)
	{
		"id": "intro_black",
		"tex": "",
		"dur": 4.5,
		"title": "HAY DEUDAS QUE NO SE PAGAN CON DINERO...",
		"sub": "",
		"sfx": "night_breeze",
		"zoom": 1.0,
		"pan": Vector2.ZERO
	},
	{
		"id": "embargo",
		"tex": "res://trailer/frames/shot_01_aviso_embargo.png",
		"dur": 4.5,
		"dialogue_speaker": "AVISO DE EMBARGO",
		"dialogue_text": "Juzgado de Partido en lo Civil · Plazo perentorio: Domingo 07:00 AM.",
		"sfx": "wood_tap",
		"zoom": 1.06,
		"pan": Vector2(-15, -10)
	},
	{
		"id": "torrico",
		"tex": "res://trailer/frames/shot_02_torrico_desesperacion.png",
		"dur": 4.8,
		"dialogue_speaker": "DON TORRICO",
		"dialogue_text": "Treinta años manejando la 131... y este domingo nos quitan todo, muchacho.",
		"sfx": "radio_tune",
		"zoom": 1.05,
		"pan": Vector2(10, -5)
	},
	{
		"id": "samuel_chamarra",
		"tex": "res://trailer/frames/shot_03_decision_chamarra.png",
		"dur": 4.5,
		"dialogue_speaker": "SAMUEL",
		"dialogue_text": "La ley no los va a salvar, padrino. Pero nosotros sí.",
		"sfx": "tea_sip",
		"zoom": 1.08,
		"pan": Vector2(0, -15)
	},
	# Acto 2: La Conspiración (0:18 - 0:45)
	{
		"id": "cartela_ley",
		"tex": "",
		"dur": 3.8,
		"title": "AL OTRO LADO DE LA LEY",
		"sub": "TEMA OFICIAL DE LA GAME JAM",
		"sfx": "clang",
		"zoom": 1.0,
		"pan": Vector2.ZERO
	},
	{
		"id": "obelisco",
		"tex": "res://trailer/frames/shot_04_obelisco_anticuchera.png",
		"dur": 4.2,
		"sub": "LA PAZ · CIUDAD DE SECRETOS Y DEUDAS",
		"sfx": "footstep",
		"zoom": 1.06,
		"pan": Vector2(-20, 0)
	},
	{
		"id": "prado_cebra",
		"tex": "res://trailer/frames/shot_05_prado_cebra_trafico.png",
		"dur": 4.5,
		"sub": "AVENIDA 16 DE JULIO · EL CONTROL DEL TRÁFICO",
		"sfx": "engine",
		"zoom": 1.05,
		"pan": Vector2(20, 0)
	},
	{
		"id": "cafeteria_julia",
		"tex": "res://trailer/frames/shot_06_cafeteria_julia_rutina.png",
		"dur": 4.5,
		"dialogue_speaker": "SNACK DOÑA JULIA",
		"dialogue_text": "Samuel sirve café a los clientes mientras vigila el objetivo.",
		"sfx": "coffee_pour",
		"zoom": 1.05,
		"pan": Vector2(10, 0)
	},
	{
		"id": "mendez_accidente",
		"tex": "res://trailer/frames/shot_07_mendez_accidente_saco.png",
		"dur": 4.5,
		"dialogue_speaker": "LA OPORTUNIDAD",
		"dialogue_text": "El saco del contador Méndez queda colgado con la llave dorada expuesta.",
		"sfx": "ceramic",
		"zoom": 1.07,
		"pan": Vector2(-10, -5)
	},
	{
		"id": "foto_llave",
		"tex": "res://trailer/frames/shot_08_foto_llave_milimetrada.png",
		"dur": 4.2,
		"dialogue_speaker": "ESPIONAJE TÉCNICO",
		"dialogue_text": "¡CLIC! Llave Maestra capturada con cotas milimétricas (Chubb 6P).",
		"sfx": "camera_shutter",
		"flash": true,
		"zoom": 1.06,
		"pan": Vector2(0, 0)
	},
	# Acto 3: El Pacto Clandestino (0:45 - 0:55)
	{
		"id": "calle_linares",
		"tex": "res://trailer/frames/shot_09_calle_linares_sombrillas.png",
		"dur": 4.2,
		"title": "UN BARRIO · UNA SEMANA · UN SOLO GOLPE",
		"sfx": "night_breeze",
		"zoom": 1.06,
		"pan": Vector2(0, -10)
	},
	{
		"id": "mirilla_choco",
		"tex": "res://trailer/frames/shot_10_mirilla_choco_chispas.png",
		"dur": 4.5,
		"dialogue_speaker": "EL CHOCO · CERRAJERO",
		"dialogue_text": "Aquí está la Llave Maestra templada. Mañana entras a Pura Pura... o no sales.",
		"sfx": "spark",
		"zoom": 1.07,
		"pan": Vector2(0, -5)
	},
	{
		"id": "equipo_entrega",
		"tex": "res://trailer/frames/shot_11_entrega_llave_equipamiento.png",
		"dur": 4.0,
		"dialogue_speaker": "EQUIPAMIENTO TÁCTICO",
		"dialogue_text": "Llave maestra, alicate aislado, linterna y croquis del galpón.",
		"sfx": "blip",
		"zoom": 1.05,
		"pan": Vector2(-10, 0)
	},
	# Acto 4: El Golpe en Pura Pura (0:55 - 1:15)
	{
		"id": "purapura_patio",
		"tex": "res://trailer/frames/shot_12_purapura_niebla_patio.png",
		"dur": 4.5,
		"sub": "PURA PURA · PATIO DE CARGA · 03:00 AM",
		"sfx": "heartbeat",
		"zoom": 1.06,
		"pan": Vector2(-15, 0)
	},
	{
		"id": "sabotaje_fusibles",
		"tex": "res://trailer/frames/shot_13_sabotaje_caja_fusibles.png",
		"dur": 4.2,
		"dialogue_speaker": "SABOTAJE",
		"dialogue_text": "Corte de fusibles: ¡el reflector gigante se apaga de golpe!",
		"sfx": "cut",
		"spark_burst": true,
		"zoom": 1.07,
		"pan": Vector2(0, 0)
	},
	{
		"id": "perro_distraccion",
		"tex": "res://trailer/frames/shot_14_distraccion_perro_senuelo.png",
		"dur": 4.2,
		"dialogue_speaker": "DISTRACTOR TÁCTICO",
		"dialogue_text": "Trozo de carne lanzado con [Q]: el perro guardián se detiene a comer.",
		"sfx": "chew",
		"zoom": 1.05,
		"pan": Vector2(10, 0)
	},
	{
		"id": "boveda_carpeta",
		"tex": "res://trailer/frames/shot_15_boveda_carpeta_roja.png",
		"dur": 5.0,
		"dialogue_speaker": "LA BÓVEDA",
		"dialogue_text": "Caja fuerte abierta: la Carpeta Roja con las escrituras del sindicato 131.",
		"sfx": "vault_open",
		"zoom": 1.06,
		"pan": Vector2(0, -10)
	},
	# Acto 5: La Fuga a Contra-Ruta (1:15 - 1:35)
	{
		"id": "alarma_salto",
		"tex": "res://trailer/frames/shot_16_alarma_salto_techo.png",
		"dur": 4.2,
		"dialogue_speaker": "¡ALARMA GENERAL!",
		"dialogue_text": "Samuel salta desde la pasarela hacia el techo del minibús en marcha.",
		"sfx": "alarm_bell",
		"alarm_flash": true,
		"zoom": 1.07,
		"pan": Vector2(0, 15)
	},
	{
		"id": "fuga_contra_ruta",
		"tex": "res://trailer/frames/shot_17_fuga_contra_ruta.png",
		"dur": 5.0,
		"title": "¡A CONTRA-RUTA!",
		"sub": "PERSECUCIÓN EXTREMA EN LA AUTOPISTA PACEÑA",
		"sfx": "tire_screech",
		"shake": true,
		"zoom": 1.08,
		"pan": Vector2(20, -5)
	},
	{
		"id": "logo_splash",
		"tex": "res://trailer/frames/shot_18_logo_contra_ruta.png",
		"dur": 5.5,
		"sfx": "success",
		"zoom": 1.04,
		"pan": Vector2(0, 0)
	},
	{
		"id": "final_pisadera",
		"tex": "res://trailer/frames/shot_19_amanecer_pisadera_illimani.png",
		"dur": 6.0,
		"dialogue_speaker": "SAMUEL",
		"dialogue_text": "¡Contra-ruta, contra-ruta... directo a San Pedro!",
		"sfx": "night_breeze",
		"zoom": 1.06,
		"pan": Vector2(-10, -5)
	}
]


func _ready() -> void:
	_setup_ui()
	_play_sequence()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE or event.keycode == KEY_SPACE or event.keycode == KEY_ENTER:
			_exit_to_menu()


func _setup_ui() -> void:
	_canvas = CanvasLayer.new()
	_canvas.layer = 100
	add_child(_canvas)

	# Fondo negro
	var bg := ColorRect.new()
	bg.size = Vector2(640, 360)
	bg.color = Color.BLACK
	_canvas.add_child(bg)

	# Vista de imagen con soporte de zoom / paneo
	_view = TextureRect.new()
	_view.size = Vector2(640, 360)
	_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_canvas.add_child(_view)

	# Destello blanco para fotos / impactos
	_flash_rect = ColorRect.new()
	_flash_rect.size = Vector2(640, 360)
	_flash_rect.color = Color(1, 1, 1, 0)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.add_child(_flash_rect)

	# Barras cinematográficas (letterbox 2.35:1)
	_letterbox_top = ColorRect.new()
	_letterbox_top.size = Vector2(640, 24)
	_letterbox_top.color = Color.BLACK
	_canvas.add_child(_letterbox_top)

	_letterbox_bot = ColorRect.new()
	_letterbox_bot.position = Vector2(0, 336)
	_letterbox_bot.size = Vector2(640, 24)
	_letterbox_bot.color = Color.BLACK
	_canvas.add_child(_letterbox_bot)

	# Cartela de título central
	_caption_lbl = Label.new()
	_caption_lbl.position = Vector2(20, 130)
	_caption_lbl.size = Vector2(600, 80)
	_caption_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_caption_lbl.add_theme_font_size_override("font_size", 24)
	_caption_lbl.add_theme_color_override("font_color", Color("ffd685"))
	_caption_lbl.add_theme_color_override("font_shadow_color", Color.BLACK)
	_caption_lbl.add_theme_constant_override("shadow_offset_x", 2)
	_caption_lbl.add_theme_constant_override("shadow_offset_y", 2)
	_canvas.add_child(_caption_lbl)

	# Panel de diálogo inferior
	_dialogue_panel = Panel.new()
	_dialogue_panel.position = Vector2(30, 275)
	_dialogue_panel.size = Vector2(580, 52)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.04, 0.05, 0.08, 0.88)
	panel_style.border_color = Color("c7a368")
	panel_style.set_border_width_all(2)
	_dialogue_panel.add_theme_stylebox_override("panel", panel_style)
	_canvas.add_child(_dialogue_panel)

	_dialogue_name = Label.new()
	_dialogue_name.position = Vector2(14, 5)
	_dialogue_name.size = Vector2(550, 18)
	_dialogue_name.add_theme_font_size_override("font_size", 14)
	_dialogue_name.add_theme_color_override("font_color", Color("dfba78"))
	_dialogue_panel.add_child(_dialogue_name)

	_dialogue_lbl = Label.new()
	_dialogue_lbl.position = Vector2(14, 23)
	_dialogue_lbl.size = Vector2(550, 24)
	_dialogue_lbl.add_theme_font_size_override("font_size", 15)
	_dialogue_lbl.add_theme_color_override("font_color", Color("ffffff"))
	_dialogue_panel.add_child(_dialogue_lbl)

	# Indicador sutil de salida en esquina superior derecha
	_exit_hint = Label.new()
	_exit_hint.text = "[ESC: SALIR]"
	_exit_hint.position = Vector2(540, 4)
	_exit_hint.size = Vector2(90, 18)
	_exit_hint.add_theme_font_size_override("font_size", 12)
	_exit_hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.45))
	_canvas.add_child(_exit_hint)


func _play_sequence() -> void:
	for shot in SHOTS:
		if not _running:
			return
		await _render_shot(shot)

	if _running:
		_exit_to_menu()


func _render_shot(shot: Dictionary) -> void:
	var tex_path: String = shot.get("tex", "")
	var duration: float = shot.get("dur", 4.0)

	# Cargar textura si existe
	if tex_path != "" and ResourceLoader.exists(tex_path):
		var tex = load(tex_path)
		_view.texture = tex
		_view.modulate = Color.WHITE
	else:
		_view.texture = null

	# Sonido
	var sfx: String = shot.get("sfx", "")
	if sfx != "" and is_instance_valid(audio):
		audio.play(sfx)

	# Flash blanco
	if shot.get("flash", false):
		_flash_rect.color = Color(1, 1, 1, 0.95)
		var ft = create_tween()
		ft.tween_property(_flash_rect, "color:a", 0.0, 0.4)

	# Alarma roja estroboscópica
	if shot.get("alarm_flash", false):
		var at = create_tween().set_loops(4)
		at.tween_property(_flash_rect, "color", Color(0.9, 0.1, 0.1, 0.45), 0.25)
		at.tween_property(_flash_rect, "color", Color(0.9, 0.1, 0.1, 0.0), 0.25)

	# Título en pantalla
	var title_text: String = shot.get("title", "")
	var sub_text: String = shot.get("sub", "")
	if title_text != "" or sub_text != "":
		_caption_lbl.visible = true
		_caption_lbl.modulate.a = 0.0
		if sub_text != "":
			_caption_lbl.text = "%s\n%s" % [title_text, sub_text]
		else:
			_caption_lbl.text = title_text
		var ct = create_tween()
		ct.tween_property(_caption_lbl, "modulate:a", 1.0, 0.5)
	else:
		_caption_lbl.visible = false

	# Diálogo inferior
	var spk: String = shot.get("dialogue_speaker", "")
	var dtxt: String = shot.get("dialogue_text", "")
	if spk != "" and dtxt != "":
		_dialogue_panel.visible = true
		_dialogue_name.text = spk
		_dialogue_lbl.text = dtxt
		_dialogue_panel.modulate.a = 0.0
		var dt = create_tween()
		dt.tween_property(_dialogue_panel, "modulate:a", 1.0, 0.4)
	else:
		_dialogue_panel.visible = false

	# Movimiento de cámara (Zoom y Paneo cinemático)
	var z_target: float = shot.get("zoom", 1.0)
	var pan_target: Vector2 = shot.get("pan", Vector2.ZERO)
	
	_view.scale = Vector2.ONE
	_view.position = Vector2.ZERO
	
	if z_target != 1.0 or pan_target != Vector2.ZERO:
		if is_instance_valid(_cur_tween):
			_cur_tween.kill()
		_cur_tween = create_tween().set_parallel(true)
		_cur_tween.tween_property(_view, "scale", Vector2(z_target, z_target), duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_cur_tween.tween_property(_view, "position", pan_target, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	# Espera la duración del fotograma
	await get_tree().create_timer(duration).timeout


func _exit_to_menu() -> void:
	if not _running:
		return
	_running = false
	if is_instance_valid(_cur_tween):
		_cur_tween.kill()
	if is_instance_valid(_canvas):
		_canvas.queue_free()
	queue_free()
	finished.emit()
	if is_instance_valid(main) and main.has_method("_show_title"):
		main._show_title()
