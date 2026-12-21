extends Button

## The big SIGH button (issue #15). Pressing it calls Economy.sigh() and plays placeholder
## feedback: shake, particle burst and a floating +N pop. Every feedback value is an exported
## knob (architecture rule 6); the defaults are placeholders — feel tuning is a HITL pass.

@export var shake_strength_px: float = 6.0
@export var burst_amount: int = 8
@export var pop_rise_px: float = 40.0
@export var pop_duration: float = 0.5

@onready var gain_pop: Label = $GainPop
@onready var burst: CPUParticles2D = $Burst

var _home_position: Vector2
var _shake_tween: Tween
var _pop_tween: Tween


func _ready() -> void:
	_home_position = position
	pressed.connect(_on_pressed)
	gain_pop.visible = false
	burst.amount = burst_amount


func _on_pressed() -> void:
	Economy.sigh()
	_play_shake()
	burst.restart()
	_play_gain_pop()


func _play_shake() -> void:
	if is_instance_valid(_shake_tween):
		_shake_tween.kill()
	_shake_tween = create_tween()
	_shake_tween.tween_property(self, "position", _home_position + Vector2(shake_strength_px, -shake_strength_px), pop_duration * 0.2)
	_shake_tween.tween_property(self, "position", _home_position, pop_duration * 0.2)


func _play_gain_pop() -> void:
	if is_instance_valid(_pop_tween):
		_pop_tween.kill()
	gain_pop.text = "+" + NumberFormat.format(Economy.balance.click_patience)
	gain_pop.visible = true
	gain_pop.modulate.a = 1.0
	_pop_tween = create_tween()
	_pop_tween.tween_property(gain_pop, "position:y", gain_pop.position.y - pop_rise_px, pop_duration)
	_pop_tween.parallel().tween_property(gain_pop, "modulate:a", 0.0, pop_duration)
	_pop_tween.tween_callback(_hide_pop)


func _hide_pop() -> void:
	gain_pop.visible = false