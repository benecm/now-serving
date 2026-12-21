extends "res://addons/gdUnit4/src/GdUnitTestSuite.gd"

## The main scene hosts the F1 debug panel; the panel builds its controls in _ready.


func test_main_scene_is_configured_and_loads_with_hidden_panel() -> void:
	var path: String = ProjectSettings.get_setting("application/run/main_scene", "")
	assert_that(path).is_equal("res://scenes/main/Main.tscn")
	var scene := ResourceLoader.load(path)
	assert_that(scene).is_not_null()
	if scene == null:
		return
	var main := (scene as PackedScene).instantiate()
	var panel := main.get_node_or_null("DebugPanel")
	assert_that(panel).is_not_null()
	if panel != null:
		assert_that((panel as CanvasItem).visible).is_false()
	main.free()


func test_debug_panel_builds_one_button_per_currency() -> void:
	var scene := ResourceLoader.load("res://scenes/ui/DebugPanel.tscn")
	assert_that(scene).is_not_null()
	if scene == null:
		return
	var panel := (scene as PackedScene).instantiate()
	add_child(panel)
	var row := panel.get_node("VBox/CurrencyRow") as HBoxContainer
	assert_that(row.get_child_count()).is_equal(Economy.CURRENCIES.size())
	remove_child(panel)
	panel.free()


func test_speed_slider_drives_engine_time_scale() -> void:
	var scene := ResourceLoader.load("res://scenes/ui/DebugPanel.tscn")
	assert_that(scene).is_not_null()
	if scene == null:
		return
	var panel := (scene as PackedScene).instantiate()
	add_child(panel)
	var slider := panel.get_node("VBox/SpeedSlider") as HSlider
	slider.value = 2.0
	assert_that(Engine.time_scale).is_equal(2.0)
	slider.value = 1.0
	assert_that(Engine.time_scale).is_equal(1.0)
	remove_child(panel)
	panel.free()