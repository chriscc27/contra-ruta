extends SceneTree
## Smoke & integration test para Día 5: Viernes (El Prado + Calle Linares).
## Uso headless: godot_console.exe --headless --path . --script res://scripts/tests/ViernesSmoke.gd
## Con captura GPU: godot_console.exe --path . --script res://scripts/tests/ViernesSmoke.gd -- --capture

func _initialize() -> void:
	var runner: Node = load("res://scripts/tests/ViernesSmokeRunner.gd").new()
	root.add_child.call_deferred(runner)
