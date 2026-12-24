extends Node
var parts = Parts.new()
var denied = ""
var bag: Inventory
var native_calls = 0
var reject_after_stage = false
func is_books_authority(): return true
func _local_inventory(): return bag
func _work_missing(action: Dictionary, inv: Inventory) -> String:
	if inv.count("toolbox") == 0: return "needs_tool"
	if action.has("used_index"):
		var i = int(action["used_index"])
		if i < 0 or i >= inv.used_parts().size(): return "needs_part"
	elif inv.count(action["item"]) < 1: return "needs_part"
	return ""
func request_work(action: Dictionary) -> Dictionary:
	native_calls += 1
	if reject_after_stage or _work_missing(action,bag)!="" or action.has("crstorage_source_v011"): return {}
	if action.has("used_index"):
		action["entry"] = bag.take_used_part(action["used_index"])
	else:
		if not bag.remove(action["item"]): return {}
	return action
func _work_denied_reason(_action, _worker): return denied
class Parts extends RefCounted:
	func slot_part_type(_slot): return "radiator"
