class_name ViernesPrado
extends "res://scripts/days/JuevesPrado.gd"
## VIERNES · Tarde en El Prado (Av. 16 de Julio) — "La Foto en el Mostrador".
##
## Acto 1 del Día 5:
## - Reutiliza 100% el mapa de El Prado y el interior de la Confitería de Doña Julia.
## - Fase 1: Briefing con Julia y llegada de la Vagoneta blindada de Valdivia con escolta armado.
## - Fase 2: Distracción en la esquina: provocar la caída de cajas en la rampa para apartar al escolta.
## - Fase 3: Llegada del Contador Méndez, servicio de café cargado y tropiezo accidental que mancha su manga.
## - Fase 4: Méndez entra al baño; minijuego cenital de fotografía a escala (plantilla de El Choco + botón de pánico).
## - Fase 5: Salida limpia de Méndez y despacho hacia la Calle Linares (Mercado de las Brujas).

enum ViernesPhase {
	BRIEFING,
	DISTRACCION,
	SERVIR_CAFE,
	BANO_FOTO,
	DESPACHO_LINARES,
	CLOSE
}

const KEY_PHOTO_MINIGAME_SCRIPT := preload("res://scripts/ui/KeyPhotoMinigame.gd")

var v_phase: ViernesPhase = ViernesPhase.BRIEFING
var vagoneta_valdivia_prop: Node2D
var escolta_viernes: StreetNPC
var cajas_distraccion: Node2D
var saco_mendez_prop: Node2D
var exit_linares_point: Node2D
var distraction_timer := 0.0
var active_photo_mg: Node = null


func _init() -> void:
	world_width = 3200
	world_height = 960
	stage_title = "VIERNES  ·  EL PRADO (AV. 16 DE JULIO)  ·  16:45"
	dialogue_file = "res://data/dialogues/viernes_prado.json"


func build_level() -> void:
	super.build_level()

	# Configurar estado inicial de Viernes: Samuel inicia dentro de la confitería con Doña Julia
	enter_shop()
	player.position = Vector2(1880, -254)
	player.face(Vector2.DOWN)

	# 1. Vagoneta Valdivia estacionada en la rampa de acceso (acera norte, X = 1690, Y = 224)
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

	# 2. Escolta privado armado de Valdivia custodiando junto a la vagoneta
	escolta_viernes = add_street_npc("escolta_vie", "Escolta de Valdivia", "escolta", Vector2(1730, 224))
	escolta_viernes.set_facing(CharacterNPC.Facing.DOWN)
	register(escolta_viernes, "Hablar con Escolta de Valdivia", func():
		if distraction_timer > 0.0:
			hud.toast("El escolta está ocupado apartando cajas y maldiciendo.", UIKit.MUTED)
		else:
			say("vie_escolta_alerta")
	, func(): return not is_inside_shop, 50.0)

	# 3. Cajas de archivo y bultos en la rampa (elemento interactivo de distracción)
	cajas_distraccion = add_city_prop("cajas_archivo", Vector2(1630, 228), Vector2(30, 16))
	cajas_distraccion.name = "CajasRampaValdivia"
	register(cajas_distraccion, func():
		return "Provocar derrumbe de cajas (Distracción) [E]" if v_phase == ViernesPhase.BRIEFING or v_phase == ViernesPhase.DISTRACCION else "Cajas de archivo derramadas"
	, _trigger_distraction, func(): return (v_phase == ViernesPhase.BRIEFING or v_phase == ViernesPhase.DISTRACCION) and not is_inside_shop, 48.0)

	# 4. Saco del Contador sobre el mostrador (visible sólo cuando entra al baño)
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


func _update_objective() -> void:
	match v_phase:
		ViernesPhase.BRIEFING:
			set_objective("Habla con Doña Julia o sal a la rampa para despejar al escolta")
		ViernesPhase.DISTRACCION:
			set_objective("Sal a la rampa de Valdivia y tumba las cajas para distraer al escolta")
		ViernesPhase.SERVIR_CAFE:
			set_objective("Sirve café negro bien caliente y El Diario al Lic. Méndez en el mostrador")
		ViernesPhase.BANO_FOTO:
			set_objective("¡Méndez en el baño! Fotografía la llave maestra sobre la plantilla en el mostrador")
		ViernesPhase.DESPACHO_LINARES:
			set_objective("Sal de la confitería y ve al extremo de El Prado rumbo a Calle Linares")
		ViernesPhase.CLOSE:
			set_objective("En camino a Calle Linares...")


func level_process(delta: float) -> void:
	super.level_process(delta)

	if distraction_timer > 0.0:
		distraction_timer = maxf(0.0, distraction_timer - delta)
		if distraction_timer <= 0.0 and is_instance_valid(escolta_viernes) and v_phase != ViernesPhase.BANO_FOTO and v_phase != ViernesPhase.DESPACHO_LINARES:
			escolta_viernes.go_to(Vector2(1730, 224), 85.0)


func _talk_julia() -> void:
	if v_phase == ViernesPhase.BRIEFING:
		say("vie_intro", func():
			v_phase = ViernesPhase.DISTRACCION
			_update_objective()
			hud.toast("Sal de la tienda y busca las cajas junto a la rampa de Valdivia.", UIKit.GOLD)
		)
	elif v_phase == ViernesPhase.DISTRACCION:
		say("vie_julia_consejo")
	elif v_phase == ViernesPhase.DESPACHO_LINARES:
		say("vie_julia_despacho")
	else:
		super._talk_julia()


func _trigger_distraction() -> void:
	if v_phase != ViernesPhase.BRIEFING and v_phase != ViernesPhase.DISTRACCION:
		return

	audio.play("wood_tap")
	audio.play("horn")
	distraction_timer = 32.0
	v_phase = ViernesPhase.SERVIR_CAFE
	_update_objective()

	# Animación de las cajas cayendo
	var tw := create_tween()
	tw.tween_property(cajas_distraccion, "position:y", 242.0, 0.25).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw.tween_property(cajas_distraccion, "rotation_degrees", 8.0, 0.2)

	# El escolta acude furioso a apartar las cajas
	if is_instance_valid(escolta_viernes):
		escolta_viernes.go_to(Vector2(1650, 238), 120.0)

	# Spawnea al contador Méndez entrando a la tienda
	_spawn_mendez_friday()

	say("vie_cajas_derrumbe", func():
		hud.toast("¡El frente del local quedó despejado! Entra al mostrador.", UIKit.GREEN)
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
