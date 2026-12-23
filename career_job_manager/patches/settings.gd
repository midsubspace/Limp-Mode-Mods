extends "res://systems/ui/phone/app_settings.gd"

func _build_main() -> void:
	super()
	var prefs := get_tree().get_first_node_in_group("cjm_preferences")
	print("[CJM] settings build prefs=", prefs != null, " net=", Net.active)
	if prefs == null:
		return
	var button := _row("CareerBreakdownToggle", "Breakdown Jobs", "ON" if bool(prefs.get("breakdown_enabled")) else "OFF")
	button.disabled = false
	button.focus_entered.connect(func() -> void: print("[CJM] toggle focused net=", Net.active))
	button.button_down.connect(func() -> void: print("[CJM] button_down"))
	button.button_up.connect(func() -> void: print("[CJM] button_up"))
	button.pressed.connect(func() -> void:
		print("[CJM] pressed signal")
		if bool(prefs.call("toggle_breakdowns")):
			_rebuild.call_deferred()
			_cjm_restore_focus.call_deferred()
		else:
			print("[CJM] preference unchanged"))

func _cjm_restore_focus() -> void:
	var next := _rows.get_node_or_null("CareerBreakdownToggle") as Control
	if next != null:
		next.grab_focus()
