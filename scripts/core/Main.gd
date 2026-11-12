extends Node
## Prólogo y Acto 1. El arte nuevo sigue la misma proyección que la muestra.
const STREETS := [preload("res://scenes/levels/SanPedro.tscn"), preload("res://scenes/levels/Obelisco.tscn"), preload("res://scenes/levels/PerezVelasco.tscn")]
const ROOM := preload("res://scenes/levels/Prologo.tscn")
const DIALOGUE := preload("res://scripts/ui/DialogueBox.gd")
const STOP_NAMES := ["SAN PEDRO", "OBELISCO", "PÉREZ VELASCO"]
const INTERACTION_RANGE := 48.0
const STREET_WIDTH := 1344.0
enum Stage { TITLE, PROLOGUE, STREET, TRANSITION, CHOICE, CAUGHT, DEPARTURE }

var stage := Stage.TITLE
var world: Node2D
var player: Player
var ui: Control
var dialogue: DialogueBox
var objective: Label
var prompt: Label
var status: Label
var notes: Label
var suspicion_bar: ProgressBar
var pause_panel: ColorRect
var pause_notes: Label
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
var radio_announced := false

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
	GameManager.caught.connect(_caught)
	_show_title()

func _clear() -> void:
	paused = false
	if is_instance_valid(world):
		remove_child(world)
		world.queue_free()
	world = null
	player = null
	selected = null
	for child in ui.get_children():
		ui.remove_child(child)
		child.queue_free()
	dialogue = null
	choice_nodes.clear()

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
	for state in ["normal", "hover", "pressed", "focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("39434a") if state in ["hover", "focus"] else Color("1c242c")
		style.border_color = Color("c5a46b") if state in ["hover", "focus"] else Color("75684f")
		style.set_border_width_all(2)
		button.add_theme_stylebox_override(state, style)
	button.pressed.connect(callback)
	ui.add_child(button)
	return button

func _show_title() -> void:
	_clear()
	stage = Stage.TITLE
	_mount_street(0, true)
	_rect(Vector2.ZERO, Vector2(640, 360), Color(0.04, 0.06, 0.09, 0.72))
	_rect(Vector2(30, 36), Vector2(3, 235), Color("c7a368"))
	_label("LA PAZ, BOLIVIA  /  UN NOIR ANDINO", Vector2(48, 43), Vector2(530, 22), 16, Color("d2ba8e"))
	_label("CONTRA-RUTA", Vector2(45, 69), Vector2(570, 62), 48)
	_label("Al otro lado de la ley", Vector2(49, 135), Vector2(500, 28), 16, Color("c6bca9"))
	_label("Una botella. Una promesa. Tu apellido en juego.", Vector2(49, 178), Vector2(550, 25), 16)
	_button("Comenzar", Vector2(49, 224), Vector2(174, 36), _start_game).grab_focus()
	_button("Controles", Vector2(235, 224), Vector2(144, 36), _show_controls)
	_label("PRÓLOGO + ACTO 1 · TRES PARADAS", Vector2(49, 302), Vector2(530, 20), 16, Color("b6b2a7"))

func _show_controls() -> void:
	var existing := ui.get_node_or_null("ControlsHelp")
	if existing:
		existing.visible = not existing.visible
		return
	var help := _rect(Vector2(40, 275), Vector2(560, 72), Color("182029"))
	help.name = "ControlsHelp"
	var text := _label("WASD / flechas: mover     E / Z: hablar o subir\nX / Espacio: vocear y mantener la tapadera\nEsc / P: pausa y libreta     Diálogos: E / Z / Enter / clic", Vector2(50, 279), Vector2(545, 64), 16)
	text.reparent(help)

func _start_game() -> void:
	_clear()
	GameManager.new_game()
	stop_index = 0
	met_torrico = false
	called_route = false
	heard_tip = false
	traits.assign(["Gorra amarilla y negra", "Bolsa de yute"])
	radio_announced = false
	stage = Stage.PROLOGUE
	world = ROOM.instantiate()
	add_child(world)
	player = world.samuel
	_rect(Vector2.ZERO, Vector2(640, 35), Color(0.04, 0.06, 0.08, 0.9))
	_label("PRÓLOGO  /  EL PACTO EN SAN PEDRO", Vector2(16, 7), Vector2(600, 22), 16, Color("dfba78"))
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
	chat_exposed = stage == Stage.STREET and is_instance_valid(world.cone) and world.cone.sees(player)
	if stage == Stage.STREET:
		world.process_mode = Node.PROCESS_MODE_DISABLED
	dialogue.start(data.get(key, []) if content.is_empty() else content)

func _conversation_finished() -> void:
	chat_exposed = false
	match conversation:
		"prologo":
			_after_fiscal_talk()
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
	stage = Stage.PROLOGUE
	# 4. Aparece en San Pedro
	_travel(0)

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
	track.bg_color = Color("353c42")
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
	if stop_index == 0:
		if not met_torrico:
			objective.text = "Habla con Torrico, junto a la puerta de la 131."
		elif not called_route:
			objective.text = "X / Espacio: vocea junto al minibús para practicar."
		elif not heard_tip:
			objective.text = "Pregunta por El Choco en el puesto de api, a la izquierda."
		else:
			objective.text = "Vuelve a la puerta de la 131 para ir al Obelisco."
	elif stop_index == 1:
		objective.text = "Habla con los pasajeros. Si te ve el guardia, mantén la tapadera."
	else:
		objective.text = "Compara los cuatro hombres de gorra con los rasgos de tu libreta."
	notes.text = "EL CHOCO · %d rasgos anotados\nEsc / P · abrir libreta" % traits.size()

func _process(delta: float) -> void:
	if stage != Stage.STREET or paused:
		return
	if dialogue.active:
		if chat_exposed:
			GameManager.add_suspicion(delta * 25.0)
			suspicion_bar.value = GameManager.suspicion
		return
	stop_time = maxf(0.0, stop_time - delta)
	voice_time = maxf(0.0, voice_time - delta)
	cover_time = maxf(0.0, cover_time - delta)
	voice_cooldown = maxf(0.0, voice_cooldown - delta)
	route_bubble.visible = voice_time > 0.0
	world.tick(delta, cover_time > 0.0)
	if stage != Stage.STREET:
		return
	suspicion_bar.value = GameManager.suspicion
	status.text = "E / Z · hablar   X · vocear   Esc · libreta    %02d s   TAPADERA %s" % [int(ceil(stop_time)), ("%0.1f s" % cover_time) if cover_time > 0 else "INACTIVA"]
	var target: CharacterNPC = world.nearest()
	prompt.text = ""
	if player.position.distance_to(world.bus_door) < 42.0:
		prompt.text = "E · Subir a la 131" if _can_board() else "Completa el tutorial antes de subir."
	elif target:
		prompt.text = "E · " + ("Observar al hombre de gorra" if target.character_id.begins_with("sospechoso") else "Hablar con " + target.display_name)
	elif player.position.x >= STREET_WIDTH - 70.0:
		var dest := "Plaza San Francisco / Pérez Velasco" if stop_index == 0 else ("Pérez Velasco" if stop_index == 1 else "")
		if not dest.is_empty():
			prompt.text = "→ Continúa a la derecha hacia " + dest
	elif player.position.x <= 70.0 and stop_index > 0:
		prompt.text = "← Continúa a la izquierda hacia Plaza San Pedro"
	ui.get_node("PromptBackground").visible = not prompt.text.is_empty()
	
	# Transición al caminar hacia los extremos del escenario
	if player.position.x >= STREET_WIDTH - 20.0:
		if stop_index == 0:
			_travel_walk(2, true, player.position.y)
		elif stop_index == 1:
			_travel_walk(2, true, player.position.y)
		return
	elif player.position.x <= 20.0 and stop_index > 0:
		_travel_walk(0, false, player.position.y)
		return
	
	if GameManager.clues.has(&"radio_131") and not radio_announced:
		radio_announced = true
		_start_conversation("radio")
	if stop_time <= 10.0 and not warned:
		warned = true
		route_bubble.text = "¡Ya, ya, vamos! — Torrico"
		voice_time = 2.4
	if stop_time <= 0.0:
		if stop_index < 2:
			_travel(stop_index + 1)
		else:
			_caught("La 131 no puede esperar. Vuelve a buscar al mensajero.")

func _can_board() -> bool:
	return stop_index == 1 or (stop_index == 0 and met_torrico and called_route and heard_tip)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and stage in [Stage.PROLOGUE, Stage.STREET]:
		_toggle_pause()
		get_viewport().set_input_as_handled()
		return
	if stage != Stage.STREET or paused or dialogue.active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_1 and stop_index != 0:
			_travel_walk(0, true, player.position.y)
			get_viewport().set_input_as_handled()
			return
		elif event.keycode == KEY_2 and stop_index != 1:
			_travel_walk(1, true, player.position.y)
			get_viewport().set_input_as_handled()
			return
		elif event.keycode == KEY_3 and stop_index != 2:
			_travel_walk(2, true, player.position.y)
			get_viewport().set_input_as_handled()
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
	var correct := selected.cup and selected.gold_tooth
	var rejected := selected
	_close_choice()
	if correct:
		_meet_choco()
	else:
		wrong_guesses += 1
		rejected.hide()
		rejected.collision_layer = 0
		GameManager.add_suspicion(40.0)
		audio.play("whistle")
		if wrong_guesses >= 3:
			_caught("Tres acusaciones equivocadas llamaron la atención de la parada.")
		if stage == Stage.STREET:
			_start_conversation("equivocado")

func _meet_choco() -> void:
	# Corte de escena: el mensajero se acerca a la pisadera antes de entregar la botella.
	stage = Stage.TRANSITION
	world.process_mode = Node.PROCESS_MODE_DISABLED
	player.can_move = false
	var fade := _rect(Vector2.ZERO, Vector2(640, 360), Color(0.03, 0.04, 0.06, 0))
	var tween := create_tween()
	tween.tween_property(fade, "color:a", 1.0, 0.35)
	await tween.finished
	player.position = world.bus_door + Vector2(-22, 0)
	player.face(Vector2.RIGHT)
	world.bus.position = Vector2(352, 336)
	selected.position = world.bus_door + Vector2(28, 0)
	var bottle := Sprite2D.new()
	bottle.texture = load("res://assets/sprites/props/botella_caiman.png")
	bottle.position = world.bus_door + Vector2(1, -14)
	world.get_node("Mundo").add_child(bottle)
	tween = create_tween()
	tween.tween_property(fade, "color:a", 0.0, 0.35)
	await tween.finished
	fade.queue_free()
	stage = Stage.STREET
	_start_conversation("choco")

func _build_pause() -> void:
	pause_panel = _rect(Vector2.ZERO, Vector2(640, 360), Color(0.03, 0.04, 0.06, 0.95))
	pause_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var title := _label("LIBRETA DE VILLCA", Vector2(50, 28), Vector2(540, 40), 32, Color("dfba78"))
	title.reparent(pause_panel)
	pause_notes = _label("", Vector2(52, 84), Vector2(540, 166), 16)
	pause_notes.reparent(pause_panel)
	_button("Continuar", Vector2(50, 286), Vector2(170, 38), _toggle_pause).reparent(pause_panel)
	_button("Menú", Vector2(232, 286), Vector2(120, 38), _show_title).reparent(pause_panel)
	_button("Sonido: activar / silenciar", Vector2(364, 286), Vector2(226, 38), _toggle_sound).reparent(pause_panel)
	pause_panel.hide()

func _toggle_sound() -> void:
	audio.enabled = not audio.enabled

func _toggle_pause() -> void:
	paused = not paused
	pause_panel.visible = paused
	dialogue.visible = dialogue.active and not paused
	dialogue.set_process(not paused)
	world.process_mode = Node.PROCESS_MODE_DISABLED if paused or (stage == Stage.STREET and dialogue.active) else Node.PROCESS_MODE_INHERIT
	if is_instance_valid(player):
		player.can_move = not paused and not dialogue.active and stage == Stage.STREET
	pause_notes.text = "EL CHOCO\n"
	for clue_text in traits:
		pause_notes.text += "  • " + clue_text + "\n"
	if GameManager.clues.has(&"radio_131"):
		pause_notes.text += "\nRADIO · Valdivia ordenó que no paren a la 131."
	if paused:
		pause_panel.get_child(2).grab_focus()
	else:
		get_viewport().gui_release_focus()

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

func _travel_walk(target_index: int, enter_from_left: bool, y_pos: float = 380.0) -> void:
	if stage == Stage.TRANSITION:
		return
	stage = Stage.TRANSITION
	world.process_mode = Node.PROCESS_MODE_DISABLED
	player.can_move = false
	player.velocity = Vector2.ZERO
	var fade := _rect(Vector2.ZERO, Vector2(640, 360), Color(0.03, 0.04, 0.06, 0.0))
	var tween := create_tween()
	tween.tween_property(fade, "color:a", 1.0, 0.3)
	await tween.finished
	_enter_street(target_index)
	stage = Stage.TRANSITION
	player.can_move = false
	player.position = Vector2(40.0 if enter_from_left else STREET_WIDTH - 45.0, clampf(y_pos, 224.0, 520.0))
	var cam: Camera2D = player.get_node_or_null("Camera2D")
	if cam:
		cam.reset_smoothing()
	fade = _rect(Vector2.ZERO, Vector2(640, 360), Color(0.03, 0.04, 0.06, 1.0))
	var dest_name: String = STOP_NAMES[target_index]
	if target_index == 2:
		dest_name = "PÉREZ VELASCO · SAN FRANCISCO"
	var caption := _label(dest_name, Vector2(60, 164), Vector2(520, 35), 28, Color("dfba78"))
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	await get_tree().create_timer(0.4).timeout
	caption.queue_free()
	tween = create_tween()
	tween.tween_property(fade, "color:a", 0.0, 0.3)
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
	_label("TAPADERA DESCUBIERTA", Vector2(62, 85), Vector2(550, 45), 32, Color("d7a582"))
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
	# Icono 16×32 mostrado al doble entero; conserva el píxel nearest.
	bottle.scale = Vector2(2, 2)
	ui.add_child(bottle)
	_label("ACTO 1 COMPLETADO  /  LA BOTELLA", Vector2(66, 57), Vector2(550, 24), 16, Color("dfba78"))
	_label("El sello de\nlas jardineras", Vector2(63, 94), Vector2(550, 105), 32)
	_label("«Busca a doña Julia en El Prado.»\nLa botella ya está contigo. ¿Contrabando… o algo más?", Vector2(66, 211), Vector2(540, 55), 16)
	_label("El Acto 2 todavía está en desarrollo.", Vector2(66, 270), Vector2(540, 20), 16, Color("bcb7a8"))
	_button("Volver al inicio", Vector2(66, 306), Vector2(210, 36), _show_title).grab_focus()

