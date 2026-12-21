extends "res://addons/gdUnit4/src/GdUnitTestSuite.gd"

## SaveSystem (issue #18): versioned JSON round-trip in user://, autosave knob exported,
## save on window close. No offline progress anywhere (PRD decision 1) — loading restores
## state as-is; time away never advances the game. Economy is snapshotted around every test
## and the save file is deleted, so suites never see each other's leftovers.

const STATE_KEYS: Array[String] = ["balances", "now_serving", "nps_bonus"]

var _snapshot_data := {}


func _save_file_path() -> String:
	return OS.get_user_data_dir().path_join("now_serving_save.json")


func _delete_save_file() -> void:
	if FileAccess.file_exists(_save_file_path()):
		DirAccess.remove_absolute(_save_file_path())


func _write_raw_save(text: String) -> void:
	var file := FileAccess.open(_save_file_path(), FileAccess.WRITE)
	assert_that(file).is_not_null()
	if file != null:
		file.store_string(text)
		file.close()


func before_test() -> void:
	_delete_save_file()
	_snapshot_data = {}
	for key in STATE_KEYS:
		var value: Variant = Economy.get(key)
		if value is Dictionary:
			value = (value as Dictionary).duplicate(true)
		_snapshot_data[key] = value


func after_test() -> void:
	for key in _snapshot_data:
		Economy.set(key, _snapshot_data[key])
	_delete_save_file()


func test_round_trip_restores_economy_state() -> void:
	# Godot's JSON keeps ~6 decimals; sub-1e-6 drift on reload is irrelevant at joke-game
	# scales (see the shortcut note in SaveSystem), so realistic values must round-trip exactly
	Economy.balances["patience"] = 103.325
	Economy.now_serving = 1234.5
	Economy.nps_bonus = 0.002
	SaveSystem.save_game()
	Economy.balances["patience"] = 0.0
	Economy.now_serving = 1.0
	Economy.nps_bonus = 0.0
	SaveSystem.load_game()
	assert_that(float(Economy.balances.get("patience", 0.0))).is_equal(103.325)
	assert_that(Economy.now_serving).is_equal(1234.5)
	assert_that(Economy.nps_bonus).is_equal(0.002)


func test_missing_save_is_a_fresh_start() -> void:
	var before := float(Economy.balances.get("patience", 0.0))
	SaveSystem.load_game()
	assert_that(float(Economy.balances.get("patience", 0.0))).is_equal(before)


func test_corrupt_save_is_ignored() -> void:
	var before: float = Economy.now_serving
	_write_raw_save("this is { not json")
	SaveSystem.load_game()
	assert_that(Economy.now_serving).is_equal(before)


func test_future_version_loads_without_crashing() -> void:
	_write_raw_save('{"version": 99, "economy": {"balances": {"patience": 5.0}, "now_serving": 7.0, "nps_bonus": 0.0}, "progress": {}}')
	SaveSystem.load_game()
	assert_that(float(Economy.balances.get("patience", 0.0))).is_equal(5.0)
	assert_that(Economy.now_serving).is_equal(7.0)


func test_window_close_triggers_a_save() -> void:
	Economy.now_serving = 4242.0
	SaveSystem._notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	var file := FileAccess.open(_save_file_path(), FileAccess.READ)
	assert_that(file).is_not_null()
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	assert_that(parsed is Dictionary).is_true()
	var economy: Dictionary = (parsed as Dictionary).get("economy", {})
	assert_that(float(economy.get("now_serving", 0.0))).is_equal(4242.0)


func test_autosave_knob_is_exported() -> void:
	var names: Array[String] = []
	for prop in SaveSystem.get_property_list():
		names.append(String(prop["name"]))
	assert_that(names.has("autosave_interval_sec")).is_true()
	assert_that(float(SaveSystem.get("autosave_interval_sec"))).is_greater(0.0)