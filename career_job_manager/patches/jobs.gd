extends "res://systems/career/jobs/career_jobs.gd"

func _cjm_blocked() -> bool:
	if Net.active:
		return false
	var prefs := get_tree().get_first_node_in_group("cjm_preferences")
	return prefs != null and not bool(prefs.get("breakdown_enabled"))

func _maybe_call() -> void:
	if _cjm_blocked() and _force_kinds.is_empty():
		return
	super()

func _road_picked(out: Dictionary) -> void:
	if _cjm_blocked() and _force_kinds.is_empty():
		_road_busy = false
		_next_call()
		return
	super(out)

func _sms_new_calls() -> void:
	if _cjm_blocked() and not CAREER_TUTORIAL_STATE.hold():
		return
	super()
