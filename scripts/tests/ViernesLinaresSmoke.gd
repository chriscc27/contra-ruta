extends SceneTree
## Test de humo e integración headless para Viernes Noche · Calle Linares.
## Uso: godot_console.exe --headless --path . -s scripts/tests/ViernesLinaresSmoke.gd

func _initialize() -> void:
	var runner: Node = load("res://scripts/tests/ViernesLinaresSmokeRunner.gd").new()
	root.add_child.call_deferred(runner)
