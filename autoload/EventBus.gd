extends Node

## Cross-system signals — CLAUDE.md rule 3. Emitters own the state; UI and other systems
## subscribe here instead of reaching into nodes with get_node() paths.

## Economy: patience changed (SIGH click, passive tick, future spending).
signal patience_changed(new_balance: float)

## Economy: the Now Serving counter moved.
signal now_serving_changed(new_value: float)

## Economy: ETA recomputed — seconds until 1,000,000 plus the stage-keyed joke line.
signal eta_changed(eta_seconds: float, line: String)