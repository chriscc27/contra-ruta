extends SceneTree
## Prueba de humo del Final B: fuga «¡A Contra-Ruta!» (DomingoFuga) + epílogo (DomingoFinalB).
## Uso: godot --headless --path . --script res://scripts/tests/DomingoFugaSmoke.gd
## Con --capture (sin --headless) guarda capturas en res://export/domingo/.
## El recorrido vive en DomingoFugaSmokeRunner.gd y se carga en tiempo de ejecución,
## cuando el autoload GameManager ya existe.

func _initialize() -> void:
	var runner: Node = load("res://scripts/tests/DomingoFugaSmokeRunner.gd").new()
	root.add_child.call_deferred(runner)
