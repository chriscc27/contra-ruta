extends SabadoBase
## Entrada al depósito por los antiguos rieles de carga.

var searchlight_north: Searchlight
var searchlight_south: Searchlight
var fuse_north: FuseBox
var fuse_south: FuseBox
var guard: NightGuard
var exit_marker: Node2D


func _init() -> void:
	stage_title = "SÁBADO  ·  PURA PURA  ·  02:10"
	dialogue_file = "res://data/dialogues/sabado.json"
	music_track = "res://assets/audio/music/Sombras en Linares.mp3"


func map_rows() -> PackedStringArray:
	var rows := PackedStringArray()
	for y in 22:
		var row := ""
		for x in 32:
			var cell := "."
			if y < 3:
				cell = "^"
			elif y < 5 or y == 21 or x == 0 or x == 31:
				cell = "B"
			elif y == 10 or y == 17:
				cell = "-"
			elif y == 18 and x == 2:
				cell = "@"
			row += cell
		rows.append(row)
	return rows


func build_level() -> void:
	add_night_prop("oficinas_fachada", Vector2(800, 240), Vector2(256, 24))
	add_night_prop("vagon_carga", Vector2(256, 448), Vector2(152, 24))
	add_night_prop("vagon_plataforma", Vector2(624, 568), Vector2(144, 22))
	add_night_prop("cajas_madera", Vector2(464, 384), Vector2(58, 16))
	add_night_prop("cajas_madera", Vector2(816, 480), Vector2(58, 16))
	add_night_prop("bidones", Vector2(144, 272), Vector2(44, 12))
	add_night_prop("transformador", Vector2(944, 256), Vector2(36, 12))
	add_streetlamp(Vector2(720, 264), "norte")
	add_streetlamp(Vector2(320, 390), "norte")
	add_streetlamp(Vector2(560, 520), "sur")
	add_streetlamp(Vector2(840, 420), "sur")
	searchlight_north = add_searchlight(Vector2(416, 256), "norte", Vector2.DOWN, 65, 180, 7)
	searchlight_south = add_searchlight(Vector2(864, 624), "sur", Vector2.UP, 70, 180, 8)
	add_searchlight(Vector2(160, 500), "sur", Vector2.RIGHT, 60, 160, 6.5)
	fuse_north = add_fuse_box(Vector2(80, 208), "norte")
	fuse_south = add_fuse_box(Vector2(944, 592), "sur")
	# Chatarra ruidosa y calaminas oxidadas repartidas orgánicamente por todo el depósito
	# La linterna táctica es clave para iluminar el camino y rodearlas sin hacer ruido metálico.

	# Sector 1: Rieles de entrada y terraplén sudoeste
	add_scrap_pile(Vector2(115, 550), "pile_b")            # Entre los rieles del desvío
	add_scrap_hazard(Vector2(190, 620), Vector2(240, 620))  # Calaminas caídas al sur del terraplén
	add_scrap_pile(Vector2(120, 435), "pile_a")            # Cúmulo de chapa en la grava oeste

	# Sector 2: Almacén de bidones y caseta norte (acceso al fusible norte)
	add_scrap_pile(Vector2(185, 295), "pile_b")            # Descarte de latas detrás de los bidones
	add_scrap_pile(Vector2(245, 235), "pile_a")            # Montículo de fierros en el callejón norte
	add_scrap_pile(Vector2(105, 245), "pile_b")            # Latas aplastadas junto al zócalo

	# Sector 3: Alrededores del vagón de carga (desecho de reparaciones ferroviarias)
	add_scrap_hazard(Vector2(300, 485), Vector2(350, 485))  # Chapas de zinc bajo el costado del vagón
	add_scrap_pile(Vector2(215, 415), "pile_a")            # Chatarra junto al testero oeste
	add_scrap_pile(Vector2(385, 420), "pile_b")            # Montículo de latas frente a la puerta corrediza

	# Sector 4: Patio central e intervías
	add_scrap_hazard(Vector2(490, 320), Vector2(490, 360))  # Franja vertical de chapas oxidadas
	add_scrap_pile(Vector2(535, 430), "pile_a")            # Gran cúmulo de calaminas en el patio central
	add_scrap_pile(Vector2(420, 505), "pile_b")            # Chapa doblada en el borde de los rieles

	# Sector 5: Vagón plataforma y rieles sur
	add_scrap_hazard(Vector2(550, 600), Vector2(595, 600))  # Calaminas caídas en la grava de la plataforma
	add_scrap_pile(Vector2(735, 575), "pile_a")            # Descarte metálico al este de la plataforma
	add_scrap_pile(Vector2(645, 510), "pile_b")            # Latas y fierros al norte de la plataforma

	# Sector 6: Sector este (transformador, cajas y fusible sur)
	add_scrap_hazard(Vector2(850, 500), Vector2(850, 545))  # Franja vertical entre las cajas y la cerca
	add_scrap_pile(Vector2(915, 620), "pile_a")            # Chatarra pesada junto a la torre sur
	add_scrap_pile(Vector2(910, 360), "pile_b")            # Montículo de alambre y latas en el pasaje este
	add_scrap_pile(Vector2(910, 225), "pile_a")            # Restos oxidados junto al transformador

	# Sector 7: Fachada de oficinas y zócalo norte
	add_scrap_pile(Vector2(630, 270), "pile_b")            # Descarte en el zócalo de la fachada
	add_scrap_hazard(Vector2(765, 260), Vector2(810, 260))  # Calaminas oxidadas al este del conducto
	# Múltiples patrullas coordinadas para elevar la tensión y la dificultad
	guard = add_guard("guardia_patio", [Vector2(368, 344), Vector2(880, 344), Vector2(880, 552), Vector2(368, 552)], [2.0, 2.5, 2.0, 2.5])
	add_guard("guardia_patio_vias", [Vector2(260, 480), Vector2(560, 480), Vector2(560, 580), Vector2(260, 580)], [2.0, 2.0, 2.5, 2.0])
	add_guard("guardia_patio_norte", [Vector2(360, 290), Vector2(580, 290), Vector2(580, 380), Vector2(360, 380)], [2.5, 2.0, 2.0, 2.5])
	add_guard("guardia_patio_este", [Vector2(760, 330), Vector2(910, 330), Vector2(910, 470), Vector2(760, 470)], [2.5, 2.0, 2.0, 2.5])
	# Perros guardianes: pasadizo de vagones, transformador norte, plataforma sur y acceso este
	add_guard_dog(Vector2(464, 460))
	add_guard_dog(Vector2(208, 264))
	add_guard_dog(Vector2(710, 490))
	add_guard_dog(Vector2(830, 280))
	# Entrada al despacho mediante conducto de ventilación en el zócalo de la fachada
	exit_marker = add_exit(Vector2(698, 238), "Entrar por el conducto de ventilación al despacho", [], _enter_office, 46.0, "vent")
	set_objective("Entra al despacho por el conducto. Usa los vagones como cobertura, distrae a los perros y corta los fusibles.", exit_marker, "Conducto al Despacho")
	if is_instance_valid(player):
		player.say("Pura Pura. Torrico espera afuera.", 3.5)
	hud.toast("Alumbra con [X] para ver calaminas y chatarra", UIKit.GOLD_BRIGHT)
	hud.toast("Con [Q] lanzas señuelos para distraer guardias", UIKit.GREEN)


func _enter_office() -> void:
	say("patio_salida", complete_stage)


func night_status() -> String:
	var off := int(not sector_powered("norte")) + int(not sector_powered("sur"))
	return "SECTORES APAGADOS %d/2" % off
