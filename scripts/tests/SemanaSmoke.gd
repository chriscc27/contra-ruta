extends SceneTree
## Recorrido de integración de Martes y Miércoles (semana del golpe v2).
## Uso: godot --headless --path . --script res://scripts/tests/SemanaSmoke.gd
## Con --capture (sin --headless) guarda capturas en res://export/semana/.
## El recorrido vive en SemanaSmokeRunner.gd y se carga en tiempo de ejecución,
## cuando el autoload GameManager ya existe.

func _initialize() -> void:
	var runner: Node = load("res://scripts/tests/SemanaSmokeRunner.gd").new()
	root.add_child.call_deferred(runner)
