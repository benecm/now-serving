extends "res://addons/gdUnit4/src/GdUnitTestSuite.gd"

## Economy upgrade purchases and effect application (issue #17). Headless, no scene tree
## (rule 4). Every Economy field a test mutates is snapshotted up front and restored after,
## because the singleton is shared across suites.

const STATE_KEYS: Array[String] = [
	"click_bonus", "click_mult", "passive_mult", "auto_clicks_per_sec",
	"cough_chance", "cough_mult", "temp_mult", "temp_mult_until",
	"nps_bonus", "_auto_click_accum", "balances", "now_serving", "purchased",
]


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


func _upgrade(effect: UpgradeData.EffectType, magnitude: float, cost: float = 10.0,
		max_purchases: int = 1, chance: float = 0.0, duration_sec: float = 0.0,
		id: String = "test_upgrade") -> UpgradeData:
	var u := UpgradeData.new()
	u.id = id
	u.title = "Test Upgrade"
	u.description = "A test upgrade."
	u.cost = cost
	u.currency = "patience"
	u.department = "waiting_room"
	u.effect_type = effect
	u.magnitude = magnitude
	u.max_purchases = max_purchases
	u.chance = chance
	u.duration_sec = duration_sec
	return u


func test_spend_currency_mirror_of_add() -> void:
	var snap := _snapshot()
	# deltas, not absolutes: the singleton carries whatever earlier suites left behind
	var before := float(Economy.balances.get("patience", 0.0))
	Economy.add_currency("patience", 50.0)
	assert_that(Economy.spend_currency("patience", 20.0)).is_true()
	# mirror the implementation's operation order so the float compare is exact
	var after_spend := (before + 50.0) - 20.0
	assert_that(float(Economy.balances.get("patience", 0.0))).is_equal(after_spend)
	assert_that(Economy.spend_currency("patience", after_spend + 0.01)).is_false()
	assert_that(float(Economy.balances.get("patience", 0.0))).is_equal(after_spend)
	assert_that(Economy.spend_currency("gold", 1.0)).is_false()
	_restore(snap)


func test_purchase_spends_currency_and_applies_click_add() -> void:
	var snap := _snapshot()
	Economy.add_currency("patience", 100.0)
	var before := float(Economy.balances.get("patience", 0.0))
	assert_that(Economy.purchase(_upgrade(UpgradeData.EffectType.CLICK_ADD, 1.0, 10.0))).is_true()
	assert_that(float(Economy.balances.get("patience", 0.0))).is_equal(before - 10.0)
	assert_that(Economy.click_bonus).is_equal(1.0)
	var p2 := float(Economy.balances.get("patience", 0.0))
	Economy.sigh()
	assert_that(float(Economy.balances.get("patience", 0.0))).is_equal(p2 + Economy.balance.click_patience + 1.0)
	_restore(snap)


func test_purchase_rejected_when_unaffordable() -> void:
	var snap := _snapshot()
	var before := float(Economy.balances.get("patience", 0.0))
	assert_that(Economy.purchase(_upgrade(UpgradeData.EffectType.CLICK_ADD, 1.0, 1.0e9))).is_false()
	assert_that(float(Economy.balances.get("patience", 0.0))).is_equal(before)
	assert_that(Economy.click_bonus).is_equal(0.0)
	_restore(snap)


func test_purchase_rejected_when_maxed_out() -> void:
	var snap := _snapshot()
	Economy.add_currency("patience", 100.0)
	var u := _upgrade(UpgradeData.EffectType.CLICK_ADD, 1.0, 10.0, 1, 0.0, 0.0, "maxed")
	assert_that(Economy.purchase(u)).is_true()
	assert_that(Economy.purchase(u)).is_false()
	assert_that(int(Economy.purchased.get("maxed", 0))).is_equal(1)
	assert_that(Economy.click_bonus).is_equal(1.0)
	_restore(snap)


func test_unlimited_upgrade_can_be_bought_repeatedly() -> void:
	var snap := _snapshot()
	Economy.add_currency("patience", 100.0)
	var u := _upgrade(UpgradeData.EffectType.CLICK_ADD, 1.0, 10.0, -1, 0.0, 0.0, "repeatable")
	assert_that(Economy.purchase(u)).is_true()
	assert_that(Economy.purchase(u)).is_true()
	assert_that(int(Economy.purchased.get("repeatable", 0))).is_equal(2)
	assert_that(Economy.click_bonus).is_equal(2.0)
	_restore(snap)


func test_passive_mult_scales_the_tick() -> void:
	var snap := _snapshot()
	Economy.add_currency("patience", 100.0)
	Economy.purchase(_upgrade(UpgradeData.EffectType.PASSIVE_MULT, 0.5, 10.0))
	var before := float(Economy.balances.get("patience", 0.0))
	Economy.tick(2.0)
	var expected := before + 2.0 * Economy.balance.passive_patience_per_sec * 1.5
	assert_that(float(Economy.balances.get("patience", 0.0))).is_equal(expected)
	_restore(snap)


func test_auto_click_sighs_per_second() -> void:
	var snap := _snapshot()
	Economy.add_currency("patience", 100.0)
	Economy.purchase(_upgrade(UpgradeData.EffectType.AUTO_CLICK, 1.0, 10.0))
	var p_before := float(Economy.balances.get("patience", 0.0))
	var s_before: float = Economy.now_serving
	Economy.tick(2.0)
	# two passive seconds + two whole auto-clicks (each a full sigh)
	var p_expected := p_before + 2.0 * Economy.balance.passive_patience_per_sec + 2.0 * Economy.balance.click_patience
	assert_that(float(Economy.balances.get("patience", 0.0))).is_equal(p_expected)
	# mirror the implementation's addition order: rate first, then one nudge per auto-click
	var s_expected := s_before + 2.0 * Economy.current_nps()
	s_expected += Economy.balance.click_nps_nudge
	s_expected += Economy.balance.click_nps_nudge
	assert_that(Economy.now_serving).is_equal(s_expected)
	_restore(snap)


func test_one_time_nps_boost_raises_the_rate() -> void:
	var snap := _snapshot()
	Economy.add_currency("patience", 100.0)
	Economy.purchase(_upgrade(UpgradeData.EffectType.ONE_TIME_NPS, 0.0005, 10.0))
	assert_that(Economy.current_nps()).is_equal(Economy.balance.base_nps + 0.0005)
	_restore(snap)


func test_temp_mult_boosts_then_expires() -> void:
	var snap := _snapshot()
	Economy.add_currency("patience", 100.0)
	Economy.purchase(_upgrade(UpgradeData.EffectType.TEMP_MULT, 3.0, 10.0, 1, 0.0, 1.0))
	var p_before := float(Economy.balances.get("patience", 0.0))
	Economy.tick(0.5)
	var boosted := p_before + 0.5 * Economy.balance.passive_patience_per_sec * 3.0
	assert_that(float(Economy.balances.get("patience", 0.0))).is_equal(boosted)
	Economy.tick(1.0)
	var p_mid := float(Economy.balances.get("patience", 0.0))
	Economy.tick(0.5)
	var plain := p_mid + 0.5 * Economy.balance.passive_patience_per_sec
	assert_that(float(Economy.balances.get("patience", 0.0))).is_equal(plain)
	_restore(snap)


func test_click_chance_mult_at_probability_edges() -> void:
	var snap := _snapshot()
	Economy.add_currency("patience", 200.0)
	Economy.purchase(_upgrade(UpgradeData.EffectType.CLICK_CHANCE_MULT, 10.0, 10.0, 1, 1.0, 0.0, "always"))
	var before := float(Economy.balances.get("patience", 0.0))
	Economy.sigh()
	var coughed := before + Economy.balance.click_patience * 10.0
	assert_that(float(Economy.balances.get("patience", 0.0))).is_equal(coughed)
	Economy.purchase(_upgrade(UpgradeData.EffectType.CLICK_CHANCE_MULT, 10.0, 10.0, 1, 0.0, 0.0, "never"))
	var before2 := float(Economy.balances.get("patience", 0.0))
	Economy.sigh()
	var plain := before2 + Economy.balance.click_patience
	assert_that(float(Economy.balances.get("patience", 0.0))).is_equal(plain)
	_restore(snap)