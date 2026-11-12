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
	searchlight_north = add_searchlight(Vector2(416, 256), "norte", Vector2.DOWN, 65, 180, 7)
	searchlight_south = add_searchlight(Vector2(864, 624), "sur", Vector2.UP, 70, 180, 8)
	fuse_north = add_fuse_box(Vector2(80, 208), "norte")
	fuse_south = add_fuse_box(Vector2(944, 592), "sur")
	add_alarm_wire(Vector2(672, 600), Vector2(752, 600))
	guard = add_guard("guardia_patio", [Vector2(368, 344), Vector2(880, 344), Vector2(880, 552), Vector2(368, 552)], [2.0, 2.5, 2.0, 2.5])
	exit_marker = add_exit(Vector2(800, 280), "Entrar al despacho de Valdivia", [], _enter_office)
	set_objective("Entra al despacho. Usa los vagones como cobertura y corta los fusibles si lo necesitas.")
	say("patio_intro")


func _enter_office() -> void:
	say("patio_salida", complete_stage)


func night_status() -> String:
	var off := int(not sector_powered("norte")) + int(not sector_powered("sur"))
	return "SECTORES APAGADOS %d/2" % off
