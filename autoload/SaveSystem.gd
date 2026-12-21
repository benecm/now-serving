extends Node

## Versioned JSON saves in user:// — CLAUDE.md rule 5 (issue #18). **No offline progress
## anywhere** (PRD decision 1: an incremental, not an idle game): loading restores state
## exactly as saved; time away never advances the economy. Autosave interval is an exported
## knob (rule 6); the game also saves when the window closes.

const SAVE_VERSION := 1
const SAVE_PATH := "user://now_serving_save.json"

## Economy fields persisted at SAVE_VERSION. When state is added (e.g. upgrade runtime
## state from issue #17), extend this list and bump SAVE_VERSION with a _migrate branch.
const ECONOMY_KEYS: Array[String] = ["balances", "now_serving", "nps_bonus"]

@export var autosave_interval_sec: float = 30.0

var _autosave_accum: float = 0.0


func _ready() -> void:
	load_game()


func _process(delta: float) -> void:
	_autosave_accum += delta
	if _autosave_accum >= autosave_interval_sec:
		_autosave_accum = 0.0
		save_game()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()


func save_game() -> void:
	# shortcut: Godot's JSON.stringify drops float precision below ~1e-6; invisible at
	# joke-game scales. Store floats as strings if saves ever need bit-exact fidelity.
	var economy := {}
	for key in ECONOMY_KEYS:
		economy[key] = Economy.get(key)
	var payload := {"version": SAVE_VERSION, "economy": economy, "progress": {}}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("SaveSystem: cannot write %s" % SAVE_PATH)
		return
	file.store_string(JSON.stringify(payload))
	file.close()


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var text := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		push_warning("SaveSystem: corrupt save at %s, starting fresh" % SAVE_PATH)
		return
	var data: Dictionary = _migrate(parsed as Dictionary)
	var economy: Dictionary = data.get("economy", {})
	for key in ECONOMY_KEYS:
		if economy.has(key):
			Economy.set(key, economy[key])


## Bump SAVE_VERSION and translate older payloads here; v1 is the only format so far.
func _migrate(data: Dictionary) -> Dictionary:
	return data