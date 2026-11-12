extends SceneTree
## Smoke & integration test para Día 4: Jueves · El Prado.
## Uso headless: godot_console.exe --headless --path . --script res://scripts/tests/JuevesSmoke.gd
## Con captura GPU: godot_console.exe --path . --script res://scripts/tests/JuevesSmoke.gd -- --capture

func _initialize() -> void:
	var runner: Node = load("res://scripts/tests/JuevesSmokeRunner.gd").new()
	root.add_child.call_deferred(runner)
