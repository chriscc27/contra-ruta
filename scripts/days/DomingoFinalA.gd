extends Node2D
## Final A. Las pruebas frenan el remate y Samuel responde por el allanamiento.

signal stage_completed
@warning_ignore("unused_signal")
signal retry_requested
signal menu_requested

const AUDIO_SCRIPT := preload("res://scripts/core/GameAudio.gd")
const DIALOGUE_SCRIPT := preload("res://scripts/ui/DialogueBox.gd")
const PANELS := [
	["final_a_1_intervencion", "final_a_intervencion", "FINAL A  ·  PONER LA CARA"],
	["final_a_2_remate_suspendido", "final_a_remate", "DÍAS DESPUÉS  ·  REMATE SUSPENDIDO"],
	["final_a_3_frente_en_alto", "final_a_despedida", "SAN PEDRO ESPERA A SAMUEL"],
]

var audio: Node
var player = null
var ui: Control
var dialogue: DialogueBox
var art: TextureRect
var caption: Label
var data: Dictionary
var panel := 0
var completed := false
var _hold := 0.0
var _pause_panel: Control


func _ready() -> void:
	data = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogues/domingo.json"))
	if audio == null:
		audio = AUDIO_SCRIPT.new()
		add_child(audio)
	if is_instance_valid(audio) and audio.has_method("stop_music"):
		audio.stop_music(0.6)
	GameManager.ending = GameManager.Ending.A_PONER_LA_CARA
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	ui = Control.new()
	ui.theme = preload("res://assets/ui/game_theme.tres")
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ui)
	art = TextureRect.new()
	art.size = Vector2(640, 360)
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(art)
	caption = UIKit.label(ui, "", Vector2(16, 8), Vector2(608, 24), 16, UIKit.GOLD_BRIGHT)
	caption.add_theme_color_override("font_outline_color", Color("10131c"))
	caption.add_theme_constant_override("outline_size", 6)
	dialogue = DIALOGUE_SCRIPT.new()
	ui.add_child(dialogue)
	dialogue.finished.connect(_next_panel)
	dialogue.line_changed.connect(func(_index): _hold = 0.0)
	dialogue.letters_revealed.connect(func(): audio.play("blip"))
	_show_panel()


func _show_panel() -> void:
	var spec: Array = PANELS[panel]
	art.texture = load("res://assets/sprites/cutscenes/%s.png" % spec[0])
	caption.text = spec[2]
	audio.play(["siren", "stamp", "sleep_chime"][panel])
	dialogue.start(data[spec[1]])


func _next_panel() -> void:
	panel += 1
	if panel < PANELS.size():
		_show_panel()
	else:
		_finish()


func _finish() -> void:
	if completed:
		return
	completed = true
	GameManager.mark_game_cleared()
	var shade := UIKit.rect(ui, Vector2.ZERO, Vector2(640, 360), Color(0.03, 0.04, 0.06, 0))
	var fade := shade.create_tween()
	fade.tween_property(shade, "color:a", 1.0, 0.6)
	await fade.finished
	stage_completed.emit()


func _process(delta: float) -> void:
	if completed or not is_instance_valid(dialogue) or not dialogue.active:
		return
	if dialogue.body.visible_characters >= dialogue.body.get_total_character_count():
		_hold += delta
		if _hold >= 4.5:
			_hold = 0.0
			dialogue.advance()


func _unhandled_input(event: InputEvent) -> void:
	if (event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE)) and not completed:
		if is_instance_valid(ui.get_node_or_null("SettingsModal")):
			return
		get_viewport().set_input_as_handled()
		if is_instance_valid(_pause_panel):
			_resume()
		else:
			_pause()


func _pause() -> void:
	set_process(false)
	dialogue.set_process(false)
	dialogue.hide()
	_pause_panel = Control.new()
	ui.add_child(_pause_panel)
	UIKit.rect(_pause_panel, Vector2.ZERO, Vector2(640, 360), Color(0.03, 0.04, 0.06, 0.92))
	UIKit.label(_pause_panel, "PAUSA", Vector2(224, 90), Vector2(224, 40), 32, UIKit.GOLD)
	UIKit.button(_pause_panel, "Continuar", Vector2(208, 145), Vector2(224, 34), _resume).grab_focus()
	var settings_btn: Button
	settings_btn = UIKit.button(_pause_panel, "Ajustes", Vector2(208, 186), Vector2(224, 34), func():
		var modal = SettingsModal.open_modal(ui)
		modal.closed.connect(func():
			if is_instance_valid(settings_btn):
				settings_btn.grab_focus()
		)
	)
	UIKit.button(_pause_panel, "Menú principal", Vector2(208, 227), Vector2(224, 34), func(): menu_requested.emit())


func _resume() -> void:
	var sm := ui.get_node_or_null("SettingsModal")
	if is_instance_valid(sm):
		sm.queue_free()
	_pause_panel.queue_free()
	_pause_panel = null
	set_process(true)
	dialogue.set_process(true)
	dialogue.visible = dialogue.active
