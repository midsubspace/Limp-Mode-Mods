extends "res://systems/career/jobs/career_jobs.gd"

var _cjm_last_state: String = ""
var _cjm_logged: Dictionary = {}

func _cjm_log_once(event: String) -> void:
	if not _cjm_logged.has(event):
		_cjm_logged[event] = true
		print("[CJM] ", event)

func _cjm_blocked() -> bool:
	var prefs := get_tree().get_first_node_in_group("cjm_preferences")
	var blocked: bool = (not Net.active or Net.is_host()) and prefs != null and not bool(prefs.get("breakdown_enabled"))
	var state: String = str([Net.active, Net.is_host() if Net.active else true, prefs != null, blocked])
	if state != _cjm_last_state:
		_cjm_logged.clear()
		_cjm_last_state = state
		print("[CJM] job gate [net, host, prefs, blocked]=", state)
	return blocked

func _maybe_call() -> void:
	if _cjm_blocked() and _force_kinds.is_empty():
		_cjm_log_once("ordinary breakdown scheduler blocked")
		return
	super()

func _road_picked(out: Dictionary) -> void:
	if _cjm_blocked() and _force_kinds.is_empty():
		_cjm_log_once("pending breakdown worker result blocked")
		_road_busy = false
		_next_call()
		return
	super(out)

func _sms_new_calls() -> void:
	if _cjm_blocked() and not CAREER_TUTORIAL_STATE.hold():
		_cjm_log_once("breakdown SMS scheduler blocked")
		return
	super()
