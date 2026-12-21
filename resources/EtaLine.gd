class_name EtaLine
extends Resource

## One stage-keyed ETA joke, rendered after "ETA: <time> — ". No id (same reasoning as
## GossipLine): lines are never referenced by other data. Economy picks the line with the
## highest min_now_serving at or below the current counter. Placeholder copy: HITL replaces.

@export var text: String = ""
@export var min_now_serving: float = 0.0