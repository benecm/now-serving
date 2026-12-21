extends "res://addons/gdUnit4/src/GdUnitTestSuite.gd"

## Economy: add_currency feeds the debug panel's buttons; the core-loop tests (issue #14) cover
## sigh, passive tick, NPS and ETA. Balances live on the shared singleton, so tests use deltas
## and restore anything they mutate.


func test_add_currency_accumulates() -> void:
	var before := float(Economy.balances.get("patience", 0.0))
	Economy.add_currency("patience", 100.0)
	assert_that(float(Economy.balances.get("patience", 0.0))).is_equal(before + 100.0)


func test_unknown_currency_is_rejected() -> void:
	Economy.add_currency("gold", 5.0)
	assert_that(Economy.balances.has("gold")).is_false()


func test_sigh_earns_patience_and_nudges_queue() -> void:
	var patience_before := float(Economy.balances.get("patience", 0.0))
	var serving_before: float = Economy.now_serving
	Economy.sigh()
	assert_that(float(Economy.balances.get("patience", 0.0))).is_equal(patience_before + Economy.balance.click_patience)
	assert_that(Economy.now_serving).is_equal(serving_before + Economy.balance.click_nps_nudge)


func test_tick_accumulates_passive_patience_and_serving() -> void:
	var patience_before := float(Economy.balances.get("patience", 0.0))
	var serving_before: float = Economy.now_serving
	Economy.tick(2.0)
	assert_that(float(Economy.balances.get("patience", 0.0))).is_equal(patience_before + 2.0 * Economy.balance.passive_patience_per_sec)
	assert_that(Economy.now_serving).is_equal(serving_before + 2.0 * Economy.current_nps())


func test_nps_bonus_raises_the_rate() -> void:
	var base: float = Economy.current_nps()
	Economy.nps_bonus = 1.0
	assert_that(Economy.current_nps()).is_equal(base + 1.0)
	Economy.nps_bonus = 0.0


func test_eta_seconds_from_target_and_nps() -> void:
	var serving_saved: float = Economy.now_serving
	var bonus_saved: float = Economy.nps_bonus
	Economy.now_serving = 1.0
	Economy.nps_bonus = 0.0
	assert_that(Economy.eta_seconds()).is_equal_approx((Economy.NOW_SERVING_TARGET - 1.0) / Economy.balance.base_nps, 0.0001)
	Economy.now_serving = serving_saved
	Economy.nps_bonus = bonus_saved


func test_eta_line_picks_highest_threshold_at_or_below_counter() -> void:
	var serving_saved: float = Economy.now_serving
	Economy.now_serving = 600.0
	assert_that(Economy.eta_line_text()).is_equal("your grandchildren may witness the serving")
	Economy.now_serving = 1.0
	assert_that(Economy.eta_line_text()).is_equal("a provisional estimate — the Ministry does not guarantee digits")
	Economy.now_serving = serving_saved


func test_format_eta_units() -> void:
	assert_that(Economy.format_eta(5.0 * 60.0)).is_equal("5 minutes")
	assert_that(Economy.format_eta(90.0 * 60.0)).is_equal("1 hour")
	assert_that(Economy.format_eta(3.0 * 86400.0)).is_equal("3 days")
	assert_that(Economy.format_eta(45.0 * 86400.0)).is_equal("1 month")
	assert_that(Economy.format_eta(317.0 * 31536000.0)).is_equal("317 years")
	assert_that(Economy.format_eta(30.0)).is_equal("moments")
	assert_that(Economy.format_eta(INF)).is_equal("never")


var _signal_fired := false


func test_sigh_emits_now_serving_signal() -> void:
	_signal_fired = false
	var cb := func(_value: float) -> void: _signal_fired = true
	EventBus.now_serving_changed.connect(cb)
	Economy.sigh()
	EventBus.now_serving_changed.disconnect(cb)
	assert_that(_signal_fired).is_true()