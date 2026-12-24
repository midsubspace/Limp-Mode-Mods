extends Node
const ACTIONS = preload("res://actions.gd")
var _crane
var _menu
var _car
var _player
func _fingerprint_inventory(_out: PackedStringArray) -> void: pass
func _slot_rows(_slot: String) -> Array: return [{"kind":"missing"}]
func _choice_action(rows: Array, _title: String, _id: String, _slot: String) -> Dictionary:
	var opts = []
	var handlers = {}
	for i in rows.size():
		opts.append({"id":str(i)})
		handlers[str(i)] = rows[i].action
	return {"action":{"options":opts},"handlers":handlers}
func _rows_for(_slot: String, _wheel: bool) -> Array: return []
func _run(action: Dictionary) -> void:
	_menu._start_action(action)
