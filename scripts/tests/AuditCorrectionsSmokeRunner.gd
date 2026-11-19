extends Node

var failures := 0
var gm: Node

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)
	print("OK: " if ok else "FALLO: ", message)

func _ready() -> void:
	_run.call_deferred()

func _run() -> void:
	gm = get_node("/root/GameManager")
	check(not gm.persistence_enabled, "Los tests no pisan la partida real")
	gm.new_game()
	gm.add_money(14 * MartesBase.SAMUEL_CUT)
	check(gm.spend_money(10) and gm.money_bs == 4, "14 pasajeros menos el dato dejan 4 Bs.")
	gm.grant_choco_deal()
	gm.set_day(gm.Day.JUEVES)
	check(gm.pay_cafe_wage(gm.Day.JUEVES) and gm.money_bs == 54, "Primer turno: jornal de 50 Bs.")
	check(not gm.pay_cafe_wage(gm.Day.JUEVES) and gm.money_bs == 54, "No se duplica el jornal")
	gm.set_energy(0)
	gm.set_day(gm.Day.VIERNES)
	check(gm.energy == 100, "Dormir entre días recupera energía")
	gm.prepare_linares_checkpoint()
	check(gm.money_bs == 101, "Segundo turno, propina y merienda dejan 101 Bs. en Linares")
	gm.prepare_linares_checkpoint()
	check(gm.money_bs == 101, "No se duplica jornal ni propina al entrar en Linares")
	check(gm.choco_balance() == 40, "Sin adelanto se deben 40 Bs.")
	check(not gm.can_afford_optional(40), "No se gasta el presupuesto de llave y herramientas en extras")
	check(gm.spend_money(gm.choco_balance()), "Se paga el saldo completo de la llave")
	gm.grant_master_key()
	check(gm.choco_balance() == 0, "Llave entregada: saldo cero")
	for price in [15, 15, 10, 12, 8]:
		check(gm.spend_money(price), "El ingreso ganado alcanza para suministros de %d Bs." % price)
	check(gm.money_bs == 1, "La ruta completa con equipo y apoyos deja 1 Bs.")
	gm.new_game()
	gm.grant_choco_deal(10)
	check(gm.choco_balance() == 30, "Con adelanto se deben solo 30 Bs.")
	gm.load_checkpoint(gm.Day.VIERNES)
	gm.prepare_linares_checkpoint()
	gm.grant_key_photo()
	var level: Node = load("res://scenes/levels/CalleLinaresNoche.tscn").instantiate()
	add_child(level)
	await get_tree().process_frame
	level._open_ferreteria_shop()
	var shop: FerreteriaShopUI
	for child in level.ui.get_children():
		if child is FerreteriaShopUI:
			shop = child
	check(shop != null, "Se abre la tienda real")
	shop._close()
	check(not gm.has_item("has_tactical_flashlight") and not gm.has_item("has_wire_cutters") and gm.item_count("dog_meat_charges") == 0, "Cerrar la tienda no regala equipo ni carne")
	gm.money_bs = 0
	shop = FerreteriaShopUI.open(level.ui)
	shop._on_item_pressed(0)
	shop._on_item_pressed(2)
	check(not gm.has_item("has_tactical_flashlight") and gm.item_count("decoy_charges") == 0, "Sin dinero no hay herramientas ni señuelos infinitos")
	shop._close()
	level._buy_dog_meat()
	level._buy_coffee_thermos()
	check(gm.item_count("dog_meat_charges") == 0 and gm.item_count("coffee_charges") == 0, "Sin dinero no se entrega carne ni café")
	level._on_choco_duplication_complete()
	check(not gm.has_item("has_master_key"), "Sin saldo no se entrega la llave")
	gm.add_money(40)
	level._on_choco_duplication_complete()
	check(gm.has_item("has_master_key") and gm.money_bs == 0, "El Choco cobra el saldo real")
	level._on_choco_duplication_complete()
	check(gm.money_bs == 0, "Recoger de nuevo no cobra dos veces")
	level.queue_free()
	await get_tree().process_frame
	for spec in [[KEY_LEFT, "move_left"], [KEY_RIGHT, "move_right"], [KEY_UP, "move_up"], [KEY_DOWN, "move_down"], [KEY_X, "action_secondary"], [KEY_SPACE, "action_secondary"]]:
		var event := InputEventKey.new()
		event.physical_keycode = spec[0]
		event.pressed = true
		check(event.is_action_pressed(spec[1]), "Control físico: " + spec[1])
	await _check_save()
	print("AUDITORÍA CORREGIDA: %d fallos" % failures)
	get_tree().quit(1 if failures else 0)

func _check_save() -> void:
	var original_path: String = gm.save_path
	gm.save_path = "user://audit_save_%d.dat" % OS.get_process_id()
	gm.persistence_enabled = true
	gm.load_checkpoint(gm.Day.SABADO)
	gm.add_note(&"audit_note", "Una pista de prueba")
	gm.set_count("decoy_charges", 2)
	var code: Array = gm.vault_code.duplicate()
	check(gm.save_stage(1) == OK, "Se guarda de forma persistente el comienzo del tramo")
	gm.new_game()
	var saved: Dictionary = gm.saved_stage()
	check(not saved.is_empty() and saved["stage"] == 1, "La partida permanece después de reiniciar el estado")
	gm.restore(saved["state"])
	check(gm.current_day == gm.Day.SABADO and gm.money_bs == 1 and gm.item_count("decoy_charges") == 2 and gm.has_note(&"audit_note") and gm.vault_code == code, "Continúan dinero, inventario, pistas y combinación exacta")
	check(gm.save_stage(2) == OK and gm.saved_stage()["stage"] == 2, "El siguiente tramo reemplaza correctamente el guardado")
	var game: Node = load("res://scenes/core/Main.tscn").instantiate()
	add_child(game)
	await get_tree().process_frame
	game._show_title()
	check(game.ui.has_node("ContinueButton"), "El menú ofrece CONTINUAR para una partida válida")
	game._resume_game()
	await get_tree().process_frame
	check(game.level.name == "SabadoGalpon" and gm.vault_code == code, "CONTINUAR monta el tramo guardado y conserva la combinación")
	game.queue_free()
	await get_tree().process_frame
	var file := FileAccess.open(gm.save_path, FileAccess.WRITE)
	file.store_var({"version": 999})
	file.close()
	check(gm.saved_stage().is_empty(), "Un guardado incompatible no se carga")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(gm.save_path))
	gm.save_path = original_path
	gm.persistence_enabled = false
