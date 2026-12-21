extends "res://addons/gdUnit4/src/GdUnitTestSuite.gd"

## NumberFormat: shared big-number display formatting (resources/NumberFormat.gd).


func test_zero_has_no_suffix() -> void:
	assert_that(NumberFormat.format(0.0)).is_equal("0")


func test_below_thousand_is_plain_integer() -> void:
	assert_that(NumberFormat.format(999.0)).is_equal("999")


func test_fractional_below_thousand_keeps_two_decimals() -> void:
	assert_that(NumberFormat.format(1.5)).is_equal("1.50")


func test_thousand_gets_k_suffix() -> void:
	assert_that(NumberFormat.format(1500.0)).is_equal("1.50K")


func test_million_gets_m_suffix() -> void:
	assert_that(NumberFormat.format(1_000_000.0)).is_equal("1.00M")


func test_billion_gets_b_suffix() -> void:
	assert_that(NumberFormat.format(1_500_000_000.0)).is_equal("1.50B")


func test_trillion_gets_t_suffix() -> void:
	assert_that(NumberFormat.format(2_500_000_000_000.0)).is_equal("2.50T")


func test_negative_value_keeps_sign() -> void:
	assert_that(NumberFormat.format(-1500.0)).is_equal("-1.50K")