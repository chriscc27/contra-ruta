extends SceneTree
## Verifica los pasos de San Pedro y el tráfico separado del Obelisco.


func _initialize() -> void:
	root.add_child.call_deferred(load("res://scripts/tests/CrucesSmokeRunner.gd").new())
