extends Node

var api: Variant
var breakdown_enabled: bool = true

func _ready() -> void:
	add_to_group("cjm_preferences")
	_init_preferences.call_deferred()

func _init_preferences() -> void:
	api = ModAPI.for_mod(self)
	if api != null:
		breakdown_enabled = bool(api.machine_get("breakdown_enabled", true))
	print("[CJM 0.1.3] init api=", api != null, " enabled=", breakdown_enabled, " net=", Net.active)

func toggle_breakdowns() -> bool:
	print("[CJM] toggle requested old=", breakdown_enabled, " net=", Net.active)
	if api == null:
		_init_preferences()
	if api == null:
		print("[CJM] toggle failed: no API")
		return false
	var desired: bool = not breakdown_enabled
	var saved: bool = api.machine_set("breakdown_enabled", desired)
	print("[CJM] machine_set result=", saved, " desired=", desired, " readback=", api.machine_get("breakdown_enabled", null))
	if not saved:
		return false
	breakdown_enabled = desired
	return true
