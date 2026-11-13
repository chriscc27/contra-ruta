extends Node
## Estado global de la semana del golpe: día actual, dinero (Bs.), sospecha, libreta e inventario.
## Se registra como autoload "GameManager" en project.godot.
##
## Conserva la API v1 (current_act, clues, collect_clue) para el prólogo mientras se migra.

signal suspicion_changed(value: float)
signal caught
signal clue_collected(clue_id: StringName)
signal money_changed(value: int)
signal note_added(entry: Dictionary)
signal day_changed(day: Day)
signal inventory_changed(item_id: String, owned: bool)
signal notebook_updated

const MAX_SUSPICION := 100.0

enum Day { LUNES, MARTES, MIERCOLES, JUEVES, VIERNES, SABADO, DOMINGO }
const DAY_NAMES := ["LUNES", "MARTES", "MIÉRCOLES", "JUEVES", "VIERNES", "SÁBADO", "DOMINGO"]
const DAY_TITLES := [
	"El Ultimátum",
	"Cobradores en la Mira",
	"Cazar al Cerrajero",
	"El Sobrino del Quiosco",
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
var money_bs: int = 0
## Pistas opcionales heredadas de la v1 (ver docs/HISTORIA.md).
var clues: Dictionary = {}
## Libreta de Samuel: { "id", "category", "text", "source", "reliable" }.
var notebook_entries: Array[Dictionary] = []
## Piezas del plan completadas (ids de PLAN_PIECES).
var plan: Dictionary = {}
var inventory: Dictionary = {}
var ending: Ending = Ending.NONE


func _init() -> void:
	_reset_inventory()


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
	return bool(inventory.get(item_id, false))


# --- Sospecha ---------------------------------------------------------------

func add_suspicion(amount: float) -> void:
	suspicion = clampf(suspicion + amount, 0.0, MAX_SUSPICION)
	suspicion_changed.emit(suspicion)
	if suspicion >= MAX_SUSPICION:
		caught.emit()


func reduce_suspicion(amount: float) -> void:
	add_suspicion(-absf(amount))


func reset_suspicion() -> void:
	suspicion = 0.0
	suspicion_changed.emit(suspicion)


# --- Dinero -----------------------------------------------------------------

func add_money(amount: int) -> void:
	money_bs = maxi(0, money_bs + amount)
	money_changed.emit(money_bs)


## Devuelve false si no alcanza (no descuenta nada).
func spend_money(amount: int) -> bool:
	if money_bs < amount:
		return false
	money_bs -= amount
	money_changed.emit(money_bs)
	return true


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

## Estado mínimo que deja el Martes, para entrar al Miércoles desde el menú de capítulos.
func load_checkpoint(day: Day) -> void:
	new_game()
	if day >= Day.MARTES:
		current_day = Day.MARTES
	if day >= Day.MIERCOLES:
		money_bs = 35
		grant_cobradores_intel()
		grant_choco_profile()
	if day >= Day.JUEVES:
		inventory["has_mm_template"] = true
		complete_plan(&"trato_choco")
		add_note(&"choco_trato", "Trato con El Choco: 40 Bs. con foto sobre plantilla milimetrada.", "plan", "El Choco")
	if day >= Day.VIERNES:
		money_bs = 70
		inventory["saw_contador_key"] = true
		add_note(&"llavero_contador", "Lic. Méndez lleva el llavero dorado con llave maestra en el bolsillo derecho del saco.", "plan", "Observado en la confitería")
		add_note(&"rutina_contador", "Viernes 17:00 en punto pasa por su café en El Prado antes de subir al depósito de Pura Pura.", "plan", "Lic. Méndez")
	current_day = day


## Lo que Samuel escucha a los cobradores en el Obelisco (Martes).
func grant_cobradores_intel() -> void:
	add_note(&"pagares_pura_pura", "Los pagarés originales están en el depósito privado de Valdivia en Pura Pura.", "plan", "Cobradores")
	add_note(&"contador_llaves", "El Contador (Lic. Méndez) baja cada tarde a El Prado con el manojo de llaves maestras.", "plan", "Cobradores")
	complete_plan(&"dato_contador")


## Rasgos verdaderos y seña que vende el Lustrabotas (Martes).
func grant_choco_profile() -> void:
	complete_plan(&"sena_choco")
	add_note(&"choco_gorra", "Gorra amarilla y negra.", "choco", "Lustrabotas")
	add_note(&"choco_morral", "Morral gastado; las herramientas le suenan al caminar.", "choco", "Lustrabotas")
	add_note(&"choco_manos", "Dedos manchados de aceite de cerradura.", "choco", "Lustrabotas")
	add_note(&"choco_diente", "Un diente de oro cuando se ríe.", "choco", "Lustrabotas")
	add_note(&"choco_sena", "Seña: «Busco un duplicado sin factura, vengo del cajón tres del Obelisco.» Acercarse tranquilo, sin guardias mirando.", "sena", "Lustrabotas")


## Copia del estado al empezar un tramo, para reintentar sin perder ni duplicar progreso.
func snapshot() -> Dictionary:
	return {
		"day": current_day,
		"money": money_bs,
		"notes": notebook_entries.duplicate(true),
		"plan": plan.duplicate(),
		"inventory": inventory.duplicate(),
		"clues": clues.duplicate(),
	}


func restore(snap: Dictionary) -> void:
	if snap.is_empty():
		return
	current_day = snap["day"]
	money_bs = snap["money"]
	notebook_entries.assign(snap["notes"].duplicate(true))
	plan = snap["plan"].duplicate()
	inventory = snap["inventory"].duplicate()
	clues = snap["clues"].duplicate()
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
	ending = Ending.NONE
	reset_suspicion()
	money_changed.emit(money_bs)
	day_changed.emit(current_day)
	notebook_updated.emit()
