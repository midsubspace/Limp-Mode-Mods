extends Node
var _used_parts: Array[Dictionary] = []
var items = {"new_part": 7}
var containers = [{"fluid": "oil", "liters": 2.5}]
var saved = {}
var writes = 0
var locked = false
func awaiting_keeper_state(): return locked
func _is_mirror(): return false
func used_parts(): return _used_parts.duplicate()
func used_part_res(id):
	if id == "battery": return PartSpec.new()
	if id == "tire" or id == "engine": return Resource.new()
	return null
func _after_change():
	writes += 1
	saved = {"used": _used_parts.duplicate(true), "items": items.duplicate(true), "containers": containers.duplicate(true)}
