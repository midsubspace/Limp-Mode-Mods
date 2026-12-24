extends Node

const CCC_AUTO_META := "ccc_auto_deadline_enabled"
var _api: Variant

func _ready() -> void:
	_api = ModAPI.for_mod(self)
	if _api == null:
		return
	get_tree().set_meta(CCC_AUTO_META, bool(_api.machine_get("auto_extend", true)))
	_api.add_pause_entry("Customer Call: Enable automatic +24h", _enable_auto)
	_api.add_pause_entry("Customer Call: Disable automatic +24h", _disable_auto)
	print("[CCC 0.2.1] auto extension=", get_tree().get_meta(CCC_AUTO_META))

func _enable_auto() -> void:
	_set_auto(true)

func _disable_auto() -> void:
	_set_auto(false)

func _set_auto(enabled: bool) -> void:
	if _api == null:
		return
	if _api.machine_set("auto_extend", enabled):
		get_tree().set_meta(CCC_AUTO_META, enabled)
		print("[CCC] automatic extension=", enabled)
