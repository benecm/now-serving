extends Node

## Single source of truth for every number (Patience, Forms, Stamps, Favours, Influence,
## Now Serving, NPS) - CLAUDE.md rule 2. Full economy logic lands in Phase 1.

const CURRENCIES: Array[String] = ["patience", "forms", "stamps", "favours", "influence"]

var balances: Dictionary = {}


func add_currency(kind: String, amount: float) -> void:
	if not CURRENCIES.has(kind):
		push_warning("Economy.add_currency: unknown currency '%s'" % kind)
		return
	balances[kind] = float(balances.get(kind, 0.0)) + amount