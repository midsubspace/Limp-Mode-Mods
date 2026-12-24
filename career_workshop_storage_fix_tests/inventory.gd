class_name Inventory
extends Node
var used: Array[Dictionary] = []
var locked = false
var bag: Inventory
var sid = "shop"
var _store: Node
var moves = 0
var limit = 99
var refusal = false
func awaiting_keeper_state(): return locked
func used_parts(): return used.duplicate(true)
func book_put_used(from: Inventory, index: int) -> bool:
	if refusal or used.size()>=limit or index<0 or index>=from.used.size(): return false
	used.append(from.used.pop_at(index))
	moves+=1
	return true
func book_take_used(to: Inventory,index: int) -> bool:
	if refusal or to.used.size()>=to.limit or index<0 or index>=used.size(): return false
	to.used.append(used.pop_at(index))
	moves+=1
	return true
