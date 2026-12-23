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
