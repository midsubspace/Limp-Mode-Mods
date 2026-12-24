extends Node
var items = {"spare_radiator":2}
var used = [{"part_id":"radiator","condition":0.4,"repair_share":0.1,"charge":-1.0}]
func is_host(): return true
func is_storage(id): return id == "shop"
func storage_ids(): return ["shop","other"]
func items_of(_id): return items.duplicate()
func used_of(_id): return used.duplicate(true)
func host_take(_id,id,n,_why):
	if items.get(id,0)<n: return false
	items[id]-=n
	return true
func host_take_used(_id,index,_why): return used.pop_at(index)
