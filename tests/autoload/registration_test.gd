extends "res://addons/gdUnit4/src/GdUnitTestSuite.gd"

## All five autoload singletons from CLAUDE.md are registered in project.godot.


func test_all_autoloads_registered() -> void:
	var names: Array[String] = ["GameState", "Economy", "EventBus", "SaveSystem", "Audio"]
	for name: String in names:
		assert_that(get_node_or_null("/root/" + name)).is_not_null()