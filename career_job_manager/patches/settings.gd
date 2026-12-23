extends "res://systems/ui/phone/app_settings.gd"

func _build_main() -> void:
	super()
	var prefs := get_tree().get_first_node_in_group("cjm_preferences")
	if prefs == null:
		return
	var button := _row("CareerBreakdownToggle", "Breakdown Jobs", "ON" if bool(prefs.get("breakdown_enabled")) else "OFF")
	button.disabled = Net.active
	button.pressed.connect(func() -> void:
		if bool(prefs.call("toggle_breakdowns")):
			_rebuild()
			var next := _rows.get_node_or_null("CareerBreakdownToggle") as Control
			if next != null:
				next.grab_focus())
