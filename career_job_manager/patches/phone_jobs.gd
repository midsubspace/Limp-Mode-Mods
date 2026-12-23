extends "res://systems/ui/phone/app_jobs.gd"

func _add_hw_row(job_id: String, entry: Dictionary) -> bool:
	var prefs := get_tree().get_first_node_in_group("cjm_preferences")
	if (not Net.active or Net.is_host()) and prefs != null and not bool(prefs.get("breakdown_enabled")):
		if CAREER_JOBS.is_road_id(job_id) and String(entry.get("state", "")) == HW_NET.STATE_OFFERED:
			if not preload("res://systems/career/tutorial/career_tutorial_state.gd").hold():
				print("[CJM] hiding offered breakdown: ", job_id)
				return false
	return super(job_id, entry)
