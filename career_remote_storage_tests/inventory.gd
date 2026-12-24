class_name Inventory
extends Node
var items: Dictionary = {}
var used: Array[Dictionary] = []
var locked = false
func awaiting_keeper_state(): return locked
func all(): return items.duplicate()
func count(id): return int(items.get(id,0))
func used_parts(): return used.duplicate(true)
func apply_save_state(state):
	items = state.items.duplicate(true)
	used.assign(state.used)
func take_used_part(idx): return used.pop_at(idx)
func remove(id,n=1):
	if count(id)<n: return false
	items[id] -= n
	return true
func add(id,n=1):
	items[id] = count(id)+n
func add_used_entry(entry):
	var ent = entry.duplicate(true)
	ent["charge"] = float(entry.get("charge",-1.0))
	ent["repair_share"] = clampf(float(entry.get("repair_share",0.0)),0,1)
	if ent.get("children",[]).is_empty(): ent.erase("children")
	if ent.get("fluids",{}).is_empty(): ent.erase("fluids")
	if absf(float(ent.get("life_mult",1.0))-1.0)<=0.000001: ent.erase("life_mult")
	used.append(ent)
