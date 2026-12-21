extends "res://addons/gdUnit4/src/GdUnitTestSuite.gd"

## DataValidator: every content .tres under res://data must load and pass field checks.

const NO_IDS: Array[String] = []


func _valid_upgrade() -> UpgradeData:
	var u := UpgradeData.new()
	u.id = "louder_sigh"
	u.title = "Louder Sigh"
	u.description = "+1 Patience per click."
	u.cost = 15.0
	u.currency = "patience"
	u.department = "waiting_room"
	u.effect_type = UpgradeData.EffectType.CLICK_ADD
	u.magnitude = 1.0
	u.max_purchases = 1
	return u


func test_valid_upgrade_has_no_problems() -> void:
	assert_that(DataValidator.problems_for(_valid_upgrade(), ["waiting_room"], NO_IDS)).is_empty()


func test_upgrade_with_empty_id_is_rejected() -> void:
	var u := _valid_upgrade()
	u.id = ""
	assert_that(DataValidator.problems_for(u, ["waiting_room"], NO_IDS)).is_not_empty()


func test_upgrade_with_negative_cost_is_rejected() -> void:
	var u := _valid_upgrade()
	u.cost = -1.0
	assert_that(DataValidator.problems_for(u, ["waiting_room"], NO_IDS)).is_not_empty()


func test_upgrade_with_unknown_currency_is_rejected() -> void:
	var u := _valid_upgrade()
	u.currency = "gold"
	assert_that(DataValidator.problems_for(u, ["waiting_room"], NO_IDS)).is_not_empty()


func test_upgrade_with_unknown_department_is_rejected() -> void:
	var u := _valid_upgrade()
	assert_that(DataValidator.problems_for(u, ["form_office"], NO_IDS)).is_not_empty()


func test_upgrade_with_zero_magnitude_is_rejected() -> void:
	var u := _valid_upgrade()
	u.magnitude = 0.0
	assert_that(DataValidator.problems_for(u, ["waiting_room"], NO_IDS)).is_not_empty()


func test_click_chance_upgrade_with_bad_chance_is_rejected() -> void:
	var u := _valid_upgrade()
	u.effect_type = UpgradeData.EffectType.CLICK_CHANCE_MULT
	u.chance = 1.5
	assert_that(DataValidator.problems_for(u, ["waiting_room"], NO_IDS)).is_not_empty()
	u.chance = 0.05
	assert_that(DataValidator.problems_for(u, ["waiting_room"], NO_IDS)).is_empty()


func test_temp_upgrade_without_duration_is_rejected() -> void:
	var u := _valid_upgrade()
	u.effect_type = UpgradeData.EffectType.TEMP_MULT
	u.duration_sec = 0.0
	assert_that(DataValidator.problems_for(u, ["waiting_room"], NO_IDS)).is_not_empty()
	u.duration_sec = 30.0
	assert_that(DataValidator.problems_for(u, ["waiting_room"], NO_IDS)).is_empty()


func test_upgrade_with_zero_max_purchases_is_rejected() -> void:
	var u := _valid_upgrade()
	u.max_purchases = 0
	assert_that(DataValidator.problems_for(u, ["waiting_room"], NO_IDS)).is_not_empty()
	u.max_purchases = -1
	assert_that(DataValidator.problems_for(u, ["waiting_room"], NO_IDS)).is_empty()


func test_valid_event_has_no_problems() -> void:
	var e := EventData.new()
	e.id = "lunch_break"
	e.title = "Lunch Break"
	e.text = "The counter closes for 15 seconds."
	assert_that(DataValidator.problems_for(e, NO_IDS, NO_IDS)).is_empty()


func test_event_with_empty_text_is_rejected() -> void:
	var e := EventData.new()
	e.id = "lunch_break"
	e.title = "Lunch Break"
	e.text = ""
	assert_that(DataValidator.problems_for(e, NO_IDS, NO_IDS)).is_not_empty()


func test_npc_with_empty_name_is_rejected() -> void:
	var n := NpcData.new()
	n.id = "doris"
	n.name = ""
	assert_that(DataValidator.problems_for(n, NO_IDS, NO_IDS)).is_not_empty()


func test_department_with_negative_unlock_is_rejected() -> void:
	var d := DepartmentData.new()
	d.id = "form_office"
	d.name = "Form Office"
	d.unlock_at = -1.0
	assert_that(DataValidator.problems_for(d, NO_IDS, NO_IDS)).is_not_empty()


func test_gossip_with_unknown_speaker_is_rejected() -> void:
	var g := GossipLine.new()
	g.text = "I heard there is a Stamp department upstairs."
	g.speaker = "gary"
	assert_that(DataValidator.problems_for(g, NO_IDS, ["doris"])).is_not_empty()


func test_valid_gossip_has_no_problems() -> void:
	var g := GossipLine.new()
	g.text = "The plant is plastic too, you know."
	g.speaker = "gary"
	g.min_now_serving = 500.0
	assert_that(DataValidator.problems_for(g, NO_IDS, ["gary"])).is_empty()


func test_data_directory_is_not_empty() -> void:
	assert_that(DataValidator.scan_files().size()).is_greater(0)


func test_data_directory_has_no_problems() -> void:
	assert_that(DataValidator.validate_directory()).is_empty()


func test_valid_eta_line_has_no_problems() -> void:
	var l := EtaLine.new()
	l.text = "do not die"
	l.min_now_serving = 990000.0
	assert_that(DataValidator.problems_for(l, NO_IDS, NO_IDS)).is_empty()


func test_eta_line_with_empty_text_is_rejected() -> void:
	var l := EtaLine.new()
	l.text = ""
	l.min_now_serving = 0.0
	assert_that(DataValidator.problems_for(l, NO_IDS, NO_IDS)).is_not_empty()


func test_eta_line_with_negative_threshold_is_rejected() -> void:
	var l := EtaLine.new()
	l.text = "soon"
	l.min_now_serving = -1.0
	assert_that(DataValidator.problems_for(l, NO_IDS, NO_IDS)).is_not_empty()


func test_valid_balance_has_no_problems() -> void:
	var b := BalanceData.new()
	b.click_patience = 1.0
	b.passive_patience_per_sec = 0.5
	b.base_nps = 0.0001
	b.click_nps_nudge = 0.05
	assert_that(DataValidator.problems_for(b, NO_IDS, NO_IDS)).is_empty()


func test_negative_balance_value_is_rejected() -> void:
	var b := BalanceData.new()
	b.base_nps = -0.0001
	assert_that(DataValidator.problems_for(b, NO_IDS, NO_IDS)).is_not_empty()