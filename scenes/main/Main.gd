extends Control

## Game root (Phase 0 skeleton): hosts the F1 debug panel. The game itself lands in Phase 1.

@onready var debug_panel: Control = $DebugPanel


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_toggle"):
		debug_panel.visible = not debug_panel.visible