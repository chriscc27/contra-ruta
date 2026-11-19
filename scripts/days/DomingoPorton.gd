extends Node2D
## Clímax del portón. El jugador decide cómo responder con el botín completo.

signal stage_completed
@warning_ignore("unused_signal")
signal retry_requested
signal menu_requested

const AUDIO_SCRIPT := preload("res://scripts/core/GameAudio.gd")
const DIALOGUE_SCRIPT := preload("res://scripts/ui/DialogueBox.gd")
const DIALOGUE_FILE := "res://data/dialogues/domingo.json"

var audio: Node
var player = null
var ui: Control
var dialogue: DialogueBox
var data: Dictionary
var actors: Node2D
var samuel: Sprite2D
var gate: Sprite2D
var choice_menu: ChoiceMenu
var completed := false
var selected_ending := -1
var _phase := "porton"
var _siren_time := 0.0
var _flash: ColorRect
var _pause_panel: Control


func _ready() -> void:
	data = JSON.parse_string(FileAccess.get_file_as_string(DIALOGUE_FILE))
	if audio == null:
		audio = AUDIO_SCRIPT.new()
		add_child(audio)
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	ui = Control.new()
	ui.theme = preload("res://assets/ui/game_theme.tres")
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ui)
	_build_porton()
	if GameManager.trailer_mode:
		layer.hide()
		return
	if is_instance_valid(audio) and audio.has_method("play_music"):
		audio.play_music("res://assets/audio/music/Sombras en Linares.mp3")
	UIKit.label(ui, "DOMINGO  ·  PURA PURA  ·  06:00", Vector2(16, 8), Vector2(608, 24), 16, UIKit.GOLD)
	dialogue = DIALOGUE_SCRIPT.new()
	ui.add_child(dialogue)
	dialogue.finished.connect(_on_dialogue_finished)
	dialogue.letters_revealed.connect(func(): audio.play("blip"))
	if not has_full_loot():
		_phase = "missing"
		dialogue.start(data["botin_incompleto"])
		return
	GameManager.ending = GameManager.Ending.NONE
	audio.play("siren", 0.3)
	dialogue.start(data["porton"])


func has_full_loot() -> bool:
	return GameManager.has_item("has_fraud_folder") and GameManager.has_item("has_deeds_box")


func _build_porton() -> void:
	var sky := Sprite2D.new()
	sky.texture = load("res://assets/sprites/props/purapura/fondo_amanecer_illimani.png")
	sky.centered = false
	add_child(sky)
	var ground := Polygon2D.new()
	ground.polygon = PackedVector2Array([Vector2(0, 170), Vector2(640, 170), Vector2(640, 360), Vector2(0, 360)])
	ground.color = Color("77747a")
	add_child(ground)
	actors = Node2D.new()
	actors.y_sort_enabled = true
	add_child(actors)
	for x in [32, 96, 160, 224, 416, 480, 544, 608]:
		_prop("res://assets/sprites/props/purapura/cerca_malla.png", Vector2(x, 198))
	gate = _prop("res://assets/sprites/props/purapura/porton_reja.png", Vector2(320, 198))
	_vehicle("vagoneta_valdivia", Vector2(174, 225))
	_vehicle("minibus_131", Vector2(530, 242))
	_vehicle("patrulla_policia_izq", Vector2(634, 214))
	_character("policia_patrulla", Vector2(600, 235))
	_character("valdivia", Vector2(252, 234))
	_character("escolta", Vector2(220, 239))
	_character("escolta", Vector2(389, 239))
	_character("torrico", Vector2(459, 245))
	for i in 6:
		_character(["vendedora", "cholita", "obrero", "senora", "estudiante", "abuelito_palomas"][i], Vector2(36 + i * 31, 265 + (i % 2) * 7))
	samuel = _character("samuel_noche", Vector2(320, 218))
	if is_instance_valid(ui):
		_flash = UIKit.rect(ui, Vector2.ZERO, Vector2(640, 360), Color(0.3, 0.4, 0.8, 0.0))


func _prop(path: String, at: Vector2) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load(path)
	sprite.position = at
	sprite.offset.y = -sprite.texture.get_height() / 2.0
	actors.add_child(sprite)
	return sprite


func _character(sheet: String, at: Vector2) -> Sprite2D:
	var sprite := _prop("res://assets/sprites/characters/%s_32x48.png" % sheet, at)
	sprite.hframes = 4
	sprite.vframes = 8
	sprite.frame = 16
	sprite.offset.y = -24
	return sprite


func _vehicle(kind: String, at: Vector2) -> Sprite2D:
	var sprite := _prop("res://assets/sprites/vehicles/v2/%s.png" % kind, at)
	sprite.hframes = 2
	return sprite


func _on_dialogue_finished() -> void:
	match _phase:
		"missing":
			UIKit.button(ui, "Volver al menú", Vector2(208, 274), Vector2(224, 38), func(): menu_requested.emit()).grab_focus()
		"porton":
			_phase = "choice"
			choice_menu = ChoiceMenu.open(ui, "El barrio espera. ¿Qué decide Samuel?", [
				"A · Entregar las pruebas y dar la cara",
				"B · Subir a la 131 y huir",
			] as Array[String])
			choice_menu.chosen.connect(select_ending)
		"entrega", "fuga":
			_finish_choice()


func select_ending(index: int) -> void:
	if _phase != "choice" or not has_full_loot() or index < 0 or index > 1:
		return
	selected_ending = index
	if is_instance_valid(choice_menu):
		choice_menu.hide()
	GameManager.ending = GameManager.Ending.A_PONER_LA_CARA if index == 0 else GameManager.Ending.B_CONTRARUTA
	_phase = "entrega" if index == 0 else "fuga"
	dialogue.start(data[_phase])


func _finish_choice() -> void:
	_phase = "departing"
	if selected_ending == 1:
		audio.play("cut")
		audio.play("spark", 0.2)
		_flash.color = Color(1.0, 0.85, 0.5, 0.85)
		var spark := create_tween()
		spark.tween_property(_flash, "color:a", 0.0, 0.35)
		gate.modulate = Color("6b7180")
		var jump := create_tween()
		jump.tween_property(samuel, "position", Vector2(375, 158), 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		jump.tween_property(samuel, "position", Vector2(480, 224), 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await jump.finished
		audio.play("engine")
	else:
		audio.play("siren")
		var walk := create_tween()
		walk.tween_property(samuel, "position", Vector2(314, 242), 0.65)
		await walk.finished
	var shade := UIKit.rect(ui, Vector2.ZERO, Vector2(640, 360), Color(0.03, 0.04, 0.06, 0))
	if is_instance_valid(audio) and audio.has_method("stop_music"):
		audio.stop_music(0.8)
	var fade := shade.create_tween()
	fade.tween_property(shade, "color:a", 1.0, 0.4)
	await fade.finished
	completed = true
	stage_completed.emit()


func _process(delta: float) -> void:
	_siren_time += delta
	if _phase != "departing" and is_instance_valid(_flash):
		_flash.color = Color(0.5, 0.16, 0.22, 0.035) if int(_siren_time * 3) % 2 == 0 else Color(0.16, 0.25, 0.6, 0.035)


func _unhandled_input(event: InputEvent) -> void:
	if (event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE)) and not completed and _phase != "departing":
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
	if is_instance_valid(choice_menu):
		choice_menu.hide()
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
	if is_instance_valid(choice_menu) and _phase == "choice":
		choice_menu.show()
		choice_menu._buttons[0].grab_focus()
