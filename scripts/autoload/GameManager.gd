extends Node
## Estado global de la partida: día semanal, inventario, libreta, sospecha y decisión final.
## Se registra como autoload "GameManager" en project.godot.

signal suspicion_changed(value: float)
signal caught
signal clue_collected(clue_id: StringName)
signal day_changed(new_day: int)
signal inventory_changed(item_id: String, owned: bool)
signal notebook_updated

const MAX_SUSPICION := 100.0

enum Act { PROLOGO, ACTO_1, ACTO_2, ACTO_3, CLIMAX, FINAL }
enum Day { LUNES, MARTES, MIERCOLES, JUEVES, VIERNES, SABADO, DOMINGO }
enum Ending { NONE, A_SISTEMA, B_CONTRARUTA }

var current_act: Act = Act.PROLOGO
var current_day: Day = Day.LUNES
var suspicion: float = 0.0
var money_bs: int = 0
## Pistas e ítems semanales de la historia (Lunes a Domingo).
var clues: Dictionary = {}
var inventory: Dictionary = {
	"chamarra": false,
	"aviso_embargo": false,
}
var notebook_entries: Array[Dictionary] = []
var ending: Ending = Ending.NONE


func set_day(day: Day) -> void:
	if current_day == day:
		return
	current_day = day
	day_changed.emit(current_day)


func set_item(item_id: String, owned: bool = true) -> void:
	if inventory.get(item_id, false) == owned:
		return
	inventory[item_id] = owned
	inventory_changed.emit(item_id, owned)


func has_item(item_id: String) -> bool:
	return bool(inventory.get(item_id, false))


func add_notebook_entry(entry_id: String, title: String, detail: String) -> void:
	for entry in notebook_entries:
		if entry.get("id", "") == entry_id:
			return
	notebook_entries.append({
		"id": entry_id,
		"title": title,
		"detail": detail,
	})
	notebook_updated.emit()


func add_suspicion(amount: float) -> void:
	suspicion = clampf(suspicion + amount, 0.0, MAX_SUSPICION)
	suspicion_changed.emit(suspicion)
	if suspicion >= MAX_SUSPICION:
		caught.emit()


func reset_suspicion() -> void:
	suspicion = 0.0
	suspicion_changed.emit(suspicion)


func collect_clue(clue_id: StringName) -> void:
	if clues.has(clue_id):
		return
	clues[clue_id] = true
	clue_collected.emit(clue_id)


func clue_count() -> int:
	return clues.size()


func new_game() -> void:
	current_act = Act.PROLOGO
	current_day = Day.LUNES
	money_bs = 0
	inventory = {
		"chamarra": false,
		"aviso_embargo": false,
	}
	notebook_entries.clear()
	clues.clear()
	ending = Ending.NONE
	reset_suspicion()
	day_changed.emit(current_day)
