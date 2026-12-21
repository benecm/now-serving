extends "res://addons/gdUnit4/src/GdUnitTestSuite.gd"

## Economy.add_currency: the debug panel's add-currency buttons depend on it (Phase 1 fills
## in the rest of the economy). Balances live on the shared singleton, so tests use deltas.


func test_add_currency_accumulates() -> void:
	var before := float(Economy.balances.get("patience", 0.0))
	Economy.add_currency("patience", 100.0)
	assert_that(float(Economy.balances.get("patience", 0.0))).is_equal(before + 100.0)


func test_unknown_currency_is_rejected() -> void:
	Economy.add_currency("gold", 5.0)
	assert_that(Economy.balances.has("gold")).is_false()