class_name DepartmentData
extends Resource

## One department/floor. unlock_at is the Now Serving milestone; each department's
## mechanic arrives with its implementation phase. See docs/DESIGN.md "Departments".

@export var id: String = ""
@export var name: String = ""
@export var unlock_at: float = 0.0