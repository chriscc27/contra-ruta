extends Node2D
## DOMINGO · FINAL B · Epílogo (~40 s, todo saltable con E).
## Cuadro 1: la radio comunitaria difunde los contratos truchos antes de las 07:00.
## Cuadro 2: cae el remate por escándalo y la vagoneta de Valdivia deja la ciudad.
## Cuadro 3: Samuel colgado en la pisadera rumbo a las laderas, con el Illimani: leyenda paceña.
## Al terminar marca GameManager.ending = B_CONTRARUTA y emite stage_completed (Main muestra
## los créditos).

signal stage_completed
@warning_ignore("unused_signal")
signal retry_requested
signal menu_requested

const AUDIO_SCRIPT := preload("res://scripts/core/GameAudio.gd")
const DIALOGUE_SCRIPT := preload("res://scripts/ui/DialogueBox.gd")
const THEME := preload("res://assets/ui/game_theme.tres")
const DIALOGUE_FILE := "res://data/dialogues/domingo_fuga.json"
const CUTSCENES := "res://assets/sprites/cutscenes/%s.png"
const FUGA_ART := "res://assets/sprites/environments/fuga/%s.png"
const CHARACTERS := "res://assets/sprites/characters/%s_32x48.png"
## Segundos que una línea completa espera antes de avanzar sola.
const AUTO_HOLD := 4.2
const LEGEND_HOLD := 6.0
const SHOUT_HOLD := 4.0

enum Cuadro { RADIO, REMATE, PISADERA, LEYENDA, DONE }

var audio: Node
var player = null
var data: Dictionary = {}
var panel: Cuadro = Cuadro.RADIO
var completed := false

var ui_layer: CanvasLayer
var ui: Control
var stage_root: Control
var dialogue: DialogueBox
var caption: Label
var legend: Control
var _hold := 0.0
var _legend_t := 0.0
var _busy := false
var shout: Label
var _shout_t := 0.0
var paused := false
var pause_menu: Control


func _ready() -> void:
	if FileAccess.file_exists(DIALOGUE_FILE):
		data = JSON.parse_string(FileAccess.get_file_as_string(DIALOGUE_FILE))
	if audio == null:
		audio = AUDIO_SCRIPT.new()
		add_child(audio)
	if is_instance_valid(audio) and audio.has_method("stop_music"):
		audio.stop_music(0.6)
	GameManager.ending = GameManager.Ending.B_CONTRARUTA
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 5
	add_child(ui_layer)
	ui = Control.new()
	ui.theme = THEME
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(ui)
	stage_root = Control.new()
	stage_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_root.clip_contents = true
	ui.add_child(stage_root)
	caption = UIKit.label(ui, "", Vector2(12, 8), Vector2(616, 20), 16, UIKit.GOLD_BRIGHT)
	caption.add_theme_color_override("font_outline_color", Color("10131c"))
	caption.add_theme_constant_override("outline_size", 6)
	dialogue = DIALOGUE_SCRIPT.new()
	ui.add_child(dialogue)
	dialogue.finished.connect(_on_dialogue_finished)
	dialogue.line_changed.connect(_on_line_changed)
	dialogue.letters_revealed.connect(func(): audio.play("blip"))
	_show_panel(Cuadro.RADIO)


func _tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path)
	return null


func _clear_stage() -> void:
	for c in stage_root.get_children():
		c.queue_free()


## Ilustración a pantalla completa con un leve acercamiento (Ken Burns).
func _art(path: String, zoom_to := 1.06, pan := Vector2.ZERO, seconds := 14.0) -> TextureRect:
	var tex := _tex(path)
	if tex == null:
		return null
	var art := TextureRect.new()
	art.texture = tex
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_SCALE
	art.size = Vector2(640, 360)
	art.pivot_offset = Vector2(320, 180)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.position = -pan
	stage_root.add_child(art)
	var tw := art.create_tween().set_parallel(true)
	tw.tween_property(art, "scale", Vector2(zoom_to, zoom_to), seconds).set_trans(Tween.TRANS_SINE)
	tw.tween_property(art, "position", pan, seconds).set_trans(Tween.TRANS_SINE)
	return art


func _show_panel(next: Cuadro) -> void:
	panel = next
	_hold = 0.0
	# La leyenda se monta sobre la ilustración de la pisadera.
	if next != Cuadro.LEYENDA:
		_clear_stage()
	match next:
		Cuadro.RADIO:
			caption.text = "RADIO COMUNITARIA SAN PEDRO  ·  98.5 FM  ·  06:52"
			if _art(CUTSCENES % "final_b_radio", 1.06, Vector2(-8, 0)) == null:
				_compose_radio_fallback()
			audio.play("radio_static", 0.0, -4.0)
			_fade_in()
			dialogue.start(data.get("epilogo_radio", []))
		Cuadro.REMATE:
			caption.text = "DÍAS DESPUÉS  ·  SAN PEDRO"
			_compose_remate()
			audio.play("stamp")
			_fade_in()
			dialogue.start(data.get("epilogo_remate", []))
		Cuadro.PISADERA:
			caption.text = ""
			if _art(CUTSCENES % "final_b_pisadera", 1.1, Vector2(26, 0), 16.0) == null:
				_compose_pisadera_fallback()
			_add_motes()
			audio.play("horn", 0.0, -6.0)
			_fade_in(0.8)
			_show_shout()
		Cuadro.LEYENDA:
			_legend_t = 0.0
			_show_legend()


func _fade_in(seconds := 0.5) -> void:
	var shade := UIKit.rect(stage_root, Vector2.ZERO, Vector2(640, 360), Color(0.03, 0.04, 0.06, 1.0))
	var tw := shade.create_tween()
	tw.tween_property(shade, "color:a", 0.0, seconds)
	tw.tween_callback(shade.queue_free)


## Cuadro 2 compuesto en el motor: amanecer en la ladera, vecinos con sus papeles, la
## vagoneta negra de Valdivia escapando y la portada del diario.
func _compose_remate() -> void:
	_tex_rect(_tex(FUGA_ART % "fuga_cielo"), Vector2.ZERO, Color("e7a184"), Vector2(640, 360))
	_tex_rect(_tex(FUGA_ART % "fuga_ladera"), Vector2(0, 40), Color(0, 0, 0, 0), Vector2(640, 160))
	_tex_rect(_tex(FUGA_ART % "fuga_casas"), Vector2(-180, 4), Color(0, 0, 0, 0), Vector2(1280, 176))
	_tex_rect(_tex(FUGA_ART % "fuga_calle"), Vector2(0, 176), Color("4b4650"), Vector2(640, 184))
	var people := ["cholita", "senora", "obrero", "vendedora", "estudiante", "abuelito_palomas"]
	for i in people.size():
		var tex := _tex(CHARACTERS % people[i])
		if tex == null:
			continue
		var npc := TextureRect.new()
		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		# Fila 7 = CHARLA (comentan la noticia); fila 4 = quieto de frente.
		atlas.region = Rect2((i % 2) * 32, (7 if i % 3 == 0 else 4) * 48, 32, 48)
		npc.texture = atlas
		npc.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		npc.position = Vector2(352 + i * 40 + (i % 2) * 6, 150 + (i % 2) * 4)
		npc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stage_root.add_child(npc)
		var bob := npc.create_tween().set_loops()
		bob.tween_property(npc, "position:y", npc.position.y - 2.0, 0.35 + i * 0.05)
		bob.tween_property(npc, "position:y", npc.position.y, 0.35 + i * 0.05)
	var van_tex := _tex("res://assets/sprites/vehicles/v2/vagoneta_valdivia_izq.png")
	if van_tex:
		var van := TextureRect.new()
		var atlas := AtlasTexture.new()
		atlas.atlas = van_tex
		atlas.region = Rect2(0, 0, van_tex.get_width() / 2.0, van_tex.get_height())
		van.texture = atlas
		van.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		van.position = Vector2(330, 238 - van_tex.get_height())
		van.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stage_root.add_child(van)
		var tw := van.create_tween()
		tw.tween_interval(0.9)
		tw.tween_callback(func(): audio.play("tire_screech", 0.0, -8.0))
		tw.tween_property(van, "position:x", -170.0, 2.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	# Portada del diario.
	var paper := Control.new()
	paper.position = Vector2(118, 48)
	paper.size = Vector2(300, 104)
	paper.pivot_offset = Vector2(150, 52)
	paper.rotation = -0.035
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_root.add_child(paper)
	UIKit.rect(paper, Vector2(3, 3), Vector2(300, 104), Color(0.05, 0.04, 0.06, 0.55))
	UIKit.rect(paper, Vector2.ZERO, Vector2(300, 104), Color("efe5cf"))
	UIKit.rect(paper, Vector2(8, 24), Vector2(284, 1), Color("3a3238"))
	var mast := UIKit.label(paper, "LA VOZ DE LA LADERA  ·  ESPECIAL", Vector2(8, 4), Vector2(284, 20), 16, Color("5a5058"))
	mast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var head := UIKit.label(paper, "¡CAE EL REMATE!", Vector2(8, 26), Vector2(284, 40), 32, Color("a8322a"))
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var sub := UIKit.label(paper, "Días después: las pruebas sostienen\nla denuncia de las familias.", Vector2(8, 64), Vector2(284, 38), 16, Color("2a2328"))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	paper.scale = Vector2(0.2, 0.2)
	var pop := paper.create_tween()
	pop.tween_property(paper, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _tex_rect(tex: Texture2D, at: Vector2, fallback: Color, size: Vector2) -> Control:
	if tex == null:
		if fallback.a <= 0.0:
			return null
		return UIKit.rect(stage_root, at, size, fallback)
	var r := TextureRect.new()
	r.texture = tex
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.position = at
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_root.add_child(r)
	return r


func _compose_radio_fallback() -> void:
	UIKit.rect(stage_root, Vector2.ZERO, Vector2(640, 360), Color("2a2230"))
	UIKit.rect(stage_root, Vector2(0, 170), Vector2(640, 190), Color("3b2f2a"))
	var tex := _tex(CHARACTERS % "locutor_radio")
	if tex == null:
		tex = _tex(CHARACTERS % "oficinista")
	if tex:
		var who := TextureRect.new()
		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2(0, 7 * 48, 32, 48)
		who.texture = atlas
		who.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		who.position = Vector2(256, 30)
		who.scale = Vector2(4, 4)
		stage_root.add_child(who)
	var on_air := UIKit.label(stage_root, "AL AIRE", Vector2(470, 40), Vector2(140, 30), 32, Color("e8513f"))
	on_air.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT


func _compose_pisadera_fallback() -> void:
	_tex_rect(_tex(FUGA_ART % "fuga_cielo"), Vector2.ZERO, Color("e7a184"), Vector2(640, 360))
	_tex_rect(_tex(FUGA_ART % "fuga_ladera"), Vector2(0, 120), Color(0, 0, 0, 0), Vector2(640, 160))


## Motas de luz del amanecer que cruzan delante (parallax de primer plano).
func _add_motes() -> void:
	var holder := Node2D.new()
	stage_root.add_child(holder)
	var motes := CPUParticles2D.new()
	motes.position = Vector2(660, 150)
	motes.amount = 26
	motes.lifetime = 5.0
	motes.preprocess = 5.0
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = Vector2(10, 150)
	motes.direction = Vector2(-1, 0)
	motes.spread = 6.0
	motes.gravity = Vector2.ZERO
	motes.initial_velocity_min = 90.0
	motes.initial_velocity_max = 170.0
	motes.scale_amount_min = 1.0
	motes.scale_amount_max = 2.0
	motes.color = Color(1.0, 0.92, 0.75, 0.55)
	holder.add_child(motes)


## El grito final de Samuel, grande sobre el cielo (sin tapar la ilustración).
func _show_shout() -> void:
	_shout_t = 0.0
	var lines: Array = data.get("epilogo_pisadera", [])
	var text := "¡Contra-ruta, contra-ruta, sube, sube!"
	if not lines.is_empty():
		text = str(lines[0].get("text", text))
	# Corta en dos renglones antes del primer «sube».
	var cut := text.find(", sube")
	if cut >= 0:
		text = text.substr(0, cut + 1) + "\n" + text.substr(cut + 2)
	shout = UIKit.label(stage_root, "«%s»" % text, Vector2(0, 18), Vector2(640, 80), 32, UIKit.GOLD_BRIGHT)
	shout.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shout.add_theme_color_override("font_outline_color", Color("10131c"))
	shout.add_theme_constant_override("outline_size", 8)
	shout.visible_ratio = 0.0
	var who := UIKit.label(stage_root, "SAMUEL, AL AMANECER", Vector2(0, 2), Vector2(640, 20), 16, UIKit.INK)
	who.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	who.add_theme_color_override("font_outline_color", Color("10131c"))
	who.add_theme_constant_override("outline_size", 6)
	audio.play("voice", 0.05)


func _show_legend() -> void:
	legend = Control.new()
	legend.mouse_filter = Control.MOUSE_FILTER_IGNORE
	legend.modulate.a = 0.0
	ui.add_child(legend)
	UIKit.rect(legend, Vector2(60, 248), Vector2(520, 92), Color("a58a60"))
	UIKit.rect(legend, Vector2(62, 250), Vector2(516, 88), Color(0.05, 0.06, 0.09, 0.92))
	var title := UIKit.label(legend, "LEYENDA PACEÑA", Vector2(62, 252), Vector2(516, 22), 16, UIKit.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var body := UIKit.label(legend, "De Samuel Villca no quedó registro en los archivos oficiales.\nEn las laderas dicen que todavía vocea, colgado de alguna\npisadera, cuando sale el sol sobre el Illimani.", Vector2(74, 274), Vector2(492, 60), 16, UIKit.INK)
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var tw := legend.create_tween()
	tw.tween_property(legend, "modulate:a", 1.0, 0.8)


func _process(delta: float) -> void:
	if panel == Cuadro.DONE or _busy or paused:
		return
	if panel == Cuadro.PISADERA:
		_shout_t += delta
		if is_instance_valid(shout):
			shout.visible_ratio = clampf((_shout_t - 0.6) / 1.2, 0.0, 1.0)
		if _shout_t >= SHOUT_HOLD:
			_show_panel(Cuadro.LEYENDA)
		return
	if panel == Cuadro.LEYENDA:
		_legend_t += delta
		if _legend_t >= LEGEND_HOLD:
			_finish()
		return
	if dialogue.active and dialogue.body.visible_characters >= dialogue.body.get_total_character_count():
		_hold += delta
		if _hold >= AUTO_HOLD:
			_hold = 0.0
			dialogue.advance()


func _unhandled_input(event: InputEvent) -> void:
	if (event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE)) and panel != Cuadro.DONE and not _busy:
		if is_instance_valid(ui.get_node_or_null("SettingsModal")):
			return
		get_viewport().set_input_as_handled()
		toggle_pause()
		return
	if paused:
		return
	var accept := event.is_action_pressed("interact") or event.is_action_pressed("ui_accept")
	if panel == Cuadro.PISADERA and accept and not _busy:
		get_viewport().set_input_as_handled()
		if is_instance_valid(shout) and shout.visible_ratio < 1.0:
			_shout_t = maxf(_shout_t, 1.8)
		else:
			_show_panel(Cuadro.LEYENDA)
		return
	if panel == Cuadro.LEYENDA and _legend_t > 0.6 and (event.is_action_pressed("interact") or event.is_action_pressed("ui_accept")):
		get_viewport().set_input_as_handled()
		_finish()


func toggle_pause() -> void:
	paused = not paused
	stage_root.process_mode = Node.PROCESS_MODE_DISABLED if paused else Node.PROCESS_MODE_INHERIT
	dialogue.process_mode = Node.PROCESS_MODE_DISABLED if paused else Node.PROCESS_MODE_INHERIT
	if not paused:
		var sm := ui.get_node_or_null("SettingsModal")
		if is_instance_valid(sm):
			sm.queue_free()
		if is_instance_valid(pause_menu):
			pause_menu.queue_free()
		pause_menu = null
		get_viewport().gui_release_focus()
		return
	pause_menu = Control.new()
	pause_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(pause_menu)
	UIKit.rect(pause_menu, Vector2.ZERO, Vector2(640, 360), Color(0.02, 0.03, 0.05, 0.85))
	var title := UIKit.label(pause_menu, "PAUSA", Vector2(180, 85), Vector2(280, 40), 32, UIKit.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var resume := UIKit.button(pause_menu, "Continuar", Vector2(206, 140), Vector2(228, 34), toggle_pause)
	var settings_btn: Button
	settings_btn = UIKit.button(pause_menu, "Ajustes", Vector2(206, 182), Vector2(228, 34), func():
		var modal = SettingsModal.open_modal(ui)
		modal.closed.connect(func():
			if is_instance_valid(settings_btn):
				settings_btn.grab_focus()
		)
	)
	UIKit.button(pause_menu, "Menú principal", Vector2(206, 224), Vector2(228, 34), func(): menu_requested.emit())
	resume.grab_focus()


func _on_line_changed(_index: int) -> void:
	_hold = 0.0
	audio.play("blip")


func _on_dialogue_finished() -> void:
	if _busy:
		return
	match panel:
		Cuadro.RADIO:
			_transition(Cuadro.REMATE)
		Cuadro.REMATE:
			_transition(Cuadro.PISADERA)
		Cuadro.PISADERA:
			_show_panel(Cuadro.LEYENDA)


func _transition(next: Cuadro) -> void:
	_busy = true
	var shade := UIKit.rect(ui, Vector2.ZERO, Vector2(640, 360), Color(0.03, 0.04, 0.06, 0.0))
	var tw := shade.create_tween()
	tw.tween_property(shade, "color:a", 1.0, 0.35)
	await tw.finished
	shade.queue_free()
	_busy = false
	_show_panel(next)


## Cierra el epílogo: Main muestra los créditos del Final B.
func _finish() -> void:
	if panel == Cuadro.DONE:
		return
	panel = Cuadro.DONE
	GameManager.ending = GameManager.Ending.B_CONTRARUTA
	GameManager.mark_game_cleared()
	audio.play("sleep_chime")
	var shade := UIKit.rect(ui, Vector2.ZERO, Vector2(640, 360), Color(0.03, 0.04, 0.06, 0.0))
	var tw := shade.create_tween()
	tw.tween_property(shade, "color:a", 1.0, 0.6)
	tw.tween_interval(0.3)
	await tw.finished
	completed = true
	stage_completed.emit()
