extends Node

## Single source of truth for every number (Patience, Forms, Stamps, Favours, Influence,
## Now Serving, NPS) — CLAUDE.md rule 2. Phase 1 core loop (issue #14): SIGH clicks, passive
## tick, NPS and the ETA joke. Balance numbers come from data (rule 1), and tick() runs
## headless without a scene tree (rule 4) so the balance simulator can drive it.

const CURRENCIES: Array[String] = ["patience", "forms", "stamps", "favours", "influence"]

## DESIGN.md: the counter starts at 1; the game ends when it reaches 1,000,000.
const NOW_SERVING_TARGET := 1_000_000.0

const BALANCE_PATH := "res://data/balance/core.tres"
const ETA_DIR := "res://data/eta"

## shortcut: 365-day years / 30-day months — joke-grade precision; real calendar only if
## playtesting ever asks for it.
const ETA_UNITS: Array = [["year", 31_536_000.0], ["month", 2_592_000.0], ["day", 86_400.0], ["hour", 3_600.0], ["minute", 60.0]]

var balances: Dictionary = {}

## The "Now Serving" counter (starts at 1 per DESIGN.md) and the numbers-served-per-second
## rate. Upgrade effects (issue #17) add to nps_bonus; the base rate lives in balance data.
var now_serving: float = 1.0
var nps_bonus: float = 0.0

var balance: BalanceData
var eta_lines: Array[EtaLine] = []


func _ready() -> void:
	balance = load(BALANCE_PATH) as BalanceData
	if balance == null:
		push_error("Economy: missing or broken %s" % BALANCE_PATH)
		return
	_load_eta_lines()


func _process(delta: float) -> void:
	tick(delta)


func add_currency(kind: String, amount: float) -> void:
	if not CURRENCIES.has(kind):
		push_warning("Economy.add_currency: unknown currency '%s'" % kind)
		return
	balances[kind] = float(balances.get(kind, 0.0)) + amount


## One SIGH: earns Patience and nudges the queue forward a little (DESIGN.md core loop step 1).
func sigh() -> void:
	add_currency("patience", balance.click_patience)
	now_serving += balance.click_nps_nudge
	_emit()


## Explicit tick — callable headless with no scene tree (rule 4); _process only drives it in
## game (the debug panel's time-scale slider applies automatically).
func tick(delta: float) -> void:
	if delta <= 0.0:
		return
	add_currency("patience", balance.passive_patience_per_sec * delta)
	now_serving += current_nps() * delta
	_emit()


func current_nps() -> float:
	return balance.base_nps + nps_bonus


func eta_seconds() -> float:
	var nps := current_nps()
	if nps <= 0.0:
		return INF
	return (NOW_SERVING_TARGET - now_serving) / nps


## The stage-keyed joke: highest min_now_serving threshold at or below the counter
## (eta_lines is sorted ascending, so the last match wins).
func eta_line_text() -> String:
	var text := ""
	for line: EtaLine in eta_lines:
		if line.min_now_serving <= now_serving:
			text = line.text
	return text


func eta_display() -> String:
	return "ETA: %s — %s" % [format_eta(eta_seconds()), eta_line_text()]


## Human-readable countdown for the ETA joke ("ETA: 312 years — ...").
static func format_eta(seconds: float) -> String:
	if is_inf(seconds):
		return "never"
	if seconds < float(ETA_UNITS[ETA_UNITS.size() - 1][1]):
		return "moments"
	for unit: Array in ETA_UNITS:
		var size := float(unit[1])
		if seconds >= size:
			var count := int(seconds / size)
			return "%d %s%s" % [count, unit[0], "" if count == 1 else "s"]
	return "moments"


func _emit() -> void:
	EventBus.patience_changed.emit(float(balances.get("patience", 0.0)))
	EventBus.now_serving_changed.emit(now_serving)
	EventBus.eta_changed.emit(eta_seconds(), eta_line_text())


func _load_eta_lines() -> void:
	eta_lines.clear()
	var dir := DirAccess.open(ETA_DIR)
	if dir == null:
		push_warning("Economy: cannot open %s" % ETA_DIR)
		return
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		if entry.ends_with(".tres"):
			var line: EtaLine = load(ETA_DIR.path_join(entry))
			if line != null:
				eta_lines.append(line)
		entry = dir.get_next()
	dir.list_dir_end()
	eta_lines.sort_custom(_eta_line_less)


static func _eta_line_less(a: EtaLine, b: EtaLine) -> bool:
	return a.min_now_serving < b.min_now_serving