class_name DataValidator
extends RefCounted

## Non-shipping data validation (CLAUDE.md layout: tools/). Every content .tres under
## res://data must load and pass the field checks here; driven by tests/data/validator_test.gd.

const DATA_DIR := "res://data"


static func scan_files() -> Array[String]:
	var files: Array[String] = []
	_scan_dir(DATA_DIR, files)
	files.sort()
	return files


static func validate_directory() -> Array[String]:
	var files := scan_files()
	var entries: Array[Dictionary] = []
	var department_ids: Array[String] = []
	var npc_ids: Array[String] = []
	var problems: Array[String] = []
	var seen: Dictionary = {}
	for path: String in files:
		var res := ResourceLoader.load(path)
		if res == null:
			problems.append("%s: failed to load" % path)
			continue
		entries.append({"path": path, "res": res})
		var id := _id_of(res)
		if id != "":
			if seen.has(id):
				problems.append("%s: duplicate id '%s' (first seen in %s)" % [path, id, seen[id]])
			else:
				seen[id] = path
		var dept := res as DepartmentData
		if dept != null:
			department_ids.append(dept.id)
		var npc := res as NpcData
		if npc != null:
			npc_ids.append(npc.id)
	# Second pass so cross-file vocabularies are complete regardless of file order.
	for entry: Dictionary in entries:
		var path: String = entry["path"]
		var res: Resource = entry["res"]
		problems.append_array(_with_path(path, problems_for(res, department_ids, npc_ids)))
	return problems


static func problems_for(res: Resource, department_ids: Array[String], npc_ids: Array[String]) -> Array[String]:
	var problems: Array[String] = []
	var u := res as UpgradeData
	if u != null:
		if u.id.is_empty():
			problems.append("id is empty")
		if u.title.is_empty():
			problems.append("title is empty")
		if u.description.is_empty():
			problems.append("description is empty")
		if u.cost < 0.0:
			problems.append("cost is negative")
		if not Economy.CURRENCIES.has(u.currency):
			problems.append("unknown currency '%s'" % u.currency)
		if not department_ids.has(u.department):
			problems.append("unknown department '%s'" % u.department)
		if u.magnitude == 0.0:
			problems.append("magnitude is zero")
		if u.effect_type == UpgradeData.EffectType.CLICK_CHANCE_MULT and (u.chance <= 0.0 or u.chance > 1.0):
			problems.append("click chance must be in (0, 1]")
		if u.effect_type == UpgradeData.EffectType.TEMP_MULT and u.duration_sec <= 0.0:
			problems.append("temporary effect needs duration_sec > 0")
		if u.max_purchases != -1 and u.max_purchases < 1:
			problems.append("max_purchases must be >= 1 or -1")
		return problems
	var e := res as EventData
	if e != null:
		if e.id.is_empty():
			problems.append("id is empty")
		if e.title.is_empty():
			problems.append("title is empty")
		if e.text.is_empty():
			problems.append("text is empty")
		return problems
	var n := res as NpcData
	if n != null:
		if n.id.is_empty():
			problems.append("id is empty")
		if n.name.is_empty():
			problems.append("name is empty")
		return problems
	var d := res as DepartmentData
	if d != null:
		if d.id.is_empty():
			problems.append("id is empty")
		if d.name.is_empty():
			problems.append("name is empty")
		if d.unlock_at < 0.0:
			problems.append("unlock_at is negative")
		return problems
	var g := res as GossipLine
	if g != null:
		if g.text.is_empty():
			problems.append("text is empty")
		if not npc_ids.has(g.speaker):
			problems.append("unknown speaker '%s'" % g.speaker)
		if g.min_now_serving < 0.0:
			problems.append("min_now_serving is negative")
		return problems
	var eta := res as EtaLine
	if eta != null:
		if eta.text.is_empty():
			problems.append("text is empty")
		if eta.min_now_serving < 0.0:
			problems.append("min_now_serving is negative")
		return problems
	var bal := res as BalanceData
	if bal != null:
		if (bal.click_patience < 0.0 or bal.passive_patience_per_sec < 0.0
				or bal.base_nps < 0.0 or bal.click_nps_nudge < 0.0):
			problems.append("negative base number")
		return problems
	problems.append("unknown content type (not one of the known resource classes)")
	return problems


static func _scan_dir(dir_path: String, files: Array[String]) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		var full := dir_path.path_join(entry)
		if dir.current_is_dir():
			if not entry.begins_with("."):
				_scan_dir(full, files)
		elif entry.ends_with(".tres"):
			files.append(full)
		entry = dir.get_next()
	dir.list_dir_end()


static func _id_of(res: Resource) -> String:
	var u := res as UpgradeData
	if u != null:
		return u.id
	var e := res as EventData
	if e != null:
		return e.id
	var n := res as NpcData
	if n != null:
		return n.id
	var d := res as DepartmentData
	if d != null:
		return d.id
	return ""


static func _with_path(path: String, problems: Array[String]) -> Array[String]:
	var out: Array[String] = []
	for p: String in problems:
		out.append("%s: %s" % [path, p])
	return out