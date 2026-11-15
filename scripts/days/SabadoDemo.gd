extends SabadoBase
## SÁBADO · Arena de demostración de SabadoBase (40×24 tiles).
## Exterior (patio con rieles, reflector + caja de fusibles, luminaria, cable de alarma,
## guardia de ronda) e interior (despacho con la Carpeta Roja y la nota de la clave, galpón
## con guardia y perro guardián, bóveda con llave maestra + SafeDial). Salida con requisitos.
## Sirve de ejemplo vivo para los tramos reales y de escenario para SabadoBaseSmoke.

var guard_patio: NightGuard
var guard_galpon: NightGuard
var searchlight: Searchlight
var fuse_box: FuseBox
var wire: AlarmWire
var dog: GuardDog
var vault_door: NightDoor
var exit_marker: Node2D


func _init() -> void:
	stage_title = "SÁBADO  ·  PURA PURA  ·  DEMO  ·  02:10"


func map_rows() -> PackedStringArray:
	return PackedStringArray([
		"^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^",
		"^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^",
		"^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^",
		"^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^",
		"BBBBBBBBBBBBBBBBBBBBBBCCCCCCCCCCCCCCCCCC",
		"BBBBBBBBBBBBBBBBBBBBBBCCCCCCCCCCCCCCCCCC",
		"....,,,...............CppppppVmmmmmmmmmm",
		"......................CppppppVmmmmmmmmmm",
		"..,,,,................CkkkkkkVmmmmmmmmmm",
		"----------------------CppppppVmmmmmmmmmm",
		"....\"\"\"...............CppppppVVVVVDVVVVV",
		"........____________..CppppppVVVVVDVVVVV",
		"........____====____..Cggggggggggggggggg",
		"........____________..Cggggggggggggggggg",
		".....~................Cggggggggggggggggg",
		"......................Cyyyyyyyyyyyyyyyyy",
		"----------------------Cggggggggggggggggg",
		"....,,,...........____Cggggggggggggggggg",
		"..................____Dggggggggggggggggg",
		".@................____Dggggggggggggggggg",
		"......................Cggggggggggggggggg",
		"...,,,,...............Cggggggggggggggggg",
		"......................Cggggggggggggggggg",
		"BBBBBBBBBBBBBBBBBBBBBBCCCCCCCCCCCCCCCCCC",
	])


func build_level() -> void:
	# Respaldo si se abre la escena suelta (F6): el equipo nocturno del Viernes.
	if not GameManager.has_plan(&"equipo_noche"):
		GameManager.load_checkpoint(GameManager.Day.SABADO)

	# --- Exterior: patio de carga ---
	add_night_prop("vagon_carga", Vector2(160, 544), Vector2(150, 22))
	add_night_prop("cajas_madera", Vector2(544, 672), Vector2(60, 14))
	add_night_prop("bidones", Vector2(616, 248), Vector2(44, 10))
	add_night_prop("caja_madera", Vector2(400, 300), Vector2(28, 10))
	add_streetlamp(Vector2(464, 236), "patio")
	searchlight = add_searchlight(Vector2(336, 470), "patio", Vector2(0.6, 1.0), 70.0, 160.0, 6.0)
	fuse_box = add_fuse_box(Vector2(80, 236), "patio")
	wire = add_alarm_wire(Vector2(656, 552), Vector2(656, 680))
	guard_patio = add_guard("guardia_patio", [Vector2(208, 392), Vector2(600, 392), Vector2(600, 520), Vector2(208, 520)], [2.5, 1.5, 2.5, 1.5])
	add_pickup("senuelo", Vector2(304, 244), "Recoger un despertador viejo", func():
		GameManager.set_count("decoy_charges", GameManager.item_count("decoy_charges") + 1)
		hud.toast("+1 señuelo", UIKit.GREEN))

	# --- Interior: despacho, bóveda y galpón ---
	add_night_prop("escritorio_valdivia", Vector2(816, 256), Vector2(90, 14))
	add_night_prop("archivador", Vector2(752, 228), Vector2(28, 10))
	add_lamp(Vector2(816, 290), 90.0, Color("ffd98a"), 1.0, "galpon")
	add_pickup("carpeta_roja", Vector2(792, 300), "Tomar la Carpeta Roja", func():
		GameManager.grant_fraud_folder()
		hud.toast("¡Carpeta Roja!", UIKit.GREEN)
		audio.play("success"))
	add_pickup("nota_clave", Vector2(852, 300), "Leer la nota de la clave", func():
		GameManager.grant_vault_note()
		hud.toast("Libreta: clave %s" % GameManager.vault_code_text(), UIKit.GREEN)
		audio.play("paper"))
	add_night_prop("casilleros_boveda", Vector2(1136, 232), Vector2(90, 12))
	add_pickup("caja_escrituras", Vector2(1104, 290), "Tomar la caja de escrituras", func():
		GameManager.grant_deeds_box()
		hud.toast("¡Escrituras y pagarés!", UIKit.GREEN)
		audio.play("success"))
	vault_door = add_door(Vector2(1104, 384), "puerta_boveda", "puerta_boveda_abierta", Vector2(32, 12))
	register(vault_door, "Abrir la bóveda", _open_vault, func() -> bool: return not vault_door.is_open, 44.0)
	add_night_prop("estante_cajas", Vector2(900, 592), Vector2(60, 14))
	add_night_prop("pallet_bultos", Vector2(1180, 600), Vector2(60, 12))
	add_lamp(Vector2(1000, 560), 130.0, Color("c8d8ff"), 0.55, "galpon")
	guard_galpon = add_guard("guardia_galpon", [Vector2(784, 464), Vector2(1216, 464), Vector2(1216, 688), Vector2(784, 688)], [2.0, 1.5, 2.0, 1.5])
	dog = add_guard_dog(Vector2(1056, 436))

	exit_marker = add_exit(Vector2(40, 680), "Salir por el hueco de la cerca", [
		["has_fraud_folder", "la Carpeta Roja"],
		["has_deeds_box", "la caja de escrituras"],
	], Callable(), 40.0, "fence_hole")

	set_objective("Demo: apaga el patio, toma la Carpeta Roja y la nota, abre la bóveda y sal.")
	say([
		{"speaker": "SAMUEL", "text": "Pura Pura, dos de la mañana. Linterna con Espacio, señuelo o carne con Q. Si corro, me escuchan."},
	])


func _open_vault() -> void:
	if not GameManager.has_item("has_master_key"):
		remind_missing(["la llave maestra de El Choco"] as Array[String])
		return
	audio.play("clink")
	open_safe_dial(GameManager.vault_code, func():
		vault_door.open("metal_door")
		hud.toast("¡La bóveda está abierta!", UIKit.GREEN))


func night_status() -> String:
	return "PATIO SIN LUZ" if not sector_powered("patio") else ""
