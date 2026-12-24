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
