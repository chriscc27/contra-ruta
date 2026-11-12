extends SceneTree
## Pruebas de la base del Sábado (SabadoBase + componentes nocturnos) sobre SabadoDemo.
## Uso: godot --headless --path . --script res://scripts/tests/SabadoBaseSmoke.gd
## Con --capture (sin --headless) guarda capturas en res://export/purapura/.
## El recorrido vive en SabadoBaseSmokeRunner.gd y se carga en tiempo de ejecución,
## cuando el autoload GameManager ya existe.

func _initialize() -> void:
	var runner: Node = load("res://scripts/tests/SabadoBaseSmokeRunner.gd").new()
	root.add_child.call_deferred(runner)
