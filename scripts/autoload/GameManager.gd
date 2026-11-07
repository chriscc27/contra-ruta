extends Node
## Estado global de la partida: acto actual, pistas recogidas, sospecha y decision final.
## Se registra como autoload "GameManager" en project.godot.

signal suspicion_changed(value: float)
signal caught
signal clue_collected(clue_id: StringName)

const MAX_SUSPICION := 100.0

enum Act { PROLOGO, ACTO_1, ACTO_2, ACTO_3, CLIMAX, FINAL }
enum Ending { NONE, A_SISTEMA, B_CONTRARUTA }

var current_act: Act = Act.PROLOGO
var suspicion: float = 0.0
## Pistas opcionales sobre Valdivia (ver docs/HISTORIA.md, "Pistas ocultas").
var clues: Dictionary = {}
var ending: Ending = Ending.NONE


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
	clues.clear()
	ending = Ending.NONE
	reset_suspicion()
