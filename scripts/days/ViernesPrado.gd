class_name ViernesPrado
extends "res://scripts/days/JuevesPrado.gd"
## VIERNES · Tarde en El Prado (Av. 16 de Julio) — "La Foto en el Mostrador".
##
## Acto 1 del Día 5:
## - Inicio progresivo en la acera exterior de El Prado (16:45) con monólogo de situación.
## - Entrada a la Confitería de Doña Julia (Cerrada al público para la operación).
## - Fase 1: Briefing con Julia y observación de la vagoneta y el escolta armado afuera.
## - Fase 2: Distracción en la esquina: provocar la caída de cajas en la rampa para apartar al escolta.
## - Fase 3: Preparación del pedido y llegada del Contador Méndez a las 17:00.
## - Fase 4: Entrega, tropiezo fingido, manchón en la manga, saco en el mostrador y Méndez al baño.
## - Fase 5: Minijuego cenital de fotografía a escala sobre la plantilla de El Choco con botón de pánico.
## - Fase 6: Salida limpia de Méndez y despacho hacia la Calle Linares (Mercado de las Brujas).

enum ViernesPhase {
	LLEGADA_PRADO,       # Caminando por la acera de El Prado hacia la confitería
	BRIEFING,            # Dentro de la confitería: Julia explica el plan y el escolta
	DISTRACCION,         # Afuera: empujar las cajas para apartar al escolta
	PREPARAR_PEDIDO,     # Dentro: preparar café y diario antes de que entre Méndez
	SERVIR_CAFE,         # Méndez en el mostrador esperando su pedido
	BANO_FOTO,           # Méndez en el baño: fotografiar la llave sobre el saco
	DESPACHO_LINARES,    # Méndez se fue: Doña Julia despacha a Samuel hacia Linares
	CLOSE                # Transición a Calle Linares
}

const KEY_PHOTO_MINIGAME_SCRIPT := preload("res://scripts/ui/KeyPhotoMinigame.gd")

var v_phase: ViernesPhase = ViernesPhase.LLEGADA_PRADO
var vagoneta_valdivia_prop: Node2D
var escolta_viernes: StreetNPC
var cajas_distraccion: Node2D
var saco_mendez_prop: Node2D
var exit_linares_point: Node2D
var distraction_timer := 0.0
var active_photo_mg: Node = null
var cartel_cerrado: Label


func _init() -> void:
	world_width = 3200
	world_height = 960
	stage_title = "VIERNES  ·  EL PRADO (AV. 16 DE JULIO)  ·  16:45"
	dialogue_file = "res://data/dialogues/viernes_prado.json"


func build_level() -> void:
	super.build_level()

	# Viernes inicia en la acera norte exterior (X=140), NO dentro de la confitería
	if is_instance_valid(player):
		player.position = Vector2(140, PRADO_NORTH_WALK_Y)
		player.face(Vector2.RIGHT)
		player.visible = true
		player.modulate = Color.WHITE
		camera.position = Vector2(0, -10)
		camera.reset_smoothing()

	# Asegurar que la bandeja empiece oculta en la calle
	if is_instance_valid(tray_hud):
		tray_hud.visible = false

	# 1. Vagoneta Valdivia estacionada en la rampa exterior (acera norte, X = 1690, Y = 224)
	var vag_tex: Texture2D = load("res://assets/sprites/vehicles/v2/vagoneta_valdivia.png")
	if vag_tex == null:
		vag_tex = load("res://assets/sprites/vehicles/vagoneta_valdivia.png")
	if vag_tex:
		var vag_prop := Prop.new()
		vag_prop.texture = vag_tex
		vag_prop.position = Vector2(1690, 224)
		vag_prop.solid = true
		vag_prop.collision_size = Vector2(72, 22)
		vag_prop.name = "VagonetaValdiviaParada"
		world.add_child(vag_prop)
		vagoneta_valdivia_prop = vag_prop

	# 2. Escolta armado de Valdivia custodiando junto a la vagoneta
	escolta_viernes = add_street_npc("escolta_vie", "Escolta de Valdivia", "escolta", Vector2(1730, 224))
	escolta_viernes.set_facing(CharacterNPC.Facing.DOWN)
	register(escolta_viernes, "Hablar con Escolta de Valdivia", func():
		if distraction_timer > 0.0:
			hud.toast("El escolta está ocupado apartando cajas y maldiciendo.", UIKit.MUTED)
		else:
			say("vie_escolta_alerta")
	, func(): return not is_inside_shop, 50.0)

	# 3. Cajas de archivo y bultos en la rampa (interacción táctica de distracción)
	cajas_distraccion = add_city_prop("cajas_archivo", Vector2(1630, 228), Vector2(30, 16))
	cajas_distraccion.name = "CajasRampaValdivia"
	register(cajas_distraccion, func():
		return "Provocar derrumbe de cajas (Distracción) [E]" if v_phase == ViernesPhase.DISTRACCION or v_phase == ViernesPhase.BRIEFING else "Cajas de archivo derramadas"
	, _trigger_distraction, func(): return (v_phase == ViernesPhase.DISTRACCION or v_phase == ViernesPhase.BRIEFING) and not is_inside_shop, 48.0)

	# 4. Saco del Contador sobre el mostrador (visible sólo durante Fase BANO_FOTO)
	saco_mendez_prop = Node2D.new()
	saco_mendez_prop.name = "SacoContadorMostrador"
	saco_mendez_prop.position = Vector2(1880, -188)
	var saco_spr := Sprite2D.new()
	saco_spr.texture = load("res://assets/sprites/items/llavero_dorado.png")
	saco_spr.scale = Vector2(0.85, 0.85)
	saco_mendez_prop.add_child(saco_spr)
	saco_mendez_prop.visible = false
	world.add_child(saco_mendez_prop)
	register(saco_mendez_prop, func():
		return "Fotografiar Llave Maestra sobre plantilla milimetrada [E]" if v_phase == ViernesPhase.BANO_FOTO else ""
	, _open_photo_minigame, func(): return is_inside_shop and v_phase == ViernesPhase.BANO_FOTO, 50.0)

	# 5. Punto de salida de El Prado hacia la Calle Linares
	exit_linares_point = Node2D.new()
	exit_linares_point.name = "SalidaHaciaLinares"
	exit_linares_point.position = Vector2(140, PRADO_NORTH_WALK_Y)
	world.add_child(exit_linares_point)
	register(exit_linares_point, func():
		return "Ir a Calle Linares · Mercado de las Brujas (20:30) [E]" if v_phase == ViernesPhase.DESPACHO_LINARES else ""
	, _exit_to_calle_linares, func(): return v_phase == ViernesPhase.DESPACHO_LINARES and not is_inside_shop, 60.0)

	_update_objective()


## Sobrescribe la construcción del interior de la tienda para eliminar COMPLETAMENTE
## el mostrador de clientes de Jueves y evitar cualquier contaminación de turnos.
func _build_shop_interior() -> void:
	shop_room = Node2D.new()
	shop_room.name = "TiendaJulia"
	shop_room.z_index = -10
	shop_room.z_as_relative = false
	add_child(shop_room)

	var tex: Texture2D = load("res://assets/sprites/environments/tienda_julia_interior.png")
	if tex:
		var spr := Sprite2D.new()
		spr.name = "FondoInterior"
		spr.texture = tex
		spr.centered = false
		spr.position = SHOP_ORIGIN
		shop_room.add_child(spr)

	var walls := StaticBody2D.new()
	walls.name = "ParedesInterior"
	world.add_child(walls)
	_add_wall_shape(walls, Vector2(1840, -348), Vector2(480, 104))
	_add_wall_shape(walls, Vector2(1606, -256), Vector2(16, 288))
	_add_wall_shape(walls, Vector2(2074, -256), Vector2(16, 288))
	_add_wall_shape(walls, Vector2(1612, -108), Vector2(24, 24))
	_add_wall_shape(walls, Vector2(1870, -108), Vector2(410, 24))

	var door_in := Node2D.new()
	door_in.name = "PuertaTiendaInterior"
	door_in.position = SHOP_DOOR_INSIDE
	world.add_child(door_in)
	register(door_in, "Salir a El Prado", exit_shop, func(): return is_inside_shop, 44.0)

	# Cartel de CERRADO POR HOY en la confitería
	cartel_cerrado = Label.new()
	cartel_cerrado.text = "CERRADO POR HOY\n(Operación privada)"
	cartel_cerrado.position = Vector2(1630, -165)
	cartel_cerrado.size = Vector2(120, 30)
	var pixel_font := load("res://assets/fonts/m5x7/m5x7.ttf") as Font
	if pixel_font:
		cartel_cerrado.add_theme_font_override("font", pixel_font)
		cartel_cerrado.add_theme_font_size_override("font_size", 12)
	cartel_cerrado.add_theme_color_override("font_color", Color(0.9, 0.7, 0.3))
	world.add_child(cartel_cerrado)

	# Mostrador principal (sin acción de abrir turno de Jueves)
	var mostrador := add_city_prop("tienda_mostrador", Vector2(1890, -180), Vector2(240, 16))
	mostrador.name = "MostradorMadera"
	# NO REGISTRAMOS "Abrir turno en el mostrador" aquí: es Viernes!

	# Estaciones de preparación para el café de Méndez
	var vitrina := add_city_prop("tienda_vitrina", Vector2(1810, -276), Vector2(50, 16))
	vitrina.name = "EstacionEmpanadas"
	register(vitrina, "Vitrina de Empanadas (Cerrada por hoy)", func():
		hud.toast("Hoy no atendemos clientes comunes. El foco es el café de Méndez.", UIKit.MUTED)
	, func(): return is_inside_shop, 42.0)

	var cafetera := add_city_prop("tienda_cafetera", Vector2(1880, -276), Vector2(36, 16))
	cafetera.name = "EstacionCafetera"
	register(cafetera, "Servir Café Negro caliente en la cafetera", _open_coffee_minigame, func(): return is_inside_shop, 42.0)

	var diarios := add_city_prop("tienda_diarios", Vector2(1950, -276), Vector2(30, 16))
	diarios.name = "EstacionDiarios"
	register(diarios, "Tomar ejemplar de El Diario", _pick_up_paper, func(): return is_inside_shop, 42.0)

	# Asientos decorativos y funcionales
	var stool_xs := [1784.0, 1836.0, 1888.0, 1940.0]
	for i in range(stool_xs.size()):
		var sx: float = stool_xs[i]
		var stool := add_city_prop("tienda_banqueta", Vector2(sx, -172), Vector2(10, 6))
		stool.name = "Banqueta%d" % (i + 1)
		register(stool, "Sentarse en la banqueta del mostrador", _sit_on_stool.bind(stool), func(): return not player.sitting and is_inside_shop, 26.0)

	var table_positions := [
		Vector2(1670, -220),
		Vector2(1730, -175),
		Vector2(1720, -130)
	]
	for i in range(table_positions.size()):
		var t_pos: Vector2 = table_positions[i]
		var mesa := add_city_prop("tienda_mesa", t_pos, Vector2(28, 14))
		mesa.name = "MesaCafe%d" % (i + 1)
		register(mesa, "Sentarse a la mesa de café", _sit_at_table_center.bind(mesa), func(): return not player.sitting and is_inside_shop, 32.0)

	# Doña Julia (con diálogo exclusivo de Viernes)
	julia = add_street_npc("julia", "Doña Julia", "julia", Vector2(2025, -254))
	julia.set_facing(CharacterNPC.Facing.DOWN)
	register(julia, func(): return _get_julia_prompt(), _talk_julia, func(): return is_inside_shop, 50.0)


## Anula por completo el inicio de turnos de Jueves
func _start_shift() -> void:
	return


## Anula por completo el spawn de clientes aleatorios de Jueves
func _spawn_shop_customer(_idx: int) -> void:
	return


func _update_objective() -> void:
	match v_phase:
		ViernesPhase.LLEGADA_PRADO:
			set_objective("Camina por la acera norte y entra a la Confitería de Doña Julia")
		ViernesPhase.BRIEFING:
			set_objective("Habla con Doña Julia en la confitería sobre el operativo [E]")
		ViernesPhase.DISTRACCION:
			set_objective("Sal a la rampa de Valdivia y empuja las cajas de archivo [E] para distraer al escolta")
		ViernesPhase.PREPARAR_PEDIDO:
			set_objective("Entra a la confitería, prepara Café Negro [E] y recoge El Diario [E]")
		ViernesPhase.SERVIR_CAFE:
			set_objective("Sírvele el café y el diario al Lic. Méndez en el mostrador [E]")
		ViernesPhase.BANO_FOTO:
			set_objective("¡Méndez en el baño! Fotografía la llave maestra sobre el saco en el mostrador [E]")
		ViernesPhase.DESPACHO_LINARES:
			set_objective("Sal a El Prado y toma el transporte hacia Calle Linares (Mercado de las Brujas)")
		ViernesPhase.CLOSE:
			set_objective("En camino a Calle Linares...")


func enter_shop() -> void:
	super.enter_shop()
	if v_phase == ViernesPhase.LLEGADA_PRADO:
		v_phase = ViernesPhase.BRIEFING
		_update_objective()
		# Al entrar, Julia da el briefing de la vagoneta y el escolta
		say("vie_julia_briefing", func():
			v_phase = ViernesPhase.DISTRACCION
			_update_objective()
			hud.toast("Sal a la rampa de Valdivia y empuja las cajas para apartar al escolta.", UIKit.GOLD_BRIGHT)
		)
	elif v_phase == ViernesPhase.PREPARAR_PEDIDO:
		hud.toast("Prepara Café Negro en la cafetera y recoge El Diario.", UIKit.GOLD_BRIGHT)


func exit_shop() -> void:
	if not is_inside_shop:
		return
	if v_phase == ViernesPhase.BANO_FOTO:
		hud.toast("¡No salgas ahora! Méndez está en el baño, debes fotografiar la llave.", UIKit.RED)
		return
	if v_phase == ViernesPhase.SERVIR_CAFE:
		hud.toast("¡Méndez está en el mostrador! Entrégale su café.", UIKit.MUTED)
		return
	super.exit_shop()


func _get_julia_prompt() -> String:
	match v_phase:
		ViernesPhase.BRIEFING:
			return "Hablar con Doña Julia (Plan operativo)"
		ViernesPhase.DISTRACCION:
			return "Doña Julia: «¡Empuja las cajas en la rampa!»"
		ViernesPhase.PREPARAR_PEDIDO:
			return "Doña Julia: «¡Prepara el café antes de que entre Méndez!»"
		ViernesPhase.SERVIR_CAFE:
			return "Doña Julia (vigilando el mostrador)"
		ViernesPhase.BANO_FOTO:
			return "Doña Julia: «¡Rápido, fotografía la llave sobre la plantilla!»"
		ViernesPhase.DESPACHO_LINARES:
			return "Despedirse de Doña Julia e ir a Calle Linares"
		_:
			return "Doña Julia"


func _talk_julia() -> void:
	match v_phase:
		ViernesPhase.BRIEFING:
			say("vie_julia_briefing", func():
				v_phase = ViernesPhase.DISTRACCION
				_update_objective()
			)
		ViernesPhase.DISTRACCION:
			say("vie_julia_espera_distraccion")
		ViernesPhase.PREPARAR_PEDIDO:
			say("vie_julia_preparar_cafe")
		ViernesPhase.DESPACHO_LINARES:
			say("vie_julia_despacho")
		_:
			say("vie_julia_espera_distraccion")


func _trigger_distraction() -> void:
	if v_phase != ViernesPhase.BRIEFING and v_phase != ViernesPhase.DISTRACCION:
		return

	audio.play("wood_tap")
	audio.play("horn")
	distraction_timer = 35.0
	v_phase = ViernesPhase.PREPARAR_PEDIDO
	_update_objective()

	# Animación de las cajas cayendo pesadamente
	var tw := create_tween()
	tw.tween_property(cajas_distraccion, "position:y", 242.0, 0.25).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw.tween_property(cajas_distraccion, "rotation_degrees", 8.0, 0.2)

	# El escolta acude furioso a apartar las cajas
	if is_instance_valid(escolta_viernes):
		escolta_viernes.go_to(Vector2(1650, 238), 120.0)

	say("vie_cajas_derrumbe", func():
		hud.toast("¡Vía libre! Entra a la confitería a preparar el café.", UIKit.GREEN)
		# Spawnea al contador Méndez caminando hacia la confitería
		_spawn_mendez_friday()
	)


func _spawn_mendez_friday() -> void:
	contador = add_street_npc("contador_vie", "Lic. Méndez", "contador", SHOP_DOOR_INSIDE)
	contador.walk_speed = 95.0
	contador.collision_layer = 0
	contador.collision_mask = 0
	contador.go_to(SHOP_COUNTER_CUSTOMER, 120.0)
	var cust := contador
	cust.arrived.connect(func(_pos):
		if not is_instance_valid(cust):
			return
		cust.set_facing(CharacterNPC.Facing.UP)
		audio.play("bell_counter")
		if is_instance_valid(active_bubble):
			active_bubble.queue_free()
		active_bubble = ORDER_BUBBLE_SCRIPT.new()
		active_bubble.position = cust.position + Vector2(0, -56)
		shop_room.add_child(active_bubble)
		active_bubble.set_items(["cafe_negro", "diario"] as Array[String])

		v_phase = ViernesPhase.SERVIR_CAFE
		_update_objective()

		say("vie_contador_llega", func():
			register(cust, func():
				var has_coffee: bool = tray_hud.has_item("cafe_negro")
				var has_paper: bool = tray_hud.has_item("diario")
				if has_coffee and has_paper:
					return "Servir Café y Diario al Lic. Méndez [E]"
				else:
					var faltan: Array[String] = []
					if not has_coffee: faltan.append("café negro")
					if not has_paper: faltan.append("diario")
					return "Falta en bandeja: %s" % ", ".join(faltan)
			, _deliver_mendez_coffee, func(): return is_inside_shop and v_phase == ViernesPhase.SERVIR_CAFE, 75.0)
		)
	)


func _deliver_mendez_coffee() -> void:
	if not tray_hud.has_item("cafe_negro") or not tray_hud.has_item("diario"):
		hud.toast("Necesitas llevar el café negro y el diario en la bandeja.", UIKit.MUTED)
		return

	tray_hud.remove_item("cafe_negro")
	tray_hud.remove_item("diario")

	if is_instance_valid(active_bubble):
		active_bubble.queue_free()
		active_bubble = null

	# Salpicadura y manchón accidental
	player.stumble(0.4)
	audio.play("water_splash")
	audio.play("ceramic")

	saco_mendez_prop.visible = true
	v_phase = ViernesPhase.BANO_FOTO
	_update_objective()

	if is_instance_valid(contador):
		contador.go_to(Vector2(2040, -290), 120.0)
		contador.arrived.connect(func(_p):
			if is_instance_valid(contador):
				contador.visible = false
			audio.play("door_close")
		)

	say("vie_tropiezo_cafe", func():
		say("vie_contador_al_bano", func():
			hud.toast("¡El grifo está corriendo! Acércate al saco y presiona [E] para fotografiar.", UIKit.GOLD_BRIGHT)
		)
	)


func _open_photo_minigame() -> void:
	if is_instance_valid(active_photo_mg):
		return

	begin_cutscene()
	var mg := KEY_PHOTO_MINIGAME_SCRIPT.new()
	mg.audio = audio
	active_photo_mg = mg
	ui.add_child(mg)

	mg.completed.connect(func(success: bool):
		active_photo_mg = null
		end_cutscene()

		if success:
			GameManager.set_item("has_photo_key", true)
			GameManager.complete_plan(&"foto_llave")
			GameManager.add_note(&"foto_escala_llave", "Foto nítida a escala 1:1 de frente y dorso de la llave maestra sobre la plantilla milimetrada.", "plan", "Cámara de Samuel")
			audio.play("ting")
			say("vie_foto_lista", func():
				_on_photo_sequence_complete()
			)
		else:
			# Fallo / Descubierto
			say("vie_descubierto_panico", func():
				GameManager.add_suspicion(45.0)
				hud.toast("¡Méndez casi te descubre! Inténtalo de nuevo con rapidez y usa [Shift].", UIKit.RED)
			)
	)


func _on_photo_sequence_complete() -> void:
	# Méndez sale del baño
	saco_mendez_prop.visible = false
	if is_instance_valid(contador):
		contador.position = SHOP_COUNTER_CUSTOMER
		contador.visible = true
	audio.play("door")

	say("vie_contador_sale", func():
		# Méndez sale de la tienda
		if is_instance_valid(contador):
			contador.go_to(SHOP_DOOR_INSIDE, 140.0)
			contador.arrived.connect(func(_pos):
				audio.play("bell_counter")
				contador.queue_free()
			)

		# La vagoneta se marcha
		if is_instance_valid(vagoneta_valdivia_prop):
			var tw_vag := create_tween()
			tw_vag.tween_property(vagoneta_valdivia_prop, "position:x", 3300.0, 3.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tw_vag.tween_callback(vagoneta_valdivia_prop.queue_free)
		if is_instance_valid(escolta_viernes):
			escolta_viernes.queue_free()

		# Julia da el despacho hacia Calle Linares
		say("vie_julia_despacho", func():
			v_phase = ViernesPhase.DESPACHO_LINARES
			_update_objective()
			hud.toast("¡Excelente! Sal a El Prado y toma el transporte hacia la Calle Linares.", UIKit.GOLD_BRIGHT)
		)
	)


func _exit_to_calle_linares() -> void:
	v_phase = ViernesPhase.CLOSE
	_update_objective()
	hud.toast("Rumbo a la Calle Linares · Mercado de las Brujas...", UIKit.GOLD)
	complete_stage()
