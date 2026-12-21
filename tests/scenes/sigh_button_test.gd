extends "res://addons/gdUnit4/src/GdUnitTestSuite.gd"

## The SIGH button (issue #15): pressing it must reach Economy, announce via EventBus and
## show the placeholder gain pop. Feel tuning (shake, particles) is HITL and not unit tested.

const SCENE_PATH := "res://scenes/ui/SighButton.tscn"


func _sigh_button() -> Button:
	var scene := ResourceLoader.load(SCENE_PATH)
	assert_that(scene).is_not_null()
	if scene == null:
		return null
	var root := (scene as PackedScene).instantiate() as Button
	add_child(root)
	return root


func _free_button(button: Button) -> void:
	if button == null:
		return
	remove_child(button)
	button.free()


func test_main_scene_hosts_sigh_button() -> void:
	var main_scene := ResourceLoader.load("res://scenes/main/Main.tscn")
	assert_that(main_scene).is_not_null()
	if main_scene == null:
		return
	var main := (main_scene as PackedScene).instantiate()
	assert_that(main.get_node_or_null("SighButton")).is_not_null()
	main.free()


func test_button_press_earns_patience_and_nudges_queue() -> void:
	var button := _sigh_button()
	if button == null:
		return
	var patience_before := float(Economy.balances.get("patience", 0.0))
	var serving_before: float = Economy.now_serving
	button.emit_signal("pressed")
	assert_that(float(Economy.balances.get("patience", 0.0))).is_equal(patience_before + Economy.balance.click_patience)
	assert_that(Economy.now_serving).is_equal(serving_before + Economy.balance.click_nps_nudge)
	_free_button(button)


func test_button_press_emits_now_serving_signal() -> void:
	var button := _sigh_button()
	if button == null:
		return
	var fired := [false]
	var cb := func(_value: float) -> void: fired[0] = true
	EventBus.now_serving_changed.connect(cb)
	button.emit_signal("pressed")
	EventBus.now_serving_changed.disconnect(cb)
	assert_that(fired[0]).is_true()
	_free_button(button)


func test_press_shows_floating_gain_pop() -> void:
	var button := _sigh_button()
	if button == null:
		return
	var pop := button.get_node_or_null("GainPop") as Label
	assert_that(pop).is_not_null()
	if pop == null:
		_free_button(button)
		return
	assert_that(pop.visible).is_false()
	button.emit_signal("pressed")
	assert_that(pop.visible).is_true()
	assert_that(pop.text).is_equal("+" + NumberFormat.format(Economy.balance.click_patience))
	_free_button(button)


func test_feedback_knobs_are_exported() -> void:
	var button := _sigh_button()
	if button == null:
		return
	var names: Array[String] = []
	for prop in button.get_property_list():
		names.append(String(prop["name"]))
	for knob in ["shake_strength_px", "burst_amount", "pop_rise_px", "pop_duration"]:
		assert_that(names.has(knob)).is_true()
	assert_that(float(button.get("shake_strength_px"))).is_not_equal(0.0)
	_free_button(button)