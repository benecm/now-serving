extends PanelContainer

## Clipboard-style upgrade panel (issue #17): the current department's upgrades as rows of
## paperwork, built entirely from data/upgrades/*.tres (rule 1 — nothing hard-coded). Buying
## goes through Economy.purchase; rows refresh on EventBus.patience_changed (rule 3).

const UPGRADE_DIR := "res://data/upgrades"
const DEPARTMENT_ID := "waiting_room"

var upgrades: Array[UpgradeData] = []

var _buy_buttons: Array[Button] = []
var _cost_labels: Array[Label] = []

@onready var list: VBoxContainer = $VBox/List


func _ready() -> void:
	_load_upgrades()
	_build_rows()
	EventBus.patience_changed.connect(_on_patience_changed)
	_refresh()


func _load_upgrades() -> void:
	upgrades.clear()
	var dir := DirAccess.open(UPGRADE_DIR)
	if dir == null:
		push_warning("UpgradePanel: cannot open %s" % UPGRADE_DIR)
		return
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		if entry.ends_with(".tres"):
			var up: UpgradeData = load(UPGRADE_DIR.path_join(entry))
			if up != null and up.department == DEPARTMENT_ID:
				upgrades.append(up)
		entry = dir.get_next()
	dir.list_dir_end()
	upgrades.sort_custom(_cost_less)


static func _cost_less(a: UpgradeData, b: UpgradeData) -> bool:
	return a.cost < b.cost


func _build_rows() -> void:
	for up: UpgradeData in upgrades:
		var row := VBoxContainer.new()
		row.name = "Row_%s" % up.id
		var title := Label.new()
		title.text = up.title
		row.add_child(title)
		var desc := Label.new()
		desc.text = up.description
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(desc)
		var buy_row := HBoxContainer.new()
		buy_row.name = "BuyRow"
		var cost := Label.new()
		cost.name = "Cost"
		buy_row.add_child(cost)
		var buy := Button.new()
		buy.name = "Buy"
		buy.pressed.connect(_on_buy.bind(up))
		buy_row.add_child(buy)
		row.add_child(buy_row)
		list.add_child(row)
		_buy_buttons.append(buy)
		_cost_labels.append(cost)


## A successful purchase emits patience_changed, which refreshes the rows; a failed one
## changes nothing, so there is nothing to refresh.
func _on_buy(up: UpgradeData) -> void:
	Economy.purchase(up)


func _on_patience_changed(_value: float) -> void:
	_refresh()


func _refresh() -> void:
	for i in upgrades.size():
		var up := upgrades[i]
		var buy := _buy_buttons[i]
		_cost_labels[i].text = "%s patience" % NumberFormat.format(up.cost)
		if Economy.is_maxed(up):
			buy.text = "SOLD OUT"
			buy.disabled = true
		else:
			buy.text = "STAMP IT"
			buy.disabled = not Economy.can_afford(up)