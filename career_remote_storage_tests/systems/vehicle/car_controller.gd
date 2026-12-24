extends Node
var parts = Parts.new()
var denied = ""
func is_books_authority(): return true
func _work_missing(_action: Dictionary, _inv: Inventory) -> String: return ""
func _pay_work(action: Dictionary, inv: Inventory) -> Dictionary:
	if action.has("used_index"):
		action["entry"] = inv.take_used_part(action["used_index"])
	else:
		if not inv.remove(action["item"]): return {}
	return action
func _work_denied_reason(_action, _worker): return denied
class Parts extends RefCounted:
	func slot_part_type(_slot): return "radiator"
