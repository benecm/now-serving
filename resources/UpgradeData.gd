class_name UpgradeData
extends Resource

## One upgrade as content data (CLAUDE.md rule 1): identity, copy, cost and the effect it
## applies when bought (issue #17). Economy reads these fields — it never hard-codes an
## upgrade. See docs/DESIGN.md "Upgrades".

enum EffectType {
	CLICK_ADD,          ## +magnitude Patience per click (stacks)
	CLICK_CHANCE_MULT,  ## clicks have `chance` probability to count ×magnitude
	PASSIVE_MULT,       ## +magnitude (fraction) to passive Patience (stacks)
	AUTO_CLICK,         ## +magnitude automatic clicks per second
	ONE_TIME_NPS,       ## one-off: +magnitude to the Now Serving rate
	TEMP_MULT,          ## ×magnitude to all gains for duration_sec seconds
}

@export var id: String = ""
@export var title: String = ""
@export var description: String = ""
@export var cost: float = 0.0
@export var currency: String = ""
@export var department: String = ""
@export var effect_type: EffectType = EffectType.CLICK_ADD
@export var magnitude: float = 0.0
## CLICK_CHANCE_MULT only: probability in (0, 1] that a click triggers the multiplier.
@export var chance: float = 0.0
## TEMP_MULT only: how long the boost lasts, in seconds.
@export var duration_sec: float = 0.0
## Purchase cap; -1 means unlimited.
@export var max_purchases: int = 1