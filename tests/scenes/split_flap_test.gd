extends "res://addons/gdUnit4/src/GdUnitTestSuite.gd"

## The split-flap Now Serving display (issue #16): binding logic is headless-testable — the
## digit slots must follow Economy via EventBus. Flip animation is decorative, not asserted.

const SCENE_PATH := "res://scenes/ui/SplitFlap.tscn"
const SLOT_COUNT := 7


func _display_in_tree() -> Node:
	var scene := ResourceLoader.load(SCENE_PATH)
	assert_that(scene).is_not_null()
	if scene == null:
		return null
	var display := (scene as PackedScene).instantiate()
	add_child(display)
	return display


func _slots(display: Node) -> Array:
	var slots: Array = display.get("digit_slots")
	assert_that(slots.size()).is_equal(SLOT_COUNT)
	return slots


func _digit_text(display: Node) -> String:
	var text := ""
	for slot in _slots(display):
		text += (slot as Label).text
	return text


func test_main_scene_hosts_display() -> void:
	var main_scene := ResourceLoader.load("res://scenes/main/Main.tscn")
	assert_that(main_scene).is_not_null()
	if main_scene == null:
		return
	var main := (main_scene as PackedScene).instantiate()
	assert_that(main.get_node_or_null("SplitFlap")).is_not_null()
	main.free()


func test_display_shows_current_serving_on_ready() -> void:
	var saved: float = Economy.now_serving
	Economy.now_serving = 42.0
	var display := _display_in_tree()
	if display == null:
		Economy.now_serving = saved
		return
	assert_that(_digit_text(display)).is_equal("42")
	Economy.now_serving = saved
	remove_child(display)
	display.free()


func test_display_follows_serving_signal() -> void:
	var display := _display_in_tree()
	if display == null:
		return
	EventBus.now_serving_changed.emit(1234.0)
	assert_that(_digit_text(display)).is_equal("1234")
	remove_child(display)
	display.free()


func test_short_values_keep_fixed_slots_without_layout_jump() -> void:
	var display := _display_in_tree()
	if display == null:
		return
	EventBus.now_serving_changed.emit(5.0)
	assert_that(_digit_text(display)).is_equal("5")
	for slot in _slots(display):
		assert_that((slot as Label).custom_minimum_size.x).is_greater(0.0)
	remove_child(display)
	display.free()


func test_seven_digit_value_fits_the_slots() -> void:
	var display := _display_in_tree()
	if display == null:
		return
	EventBus.now_serving_changed.emit(1000000.0)
	assert_that(_digit_text(display)).is_equal("1000000")
	remove_child(display)
	display.free()


func test_flip_knobs_are_exported() -> void:
	var display := _display_in_tree()
	if display == null:
		return
	var names: Array[String] = []
	for prop in display.get_property_list():
		names.append(String(prop["name"]))
	assert_that(names.has("flip_duration")).is_true()
	assert_that(names.has("stagger_per_digit")).is_true()
	assert_that(float(display.get("flip_duration"))).is_greater(0.0)
	remove_child(display)
	display.free()