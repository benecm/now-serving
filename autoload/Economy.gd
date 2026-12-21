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

## Upgrade runtime state (issue #17) — mutated only by purchase()/spend_currency(); #18 saves it.
var click_bonus: float = 0.0          ## flat Patience added per click
var click_mult: float = 1.0           ## multiplier on click gain
var passive_mult: float = 1.0         ## multiplier on passive Patience
var auto_clicks_per_sec: float = 0.0  ## whole auto-clicks (each a full sigh) per second
var cough_chance: float = 0.0         ## CLICK_CHANCE_MULT roll probability (0 = no roll)
var cough_mult: float = 0.0           ## CLICK_CHANCE_MULT payout multiplier
var temp_mult: float = 1.0            ## active temporary multiplier on all gains
var temp_mult_until: float = 0.0      ## _game_time seconds when the temp boost expires
var purchased: Dictionary = {}        ## upgrade id -> times bought

var balance: BalanceData
var eta_lines: Array[EtaLine] = []

var _game_time: float = 0.0
var _auto_click_accum: float = 0.0
var _rng := RandomNumberGenerator.new()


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


## Mirror of add_currency: spends if affordable, returns false (and changes nothing) otherwise.
func spend_currency(kind: String, amount: float) -> bool:
	if not CURRENCIES.has(kind):
		push_warning("Economy.spend_currency: unknown currency '%s'" % kind)
		return false
	var have := float(balances.get(kind, 0.0))
	if have < amount:
		return false
	balances[kind] = have - amount
	return true


## One SIGH: earns Patience and nudges the queue forward a little (DESIGN.md core loop step 1).
func sigh() -> void:
	add_currency("patience", click_gain())
	now_serving += balance.click_nps_nudge * _temp_mult()
	_emit()


## What one click earns, after upgrades and the Dramatic Cough gamble.
func click_gain() -> float:
	var gain := (balance.click_patience + click_bonus) * click_mult
	if cough_mult > 0.0 and _rng.randf() < cough_chance:
		gain *= cough_mult
	return gain * _temp_mult()


## Passive Patience per second, after upgrades.
func passive_gain_per_sec() -> float:
	return balance.passive_patience_per_sec * passive_mult * _temp_mult()


## Explicit tick — callable headless with no scene tree (rule 4); _process only drives it in
## game (the debug panel's time-scale slider applies automatically).
func tick(delta: float) -> void:
	if delta <= 0.0:
		return
	_game_time += delta
	add_currency("patience", passive_gain_per_sec() * delta)
	now_serving += current_nps() * delta
	_apply_auto_clicks(delta)
	_emit()


## Auto-clicks accrue fractionally and fire as whole sighs (Tap Foot Impatiently).
func _apply_auto_clicks(delta: float) -> void:
	if auto_clicks_per_sec <= 0.0:
		return
	_auto_click_accum += auto_clicks_per_sec * delta
	while _auto_click_accum >= 1.0:
		_auto_click_accum -= 1.0
		sigh()


func current_nps() -> float:
	return (balance.base_nps + nps_bonus) * _temp_mult()


func _temp_mult() -> float:
	return temp_mult if _game_time < temp_mult_until else 1.0


## --- Upgrades (issue #17) -------------------------------------------------------------


func can_afford(up: UpgradeData) -> bool:
	return float(balances.get(up.currency, 0.0)) >= up.cost


func is_maxed(up: UpgradeData) -> bool:
	return up.max_purchases != -1 and int(purchased.get(up.id, 0)) >= up.max_purchases


## Buy flow (DESIGN.md core loop step 3): affordability → spend → apply effect → emit.
## Returns false (charging nothing) when unaffordable or maxed out.
func purchase(up: UpgradeData) -> bool:
	if is_maxed(up) or not spend_currency(up.currency, up.cost):
		return false
	purchased[up.id] = int(purchased.get(up.id, 0)) + 1
	_apply_effect(up)
	_emit()
	return true


func _apply_effect(up: UpgradeData) -> void:
	match up.effect_type:
		UpgradeData.EffectType.CLICK_ADD:
			click_bonus += up.magnitude
		UpgradeData.EffectType.CLICK_CHANCE_MULT:
			cough_chance = up.chance
			cough_mult = up.magnitude
		UpgradeData.EffectType.PASSIVE_MULT:
			passive_mult += up.magnitude
		UpgradeData.EffectType.AUTO_CLICK:
			auto_clicks_per_sec += up.magnitude
		UpgradeData.EffectType.ONE_TIME_NPS:
			nps_bonus += up.magnitude
		UpgradeData.EffectType.TEMP_MULT:
			temp_mult = up.magnitude
			temp_mult_until = _game_time + up.duration_sec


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