extends PanelContainer

## F1 debug panel skeleton (CLAUDE.md rule 7). Game speed and add-currency work now;
## jump-to-N, trigger-event and unlock-department arrive with those systems (Phase 1-2).

@export var add_amount: float = 100.0

@onready var speed_slider: HSlider = $VBox/SpeedSlider
@onready var speed_label: Label = $VBox/SpeedLabel
@onready var currency_row: HBoxContainer = $VBox/CurrencyRow
@onready var values_label: Label = $VBox/ValuesLabel


func _ready() -> void:
	speed_slider.value_changed.connect(_on_speed_changed)
	for kind: String in Economy.CURRENCIES:
		var button := Button.new()
		button.text = "+ " + kind.capitalize()
		button.pressed.connect(_on_currency_pressed.bind(kind))
		currency_row.add_child(button)
	_refresh()


func _on_speed_changed(value: float) -> void:
	Engine.time_scale = value
	_refresh()


func _on_currency_pressed(kind: String) -> void:
	Economy.add_currency(kind, add_amount)
	_refresh()


func _refresh() -> void:
	speed_label.text = "Speed: %.2fx" % speed_slider.value
	var parts: Array[String] = []
	for kind: String in Economy.CURRENCIES:
		var amount := NumberFormat.format(float(Economy.balances.get(kind, 0.0)))
		parts.append("%s: %s" % [kind.capitalize(), amount])
	values_label.text = " | ".join(parts)