extends "res://systems/career/workshop/career_workshop.gd"

# This separate timestamp never replaces the promised workshop deadline.
const CCC_CALL_KEY := "ccc_pickup_h"
const CCC_DELAY_H: float = 3.0 / 60.0

func ccc_call_status(job_id: String) -> String:
	if not is_host() or (Net.active and not Net.is_host()):
		return "guest"
	if not RunSave.career_world():
		return "not_career"
	if not on():
		return "workshop_off"
	if CAREER_TUTORIAL_STATE.hold():
		return "tutorial_hold"
	if not RULES.is_job_id(job_id):
		return "wrong_job_type"
	var e: Dictionary = RunSave.job_entry(job_id)
	if String(e.get("state", "")) != "ready":
		return "not_ready"
	if bool(e.get("cw_paid", false)):
		return "already_paid"
	if RunSave.is_own_ws_job(e) or int(e.get(JOB_RULES.PID_KEY, -1)) < 0:
		return "no_customer"
	if not is_team_shop(String(e.get(RULES.SHOP_KEY, ""))):
		return "not_team_shop"
	if not bool(e.get(AWAY_KEY, false)):
		return "customer_here"
	if e.has(CCC_CALL_KEY):
		return "scheduled"
	if not e.has(RULES.WANT_KEY):
		return "no_deadline"
	if float(e[RULES.WANT_KEY]) <= float(RunSave.world_hours) + CCC_DELAY_H:
		return "soon"
	return "available"

func ccc_request_call(job_id: String) -> bool:
	if ccc_call_status(job_id) != "available":
		print("[CCC] call declined: ", job_id, " status=", ccc_call_status(job_id))
		return false
	var e: Dictionary = RunSave.job_entry(job_id).duplicate(true)
	var due: float = float(RunSave.world_hours) + CCC_DELAY_H
	e[CCC_CALL_KEY] = due
	RunSave._set_job_entry(job_id, e)
	print("[CCC] called customer for ", job_id, " return_h=", due,
		" original_deadline_h=", e[RULES.WANT_KEY])
	return true

func _tick_job(job_id: String, entry: Dictionary, now: float) -> void:
	if bool(get_tree().get_meta("ccc_auto_deadline_enabled", false)) and not bool(entry.get(CCC_AUTO_KEY, false)):
		if ccc_extend_status(job_id) == "available" and _ccc_extend(job_id, true):
			entry = RunSave.job_entry(job_id)
	_ccc_sync_expiration(job_id, entry)
	# Only touch jobs explicitly scheduled by this mod. The original tick
	# still handles every job, customer return, billing and departure.
	if is_host() and (not Net.active or Net.is_host()) and entry.has(CCC_CALL_KEY):
		var state: String = String(entry.get("state", ""))
		if state == "open":
			# A repair that becomes unfinished again must be called anew.
			var reset: Dictionary = entry.duplicate(true)
			reset.erase(CCC_CALL_KEY)
			RunSave._set_job_entry(job_id, reset)
			entry = RunSave.job_entry(job_id)
			print("[CCC] call reset: job reopened ", job_id)
		elif not CAREER_TUTORIAL_STATE.hold() and ccc_call_status(job_id) == "scheduled" \
				and now >= float(entry[CCC_CALL_KEY]) \
				and String(entry.get(RULES.PHASE_KEY, "")) in [PH_ON_LIFT, PH_PLAYER_BAY, PH_PARKED] \
				and not _driving(job_id):
			# Use the exact normal return routine; no direct payment or removal.
			_come_back(job_id)
			entry = RunSave.job_entry(job_id)
			print("[CCC] normal customer return initiated: ", job_id, " now_h=", now,
				" promised_h=", entry.get(RULES.WANT_KEY, -1))
	super(job_id, entry, now)

# Persist the automatic marker in the same job entry as the new deadline.
const CCC_AUTO_KEY := "ccc_auto_extended_v1"
const CCC_EXTENSION_H: float = 24.0
const CCC_EXTENDED_KEY := "ccc_deadline_extended_v2"
const CCC_ACCEPTED_KEY := "career_jobs_accepted_h"

func ccc_extend_status(job_id: String) -> String:
	if not is_host() or (Net.active and not Net.is_host()):
		return "guest"
	if not RunSave.career_world() or not on() or CAREER_TUTORIAL_STATE.hold():
		return "unavailable"
	if not RULES.is_job_id(job_id):
		return "wrong_job_type"
	var e: Dictionary = RunSave.job_entry(job_id)
	if String(e.get("state", "")) != "open" or bool(e.get("cw_paid", false)):
		return "not_open"
	if RunSave.is_own_ws_job(e) or int(e.get(JOB_RULES.PID_KEY, -1)) < 0:
		return "no_customer"
	if not is_team_shop(String(e.get(RULES.SHOP_KEY, ""))):
		return "not_team_shop"
	if not e.has(RULES.WANT_KEY) or e.has(CCC_CALL_KEY):
		return "no_deadline_or_called"
	if not bool(e.get(AWAY_KEY, false)):
		return "customer_here"
	return "available"

func ccc_request_extension(job_id: String) -> bool:
	return _ccc_extend(job_id, false)

func _ccc_extend(job_id: String, automatic: bool) -> bool:
	if ccc_extend_status(job_id) != "available":
		return false
	var e: Dictionary = RunSave.job_entry(job_id).duplicate(true)
	if automatic and bool(e.get(CCC_AUTO_KEY, false)):
		return false
	var old_h: float = float(e[RULES.WANT_KEY])
	e[RULES.WANT_KEY] = old_h + CCC_EXTENSION_H
	e[CCC_EXTENDED_KEY] = true
	if automatic:
		e[CCC_AUTO_KEY] = true
	RunSave._set_job_entry(job_id, e)
	_ccc_sync_expiration(job_id, e)
	print("[CCC] deadline extended job=", job_id, " automatic=", automatic,
		" old_h=", old_h, " new_h=", e[RULES.WANT_KEY])
	return true

# The native accepted-job watchdog stores acceptance stamps separately.
# Ensure its expiry is no earlier than the promised pickup plus native grace.
func _ccc_sync_expiration(job_id: String, entry: Dictionary) -> void:
	if not is_host() or (Net.active and not Net.is_host()) or not RunSave.career_world():
		return
	if not RULES.is_job_id(job_id) or not JOB_RULES.is_career(entry):
		return
	if not String(entry.get("state", "")) in ["open", "ready"] or bool(entry.get("cw_paid", false)):
		return
	if not bool(entry.get(CCC_AUTO_KEY, false)) and not bool(entry.get(CCC_EXTENDED_KEY, false)):
		return
	if not entry.has(RULES.WANT_KEY) or RunSave.is_own_ws_job(entry) or not is_team_shop(String(entry.get(RULES.SHOP_KEY, ""))):
		return
	var limit: float = JOB_RULES.accepted_deadline_h(true)
	if limit <= 0.0:
		return
	var raw: Variant = RunSave.story.get(CCC_ACCEPTED_KEY, {})
	var stamps: Dictionary = raw if raw is Dictionary else {}
	var grace: float = maxf(0.0, float(RULES.bal().late_grace_h))
	var target: float = float(entry[RULES.WANT_KEY]) + grace - limit + 0.01
	var old: float = float(stamps.get(job_id, RunSave.world_hours))
	if stamps.has(job_id) and old >= target:
		return
	stamps[job_id] = maxf(old, target)
	RunSave.story[CCC_ACCEPTED_KEY] = stamps
	print("[CCC] expiration synchronized job=", job_id, " expiry_h=", float(stamps[job_id]) + limit, " promised_h=", entry[RULES.WANT_KEY])
