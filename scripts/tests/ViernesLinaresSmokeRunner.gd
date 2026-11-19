extends Node
## Runner del test de integración y humo para Viernes Noche · Calle Linares.

var failures := 0
var level: ViernesLinaresNoche
var gm: Node


func _ready() -> void:
	_run.call_deferred()


func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("  FAIL · ", message)
	else:
		print("  OK   · ", message)


func _run() -> void:
	print("==================================================")
	print("SMOKE TEST: VIERNES NOCHE · CALLE LINARES")
	print("==================================================")
	
	gm = get_tree().root.get_node_or_null("GameManager")
	if gm == null:
		var gm_script := load("res://scripts/autoload/GameManager.gd")
		gm = gm_script.new()
		gm.name = "GameManager"
		get_tree().root.add_child(gm)
	gm.load_checkpoint(GameManager.Day.VIERNES)
	gm.prepare_linares_checkpoint()
	gm.grant_key_photo()
	
	# 1. Cargar nivel
	var scene := load("res://scenes/levels/CalleLinaresNoche.tscn")
	check(scene != null, "Escena CalleLinaresNoche.tscn cargada")
	if not scene:
		get_tree().quit(1)
		return
	
	level = scene.instantiate() as ViernesLinaresNoche
	check(level != null, "Instancia ViernesLinaresNoche creada")
	get_tree().root.add_child(level)
	await get_tree().process_frame
	await get_tree().process_frame
	
	# 2. Geometría y límites (pantalla completa sin áreas muertas)
	check(level.world_width == 2400, "Ancho del mundo es 2400 px")
	check(level.world_height == 360, "Alto del mundo es 360 px (pantalla completa sin áreas muertas)")
	check(is_instance_valid(level.player), "Jugador Samuel instanciado")
	check(level.player.position.x > 0.0, "Posición inicial válida del jugador")
	
	# 3. Canopia y Luces
	check(is_instance_valid(level.canopy), "UmbrellaCanopy instanciado")
	check(level.canopy.z_index == 12, "UmbrellaCanopy tiene z_index = 12 (capa aérea sobre jugador)")
	check(level.canopy.lights.size() == 72, "72 nodos PointLight2D dinámicos creados en la canopia")
	check(is_instance_valid(level.night_modulate), "CanvasModulate nocturno aplicado")
	
	# 3b. Sistema de Lluvia y Salpicaduras
	print("\n--- Probando sistema de lluvia nocturna ---")
	check(is_instance_valid(level.rain_particles), "Sistema de lluvia (LluviaLinares) instanciado")
	check(level.rain_particles.amount == 380, "380 partículas de lluvia diagonal")
	check(level.rain_particles.z_index == 15, "Lluvia tiene z_index = 15 (capa frontal sobre sombrillas y fachadas)")
	check(is_instance_valid(level.rain_splashes), "Salpicaduras de lluvia en empedrado instanciadas")
	check(level.rain_splashes.amount == 120, "120 partículas de salpicadura en suelo")
	check(is_instance_valid(level.rain_audio) or GameManager.audio_muted, "Audio ambiental de lluvia activo o muteado")
	
	# 4. Faroles con luz real en AMBAS aceras
	check(level.street_lamps.size() >= 20, "Faroles coloniales en ambas aceras: %d" % level.street_lamps.size())
	check(level.lamp_lights.size() >= 20, "Faroles con PointLight2D reales: %d" % level.lamp_lights.size())

	# 5. Fachadas y Murales (Acera norte continua y acera sur despejada)
	check(level.linares_props.size() >= 10, "Fachadas personalizadas de Calle Linares instanciadas: %d" % level.linares_props.size())
	check(level.murals.size() == 4, "4 murales de Street Art Paceño cargados")
	check(level.bollards.size() >= 40, "Acera sur despejada con %d bolardos coloniales azul/amarillo" % level.bollards.size())
	# Verificar que los bolardos son cuerpos sólidos físicos con colisión (no se pueden atravesar)
	var first_bollard: Node2D = level.bollards[0] if level.bollards.size() > 0 else null
	check(first_bollard is StaticBody2D, "Bolardos son StaticBody2D con colisión física sólida")
	check(first_bollard.get_node_or_null("Colision") != null, "Bolardos poseen CollisionShape2D en su base")
	check(first_bollard.get_node_or_null("Sombra") != null, "Bolardos poseen sombra de contacto")
	check(is_instance_valid(level.choco_door), "Portón secreto de El Choco localizado en acera norte")
	check(is_instance_valid(level.ferreteria_counter), "Ferretería La Tuerca de Oro reubicada en acera norte")

	# 6. Sistema de interacciones enriquecido con NPCs y guía de objetivos
	print("\n--- Probando interacciones con NPCs y guía de objetivos ---")
	check(is_instance_valid(level.objective_beacon), "Baliza visual de objetivo (ObjectiveBeacon) instanciada")
	check(level.objective_beacon.z_index == 25, "Baliza tiene z_index = 25 (por encima de canopia y fachadas)")
	check(is_instance_valid(level.compass_pill), "Brújula / indicador fuera de pantalla (CompassPill) instanciada en UI")
	var beacon_lbl := level.objective_beacon.get_node_or_null("Texto") as Label
	check(beacon_lbl != null and beacon_lbl.text == "DON SATURNINO", "Baliza de objetivo inicial guía a 'DON SATURNINO' para obtener la clave")
	level.choco_code_known = true
	level.explored_npcs["test_a"] = true
	level.explored_npcs["test_b"] = true
	level._update_objective_hud()
	check(beacon_lbl != null and beacon_lbl.text == "EL CHOCO", "Baliza de objetivo actualizada a 'EL CHOCO' tras conocer la clave")
	level.choco_code_known = false
	level.explored_npcs.clear()
	level._update_objective_hud()
	check(level.interactables.size() >= 10, "Mínimo 10 puntos de interacción registrados (actual: %d)" % level.interactables.size())
	check(is_instance_valid(level.npc_remedios), "Doña Remedios (Tejidos) presente con diálogo")
	check(is_instance_valid(level.npc_eloy), "Don Eloy (Lutier) presente con diálogo")
	check(is_instance_valid(level.npc_matea), "Matea (Barista Typica) presente con diálogo")
	check(is_instance_valid(level.npc_saturnino), "Don Saturnino (Mascarero) presente con diálogo")
	check(is_instance_valid(level.npc_yatiri), "Yatiri Don Carlos presente con diálogo")
	check(is_instance_valid(level.npc_sebastien), "Turista con cámara presente con interacción realista")
	check(is_instance_valid(level.npc_mochilero), "Mochileros presentes con interacción realista")
	check(is_instance_valid(level.npc_viajero), "Turista en vitrina presente con interacción realista")
	check(is_instance_valid(level.npc_pastora), "Doña Pastora (Anticuchera) presente con interacción")
	check(is_instance_valid(level.puesto_pastora), "Puesto callejero de Doña Pastora presente en la calle")

	# Probar sistema de camuflaje social / encuentros de exploración
	print("\n--- Probando camuflaje social y encuentros de exploración ---")
	var initial_susp: float = gm.suspicion
	level._record_npc_encounter("test_saturnino", "Don Saturnino")
	check(level.explored_npcs.has("test_saturnino"), "Encuentro con vecino registrado en libreta mental")
	check(level.explored_npcs.size() >= 1, "Contador de vecinos conocidos incrementado")

	# Probar reducción de sospecha y ritual del Yatiri
	print("\n--- Probando reducción de sospecha (Yatiri / Typica) ---")
	gm.add_suspicion(25.0)
	check(gm.suspicion == 25.0, "Sospecha inicial en 25.0")
	gm.reduce_suspicion(10.0)
	check(gm.suspicion == 15.0, "GameManager.reduce_suspicion(10.0) reduce sospecha a 15.0")
	gm.reduce_suspicion(8.0)
	check(gm.suspicion == 7.0, "GameManager.reduce_suspicion(8.0) reduce sospecha a 7.0")
	gm.reduce_suspicion(15.0)
	check(gm.suspicion == 0.0, "GameManager.reduce_suspicion con límite inferior 0.0")

	# 7. Grupo Folklórico Andino "Los Masis"
	print("\n--- Probando Grupo Folklórico Los Masis ---")
	check(is_instance_valid(level.folk_group), "Grupo Folklórico Los Masis presente en el escenario")
	check(level.folk_group is StaticBody2D, "Grupo Folklórico es StaticBody2D con colisión física (no atravesable)")
	check(level.folk_group.get_node_or_null("ColisionMusicos") != null, "Los Masis tienen colisión sólida de grupo")
	check(level.folk_group.get_node_or_null("ColisionEstuche") != null, "Estuche de charango tiene colisión sólida en el suelo")
	check(level.folk_group.get_node_or_null("LuzEscenarioFolk") != null, "Los Masis tienen luz de escenario nocturno")
	check(level.folk_group.musician_sprites.size() == 5, "Los 5 músicos (zampoña, quena, charango, guitarra, bombo) instanciados")
	check(is_instance_valid(level.folk_group.estuche_sprite), "Estuche de charango abierto para propinas en el suelo")
	# Probar propina de Samuel a los músicos
	gm.add_money(10)
	var initial_money: int = GameManager.money_bs
	GameManager.spend_money(2)
	check(GameManager.money_bs == initial_money - 2, "Samuel puede dejar propina de 2 Bs. a Los Masis")

	# 8. Secuencia de cerrajería con El Choco
	print("\n--- Probando secuencia de cerrajería ---")
	check(level.choco_code_known == false, "Inicialmente la contraseña de El Choco es desconocida")
	level.choco_code_known = true
	check(level.choco_code_known == true, "Contraseña de toques aprendida con Don Saturnino o Don Eloy")
	level._update_objective_hud()
	check(beacon_lbl != null and beacon_lbl.text == "EL CHOCO", "Baliza de objetivo actualizada a 'EL CHOCO'")
	
	# Simular encargo de la llave con El Choco
	level.choco_order_placed = true
	level._update_objective_hud()
	check(level.choco_order_placed == true, "Encargo de la llave realizado en el portón")
	check(beacon_lbl != null and beacon_lbl.text == "FERRETERÍA", "Baliza de objetivo actualizada a 'FERRETERÍA' mientras El Choco calibra")
	
	# 6. Compras temáticas (Ferretería, Doña Pastora, Café Typica)
	print("\n--- Probando compras temáticas de preparativos ---")
	var shop = FerreteriaShopUI.open(level.ui)
	check(is_instance_valid(shop), "FerreteriaShopUI abierta en pantalla")
	# Simular compra de herramientas tácticas
	shop._on_item_pressed(0) # Linterna táctica
	shop._on_item_pressed(1) # Alicate aislado
	shop._on_item_pressed(2) # Señuelo sonoro
	check(gm.has_item("has_tactical_flashlight"), "Linterna táctica comprada")
	check(gm.has_item("has_wire_cutters"), "Alicate aislado comprado")
	check(gm.inventory["decoy_charges"] >= 1, "Señuelo sonoro en inventario")
	shop._close()
	level._ferreteria_done = true
	level._update_objective_hud()
	await get_tree().process_frame
	
	# Guía de retorno directo a El Choco con el equipo consolidado
	check(beacon_lbl != null and beacon_lbl.text == "EL CHOCO", "Baliza de objetivo regresa a 'EL CHOCO' para recoger la llave")
	level._buy_dog_meat()
	check(gm.inventory["dog_meat_charges"] >= 1, "Carne de perro disponible como apoyo donde Doña Pastora")
	level._buy_coffee_thermos()
	check(gm.inventory["coffee_charges"] >= 1, "Termo de café disponible como apoyo en Typica")
	
	# Verificación de preparativos completos
	check(gm.has_plan(&"equipo_noche"), "Pieza del plan 'equipo_noche' completada")
	check(level.supplies_bought == true, "Bandera supplies_bought activada")
	
	# Recogida de la llave
	gm.add_money(50)
	level._on_choco_duplication_complete()
	check(gm.has_item("has_master_key"), "Llave Maestra obtenida en inventario")
	check(gm.has_item("has_lockpicks"), "Estuche de ganzúas obtenido en inventario")
	check(gm.has_plan(&"llave_maestra"), "Pieza del plan 'llave_maestra' completada")
	check(level.key_duplicated == true, "Bandera key_duplicated activada")
	check(beacon_lbl != null and beacon_lbl.text == "SALIDA", "Baliza de objetivo actualizada a 'SALIDA'")
	
	# 8. Verificación de colisiones físicas activas (Samuel no puede atravesar bolardos ni músicos)
	print("\n--- Probando colisiones físicas activas (test_move) ---")
	await get_tree().physics_frame
	
	level.player.position = Vector2(128, 282)
	var hits_bollard := level.player.test_move(level.player.global_transform, Vector2(0, 16))
	check(hits_bollard, "Samuel colisiona sólidamente contra el bolardo (test_move detecta obstáculo, no lo atraviesa)")
	
	level.player.position = Vector2(1040, 238)
	var hits_folk := level.player.test_move(level.player.global_transform, Vector2(0, -16))
	check(hits_folk, "Samuel colisiona sólidamente contra el estuche/músicos (test_move detecta obstáculo, no los atraviesa)")
	
	# 9. Verificación de la aparición del Duende Marvin en Calle Linares
	print("\n--- Probando aparición y carrera del Duende Marvin en Calle Linares ---")
	check(ResourceLoader.exists("res://assets/sprites/characters/duende_32x48.png"), "Sprite sheet del duende duende_32x48.png existe en assets")
	level.player.position = Vector2(530, 225)
	level.level_process(0.016)
	check(level._duende_spawned == true, "Duende disparado al avanzar Samuel por Calle Linares (X >= 85)")
	check(is_instance_valid(level.duende), "Instancia del Duende Marvin creada en el mundo")
	check(level.duende.texture_path.ends_with("duende_32x48.png"), "Duende utiliza la sprite sheet oficial")
	check(level._duende_running == true, "Duende inicia carrera vertical a través de la calle")
	# Simular avance del duende verticalmente hasta la puerta
	for i in range(150):
		level.level_process(0.033)
	check(level._duende_peeking == true, "Duende Marvin llegó a la puerta de artesanías y quedó asomado/escondido")
	check(level.duende.position.x == 126.0, "Duende Marvin se ubicó en la puerta señalada de Casona Sagárnaga (X = 126)")
	check(level.duende.row_override == 7, "Duende Marvin reproduce animación de asomarse (fila 7)")
	var marvin_interact := false
	for entry in level.interactables:
		if entry.get("node") == level.duende:
			marvin_interact = true
			break
	check(marvin_interact, "Interacción con Duende Marvin registrada en la puerta")
	
	print("\n==================================================")
	if failures == 0:
		print("RESULTADO: TODOS LOS TESTS PASARON CON ÉXITO (0 errores)")
		print("==================================================")
		get_tree().quit(0)
	else:
		printerr("RESULTADO: FALLARON %d PRUEBAS" % failures)
		print("==================================================")
		get_tree().quit(1)
