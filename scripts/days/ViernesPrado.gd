class_name ViernesPrado
extends "res://scripts/days/JuevesPrado.gd"
## VIERNES · Tarde en El Prado (Av. 16 de Julio) — "La Foto en el Mostrador".
##
## Acto 1 del Día 5:
## - Samuel llega por la acera sur (X=240, Y=850), experimentando el tráfico paceño de viernes por la tarde.
## - Al acercarse al cruce central y la rampa norte, descubre la vagoneta blindada de Valdivia mal aparcada
##   (recogen archivos semanales para Pura Pura) con escolta armado vigilando.
## - Samuel decide avisar al Varita de Tránsito en el cruce central sobre la infracción.
## - El Varita acude a hacer circular la vagoneta y discute con los escoltas, despejando la entrada.
## - Samuel entra a la cafetería antes de las 17:00 para alistarse y hablar con Doña Julia con [E].
## - Llega el Contador Méndez apresurado antes de subir a Pura Pura.
## - Samuel finge un traspié al servir el café caliente, salpicando el puño y la manga de Méndez.
## - Para salvar su saco de alpaca, Méndez se lo quita y lo apoya en el mostrador ("cuídenme esto"),
##   saliendo al baño exterior de la galería.
## - Minijuego de fotografía cenital de la llave sobre la plantilla milimetrada.
## - Méndez regresa furioso porque el baño público estaba cerrado por mantenimiento; viaja manchado por prisa.
## - Méndez recoge su saco del mostrador, deja propina y sale apresuradamente por la puerta.
## - Solo una vez que Méndez ha salido completamente de la cafetería, Doña Julia felicita a Samuel
##   y le indica el fin de turno (el reloj avanza a las 18:00).
## - Samuel sale a El Prado con apetito, compra un api con pastel caliente en la Alameda (18:00 a 19:00),
##   se sienta en una banca y presencia el atardecer paceño y el encendido de luces nocturnas.
## - A las 19:00, con El Prado iluminado de noche, se dirige a la Calle de los Paraguas (Linares).

enum ViernesPhase {
	LLEGADA_PRADO,       # Samuel inicia en la acera sur y cruza El Prado
	AVISAR_VARITA,       # Vagoneta vista, debe avisar al Varita de Tránsito
	DISCUSION_TRANSITO,  # Varita discute con el escolta, vía libre para entrar
	HABLAR_CON_JULIA,    # Samuel entra a la cafetería libremente y habla con Julia con [E]
	PREPARAR_PEDIDO,     # Dentro: preparar café y queque casero antes de que entre Méndez
	SERVIR_CAFE,         # Méndez en mostrador esperando pedido
	BANO_FOTO,           # Méndez en baño exterior: foto sobre el saco
	RETORNO_MENDEZ,      # Foto tomada: Méndez retorna furioso, recoge su saco y sale
	DESPACHO_JULIA,      # Méndez salió por completo: Julia felicita y despacha turno (18:00)
	MERIENDA_PRADO,      # En El Prado (18:00): Comprar api con pastel caliente en la Alameda
	BANCA_TIME_LAPSE,    # Sentado en banca de la Alameda: time-lapse de 18:00 a 19:00 con caída de la noche
	RUMBO_PARAGUAS,      # 19:00: Noche plena en El Prado, dirigirse a Calle de los Paraguas
	CLOSE                # Transición a Calle Linares (Acto 2)
}

const KEY_PHOTO_MINIGAME_SCRIPT := preload("res://scripts/ui/KeyPhotoMinigame.gd")

var v_phase: ViernesPhase = ViernesPhase.LLEGADA_PRADO
var vagoneta_valdivia_prop: Node2D
var escolta_viernes: StreetNPC
var saco_mendez_prop: Node2D
var exit_linares_point: Node2D
var puesto_api_prop: Node2D
var active_photo_mg: Node = null
var varita_original_pos := Vector2(1560, 430)
var _spotted_vagoneta := false
var _dispute_timer := 2.5
var _dispute_step := 0

# Banderas de protección contra dobles activaciones
var _varita_denounced := false
var _julia_saludo_done := false
var _mendez_coffee_delivered := false
var _photo_minigame_running := false
var _merienda_comprada := false
var _timelapse_started := false
var _exiting_level := false

# Temporizador de Méndez en el baño exterior
var mendez_bano_timer := 22.0
var mendez_bano_max := 22.0
var mendez_bano_active := false
var mendez_bano_warned := false

# Sistema de Iluminación Nocturna
var night_modulate: CanvasModulate
var prado_lights: Array[PointLight2D] = []
var store_lights: Array[PointLight2D] = []
var _night_active := false
var _lamp_time := 0.0

const DISPUTE_LINES: Array[Dictionary] = [
	{"speaker": "varita", "text": "¡Circule, le digo! ¡Está bloqueando toda la vereda!"},
	{"speaker": "escolta", "text": "¡Es vehículo oficial de Inversiones Valdivia, oficial!"},
	{"speaker": "varita", "text": "¡Me da igual de quién sea! ¡Licencia y documentos!"},
	{"speaker": "escolta", "text": "¡Tenemos orden de gerencia para recoger archivos!"},
	{"speaker": "varita", "text": "¡O mueve la vagoneta o le clavo cepo y boleta ahora mismo!"},
	{"speaker": "escolta", "text": "¡No sabe con quién se está metiendo, oficial!"},
	{"speaker": "varita", "text": "¡Aquí la ley es para todos! ¡Circulen ya!"},
	{"speaker": "escolta", "text": "¡Hable con los abogados de la empresa si se atreve!"}
]


func _init() -> void:
	world_width = 3200
	world_height = 960
	stage_title = "VIERNES  ·  EL PRADO (AV. 16 DE JULIO)  ·  16:45"
	dialogue_file = "res://data/dialogues/viernes_prado.json"
	music_track = "res://assets/audio/music/El Ritmo de la Hoyada.mp3"


func build_level() -> void:
	super.build_level()

	# Viernes inicia en la acera sur (X=240, Y=PRADO_SOUTH_WALK_Y), para cruzar la avenida
	if is_instance_valid(player):
		player.position = Vector2(240, PRADO_SOUTH_WALK_Y)
		player.face(Vector2.RIGHT)
		player.visible = true
		player.modulate = Color.WHITE
		camera.position = Vector2(0, -10)
		camera.reset_smoothing()

	# Eliminar escolta_lobby duplicado de Jueves si fue creado por super.build_level()
	if is_instance_valid(escolta_lobby):
		unregister(escolta_lobby)
		escolta_lobby.queue_free()
		escolta_lobby = null

	# Bandeja empieza oculta en la calle
	_update_tray_visibility()

	# 1. Vagoneta Valdivia estacionada encima de la vereda (acera norte, X = 1700, Y = 224)
	var vag_tex: Texture2D = load("res://assets/sprites/vehicles/v2/vagoneta_valdivia.png")
	if vag_tex == null:
		vag_tex = load("res://assets/sprites/vehicles/vagoneta_valdivia.png")
	if vag_tex:
		var vag_body := StaticBody2D.new()
		vag_body.name = "VagonetaValdiviaParada"
		vag_body.position = Vector2(1700, 224)
		vag_body.collision_layer = 1
		vag_body.collision_mask = 1

		var spr := Sprite2D.new()
		spr.texture = vag_tex
		spr.hframes = 2
		spr.frame = 0
		spr.offset = Vector2(0, -26)
		spr.name = "SpriteVagoneta"
		vag_body.add_child(spr)

		var col := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(116, 26)
		col.shape = rect
		col.position = Vector2(0, -13)
		vag_body.add_child(col)

		world.add_child(vag_body)
		vagoneta_valdivia_prop = vag_body

	# 2. Escolta armado de Valdivia custodiando junto a la vagoneta
	escolta_viernes = add_street_npc("escolta_vie", "Escolta de Valdivia", "escolta", Vector2(1775, 224))
	escolta_viernes.set_facing(CharacterNPC.Facing.DOWN)
	register(escolta_viernes, "Hablar con Escolta de Valdivia", func():
		if v_phase == ViernesPhase.DISCUSION_TRANSITO:
			hud.toast("El escolta está ocupado discutiendo acaloradamente con el Varita.", UIKit.MUTED)
		else:
			say("vie_escolta_alerta")
	, func(): return not is_inside_shop, 50.0)

	# 3. Interacción adaptada con el Varita de Tránsito
	_update_varita_interaction()

	# 4. Saco del Contador sobre el mostrador (visible sólo durante Fase BANO_FOTO)
	saco_mendez_prop = Node2D.new()
	saco_mendez_prop.name = "SacoContadorMostrador"
	saco_mendez_prop.position = Vector2(1880, -222)
	saco_mendez_prop.z_index = 2

	var saco_spr := Sprite2D.new()
	saco_spr.name = "SpriteSaco"
	saco_spr.texture = load("res://assets/sprites/items/saco_mostrador.png")
	saco_spr.centered = true
	saco_mendez_prop.add_child(saco_spr)
	saco_mendez_prop.visible = false
	world.add_child(saco_mendez_prop)

	register(saco_mendez_prop, func():
		return "Fotografiar Llave Maestra sobre plantilla milimetrada [E]" if (v_phase == ViernesPhase.BANO_FOTO and not GameManager.has_item("has_photo_key") and not is_in_cutscene() and not _photo_minigame_running) else ""
	, _open_photo_minigame, func(): return is_inside_shop and v_phase == ViernesPhase.BANO_FOTO and not GameManager.has_item("has_photo_key") and not is_in_cutscene() and not _photo_minigame_running, 50.0)

	# 5. Puesto de Api y Pasteles de Doña Gregoria en La Alameda (X = 1720, Y = 500)
	# Usamos el sprite pixel-art oficial de la ciudad (aguayo_venta de 64x26 px) y la NPC casera_api (32x48 px)
	var aguayo_puesto := add_city_prop("aguayo_venta", Vector2(1720, 500), Vector2.ZERO)
	aguayo_puesto.name = "PuestoApiAlameda"
	puesto_api_prop = aguayo_puesto

	var casera_gregoria := add_street_npc("casera_gregoria", "Doña Gregoria (Api y Pasteles)", "casera_api", Vector2(1720, 484))
	casera_gregoria.set_facing(CharacterNPC.Facing.DOWN)

	var buy_prompt := func():
		return "Comprar Api morado con pastel caliente (5 Bs.) [E]" if (v_phase == ViernesPhase.MERIENDA_PRADO and not _merienda_comprada and not is_in_cutscene()) else "Puesto de Api de Doña Gregoria"
	register(puesto_api_prop, buy_prompt, _buy_merienda_api, func(): return not is_inside_shop and v_phase == ViernesPhase.MERIENDA_PRADO and not _merienda_comprada and not is_in_cutscene(), 55.0)
	register(casera_gregoria, buy_prompt, _buy_merienda_api, func(): return not is_inside_shop and v_phase == ViernesPhase.MERIENDA_PRADO and not _merienda_comprada and not is_in_cutscene(), 55.0)

	# 6. Punto de salida de El Prado hacia la Calle Linares
	exit_linares_point = Node2D.new()
	exit_linares_point.name = "SalidaHaciaLinares"
	exit_linares_point.position = Vector2(140, PRADO_NORTH_WALK_Y)
	world.add_child(exit_linares_point)

	register(exit_linares_point, func():
		return "Ir a Calle Linares · Mercado de las Brujas [E]" if (v_phase == ViernesPhase.RUMBO_PARAGUAS and not _exiting_level) else ""
	, _exit_to_calle_linares, func(): return v_phase == ViernesPhase.RUMBO_PARAGUAS and not is_inside_shop and not _exiting_level, 60.0)

	# 7. Configuración de luces nocturnas y CanvasModulate
	_setup_night_lighting()

	_update_objective()

	# Monólogo situacional en la acera sur
	say("vie_intro_calle")


func _process(delta: float) -> void:
	super._process(delta)
	_process_mendez_bano_timer(delta)


func _process_mendez_bano_timer(delta: float) -> void:
	if not mendez_bano_active or v_phase != ViernesPhase.BANO_FOTO:
		return

	# Si el minijuego de fotos está activo, sincronizamos con su temporizador
	if is_instance_valid(active_photo_mg):
		if active_photo_mg.has_method("get_remaining_time"):
			mendez_bano_timer = active_photo_mg.get_remaining_time()
		return

	# En la cafetería antes de abrir el minijuego (apenas Méndez salió al baño):
	mendez_bano_timer = maxf(0.0, mendez_bano_timer - delta)

	if mendez_bano_timer > 6.0:
		set_objective("¡Fotografía la llave sobre el saco en el mostrador! [E] (Méndez vuelve en %.0fs)" % ceilf(mendez_bano_timer), saco_mendez_prop, "Saco con Llave")
	elif mendez_bano_timer > 0.0:
		set_objective("¡PASOS EN PASILLO! Méndez vuelve en %.1fs ¡Fotografía la llave ya! [E]" % mendez_bano_timer, saco_mendez_prop, "Saco con Llave")
		if not mendez_bano_warned:
			mendez_bano_warned = true
			audio.play("water_faucet")
			hud.toast("¡Se escuchan pasos apresurados volviendo por la galería!", UIKit.RED)
	else:
		mendez_bano_active = false
		_on_mendez_bano_timeout()


func _setup_night_lighting() -> void:
	# 1. CanvasModulate ambiental
	night_modulate = CanvasModulate.new()
	night_modulate.name = "CanvasModulateViernes"
	night_modulate.color = Color(1.0, 0.98, 0.96, 1.0)
	world.add_child(night_modulate)

	var light_128 := load("res://assets/sprites/lights/light_radial_128.png") as Texture2D
	if not light_128:
		return

	# 2. Faroles de 5 globos en La Alameda (Y = 456 y Y = 596) - Iluminación cálida equilibrada
	var alameda_fx := [200.0, 460.0, 710.0, 1060.0, 1410.0, 1676.0, 1948.0, 2256.0, 2580.0, 2890.0, 3140.0]
	for fx in alameda_fx:
		for fy in [456.0, 596.0]:
			var pl := PointLight2D.new()
			pl.name = "FarolAlameda_%d_%d" % [int(fx), int(fy)]
			pl.texture = light_128
			pl.texture_scale = 1.30
			pl.color = Color(1.0, 0.86, 0.52, 0.95)
			pl.energy = 0.0
			pl.enabled = false
			pl.position = Vector2(fx, fy - 48.0)
			world.add_child(pl)
			prado_lights.append(pl)

	# 3. Faroles coloniales en la Acera Sur (Y = 820)
	var sur_xs := [248.0, 520.0, 780.0, 1180.0, 1480.0, 1780.0, 2180.0, 2480.0, 2780.0, 3080.0]
	for sx in sur_xs:
		var pl_sur := PointLight2D.new()
		pl_sur.name = "FarolSur_%d" % int(sx)
		pl_sur.texture = light_128
		pl_sur.texture_scale = 1.35
		pl_sur.color = Color(1.0, 0.84, 0.48, 0.95)
		pl_sur.energy = 0.0
		pl_sur.enabled = false
		pl_sur.position = Vector2(sx, 820.0 - 60.0)
		world.add_child(pl_sur)
		prado_lights.append(pl_sur)

	# 4. Faroles y luminarias en la Acera Norte (Y = 220)
	var norte_xs := [180.0, 460.0, 780.0, 1100.0, 1460.0, 1740.0, 2060.0, 2380.0, 2700.0, 3040.0]
	for nx in norte_xs:
		var pl_nor := PointLight2D.new()
		pl_nor.name = "FarolNorte_%d" % int(nx)
		pl_nor.texture = light_128
		pl_nor.texture_scale = 1.35
		pl_nor.color = Color(1.0, 0.86, 0.50, 0.95)
		pl_nor.energy = 0.0
		pl_nor.enabled = false
		pl_nor.position = Vector2(nx, 220.0 - 50.0)
		world.add_child(pl_nor)
		prado_lights.append(pl_nor)

	# 5. Iluminación arquitectónica de fachadas y ventanales (Acera Norte)
	# Cada edificio real de El Prado con iluminación propia sobre su fachada
	var facades_config: Array[Dictionary] = [
		{"name": "LuzEdifAlameda", "x": 128.0, "y": 110.0, "color": Color(0.95, 0.90, 0.70, 1.0), "scale": 1.35, "energy": 0.45},
		{"name": "LuzMulticentro", "x": 400.0, "y": 110.0, "color": Color(0.80, 0.90, 1.0, 1.0), "scale": 1.40, "energy": 0.45},
		{"name": "LuzDiscolandia", "x": 816.0, "y": 120.0, "color": Color(1.0, 0.85, 0.50, 1.0), "scale": 1.30, "energy": 0.45},
		{"name": "LuzHeladeriaBrosso", "x": 1024.0, "y": 125.0, "color": Color(1.0, 0.90, 0.65, 1.0), "scale": 1.25, "energy": 0.45},
		{"name": "NeonMonjeCampero", "x": 1216.0, "y": 125.0, "color": Color(1.0, 0.40, 0.30, 1.0), "scale": 1.30, "energy": 0.50},
		{"name": "LuzPizzeriaPelis", "x": 1408.0, "y": 125.0, "color": Color(1.0, 0.75, 0.40, 1.0), "scale": 1.25, "energy": 0.45},
		{"name": "LuzGaleriaPrado", "x": 1760.0, "y": 130.0, "color": Color(1.0, 0.88, 0.55, 1.0), "scale": 1.25, "energy": 0.42},
		{"name": "LuzTiendaJulia", "x": 1896.0, "y": 130.0, "color": Color(1.0, 0.85, 0.50, 1.0), "scale": 1.25, "energy": 0.45},
		{"name": "LuzEdifValdivia", "x": 2072.0, "y": 115.0, "color": Color(0.85, 0.92, 1.0, 1.0), "scale": 1.35, "energy": 0.45},
		{"name": "NeonBitsAndIce", "x": 2256.0, "y": 125.0, "color": Color(0.95, 0.70, 0.90, 1.0), "scale": 1.25, "energy": 0.45},
		{"name": "NeonBurgerQueen", "x": 2416.0, "y": 125.0, "color": Color(1.0, 0.85, 0.40, 1.0), "scale": 1.30, "energy": 0.50},
		{"name": "LuzHotelPlaza", "x": 2784.0, "y": 110.0, "color": Color(1.0, 0.92, 0.70, 1.0), "scale": 1.40, "energy": 0.45},
		{"name": "LuzBasilica", "x": 3056.0, "y": 115.0, "color": Color(1.0, 0.88, 0.60, 1.0), "scale": 1.40, "energy": 0.45},
	]

	for cfg in facades_config:
		var pl := PointLight2D.new()
		pl.name = cfg["name"]
		pl.texture = light_128
		pl.texture_scale = cfg["scale"]
		pl.color = cfg["color"]
		pl.energy = 0.0
		pl.enabled = false
		pl.position = Vector2(cfg["x"], cfg["y"])
		world.add_child(pl)
		store_lights.append(pl)

	# 6. Puesto de Api de Doña Gregoria en La Alameda (luz cálida suave de farolito)
	var l_api := PointLight2D.new()
	l_api.name = "LuzPuestoApi"
	l_api.texture = light_128
	l_api.texture_scale = 1.10
	l_api.color = Color(1.0, 0.82, 0.45, 1.0)
	l_api.energy = 0.0
	l_api.enabled = false
	l_api.position = Vector2(1720.0, 480.0)
	world.add_child(l_api)
	store_lights.append(l_api)


func _activate_night_lighting() -> void:
	_night_active = true
	audio.play("ting")

	# 1. Habilitar y encender faroles con energía cálida equilibrada (sin quemar blancos)
	for l in prado_lights:
		if is_instance_valid(l):
			l.enabled = true
			var tw_l := create_tween()
			tw_l.tween_property(l, "energy", randf_range(0.66, 0.76), randf_range(0.3, 0.6))

	# 2. Habilitar y encender iluminación arquitectónica de edificios y comercios
	for sl in store_lights:
		if is_instance_valid(sl):
			sl.enabled = true
			var tw_s := create_tween()
			tw_s.tween_property(sl, "energy", randf_range(0.42, 0.50), randf_range(0.4, 0.7))

	# 3. Faros y luces traseras en todo el tráfico vehicular
	TrafficVehicle.set_global_night_lights(get_tree(), true)


## Sobrescribe la construcción del interior de la tienda para eliminar
## el mostrador de clientes de Jueves y el cartel de cerrado.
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

	# Mostrador principal
	var mostrador := add_city_prop("tienda_mostrador", Vector2(1890, -180), Vector2(240, 16))
	mostrador.name = "MostradorMadera"

	# Estaciones de preparación para el café de Méndez
	var vitrina := add_city_prop("tienda_vitrina", Vector2(1810, -276), Vector2(50, 16))
	vitrina.name = "EstacionEmpanadas"
	register(vitrina, "Vitrina de Empanadas (Doña Julia)", func():
		hud.toast("Hoy no atendemos clientes comunes. El foco es el café y el queque de Méndez.", UIKit.MUTED)
	, func(): return is_inside_shop, 42.0)

	var cafetera := add_city_prop("tienda_cafetera", Vector2(1880, -276), Vector2(36, 16))
	cafetera.name = "EstacionCafetera"
	var can_serve_coffee := func() -> bool:
		return (v_phase == ViernesPhase.PREPARAR_PEDIDO or v_phase == ViernesPhase.SERVIR_CAFE) and not _mendez_coffee_delivered
	var cafetera_prompt := func():
		return "Servir Café Negro caliente en la cafetera [E]" if can_serve_coffee.call() else "Cafetera de la cafetería"
	var cafetera_action := func():
		if can_serve_coffee.call():
			_open_coffee_minigame()
		else:
			hud.toast("Ya no necesitas preparar más café en este turno.", UIKit.MUTED)
	register(cafetera, cafetera_prompt, cafetera_action, func(): return is_inside_shop and not is_in_cutscene(), 42.0)

	var queque_prop := add_city_prop("tienda_queque", Vector2(1950, -276), Vector2(30, 16))
	queque_prop.name = "EstacionQueque"
	var can_serve_queque := func() -> bool:
		return (v_phase == ViernesPhase.PREPARAR_PEDIDO or v_phase == ViernesPhase.SERVIR_CAFE) and not _mendez_coffee_delivered
	var queque_prompt := func():
		return "Servir Porción de Queque Casero [E]" if can_serve_queque.call() else "Campana de Queque Casero"
	var queque_action := func():
		if can_serve_queque.call():
			_pick_up_queque()
		else:
			hud.toast("Ya tienes o no requieres más queque casero.", UIKit.MUTED)
	register(queque_prop, queque_prompt, queque_action, func(): return is_inside_shop and not is_in_cutscene(), 42.0)

	# Asientos decorativos y funcionales (deshabilitados durante momentos críticos del operativo)
	var can_sit := func() -> bool:
		return not player.sitting and is_inside_shop and not is_in_cutscene() and v_phase != ViernesPhase.BANO_FOTO and v_phase != ViernesPhase.RETORNO_MENDEZ and v_phase != ViernesPhase.SERVIR_CAFE

	var stool_xs := [1784.0, 1836.0, 1888.0, 1940.0]
	for i in range(stool_xs.size()):
		var sx: float = stool_xs[i]
		var stool := add_city_prop("tienda_banqueta", Vector2(sx, -172), Vector2(10, 6))
		stool.name = "Banqueta%d" % (i + 1)
		register(stool, "Sentarse en la banqueta del mostrador", _sit_on_stool.bind(stool), func(): return can_sit.call() and is_instance_valid(player) and player.global_position.y > stool.global_position.y - 2.0, 26.0)

	var table_positions := [
		Vector2(1645, -230),
		Vector2(1725, -230),
		Vector2(1685, -175)
	]
	for i in range(table_positions.size()):
		var t_pos: Vector2 = table_positions[i]
		var mesa := add_city_prop("tienda_mesa", t_pos, Vector2(28, 14))
		mesa.name = "MesaCafe%d" % (i + 1)
		register(mesa, "Sentarse a la mesa de café", _sit_at_table_center.bind(mesa), can_sit, 32.0)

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


## En Viernes la llegada se gestiona independientemente en la acera sur
func _start_intro_walk() -> void:
	pass


func level_process(delta: float) -> void:
	_update_tray_visibility()

	# Calzada y acera exterior: aproximación a la rampa para avistar vagoneta
	if v_phase == ViernesPhase.LLEGADA_PRADO and not is_inside_shop:
		if is_instance_valid(player):
			var d_car := player.position.distance_to(Vector2(1700, 224))
			var d_guard := player.position.distance_to(Vector2(1775, 224))
			if minf(d_car, d_guard) <= 60.0:
				_spot_vagoneta()

	# Globos de diálogo dinámicos de la discusión entre el Varita y el Escolta
	if v_phase == ViernesPhase.DISCUSION_TRANSITO or v_phase == ViernesPhase.PREPARAR_PEDIDO or v_phase == ViernesPhase.SERVIR_CAFE:
		_dispute_timer -= delta
		if _dispute_timer <= 0.0:
			_dispute_timer = 3.6
			if not DISPUTE_LINES.is_empty():
				var line: Dictionary = DISPUTE_LINES[_dispute_step % DISPUTE_LINES.size()]
				_dispute_step += 1
				if line["speaker"] == "varita" and is_instance_valid(varita):
					varita.say(line["text"], 3.0)
				elif line["speaker"] == "escolta" and is_instance_valid(escolta_viernes):
					escolta_viernes.say(line["text"], 3.0)

	# Sutil parpadeo cálido de luminarias si la noche está activa (solo las visibles cerca del jugador)
	if _night_active and is_instance_valid(player):
		_lamp_time += delta
		var px := player.position.x
		for i in range(prado_lights.size()):
			var l := prado_lights[i]
			if is_instance_valid(l) and l.enabled and absf(l.position.x - px) < 450.0:
				l.energy = 0.70 + sin(_lamp_time * 3.5 + float(i)) * 0.04

	# Salida automática al caminar al extremo oeste de El Prado a las 19:00
	if v_phase == ViernesPhase.RUMBO_PARAGUAS and not is_inside_shop and not _exiting_level:
		if player.position.x <= 160.0:
			_exit_to_calle_linares()


func _spot_vagoneta() -> void:
	if v_phase != ViernesPhase.LLEGADA_PRADO:
		return
	_spotted_vagoneta = true
	v_phase = ViernesPhase.AVISAR_VARITA
	_update_objective()
	_update_varita_interaction()
	say("vie_spot_vagoneta")


func _update_varita_interaction() -> void:
	if not is_instance_valid(varita):
		return
	unregister(varita)
	if v_phase == ViernesPhase.AVISAR_VARITA and not _varita_denounced:
		register(varita, "Denunciar vagoneta mal aparcada al Varita [E]", _talk_varita_denuncia, func(): return not is_inside_shop and not _varita_denounced and not is_in_cutscene(), 55.0)
	elif v_phase == ViernesPhase.AVISAR_VARITA and _varita_denounced:
		register(varita, "Varita de Tránsito (acudiendo a despejar la vereda)", func():
			hud.toast("El Varita va camino a intervenir al chofer de la vagoneta.", UIKit.MUTED)
		, func(): return not is_inside_shop, 55.0)
	elif v_phase == ViernesPhase.DISCUSION_TRANSITO:
		register(varita, "Varita de Tránsito (discutiendo con el escolta)", func(): say("vie_varita_discute"), func(): return not is_inside_shop and not is_in_cutscene(), 55.0)
	else:
		register(varita, "Hablar con el Varita de Tránsito", func():
			if v_phase == ViernesPhase.LLEGADA_PRADO:
				hud.toast("El Varita está controlando el tráfico del cruce central.", UIKit.MUTED)
			else:
				hud.toast("El Varita ya despejó la vereda de acceso.", UIKit.MUTED)
		, func(): return not is_inside_shop and not is_in_cutscene(), 55.0)


func _talk_varita_denuncia() -> void:
	if v_phase != ViernesPhase.AVISAR_VARITA or _varita_denounced or is_in_cutscene():
		return
	_varita_denounced = true
	_update_varita_interaction()
	say("vie_varita_denuncia", _on_varita_denuncia_done)


func _on_varita_denuncia_done() -> void:
	if is_instance_valid(varita):
		# 1. Varita camina por la mediana central hacia el paso peatonal
		varita.go_to(Vector2(1600, 430), 105.0)
		varita.arrived.connect(_on_varita_at_north_crossing, CONNECT_ONE_SHOT)


func _on_varita_at_north_crossing(_pos: Vector2 = Vector2.ZERO) -> void:
	if not is_instance_valid(varita):
		return
	# 2. Varita solicita semáforo peatonal en verde para detener el tráfico
	if intersections.size() > 1:
		intersections[1].request_pedestrian_phase()
	_poll_varita_cross_north()


func _poll_varita_cross_north() -> void:
	if not is_instance_valid(varita):
		return
	if intersections.size() > 1 and intersections[1].pedestrian_walk_allowed():
		# 3. Cruza seguro por el paso de cebra hacia la acera norte
		varita.go_to(Vector2(1600, 236), 110.0)
		varita.arrived.connect(_on_varita_across_street, CONNECT_ONE_SHOT)
	else:
		get_tree().create_timer(0.2).timeout.connect(_poll_varita_cross_north)


func _on_varita_across_street(_pos: Vector2 = Vector2.ZERO) -> void:
	if not is_instance_valid(varita):
		return
	# 4. En la acera norte, avanza hacia el frente de la vagoneta
	varita.go_to(Vector2(1630, 224), 105.0)
	varita.arrived.connect(_on_varita_at_vagoneta, CONNECT_ONE_SHOT)


func _on_varita_at_vagoneta(_pos: Vector2 = Vector2.ZERO) -> void:
	_start_discussion()


func _start_discussion() -> void:
	if is_instance_valid(varita):
		varita.position = Vector2(1630, 224)
		varita.set_facing(CharacterNPC.Facing.SIDE, false)
		var tw_var := create_tween().set_loops(4)
		tw_var.tween_property(varita, "position:y", 222.0, 0.15)
		tw_var.tween_property(varita, "position:y", 224.0, 0.15)
	if is_instance_valid(escolta_viernes):
		escolta_viernes.position = Vector2(1775, 224)
		escolta_viernes.set_facing(CharacterNPC.Facing.SIDE, true)
		var tw_esc := create_tween().set_loops(4)
		tw_esc.tween_property(escolta_viernes, "rotation_degrees", -5.0, 0.12)
		tw_esc.tween_property(escolta_viernes, "rotation_degrees", 5.0, 0.12)
		tw_esc.chain().tween_property(escolta_viernes, "rotation_degrees", 0.0, 0.1)

	audio.play("whistle")
	v_phase = ViernesPhase.DISCUSION_TRANSITO
	_update_objective()
	_update_varita_interaction()
	_dispute_timer = 0.8
	_dispute_step = 0
	say("vie_varita_discute", _on_varita_discute_done)


func _on_varita_discute_done() -> void:
	hud.toast("¡Vía libre! Entra a la cafetería antes de que llegue Méndez.", UIKit.GOLD_BRIGHT)


func _trigger_varita_distraction() -> void:
	if v_phase == ViernesPhase.LLEGADA_PRADO:
		_spot_vagoneta()
	_start_discussion()


func _update_objective() -> void:
	match v_phase:
		ViernesPhase.LLEGADA_PRADO:
			set_objective("Cruza El Prado hacia la Cafetería de Doña Julia en la acera norte", SHOP_DOOR_OUTSIDE, "Cafetería Doña Julia")
		ViernesPhase.AVISAR_VARITA:
			set_objective("Avisa al Varita de Tránsito en el cruce central [E] para distraer a los escoltas", varita, "Varita de Tránsito")
		ViernesPhase.DISCUSION_TRANSITO:
			set_objective("Los escoltas están distraídos. Entra a la Cafetería de Doña Julia [E]", SHOP_DOOR_OUTSIDE, "Cafetería Doña Julia")
		ViernesPhase.HABLAR_CON_JULIA:
			set_objective("Acércate a Doña Julia y habla con ella sobre el operativo [E]", julia, "Doña Julia")
		ViernesPhase.PREPARAR_PEDIDO:
			set_objective("Prepara Café Negro [E] y sirve Queque Casero [E] antes de las 17:00", Vector2(1880, -276), "Cafetera")
		ViernesPhase.SERVIR_CAFE:
			set_objective("Sírvele el café y el queque al Lic. Méndez en el mostrador [E]", contador, "Lic. Méndez")
		ViernesPhase.BANO_FOTO:
			set_objective("¡Fotografía la llave sobre el saco en el mostrador! [E]", saco_mendez_prop, "Saco con Llave")
		ViernesPhase.RETORNO_MENDEZ:
			set_objective("Guarda la cámara. Méndez regresa del baño...")
			clear_guide()
		ViernesPhase.DESPACHO_JULIA:
			set_objective("Terminó tu turno de la tarde (18:00). Sal a El Prado [E]", SHOP_DOOR_INSIDE, "Salida a El Prado")
		ViernesPhase.MERIENDA_PRADO:
			set_objective("Compra algo caliente para merendar en el puesto de la Alameda [E]", puesto_api_prop, "Puesto de Api")
		ViernesPhase.BANCA_TIME_LAPSE:
			set_objective("Siéntate en la banca de la Alameda a merendar y hacer hora [E]", Vector2(1716, 484), "Banca Alameda")
		ViernesPhase.RUMBO_PARAGUAS:
			set_objective("Dirígete a la Calle de los Paraguas / Calle Linares (Extremo Oeste) [E]", exit_linares_point, "Calle Linares")
		ViernesPhase.CLOSE:
			set_objective("En camino a Calle Linares...")
			clear_guide()


func has_active_orders() -> bool:
	return v_phase == ViernesPhase.PREPARAR_PEDIDO or v_phase == ViernesPhase.SERVIR_CAFE or is_instance_valid(active_bubble)


func enter_shop() -> void:
	if v_phase == ViernesPhase.LLEGADA_PRADO:
		_spot_vagoneta()
		return
	elif v_phase == ViernesPhase.AVISAR_VARITA:
		hud.toast("¡El escolta armado vigila la vereda! Denuncia la vagoneta al Varita primero.", UIKit.RED)
		return

	super.enter_shop()

	# Restaurar luz cálida de interiores si CanvasModulate estaba activo
	if is_instance_valid(night_modulate):
		night_modulate.color = Color(1.0, 0.96, 0.92, 1.0)

	if v_phase == ViernesPhase.DISCUSION_TRANSITO:
		v_phase = ViernesPhase.HABLAR_CON_JULIA
		_update_objective()
		_update_tray_visibility()
		hud.toast("Entraste a la cafetería. Acércate a Doña Julia.", UIKit.GOLD)
	elif v_phase == ViernesPhase.PREPARAR_PEDIDO:
		hud.toast("Prepara Café Negro en la cafetera y sirve Queque Casero.", UIKit.GOLD_BRIGHT)
	_update_tray_visibility()


func _on_julia_saludo_done() -> void:
	v_phase = ViernesPhase.PREPARAR_PEDIDO
	_update_objective()
	_update_tray_visibility()
	hud.toast("Prepara Café Negro en la cafetera y sirve Queque Casero.", UIKit.GOLD_BRIGHT)
	_spawn_mendez_friday()


func exit_shop() -> void:
	if not is_inside_shop or is_in_cutscene():
		return
	if v_phase == ViernesPhase.BANO_FOTO:
		hud.toast("¡No salgas ahora! Méndez está en el baño, debes fotografiar la llave.", UIKit.RED)
		return
	if v_phase == ViernesPhase.RETORNO_MENDEZ:
		hud.toast("¡Espera a que Méndez recoja su saco y se retire!", UIKit.RED)
		return
	if v_phase == ViernesPhase.SERVIR_CAFE:
		hud.toast("¡Méndez está en el mostrador! Sírvele su café y queque.", UIKit.MUTED)
		return

	super.exit_shop()

	# Restaurar tono ambiental exterior
	if is_instance_valid(night_modulate):
		if _night_active:
			night_modulate.color = Color(0.64, 0.62, 0.72, 1.0)
		elif v_phase == ViernesPhase.DESPACHO_JULIA or v_phase == ViernesPhase.MERIENDA_PRADO:
			night_modulate.color = Color(0.85, 0.78, 0.72, 1.0)

	if v_phase == ViernesPhase.DESPACHO_JULIA:
		v_phase = ViernesPhase.MERIENDA_PRADO
		_update_objective()
		_update_tray_visibility()
		hud.set_title("VIERNES  ·  EL PRADO (AV. 16 DE JULIO)  ·  18:00 (ATARDECER)")
		get_tree().create_timer(0.4, false).timeout.connect(func():
			say("vie_hambre_prado")
		)


func _get_julia_prompt() -> String:
	match v_phase:
		ViernesPhase.HABLAR_CON_JULIA:
			return "Hablar con Doña Julia sobre la llegada de Méndez [E]"
		ViernesPhase.PREPARAR_PEDIDO:
			return "Doña Julia: «¡Prepara el café antes de que entre Méndez!»"
		ViernesPhase.SERVIR_CAFE:
			return "Doña Julia (vigilando el mostrador)"
		ViernesPhase.BANO_FOTO:
			return "Doña Julia: «¡Rápido, fotografía la llave sobre la plantilla!»"
		ViernesPhase.RETORNO_MENDEZ:
			return "Doña Julia (atenta al mostrador)"
		ViernesPhase.DESPACHO_JULIA:
			return "Despedirse de Doña Julia [E]"
		_:
			return "Doña Julia"


func _talk_julia() -> void:
	if is_in_cutscene():
		return
	match v_phase:
		ViernesPhase.HABLAR_CON_JULIA:
			if _julia_saludo_done:
				return
			_julia_saludo_done = true
			say("vie_julia_saludo_turno", _on_julia_saludo_done)
		ViernesPhase.PREPARAR_PEDIDO:
			say("vie_julia_preparar_cafe")
		ViernesPhase.DESPACHO_JULIA:
			say("vie_julia_despacho")
		_:
			hud.toast("Doña Julia está atenta a los movimientos del mostrador.", UIKit.MUTED)


func _spawn_mendez_friday() -> void:
	contador = add_street_npc("contador_vie", "Lic. Méndez", "contador", SHOP_DOOR_INSIDE)
	contador.walk_speed = 95.0
	contador.collision_layer = 0
	contador.collision_mask = 0
	contador.go_to(SHOP_COUNTER_CUSTOMER, 120.0)
	contador.arrived.connect(_on_contador_arrived, CONNECT_ONE_SHOT)


func _on_contador_arrived(_pos: Vector2 = Vector2.ZERO) -> void:
	if not is_instance_valid(contador):
		return
	contador.set_facing(CharacterNPC.Facing.UP)
	audio.play("bell_counter")
	if is_instance_valid(active_bubble):
		active_bubble.queue_free()
	active_bubble = ORDER_BUBBLE_SCRIPT.new()
	active_bubble.position = contador.position + Vector2(0, -56)
	shop_room.add_child(active_bubble)
	active_bubble.set_items(["cafe_negro", "queque"] as Array[String])

	v_phase = ViernesPhase.SERVIR_CAFE
	_update_objective()
	_update_tray_visibility()

	say("vie_contador_llega", _on_contador_llega_done)


func _on_contador_llega_done() -> void:
	if is_instance_valid(contador):
		register(contador, _get_mendez_delivery_prompt, _deliver_mendez_coffee, _can_deliver_mendez_coffee, 75.0)
		_update_tray_visibility()


func _get_mendez_delivery_prompt() -> String:
	var has_coffee: bool = tray_hud.has_item("cafe_negro")
	var has_queque: bool = tray_hud.has_item("queque")
	if has_coffee and has_queque:
		return "Servir Café y Queque Casero al Lic. Méndez [E]"
	var faltan: Array[String] = []
	if not has_coffee: faltan.append("café negro")
	if not has_queque: faltan.append("queque casero")
	return "Falta en bandeja: %s" % ", ".join(faltan)


func _can_deliver_mendez_coffee() -> bool:
	return is_inside_shop and v_phase == ViernesPhase.SERVIR_CAFE


func _play_coffee_spill_animation() -> void:
	var spill := Node2D.new()
	spill.name = "CoffeeSpillEffect"
	spill.position = SHOP_COUNTER_DELIVERY + Vector2(10, 15)
	spill.z_index = 10
	shop_room.add_child(spill)

	# 1. Taza de café que se ladea
	var cup := Sprite2D.new()
	cup.texture = load("res://assets/sprites/ui/icon_cafe_negro.png")
	cup.scale = Vector2(0.85, 0.85)
	spill.add_child(cup)

	# 2. Gotas de café salpicadas
	var drops: Array[ColorRect] = []
	for i in range(8):
		var drop := ColorRect.new()
		drop.size = Vector2(3, 3) if i % 2 == 0 else Vector2(2, 2)
		drop.color = Color(0.24, 0.14, 0.06, 0.95)
		spill.add_child(drop)
		drops.append(drop)

	var tw := create_tween().set_parallel(true)
	tw.tween_property(cup, "rotation_degrees", -45.0, 0.12)
	tw.tween_property(cup, "position:x", 12.0, 0.15)
	for i in range(drops.size()):
		var target_x := randf_range(16.0, 36.0)
		var target_y := randf_range(-14.0, 16.0)
		tw.tween_property(drops[i], "position", Vector2(target_x, target_y), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(drops[i], "modulate:a", 0.0, 0.35).set_delay(0.2)

	var clean_tw := create_tween()
	clean_tw.tween_interval(1.2)
	clean_tw.tween_callback(spill.queue_free)


func _animate_saco_drop() -> void:
	if not is_instance_valid(contador):
		return

	# 1. Méndez se sacude el saco caliente, se desabrocha y se lo quita
	audio.play("paper_fold")
	audio.play("clink")
	var tw_c := create_tween()
	tw_c.tween_property(contador, "scale:x", 1.15, 0.14)
	tw_c.tween_property(contador, "scale:y", 0.90, 0.14)
	tw_c.tween_callback(func():
		if is_instance_valid(contador) and is_instance_valid(contador.sprite):
			contador.sprite.texture = load("res://assets/sprites/characters/contador_sin_saco_32x48.png")
	)
	tw_c.tween_property(contador, "scale", Vector2.ONE, 0.16)

	# 2. El saco nace a la altura de las manos de Méndez y se apoya en parábola en la superficie de mármol del mostrador (Y = -222)
	saco_mendez_prop.visible = true
	saco_mendez_prop.position = Vector2(1880, -178)
	saco_mendez_prop.rotation_degrees = -18.0
	saco_mendez_prop.scale = Vector2(0.65, 0.65)
	saco_mendez_prop.modulate.a = 0.6

	var tw_s := create_tween().set_parallel(true)
	tw_s.tween_property(saco_mendez_prop, "position:y", -238.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw_s.chain().tween_property(saco_mendez_prop, "position:y", -222.0, 0.24).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw_s.tween_property(saco_mendez_prop, "scale", Vector2(1.0, 1.0), 0.46)
	tw_s.tween_property(saco_mendez_prop, "rotation_degrees", 0.0, 0.46)
	tw_s.tween_property(saco_mendez_prop, "modulate:a", 1.0, 0.25)

	tw_s.chain().tween_callback(func():
		audio.play("clink")
		audio.play("ceramic")
	)

	# 3. Tras posarse el saco en el mostrador, Méndez avisa y se va al baño
	get_tree().create_timer(0.55, false).timeout.connect(_on_saco_drop_completed)


func _on_saco_drop_completed() -> void:
	if not is_instance_valid(contador):
		return
	contador.say("¡Cuídenme el saco en el mostrador! ¡Voy al baño de la galería!", 2.2)
	get_tree().create_timer(0.8, false).timeout.connect(func():
		if is_instance_valid(contador):
			contador.set_facing(CharacterNPC.Facing.DOWN)
			contador.go_to(SHOP_DOOR_INSIDE, 130.0)
			contador.arrived.connect(_on_contador_exit_to_restroom, CONNECT_ONE_SHOT)
	)


func _animate_saco_pickup() -> void:
	if not is_instance_valid(saco_mendez_prop):
		return
	# Méndez se inclina y recoge el saco del mostrador
	if is_instance_valid(contador):
		var tw_c := create_tween()
		tw_c.tween_property(contador, "position:y", SHOP_COUNTER_CUSTOMER.y - 6.0, 0.12)
		tw_c.tween_property(contador, "position:y", SHOP_COUNTER_CUSTOMER.y, 0.18)

	var tw_s := create_tween().set_parallel(true)
	tw_s.tween_property(saco_mendez_prop, "position:y", -178.0, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw_s.tween_property(saco_mendez_prop, "scale", Vector2(0.65, 0.65), 0.28)
	tw_s.tween_property(saco_mendez_prop, "modulate:a", 0.0, 0.28)

	audio.play("paper_fold")
	audio.play("clink")
	tw_s.chain().tween_callback(func():
		saco_mendez_prop.visible = false
		saco_mendez_prop.modulate.a = 1.0
		saco_mendez_prop.scale = Vector2.ONE
		saco_mendez_prop.position = Vector2(1880, -222)
		# Méndez se pone el saco y vuelve a su apariencia con terno completo
		if is_instance_valid(contador) and is_instance_valid(contador.sprite):
			contador.sprite.texture = load("res://assets/sprites/characters/contador_32x48.png")
	)


func _animate_key_return_to_pocket() -> void:
	if is_instance_valid(player):
		var tw_p := create_tween()
		tw_p.tween_property(player, "position:y", player.position.y + 6.0, 0.14)
		tw_p.tween_property(player, "position:y", player.position.y, 0.14)
	audio.play("clink")
	hud.toast("¡Fotos a escala 1:1 guardadas en el rollo de cámara!", UIKit.GOLD_BRIGHT)


func _advance_time_to_18() -> void:
	var tw_time := create_tween()
	tw_time.tween_callback(func(): hud.set_title("VIERNES  ·  EL PRADO (AV. 16 DE JULIO)  ·  17:15"))
	tw_time.tween_interval(0.25)
	tw_time.tween_callback(func(): hud.set_title("VIERNES  ·  EL PRADO (AV. 16 DE JULIO)  ·  17:45"))
	tw_time.tween_interval(0.25)
	tw_time.tween_callback(func(): hud.set_title("VIERNES  ·  EL PRADO (AV. 16 DE JULIO)  ·  18:00 (FIN DE TURNO)"))


func _deliver_mendez_coffee() -> void:
	if _mendez_coffee_delivered or v_phase != ViernesPhase.SERVIR_CAFE or is_in_cutscene():
		return
	if not tray_hud.has_item("cafe_negro") or not tray_hud.has_item("queque"):
		hud.toast("Necesitas llevar el café negro y el queque en la bandeja.", UIKit.MUTED)
		return

	_mendez_coffee_delivered = true
	if is_instance_valid(contador):
		unregister(contador)

	begin_cutscene()

	tray_hud.remove_item("cafe_negro")
	tray_hud.remove_item("queque")

	if is_instance_valid(active_bubble):
		active_bubble.queue_free()
		active_bubble = null

	# Salpicadura y manchón accidental animado
	player.stumble(0.4)
	audio.play("water_splash")
	audio.play("ceramic")
	_play_coffee_spill_animation()

	# Sobresalto de Méndez hacia atrás por el café caliente
	if is_instance_valid(contador):
		var tw_m := create_tween()
		tw_m.tween_property(contador, "position:y", SHOP_COUNTER_CUSTOMER.y + 8.0, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw_m.tween_property(contador, "position:y", SHOP_COUNTER_CUSTOMER.y, 0.18)

	say("vie_tropiezo_cafe", _on_tropiezo_done)


func _on_tropiezo_done() -> void:
	# Méndez deja el saco en el mostrador con animación orgánica
	_animate_saco_drop()


func _on_contador_exit_to_restroom(_pos: Vector2 = Vector2.ZERO) -> void:
	if is_instance_valid(contador):
		contador.visible = false
	audio.play("bell_counter")

	# Una vez que Méndez salió por completo, Doña Julia habla
	v_phase = ViernesPhase.BANO_FOTO
	_update_objective()
	_update_tray_visibility()
	say("vie_contador_al_bano", _on_contador_al_bano_done)


func _on_contador_al_bano_done() -> void:
	# El tiempo de Méndez en el baño comienza a correr inmediatamente y Samuel recupera el control
	end_cutscene()
	mendez_bano_timer = 22.0
	mendez_bano_max = 22.0
	mendez_bano_active = true
	mendez_bano_warned = false
	hud.toast("¡Méndez salió a los baños! Tienes poco tiempo. Acércate al saco y presiona [E] para fotografiar.", UIKit.GOLD_BRIGHT)


func _open_photo_minigame() -> void:
	if is_instance_valid(active_photo_mg) or _photo_minigame_running or GameManager.has_item("has_photo_key") or is_in_cutscene() or v_phase != ViernesPhase.BANO_FOTO:
		return

	_photo_minigame_running = true
	begin_cutscene()
	var mg := KEY_PHOTO_MINIGAME_SCRIPT.new()
	mg.audio = audio
	active_photo_mg = mg
	ui.add_child(mg)
	mg.set_remaining_time(mendez_bano_timer, mendez_bano_max)
	mg.completed.connect(_on_photo_minigame_completed)
	mg.cancelled.connect(func():
		active_photo_mg = null
		_photo_minigame_running = false
		end_cutscene()
		hud.toast("Dejaste la llave en su sitio. Puedes volver a intentarlo cuando quieras [E].", UIKit.MUTED)
	)


func _on_photo_minigame_completed(success: bool) -> void:
	active_photo_mg = null
	_photo_minigame_running = false

	if success:
		mendez_bano_active = false
		v_phase = ViernesPhase.RETORNO_MENDEZ
		if is_instance_valid(saco_mendez_prop):
			unregister(saco_mendez_prop)
		GameManager.set_item("has_photo_key", true)
		GameManager.complete_plan(&"foto_llave")
		GameManager.add_note(&"foto_escala_llave", "Foto nítida a escala 1:1 de frente y dorso de la llave maestra sobre la plantilla milimetrada.", "plan", "Cámara de Samuel")
		audio.play("ting")
		set_objective("Guarda la cámara. Méndez regresa del baño...")
		clear_guide()
		# Mantenemos cutscene activa para impedir cualquier interacción mientras Méndez vuelve
		say("vie_foto_lista", _on_photo_sequence_complete)
	else:
		mendez_bano_active = false
		end_cutscene()
		say("vie_descubierto_panico", _on_photo_panico_done)


func _on_photo_panico_done() -> void:
	GameManager.add_suspicion(35.0)
	hud.toast("¡Méndez casi te descubre! Inténtalo de nuevo con mayor rapidez.", UIKit.RED)
	# Reiniciar el temporizador para la segunda oportunidad
	mendez_bano_timer = 20.0
	mendez_bano_active = true
	mendez_bano_warned = false


func _on_mendez_bano_timeout() -> void:
	if not is_inside_shop or v_phase != ViernesPhase.BANO_FOTO:
		return
	mendez_bano_active = false
	audio.play("bell_counter")
	if is_instance_valid(contador):
		contador.position = SHOP_DOOR_INSIDE
		contador.visible = true
		if is_instance_valid(contador.sprite):
			contador.sprite.texture = load("res://assets/sprites/characters/contador_sin_saco_32x48.png")
		contador.set_facing(CharacterNPC.Facing.UP)
		contador.say("¡Muchacho! ¿Qué haces ahí parado? Pensé que te habías llevado mi saco...", 2.2)
	say("vie_descubierto_panico", func():
		GameManager.add_suspicion(35.0)
		hud.toast("¡Méndez regresó antes de que fotografiaras la llave! No te demores.", UIKit.RED)
		if is_instance_valid(contador):
			contador.say("Iré a buscar la llave del conserje... cuiden el saco.", 2.0)
			get_tree().create_timer(1.2, false).timeout.connect(func():
				if is_instance_valid(contador):
					contador.set_facing(CharacterNPC.Facing.DOWN)
					contador.go_to(SHOP_DOOR_INSIDE, 130.0)
					contador.arrived.connect(_on_contador_exit_to_restroom, CONNECT_ONE_SHOT)
			)
	)


func _on_photo_sequence_complete() -> void:
	_animate_key_return_to_pocket()

	# Méndez reingresa por la puerta principal de la cafetería (en camisa)
	if is_instance_valid(contador):
		contador.position = SHOP_DOOR_INSIDE
		contador.visible = true
		if is_instance_valid(contador.sprite):
			contador.sprite.texture = load("res://assets/sprites/characters/contador_sin_saco_32x48.png")
		audio.play("bell_counter")
		contador.say("¡Maldita sea! ¡El baño de la galería está trancado con candado!", 2.2)
		contador.go_to(SHOP_COUNTER_CUSTOMER, 135.0)
		contador.arrived.connect(_on_contador_returned_angry, CONNECT_ONE_SHOT)
	else:
		_on_mendez_depart()


func _on_contador_returned_angry(_pos: Vector2 = Vector2.ZERO) -> void:
	if not is_instance_valid(contador):
		return
	contador.set_facing(CharacterNPC.Facing.UP)
	contador.say("¡Qué pésimo servicio! Me voy volando con la camisa manchada a Pura Pura.", 2.2)
	get_tree().create_timer(1.8, false).timeout.connect(func():
		if not is_instance_valid(contador):
			return
		contador.say("Aquí está lo del café y dos pesos de propina por el susto.", 1.8)
		if not GameManager.has_item("mendez_tip_paid"):
			GameManager.set_item("mendez_tip_paid", true)
			GameManager.add_money(2)
		audio.play("coins")
		_animate_saco_pickup()
		get_tree().create_timer(1.1, false).timeout.connect(_on_mendez_depart)
	)


func _on_mendez_depart() -> void:
	# Méndez sale de la tienda apurado hacia la puerta
	if is_instance_valid(contador):
		contador.set_facing(CharacterNPC.Facing.DOWN)
		contador.go_to(SHOP_DOOR_INSIDE, 140.0)
		contador.arrived.connect(_on_mendez_departed_door, CONNECT_ONE_SHOT)

	# La vagoneta y el escolta se marchan
	if is_instance_valid(vagoneta_valdivia_prop):
		var tw_vag := create_tween()
		tw_vag.tween_property(vagoneta_valdivia_prop, "position:x", 3300.0, 3.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw_vag.tween_callback(vagoneta_valdivia_prop.queue_free)
	if is_instance_valid(escolta_viernes):
		escolta_viernes.queue_free()

	# El Varita regresa a su puesto en el cruce central respetando el paso peatonal
	if is_instance_valid(varita):
		varita.go_to(Vector2(1600, 236), 100.0)
		varita.arrived.connect(_on_varita_return_at_crossing, CONNECT_ONE_SHOT)


func _on_mendez_departed_door(_pos: Vector2 = Vector2.ZERO) -> void:
	audio.play("bell_counter")
	if is_instance_valid(contador):
		contador.queue_free()
		contador = null

	# SOLO TRAS LA SALIDA COMPLETA DE MÉNDEZ:
	# 1. El reloj avanza a las 18:00
	_advance_time_to_18()

	# 2. Termina la cinemática de retorno
	end_cutscene()

	# 3. Doña Julia le habla a Samuel felicitándolo y dando fin al turno
	get_tree().create_timer(0.4, false).timeout.connect(func():
		if is_instance_valid(julia):
			julia.set_facing(CharacterNPC.Facing.SIDE, true)
		say("vie_julia_despacho", _on_julia_despacho_done)
	)


func _on_varita_return_at_crossing(_pos: Vector2 = Vector2.ZERO) -> void:
	if not is_instance_valid(varita):
		return
	if intersections.size() > 1:
		intersections[1].request_pedestrian_phase()
	_poll_varita_cross_south()


func _poll_varita_cross_south() -> void:
	if not is_instance_valid(varita):
		return
	if intersections.size() > 1 and intersections[1].pedestrian_walk_allowed():
		varita.go_to(varita_original_pos, 100.0)
		varita.arrived.connect(_on_varita_returned_south, CONNECT_ONE_SHOT)
	else:
		get_tree().create_timer(0.2).timeout.connect(_poll_varita_cross_south)


func _on_varita_returned_south(_pos: Vector2 = Vector2.ZERO) -> void:
	if is_instance_valid(varita):
		varita.set_facing(CharacterNPC.Facing.DOWN)
	_update_varita_interaction()


func _on_julia_despacho_done() -> void:
	GameManager.pay_cafe_wage(GameManager.Day.VIERNES)
	hud.toast("Julia te paga 50 Bs. por tu segundo turno y el cierre.", UIKit.GOLD_BRIGHT)
	v_phase = ViernesPhase.DESPACHO_JULIA
	_update_objective()
	_update_tray_visibility()
	hud.toast("Terminó tu turno de la tarde. Sal a El Prado a tomar aire y merendar.", UIKit.GOLD_BRIGHT)


func _buy_merienda_api() -> void:
	if v_phase != ViernesPhase.MERIENDA_PRADO or _merienda_comprada or is_in_cutscene():
		return
	if GameManager.money_bs >= 5:
		_merienda_comprada = true
		GameManager.add_money(-5)
		GameManager.set_item("merienda_viernes", true)
		GameManager.add_energy(60.0)
		audio.play("coins")
		audio.play("ting")
		say("vie_merienda_comprada", _on_merienda_comprada_done)
	else:
		hud.toast("Necesitas 5 Bs. para comprar el api y el pastel.", UIKit.RED)


func _on_merienda_comprada_done() -> void:
	v_phase = ViernesPhase.BANCA_TIME_LAPSE
	_update_objective()
	hud.toast("Tienes tu merienda caliente (+60 Energía). Siéntate en una banca de la Alameda a descansar.", UIKit.GOLD_BRIGHT)


## Gancho cuando Samuel se sienta en una banca de La Alameda
func on_sat_down() -> void:
	super.on_sat_down()
	if v_phase == ViernesPhase.BANCA_TIME_LAPSE and not is_inside_shop:
		_start_merienda_timelapse()


func _start_merienda_timelapse() -> void:
	if _timelapse_started or v_phase != ViernesPhase.BANCA_TIME_LAPSE:
		return
	_timelapse_started = true
	begin_cutscene()
	say("vie_merienda_banca", _run_nightfall_timelapse, false)


func _run_nightfall_timelapse() -> void:
	# Secuencia de Time-lapse de 18:00 a 19:00 (anochecer urbano natural)
	var tw := create_tween()
	# 18:00 -> 18:30 (Atardecer a Crepúsculo)
	tw.tween_interval(0.8)
	tw.tween_callback(func():
		hud.set_title("VIERNES  ·  EL PRADO (AV. 16 DE JULIO)  ·  18:30 (CREPÚSCULO)")
	)
	tw.tween_property(night_modulate, "color", Color(0.78, 0.72, 0.76, 1.0), 1.2)

	# 18:30 -> 18:45: Se encienden las luces urbanas
	tw.tween_interval(0.6)
	tw.tween_callback(func():
		_activate_night_lighting()
		hud.set_title("VIERNES  ·  EL PRADO (AV. 16 DE JULIO)  ·  18:45")
	)
	tw.tween_property(night_modulate, "color", Color(0.70, 0.67, 0.74, 1.0), 1.0)

	# 18:45 -> 19:00: Noche plena pero muy bien iluminada de forma natural
	tw.tween_interval(0.6)
	tw.tween_callback(func():
		hud.set_title("VIERNES  ·  EL PRADO (AV. 16 DE JULIO)  ·  19:00 (NOCHE)")
	)
	tw.tween_property(night_modulate, "color", Color(0.64, 0.62, 0.72, 1.0), 1.0)

	# Fin del time-lapse: Samuel se levanta y se activa rumbo a Calle Linares
	tw.tween_interval(0.8)
	tw.tween_callback(_on_timelapse_completed)


func _on_timelapse_completed() -> void:
	end_cutscene()
	if is_instance_valid(player) and player.sitting:
		player.stand_up()
	v_phase = ViernesPhase.RUMBO_PARAGUAS
	_update_objective()
	say("vie_hora_paraguas", func():
		hud.toast("¡Son las 19:00! Dirígete al extremo oeste hacia la Calle de los Paraguas.", UIKit.GOLD_BRIGHT)
	)


func _exit_to_calle_linares() -> void:
	if _exiting_level or v_phase != ViernesPhase.RUMBO_PARAGUAS:
		return
	_exiting_level = true
	v_phase = ViernesPhase.CLOSE
	_update_objective()
	_update_tray_visibility()
	hud.toast("Rumbo a Calle Linares · Mercado de las Brujas...", UIKit.GOLD)
	complete_stage()
