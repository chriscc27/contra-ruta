extends SceneTree

func _initialize() -> void:
	var runner: Node = load("res://scripts/tests/TestAceraSurRunner.gd").new()
	root.add_child.call_deferred(runner)
