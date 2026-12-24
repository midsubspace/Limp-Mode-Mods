extends Node
var used = [{"part_id":"battery","condition":0.1,"charge":0.0}]
var items = {"new_part": 4}
var writes = 0
var owned = true
func is_host(): return true
func is_storage(_sid): return owned
func takes_used(_sid): return true
func used_of(_sid): return used.duplicate(true)
func items_of(_sid): return items.duplicate()
func _host_write(_sid, new_items, new_used):
	writes += 1
	items = new_items
	used = new_used
