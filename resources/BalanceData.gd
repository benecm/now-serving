class_name BalanceData
extends Resource

## Base numbers for the core loop (CLAUDE.md rule 1: balance numbers live in data, not code).
## The values in data/balance/core.tres are clearly-marked PLACEHOLDERS derived from DESIGN.md
## pacing targets; tools/balance_sim.gd output + the HITL balance pass tune them (PRD #13).

@export var click_patience: float = 1.0
@export var passive_patience_per_sec: float = 0.5
@export var base_nps: float = 0.0001
@export var click_nps_nudge: float = 0.05