extends "res://addons/gdUnit4/src/GdUnitTestSuite.gd"

## The clipboard upgrade panel (issue #17): builds its rows from data/upgrades/*.tres for the
## Waiting Room, buys through Economy.purchase and refreshes on affordability. Purchases
## mutate the shared Economy singleton, so state is snapshotted and restored.

const SCENE_PATH := "res://scenes/ui/UpgradePanel.tscn"
const LIST_PATH := "VBox/List"
const EXPECTED_UPGRADES := 15

const STATE_KEYS: Array[String] = ["click_bonus", "balances", "purchased", "now_serving"]


func _panel_in_tree() -> Node:
	var scene := ResourceLoader.load(SCENE_PATH)
	assert_that(scene).is_not_null()
	if scene == null:
		return null
	var panel := (scene as PackedScene).instantiate()
	add_child(panel)
	return panel


func _snapshot() -> Dictionary:
	var snap := {}
	for key in STATE_KEYS:
		var value: Variant = Economy.get(key)
		if value is Dictionary:
			value = (value as Dictionary).duplicate(true)
		snap[key] = value
	return snap


func _restore(snap: Dictionary) -> void:
	for key in snap:
		Economy.set(key, snap[key])


func _free_panel(panel: Node) -> void:
	if panel == null:
		return
	remove_child(panel)
	panel.free()


func test_main_scene_hosts_upgrade_panel() -> void:
	var main_scene := ResourceLoader.load("res://scenes/main/Main.tscn")
	assert_that(main_scene).is_not_null()
	if main_scene == null:
		return
	var main := (main_scene as PackedScene).instantiate()
	assert_that(main.get_node_or_null("UpgradePanel")).is_not_null()
	main.free()


func test_panel_lists_every_waiting_room_upgrade_sorted_by_cost() -> void:
	var panel := _panel_in_tree()
	if panel == null:
		return
	var list := panel.get_node(LIST_PATH) as VBoxContainer
	assert_that(list.get_child_count()).is_equal(EXPECTED_UPGRADES)
	# cheapest first: Louder Sigh costs 15
	var first := list.get_child(0) as Control
	assert_that(first.name).is_equal("Row_louder_sigh")
	_free_panel(panel)


func test_buy_button_purchases_when_affordable() -> void:
	var snap := _snapshot()
	var panel := _panel_in_tree()
	if panel == null:
		_restore(snap)
		return
	Economy.add_currency("patience", 1000.0)
	EventBus.patience_changed.emit(1000.0)
	var buy := panel.get_node(LIST_PATH + "/Row_louder_sigh/BuyRow/Buy") as Button
	buy.emit_signal("pressed")
	assert_that(int(Economy.purchased.get("louder_sigh", 0))).is_equal(1)
	assert_that(Economy.click_bonus).is_equal(1.0)
	_restore(snap)
	_free_panel(panel)


func test_buy_button_disabled_when_unaffordable() -> void:
	var snap := _snapshot()
	var panel := _panel_in_tree()
	if panel == null:
		_restore(snap)
		return
	Economy.balances["patience"] = 0.0
	EventBus.patience_changed.emit(0.0)
	var buy := panel.get_node(LIST_PATH + "/Row_louder_sigh/BuyRow/Buy") as Button
	assert_that(buy.disabled).is_true()
	buy.emit_signal("pressed")
	assert_that(int(Economy.purchased.get("louder_sigh", 0))).is_equal(0)
	_restore(snap)
	_free_panel(panel)