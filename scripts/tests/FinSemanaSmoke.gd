extends SceneTree
## Recorrido integrado de sábado, checkpoints y las dos ramas del domingo.
## godot --headless --path . --script res://scripts/tests/FinSemanaSmoke.gd
## Añadir -- --capture sin --headless para capturas del recorrido.


func _initialize() -> void:
	var runner: Node = load("res://scripts/tests/FinSemanaSmokeRunner.gd").new()
	root.add_child.call_deferred(runner)
