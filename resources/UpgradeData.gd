class_name UpgradeData
extends Resource

## One upgrade as content data (CLAUDE.md rule 1). The effect model arrives with
## Economy in Phase 1; this shape covers identity, copy and cost. See docs/DESIGN.md "Upgrades".

@export var id: String = ""
@export var title: String = ""
@export var description: String = ""
@export var cost: float = 0.0
@export var currency: String = ""
@export var department: String = ""