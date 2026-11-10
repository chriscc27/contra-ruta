extends Node2D
## Prólogo cinematográfico: despertar en primera persona, llamada a la puerta,
## transición a tercera persona, caminata de Samuel y entrada animada del Fiscal Valdivia.

var samuel: Player
var valdivia: CharacterNPC
var badge: Node2D

var pov_layer: CanvasLayer
var pov_sprite: Sprite2D
var eyelid_overlay: Node2D
var eyelid_open := 0.0

var in_pov := true
var valdivia_entered := false

func _ready() -> void:
	# 1. Habitación ortográfica en tercera persona (fondo y actores)
	var background := Sprite2D.new()
	background.texture = load("res://assets/sprites/cutscenes/cuarto_samuel_ortografico.png")
	background.centered = false
	add_child(background)
	
	var actors := Node2D.new()
	actors.y_sort_enabled = true
	add_child(actors)
	
	# Samuel inicia en el borde de la cama sobre el piso en escala proporcionada (2.4x)
	samuel = load("res://scenes/entities/Player.tscn").instantiate()
	samuel.position = Vector2(175, 230)
	samuel.scale = Vector2(2.4, 2.4)
	samuel.can_move = false
	actors.add_child(samuel)
	samuel.face(Vector2.RIGHT)
	
	# Fiscal Valdivia con sprite sheet animado de estilo idéntico a Samuel
	valdivia = load("res://scripts/entities/CharacterNPC.gd").new()
	valdivia.texture_path = "res://assets/sprites/characters/valdivia_32x48.png"
	valdivia.position = Vector2(530, 230)
	valdivia.scale = Vector2(2.4, 2.4)
	valdivia.display_name = "Fiscal Valdivia"
	actors.add_child(valdivia)
	valdivia.set_facing(CharacterNPC.Facing.SIDE, true) # Mirando a la izquierda (hacia Samuel)
	valdivia.hide()
	
	# Placa enmarcada sobre el escritorio
	badge = Node2D.new()
	badge.position = Vector2(393, 115)
	badge.draw.connect(_draw_badge)
	add_child(badge)
	badge.hide()
	
	# 2. Capa en primera persona (POV del despertar)
	_setup_pov()
	
	# Comienza la animación de apertura de ojos grogui al sonar la alarma
	start_waking_sequence()

func _setup_pov() -> void:
	pov_layer = CanvasLayer.new()
	pov_layer.layer = 5 # Por encima del fondo, por debajo de la UI de diálogos (layer 10)
	add_child(pov_layer)
	
	pov_sprite = Sprite2D.new()
	pov_sprite.texture = load("res://assets/sprites/cutscenes/cuarto_samuel_pov.png")
	pov_sprite.centered = false
	pov_layer.add_child(pov_sprite)
	
	eyelid_overlay = Node2D.new()
	eyelid_overlay.draw.connect(_draw_eyelids)
	pov_layer.add_child(eyelid_overlay)

func _draw_eyelids() -> void:
	if eyelid_open >= 1.0:
		return
	if eyelid_open <= 0.0:
		eyelid_overlay.draw_rect(Rect2(0, 0, 640, 360), Color.BLACK)
		return
	
	# Párpados abriéndose con arco elíptico en el centro
	var slit_h := 180.0 * eyelid_open
	var top_h := 180.0 - slit_h
	var bot_y := 180.0 + slit_h
	
	# Párpado superior
	eyelid_overlay.draw_rect(Rect2(0, 0, 640, top_h), Color.BLACK)
	# Párpado inferior
	eyelid_overlay.draw_rect(Rect2(0, bot_y, 640, 360 - bot_y), Color.BLACK)
	
	# Sombras curvas de los párpados
	eyelid_overlay.draw_rect(Rect2(0, top_h, 640, minf(16.0, slit_h * 0.3)), Color(0, 0, 0, 0.55))
	eyelid_overlay.draw_rect(Rect2(0, bot_y - minf(16.0, slit_h * 0.3), 640, minf(16.0, slit_h * 0.3)), Color(0, 0, 0, 0.55))

func set_eyelid_open(val: float) -> void:
	eyelid_open = clampf(val, 0.0, 1.0)
	if is_instance_valid(eyelid_overlay):
		eyelid_overlay.queue_redraw()

func start_waking_sequence() -> void:
	eyelid_open = 0.0
	if is_instance_valid(eyelid_overlay):
		eyelid_overlay.queue_redraw()
	
	# Parpadeo grogui realista: abre una rendija, parpadea y abre los ojos completamente
	var tween := create_tween()
	tween.tween_interval(0.6)
	tween.tween_method(set_eyelid_open, 0.0, 0.45, 1.2).set_trans(Tween.TRANS_SINE)
	tween.tween_method(set_eyelid_open, 0.45, 0.2, 0.3).set_trans(Tween.TRANS_SINE)
	tween.tween_method(set_eyelid_open, 0.2, 0.85, 0.9).set_trans(Tween.TRANS_SINE)
	tween.tween_method(set_eyelid_open, 0.85, 0.65, 0.25).set_trans(Tween.TRANS_SINE)
	tween.tween_method(set_eyelid_open, 0.65, 1.0, 0.8).set_trans(Tween.TRANS_SINE)

func transition_to_room_and_enter_valdivia() -> void:
	if not in_pov:
		if not valdivia_entered:
			enter_valdivia()
		return
	in_pov = false
	
	# Desvanecer la vista POV hacia la vista del cuarto ortográfico
	if is_instance_valid(pov_layer):
		var fade := create_tween()
		fade.tween_property(pov_layer, "offset:y", -30.0, 0.5).set_trans(Tween.TRANS_QUAD)
		var sprite_fade := create_tween()
		sprite_fade.tween_property(pov_sprite, "modulate:a", 0.0, 0.5)
		await sprite_fade.finished
		pov_layer.queue_free()
	
	# Samuel camina desde el borde de la cama hasta el centro de la habitación
	samuel.position = Vector2(175, 230)
	samuel.face(Vector2.RIGHT)
	samuel.scripted_moving = true
	var walk_tween := create_tween()
	walk_tween.tween_property(samuel, "position:x", 240.0, 1.0).set_trans(Tween.TRANS_LINEAR)
	await walk_tween.finished
	samuel.scripted_moving = false
	samuel.face(Vector2.RIGHT)
	
	# Espera un breve segundo dramático y entra el Fiscal
	await get_tree().create_timer(0.2).timeout
	enter_valdivia()

func enter_valdivia() -> void:
	if valdivia_entered:
		return
	valdivia_entered = true
	
	# Por si se llama directamente (p. ej. en pruebas de humo)
	if in_pov and is_instance_valid(pov_layer):
		in_pov = false
		pov_layer.queue_free()
		samuel.position = Vector2(240, 230)
		samuel.scripted_moving = false
		samuel.face(Vector2.RIGHT)
	
	valdivia.position = Vector2(530, 230)
	valdivia.set_facing(CharacterNPC.Facing.SIDE, true)
	valdivia.set_moving(true)
	valdivia.show()
	
	var tween := create_tween()
	tween.tween_property(valdivia, "position:x", 445.0, 1.4).set_trans(Tween.TRANS_LINEAR)
	await tween.finished
	valdivia.set_moving(false)
	valdivia.set_facing(CharacterNPC.Facing.SIDE, true)

func dismiss_valdivia() -> void:
	if is_instance_valid(valdivia):
		valdivia.hide()

func samuel_exit() -> void:
	if not is_instance_valid(samuel):
		return
	samuel.face(Vector2.RIGHT)
	samuel.scripted_moving = true
	var walk_tween := create_tween()
	walk_tween.tween_property(samuel, "position:x", 540.0, 1.6).set_trans(Tween.TRANS_LINEAR)
	await walk_tween.finished
	samuel.scripted_moving = false
	samuel.hide()

func reveal_badge() -> void:
	badge.show()
	badge.queue_redraw()

func _draw_badge() -> void:
	badge.draw_rect(Rect2(-10, -14, 23, 30), Color("49372c"))
	badge.draw_rect(Rect2(-8, -12, 19, 26), Color("233039"))
	badge.draw_colored_polygon(PackedVector2Array([Vector2(-5,-5), Vector2(7,-5), Vector2(7,3), Vector2(1,9), Vector2(-5,3)]), Color("c9a560"))
