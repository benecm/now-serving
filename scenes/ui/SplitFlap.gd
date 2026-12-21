extends HBoxContainer

## Split-flap style "Now Serving" counter (issue #16). Binds to Economy through
## EventBus.now_serving_changed; seven fixed-width digit slots (ticket No. 1,000,000) so the
## layout never jumps as the counter grows. Placeholder look: digits blink with a stagger
## instead of real flap art — the feel/art HITL pass decides the real animation.
## Flip timing is exported knobs (rule 6).

const SLOT_COUNT := 7

@export var flip_duration: float = 0.08
@export var stagger_per_digit: float = 0.03

var digit_slots: Array[Label] = []

var _flip_tween: Tween


func _ready() -> void:
	var prefix := Label.new()
	prefix.text = "Now Serving:"
	prefix.custom_minimum_size = Vector2(110, 0)
	add_child(prefix)
	for i in SLOT_COUNT:
		var slot := Label.new()
		slot.name = "Digit%d" % i
		slot.custom_minimum_size = Vector2(22, 0)
		slot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(slot)
		digit_slots.append(slot)
	set_serving(Economy.now_serving)
	EventBus.now_serving_changed.connect(_on_serving_changed)


func _on_serving_changed(new_value: float) -> void:
	set_serving(new_value)


func set_serving(value: float) -> void:
	var text := str(int(minf(value, 9_999_999.0)))
	var pad := SLOT_COUNT - text.length()
	var flipped_orders: Array[int] = []
	for i in SLOT_COUNT:
		var slot := digit_slots[i]
		var next := text[i - pad] if i >= pad else ""
		if next != slot.text:
			slot.text = next
			if next != "":
				flipped_orders.append(i - pad)
	_animate_flips(flipped_orders)


func _animate_flips(changed_orders: Array[int]) -> void:
	if changed_orders.is_empty():
		return
	if is_instance_valid(_flip_tween):
		_flip_tween.kill()
	_flip_tween = create_tween()
	for order in changed_orders:
		var slot := digit_slots[order]
		_flip_tween.tween_interval(stagger_per_digit)
		_flip_tween.tween_property(slot, "modulate:a", 0.15, flip_duration * 0.5)
		_flip_tween.tween_property(slot, "modulate:a", 1.0, flip_duration * 0.5)