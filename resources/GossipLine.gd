class_name GossipLine
extends Resource

## One overheard gossip bubble. No id: feed items are never referenced by other data.
## min_now_serving gates the line; the Phase 2 gossip feed filters by progress.

@export var text: String = ""
@export var speaker: String = ""
@export var min_now_serving: float = 0.0