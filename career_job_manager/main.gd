extends Node

var api: Variant
var breakdown_enabled: bool = true

func _ready() -> void:
	api = ModAPI.for_mod(self)
	if api != null:
		breakdown_enabled = bool(api.machine_get("breakdown_enabled", true))
	add_to_group("cjm_preferences")

func toggle_breakdowns() -> bool:
	if api == null:
		return false
	if not api.machine_set("breakdown_enabled", not breakdown_enabled):
		return false
	breakdown_enabled = not breakdown_enabled
	return true
