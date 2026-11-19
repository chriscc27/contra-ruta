extends Node
## Estado global de la semana del golpe: día actual, dinero (Bs.), sospecha, libreta e inventario.
## Se registra como autoload "GameManager" en project.godot.
##
## Conserva la API v1 (current_act, clues, collect_clue) para el prólogo mientras se migra.

signal suspicion_changed(value: float)
signal caught
signal clue_collected(clue_id: StringName)
signal money_changed(value: float)
signal note_added(entry: Dictionary)
signal day_changed(day: Day)
signal inventory_changed(item_id: String, owned: bool)
signal notebook_updated
signal energy_changed(value: float)

const MAX_SUSPICION := 100.0
const MAX_ENERGY := 100.0
const CAFE_WAGE := 50.0
const CHOCO_PRICE := 40.0
const REQUIRED_TOOLS_PRICE := 30.0

enum Day { LUNES, MARTES, MIERCOLES, JUEVES, VIERNES, SABADO, DOMINGO }
const DAY_NAMES := ["LUNES", "MARTES", "MIÉRCOLES", "JUEVES", "VIERNES", "SÁBADO", "DOMINGO"]
const DAY_TITLES := [
	"El Ultimátum",
	"Cobradores en la Mira",
	"Cazar al Cerrajero",
	"El Sobrino de la Cafetería",
	"La Foto en el Mostrador",
	"El Golpe en Pura Pura",
	"Contra-Ruta",
]

## Piezas del plan que se muestran en el tablero de Samuel (DayTransition y libreta).
const PLAN_PIECES := [
	{"id": &"dato_contador", "label": "Dónde están los pagarés y quién tiene las llaves"},
	{"id": &"sena_choco", "label": "Rasgos y seña de El Choco"},
	{"id": &"trato_choco", "label": "Trato con El Choco + plantilla milimetrada"},
	{"id": &"foto_llave", "label": "Foto a escala de la llave del Contador"},
	{"id": &"llave_maestra", "label": "Llave maestra tallada"},
	{"id": &"equipo_noche", "label": "Equipo nocturno de ferretería"},
	{"id": &"botin", "label": "Carpeta Roja + Pagarés originales"},
]

enum Act { PROLOGO, ACTO_1, ACTO_2, ACTO_3, CLIMAX, FINAL }
enum Ending { NONE, A_PONER_LA_CARA, B_CONTRARUTA, A_SISTEMA = A_PONER_LA_CARA }

var current_act: Act = Act.PROLOGO
var current_day: Day = Day.LUNES
var suspicion: float = 0.0
var energy: float = 100.0
var money_bs: float = 0.0
var trailer_mode: bool = false
## Pistas opcionales heredadas de la v1 (ver docs/HISTORIA.md).
var clues: Dictionary = {}
## Libreta de Samuel: { "id", "category", "text", "source", "reliable" }.
var notebook_entries: Array[Dictionary] = []
## Piezas del plan completadas (ids de PLAN_PIECES).
var plan: Dictionary = {}
var inventory: Dictionary = {}
var ending: Ending = Ending.NONE
## Clave semanal de la bóveda de Pura Pura (4 dígitos 0-9). Se sortea en new_game().
var vault_code: Array[int] = [0, 0, 0, 0]
var save_path := "user://contra_ruta_save.dat"
## Las pruebas lanzadas con --script nunca pisan la partida de la persona.
var persistence_enabled := not ("--script" in OS.get_cmdline_args() or "-s" in OS.get_cmdline_args())

## Id de la nota de la libreta con la clave de la bóveda (la usa SafeDial).
const VAULT_NOTE_ID := &"clave_boveda"


func _init() -> void:
	_reset_inventory()
	_roll_vault_code()


func _reset_inventory() -> void:
	inventory = {
		"chamarra": false,
		"aviso_embargo": false,
		"has_mm_template": false,
		"saw_contador_key": false,
		"has_photo_key": false,
		"has_master_key": false,
		"has_lockpicks": false,
		"has_tactical_flashlight": false,
		"has_wire_cutters": false,
		"decoy_charges": 0,
		"dog_meat_charges": 0,
		"coffee_charges": 0,
		"has_fraud_folder": false,
		"has_deeds_box": false,
	}


# --- Inventario e ítems -----------------------------------------------------

func set_item(item_id: String, owned: bool = true) -> void:
	if inventory.get(item_id, false) == owned:
		return
	inventory[item_id] = owned
	inventory_changed.emit(item_id, owned)


func has_item(item_id: String) -> bool:
	var value: Variant = inventory.get(item_id, false)
	if value is int or value is float:
		return value > 0
	return bool(value)


## Consumibles (decoy_charges, dog_meat_charges): cantidad actual.
func item_count(item_id: String) -> int:
	var value: Variant = inventory.get(item_id, 0)
	if value is bool:
		return 1 if value else 0
	return int(value)


func set_count(item_id: String, amount: int) -> void:
	amount = maxi(0, amount)
	inventory[item_id] = amount
	inventory_changed.emit(item_id, amount > 0)


## Gasta una carga de un consumible. Devuelve false si no quedaba ninguna.
func use_charge(item_id: String) -> bool:
	var n := item_count(item_id)
	if n <= 0:
		return false
	set_count(item_id, n - 1)
	return true


# --- Sospecha ---------------------------------------------------------------

func add_suspicion(amount: float) -> void:
	if trailer_mode:
		return
	suspicion = clampf(suspicion + amount, 0.0, MAX_SUSPICION)
	suspicion_changed.emit(suspicion)
	if suspicion >= MAX_SUSPICION:
		caught.emit()


func reduce_suspicion(amount: float) -> void:
	add_suspicion(-absf(amount))


func reset_suspicion() -> void:
	suspicion = 0.0
	suspicion_changed.emit(suspicion)


# --- Energía ----------------------------------------------------------------

func set_energy(val: float) -> void:
	energy = clampf(val, 0.0, MAX_ENERGY)
	energy_changed.emit(energy)


func add_energy(amount: float) -> void:
	set_energy(energy + amount)


func reset_energy() -> void:
	set_energy(MAX_ENERGY)


# --- Dinero -----------------------------------------------------------------

func add_money(amount: float) -> void:
	money_bs = maxf(0.0, money_bs + amount)
	money_changed.emit(money_bs)


## Devuelve false si no alcanza (no descuenta nada).
func spend_money(amount: float) -> bool:
	if amount < 0.0 or money_bs < amount:
		return false
	money_bs -= amount
	money_changed.emit(money_bs)
	return true


func pay_cafe_wage(day: Day) -> bool:
	var id := "wage_jueves" if day == Day.JUEVES else "wage_viernes"
	if has_item(id):
		return false
	set_item(id, true)
	add_money(CAFE_WAGE)
	return true


func choco_balance() -> float:
	if has_item("has_master_key"):
		return 0.0
	return maxf(0.0, CHOCO_PRICE - float(inventory.get("choco_advance_paid", 0)))


func prepare_linares_checkpoint() -> void:
	grant_key_photo()
	pay_cafe_wage(Day.VIERNES)
	if not has_item("mendez_tip_paid"):
		set_item("mendez_tip_paid", true)
		add_money(2)
	if not has_item("merienda_viernes") and spend_money(5):
		set_item("merienda_viernes", true)


## Las compras opcionales nunca consumen el dinero de las obligaciones del plan.
func optional_reserve() -> float:
	if current_day >= Day.SABADO:
		return 0.0
	var needed := 0.0 if has_item("has_master_key") else choco_balance()
	if not has_item("has_tactical_flashlight"):
		needed += 15.0
	if not has_item("has_wire_cutters"):
		needed += 15.0
	if not has_item("merienda_viernes"):
		needed += 5.0
	var future_wages := 0.0
	if current_day <= Day.JUEVES and not has_item("wage_jueves"):
		future_wages += CAFE_WAGE
	if current_day <= Day.VIERNES and not has_item("wage_viernes"):
		future_wages += CAFE_WAGE
	return maxf(0.0, needed - future_wages)


func can_afford_optional(amount: float) -> bool:
	return amount >= 0.0 and money_bs - amount >= optional_reserve()


func format_money(amount: float = -1.0) -> String:
	var val: float = money_bs if amount < 0.0 else amount
	if is_zero_approx(fmod(val, 1.0)):
		return "%d Bs." % int(val)
	return "%.2f Bs." % val


# --- Libreta ----------------------------------------------------------------

func add_note(id: StringName, text: String, category := "pista", source := "", reliable := true) -> void:
	if has_note(id):
		return
	var entry := {"id": id, "category": category, "text": text, "source": source, "reliable": reliable}
	notebook_entries.append(entry)
	note_added.emit(entry)
	notebook_updated.emit()


func add_notebook_entry(entry_id: String, title: String, detail: String) -> void:
	for entry in notebook_entries:
		if entry.get("id", "") == entry_id:
			return
	notebook_entries.append({
		"id": entry_id,
		"title": title,
		"detail": detail,
		"category": "lunes",
		"text": "%s: %s" % [title, detail],
	})
	notebook_updated.emit()


func has_note(id: StringName) -> bool:
	for entry in notebook_entries:
		if entry["id"] == id:
			return true
	return false


func notes_in(category: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry in notebook_entries:
		if entry.get("category", "") == category:
			result.append(entry)
	return result


func complete_plan(id: StringName) -> void:
	plan[id] = true


func has_plan(id: StringName) -> bool:
	return plan.get(id, false)


# --- Calendario -------------------------------------------------------------

func set_day(day: Day) -> void:
	if current_day == day:
		return
	current_day = day
	reset_energy()
	day_changed.emit(day)


func day_name(day: Day = current_day) -> String:
	return DAY_NAMES[day]


## Días que faltan para el remate del domingo 07:00.
func days_left(day: Day = current_day) -> int:
	return Day.DOMINGO - day


# --- Pistas v1 --------------------------------------------------------------

func collect_clue(clue_id: StringName) -> void:
	if clues.has(clue_id):
		return
	clues[clue_id] = true
	clue_collected.emit(clue_id)


func clue_count() -> int:
	return clues.size()


# --- Partida ----------------------------------------------------------------

## Estado acumulado con el que se entra a cada día desde el menú de capítulos
## Ruta de referencia sin gastos de paseo: 14 pasajeros × 1 - dato 10 = 4 Bs.
## Jueves 4; Viernes 54 tras jornal 50; Linares 101 tras segundo jornal,
## propina 2 y merienda 5. Llave 40 + equipo completo 60 dejan 1 Bs.
func load_checkpoint(day: Day) -> void:
	new_game()
	if day >= Day.MARTES:
		current_day = Day.MARTES
	if day >= Day.MIERCOLES:
		money_bs = 4
		grant_cobradores_intel()
		grant_choco_profile()
	if day >= Day.JUEVES:
		money_bs = 4
		grant_choco_deal()
	if day >= Day.VIERNES:
		money_bs = 54
		inventory["wage_jueves"] = true
		inventory["saw_contador_key"] = true
		add_note(&"llavero_contador", "Lic. Méndez lleva el llavero dorado con llave maestra en el bolsillo derecho del saco.", "plan", "Observado en la cafetería")
		add_note(&"rutina_contador", "Viernes 17:00 en punto pasa por su café en El Prado antes de subir al depósito de Pura Pura.", "plan", "Lic. Méndez")
	if day >= Day.SABADO:
		grant_key_photo()
		grant_master_key()
		grant_night_gear()
		inventory["wage_viernes"] = true
		inventory["merienda_viernes"] = true
		money_bs = 1
	if day >= Day.DOMINGO:
		grant_full_loot()
	current_day = day
	money_changed.emit(money_bs)


## Miércoles: trato con El Choco (plantilla milimetrada + adelanto de 10 Bs.).
func grant_choco_deal(advance_paid := 0) -> void:
	set_item("has_mm_template", true)
	inventory["choco_advance_paid"] = advance_paid
	complete_plan(&"trato_choco")
	add_note(&"choco_trato", "Llave: 40 Bs. en total. Adelanto: %d Bs.; saldo: %d Bs. Viernes 20:30, zaguán de Calle Linares." % [advance_paid, int(choco_balance())], "plan", "El Choco")


## Viernes tarde: foto a escala (cara A y B) de la llave del Contador.
func grant_key_photo() -> void:
	set_item("has_photo_key", true)
	complete_plan(&"foto_llave")
	add_note(&"foto_llave", "Foto a escala de la llave del Contador: frente y dorso, sobre la plantilla milimetrada.", "plan", "Samuel")


## Viernes noche: El Choco talla la llave maestra y suelta su estuche de ganzúas.
func grant_master_key() -> void:
	set_item("has_master_key", true)
	set_item("has_lockpicks", true)
	complete_plan(&"llave_maestra")
	add_note(&"llave_maestra", "Llave maestra de Pura Pura tallada por El Choco, con su estuche de ganzúas.", "plan", "El Choco")


## Viernes noche: compras de ferretería para el Sábado (por defecto, el equipo completo).
func grant_night_gear(tactical := true, cutters := true, decoys := 2, meat := 1, coffee := 3) -> void:
	set_item("has_tactical_flashlight", tactical)
	set_item("has_wire_cutters", cutters)
	set_count("decoy_charges", decoys)
	set_count("dog_meat_charges", meat)
	set_count("coffee_charges", coffee)
	complete_plan(&"equipo_noche")


## Nota del despacho de Valdivia con la clave semanal de la bóveda (4 dígitos).
func grant_vault_note() -> void:
	add_note(VAULT_NOTE_ID, "Clave semanal de la bóveda: %s." % vault_code_text(), "plan", "Despacho de Valdivia")


## Botín 1: la Carpeta Roja de contratos truchos.
func grant_fraud_folder() -> void:
	set_item("has_fraud_folder", true)
	_check_loot()


## Botín 2: la caja de escrituras y pagarés originales de la bóveda.
func grant_deeds_box() -> void:
	set_item("has_deeds_box", true)
	_check_loot()


## Botín completo (para entrar al Domingo): carpeta + escrituras + nota de la clave.
func grant_full_loot() -> void:
	grant_vault_note()
	grant_fraud_folder()
	grant_deeds_box()


func _check_loot() -> void:
	if has_item("has_fraud_folder") and has_item("has_deeds_box"):
		complete_plan(&"botin")


## "4 7 1 9"
func vault_code_text() -> String:
	var parts: PackedStringArray = []
	for d in vault_code:
		parts.append(str(d))
	return " ".join(parts)


func _roll_vault_code() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	vault_code.clear()
	for i in 4:
		vault_code.append(rng.randi_range(0, 9))


## Lo que Samuel escucha a los cobradores en el Obelisco (Martes).
func grant_cobradores_intel() -> void:
	add_note(&"pagares_pura_pura", "Los pagarés originales están en el depósito privado de Valdivia en Pura Pura.", "plan", "Cobradores")
	add_note(&"contador_llaves", "El Contador (Lic. Méndez) baja cada tarde a El Prado con el manojo de llaves maestras.", "plan", "Cobradores")
	complete_plan(&"dato_contador")


## Contacto y seña que vende el Lustrabotas (Martes). Los rasgos físicos se descubren hablando con los caseros en San Francisco.
func grant_choco_profile() -> void:
	complete_plan(&"sena_choco")
	add_note(&"choco_contacto", "El Choco opera en San Francisco y la Pérez. Preguntar a los caseros de la plaza para reconocerlo.", "choco", "Lustrabotas")
	add_note(&"choco_sena", "Seña: «Busco un duplicado sin factura, vengo de parte del lustrabotas del Obelisco.» Acercarse tranquilo, sin guardias mirando.", "sena", "Lustrabotas")


## Copia del estado al empezar un tramo, para reintentar sin perder ni duplicar progreso.
func snapshot() -> Dictionary:
	return {
		"day": current_day,
		"money": money_bs,
		"energy": energy,
		"notes": notebook_entries.duplicate(true),
		"plan": plan.duplicate(),
		"inventory": inventory.duplicate(),
		"clues": clues.duplicate(),
		"vault_code": vault_code.duplicate(),
		"ending": ending,
	}


func save_stage(stage_index: int) -> Error:
	if not persistence_enabled:
		return OK
	var temp_path := save_path + ".tmp"
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_var({"version": 1, "stage": stage_index, "state": snapshot()})
	var result := file.get_error()
	file.close()
	if result != OK:
		return result
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(temp_path), ProjectSettings.globalize_path(save_path))


func saved_stage() -> Dictionary:
	if not persistence_enabled or not FileAccess.file_exists(save_path):
		return {}
	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		return {}
	var payload: Variant = file.get_var(false)
	if not payload is Dictionary or payload.get("version") != 1 or not payload.get("stage") is int:
		return {}
	var state: Variant = payload.get("state")
	if not state is Dictionary:
		return {}
	for key in ["day", "money", "energy", "notes", "plan", "inventory", "clues", "vault_code", "ending"]:
		if not state.has(key):
			return {}
	if not state["day"] is int or state["day"] < 0 or state["day"] > Day.DOMINGO or payload["stage"] < 0 or payload["stage"] > 4:
		return {}
	if not (state["money"] is int or state["money"] is float) or not is_finite(float(state["money"])) or state["money"] < 0:
		return {}
	if not (state["energy"] is int or state["energy"] is float) or not is_finite(float(state["energy"])):
		return {}
	if not state["notes"] is Array or not state["plan"] is Dictionary or not state["inventory"] is Dictionary or not state["clues"] is Dictionary or not state["vault_code"] is Array:
		return {}
	if state["vault_code"].size() != 4 or not state["ending"] is int or state["ending"] < 0 or state["ending"] > Ending.B_CONTRARUTA:
		return {}
	for digit in state["vault_code"]:
		if not digit is int or digit < 0 or digit > 9:
			return {}
	for entry in state["notes"]:
		if not entry is Dictionary or not entry.has("id"):
			return {}
	return payload


func restore(snap: Dictionary) -> void:
	if snap.is_empty():
		return
	current_day = snap["day"]
	money_bs = snap["money"]
	set_energy(snap.get("energy", MAX_ENERGY))
	notebook_entries.assign(snap["notes"].duplicate(true))
	plan = snap["plan"].duplicate()
	inventory = snap["inventory"].duplicate()
	clues = snap["clues"].duplicate()
	if snap.has("vault_code"):
		vault_code.assign(snap["vault_code"])
	if snap.has("ending"):
		ending = snap["ending"]
	reset_suspicion()
	money_changed.emit(money_bs)
	notebook_updated.emit()


func new_game() -> void:
	current_act = Act.PROLOGO
	current_day = Day.LUNES
	money_bs = 0
	clues.clear()
	notebook_entries.clear()
	plan.clear()
	_reset_inventory()
	_roll_vault_code()
	ending = Ending.NONE
	reset_suspicion()
	reset_energy()
	money_changed.emit(money_bs)
	day_changed.emit(current_day)
	notebook_updated.emit()


# --- Configuración global del juego (Audio, Pantalla, Opciones) -----------------
const SETTINGS_FILE := "user://settings.cfg"

var master_volume: float = 1.0 # 0.0 .. 1.0
var music_volume: float = 0.8  # 0.0 .. 1.0
var sfx_volume: float = 1.0    # 0.0 .. 1.0
var audio_muted: bool = false
var fullscreen_enabled: bool = false
var game_cleared: bool = false

signal settings_changed


func _ready() -> void:
	load_settings()


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_FILE) == OK:
		master_volume = clampf(float(cfg.get_value("audio", "master_volume", 1.0)), 0.0, 1.0)
		music_volume = clampf(float(cfg.get_value("audio", "music_volume", 0.8)), 0.0, 1.0)
		sfx_volume = clampf(float(cfg.get_value("audio", "sfx_volume", 1.0)), 0.0, 1.0)
		audio_muted = bool(cfg.get_value("audio", "muted", false))
		fullscreen_enabled = bool(cfg.get_value("display", "fullscreen", false))
		game_cleared = bool(cfg.get_value("progress", "game_cleared", false))
	apply_settings()


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master_volume", master_volume)
	cfg.set_value("audio", "music_volume", music_volume)
	cfg.set_value("audio", "sfx_volume", sfx_volume)
	cfg.set_value("audio", "muted", audio_muted)
	cfg.set_value("display", "fullscreen", fullscreen_enabled)
	cfg.set_value("progress", "game_cleared", game_cleared)
	cfg.save(SETTINGS_FILE)
	settings_changed.emit()


func mark_game_cleared() -> void:
	game_cleared = true
	save_settings()


func is_game_cleared() -> bool:
	if game_cleared:
		return true
	if ending == Ending.A_PONER_LA_CARA or ending == Ending.B_CONTRARUTA:
		return true
	var saved := saved_stage()
	if not saved.is_empty():
		var end_val = saved.get("state", {}).get("ending", Ending.NONE)
		if end_val == Ending.A_PONER_LA_CARA or end_val == Ending.B_CONTRARUTA:
			return true
	return false


func apply_settings() -> void:
	if DisplayServer.get_name() != "headless":
		if fullscreen_enabled:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	settings_changed.emit()


func set_master_volume(vol: float) -> void:
	master_volume = clampf(vol, 0.0, 1.0)
	save_settings()


func set_music_volume(vol: float) -> void:
	music_volume = clampf(vol, 0.0, 1.0)
	save_settings()


func set_sfx_volume(vol: float) -> void:
	sfx_volume = clampf(vol, 0.0, 1.0)
	save_settings()


func set_audio_muted(m: bool) -> void:
	audio_muted = m
	save_settings()


func toggle_audio_mute() -> void:
	set_audio_muted(not audio_muted)


func set_fullscreen(fs: bool) -> void:
	fullscreen_enabled = fs
	apply_settings()
	save_settings()


func toggle_fullscreen() -> void:
	set_fullscreen(not fullscreen_enabled)


func get_music_db(base_db: float = -6.0) -> float:
	if audio_muted or master_volume <= 0.001 or music_volume <= 0.001:
		return -80.0
	var linear: float = master_volume * music_volume
	return base_db + 20.0 * (log(linear) / log(10.0))


func get_sfx_db(base_db: float = -12.0) -> float:
	if audio_muted or master_volume <= 0.001 or sfx_volume <= 0.001:
		return -80.0
	var linear: float = master_volume * sfx_volume
	return base_db + 20.0 * (log(linear) / log(10.0))

