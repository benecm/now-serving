extends "res://addons/gdUnit4/src/GdUnitTestSuite.gd"

## Smoke test: proves the gdUnit4 harness runs headless from the CLI.


func test_harness_runs() -> void:
	assert_that(1 + 1).is_equal(2)