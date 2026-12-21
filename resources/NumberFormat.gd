class_name NumberFormat
extends RefCounted

## Shared big-number display formatting; every currency display goes through this (CLAUDE.md).
## shortcut: suffixes stop at T, extend SUFFIXES if the balance ever passes 999T.

const DECIMALS := 2
const SUFFIXES := ["K", "M", "B", "T"]


static func format(value: float) -> String:
	if value < 0.0:
		return "-" + format(-value)
	if value < 1000.0:
		if is_equal_approx(fmod(value, 1.0), 0.0):
			return str(int(value))
		return "%.*f" % [DECIMALS, value]
	var scaled := value
	var tier := 0
	while scaled >= 1000.0 and tier < SUFFIXES.size():
		scaled /= 1000.0
		tier += 1
	return "%.*f" % [DECIMALS, scaled] + SUFFIXES[clampi(tier - 1, 0, SUFFIXES.size() - 1)]