extends Node
var _car
var _inventory: Inventory
var _active: Dictionary = {}
var _paused: Dictionary = {}
var context_ok = true
var completed: Dictionary = {}
func spares_for(_part_type: String) -> Array: return []
func _start_action(action: Dictionary) -> void:
	_active = action
func _finish_timed() -> void:
	var action = _active
	_active = {}
	completed = _car.request_work(action)
func _cancel_action() -> void:
	_paused = _active
	_active = {}
func _discard_paused() -> void:
	_paused = {}
func _action_context_ok() -> bool: return context_ok
