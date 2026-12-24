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
	print("[CJM 0.1.4] init api=", api != null, " enabled=", breakdown_enabled, " net=", Net.active)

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
	_diag_wait = 0.0
	return true


# Diagnostic observer only: no replacements or calls that create, accept,
# reroute, cancel or remove house jobs. Sample the host once per 10 seconds.
const DIAG_INTERVAL: float = 10.0
var _diag_wait: float = 0.0
var _diag_world: bool = false

func _process(delta: float) -> void:
	if not RunSave.career_world() or (Net.active and not Net.is_host()):
		_diag_world = false
		_diag_wait = 0.0
		return
	if not _diag_world:
		_diag_world = true
		_diag_wait = 0.0
		print("[CJM DIAG] career host entered; sampling every 10 seconds")
	_diag_wait -= delta
	if _diag_wait > 0.0:
		return
	_diag_wait = DIAG_INTERVAL
	_diag_snapshot()

func _diag_snapshot() -> void:
	var now: float = float(RunSave.world_hours)
	var bank: Variant = RunSave.get("rp_bank")
	var ws: Node = bank.get_node_or_null("CareerWorkshop") if bank is Node else null
	var npc: Node = ws.get_node_or_null("CareerNpcCars") if ws != null else null
	var scheduler: Node = get_tree().get_first_node_in_group("career_jobs")
	var saved: Dictionary = RunSave.story
	var people: Dictionary = RunSave.career_people_book()
	var tutorial := load("res://systems/career/tutorial/career_tutorial_state.gd") as Script
	var hours := load("res://systems/career/career_work_hours.gd") as Script
	var spots := load("res://systems/career/workshop/career_workshop_spots.gd") as Script
	var npc_main := load("res://systems/career/people/career_npc_car_main.gd") as Script
	if tutorial == null or hours == null or spots == null or npc_main == null:
		print("[CJM DIAG] unavailable: game diagnostic script missing")
		return
	var held: bool = bool(tutorial.call("hold"))
	var open_now: bool = bool(hours.call("is_open", now))
	var ready: bool = not people.is_empty()
	var files_ready: bool = ready and npc != null and bool(npc.get_script().call("files_ready", people))
	var npc_book: Dictionary = _diag_dict(saved.get("career_npc_cars", {}))
	var queue: Array = _diag_array(npc_book.get("queue", []))
	var job_knobs: Resource = npc_main.call("bal") as Resource
	var job_dice: bool = job_knobs != null and bool(job_knobs.get("job_dice"))
	var jobs: Dictionary = RunSave.job_book()
	var road_states: Dictionary = {}
	for id in jobs:
		if String(id).begins_with("hw_rep_cj_"):
			var state: String = String(_diag_dict(jobs[id]).get("state", "?"))
			road_states[state] = int(road_states.get(state, 0)) + 1
	var info: Dictionary = {
		"breakdowns_enabled": breakdown_enabled, "world_h": snappedf(now, 0.01),
		"clock_h": snappedf(float(hours.call("clock", now)), 0.01),
		"working_hours": open_now, "tutorial_hold": held,
		"people_ready": ready, "people_count": _diag_array(people.get("people", [])).size(),
		"npc_files_ready": files_ready, "npc_node": npc != null, "workshop_node": ws != null,
		"road_scheduler": scheduler != null, "road_states": road_states,
		"job_dice_enabled": job_dice, "npc_queue_total": queue.size(),
		"npc_last_hour": npc_book.get("jh", -1), "team_points": npc_book.get("team_pts", 0),
		"npc_day_plan": npc_book.get("jplan", {}), "npc_saved_counters": npc_book.get("n", {})
	}
	if npc != null:
		info["npc_worker"] = npc.get("_job")
		info["npc_today"] = npc.get("job_today")
		info["npc_inbound"] = _diag_dict(npc.get("inbound")).size()
	if scheduler != null:
		info["road_busy"] = scheduler.get("_road_busy")
		info["road_next_call_h"] = scheduler.get("next_call_h")
		info["road_forced_kinds"] = str(scheduler.get("_force_kinds"))
	print("[CJM DIAG] world ", JSON.stringify(info))
	if ws == null:
		return
	var houses: Array = ws.call("team_houses")
	var workshops: Array = ws.call("team_workshops")
	var enabled: bool = bool(ws.call("on"))
	var repair_target: String = String(npc.call("team_shop", "repair")) if npc != null else ""
	print("[CJM DIAG] businesses ", JSON.stringify({"workshop_system_on": enabled,
		"houses": houses, "house_targets": ws.call("house_targets"), "workshops": workshops,
		"repair_target": repair_target}))
	for house in houses:
		_diag_house(ws, npc, spots, String(house), queue, jobs, now, held, open_now, ready, files_ready, enabled, repair_target)

func _diag_house(ws: Node, npc: Node, spots: Script, plot: String, queue: Array, jobs: Dictionary,
		now: float, held: bool, open_now: bool, ready: bool, files_ready: bool, enabled: bool, repair_target: String) -> void:
	var total: int = 0
	var due: int = 0
	var forced_due: int = 0
	var next_due: float = -1.0
	for item in queue:
		var row: Dictionary = _diag_dict(item)
		if String(row.get("plot", "")) != plot:
			continue
		total += 1
		var at: float = float(row.get("due_h", 0.0))
		if next_due < 0.0 or at < next_due:
			next_due = at
		if at <= now:
			due += 1
			if bool(row.get("forced", false)):
				forced_due += 1
	var house_on: bool = bool(ws.call("house_on", plot))
	var arriving: bool = _diag_dict(ws.get("_arriving")).has(plot)
	var cap: int = int(spots.call("stall_count", plot))
	var unfinished: int = int(ws.call("house_open_jobs", plot))
	var free: int = int(ws.call("free_stall", plot))
	var states: Dictionary = {}
	var active_jobs: Dictionary = {}
	for id in jobs:
		var row: Dictionary = _diag_dict(jobs[id])
		if String(row.get("cw_shop", "")) != plot:
			continue
		var state: String = String(row.get("state", "?"))
		states[state] = int(states.get(state, 0)) + 1
		if state in ["offered", "open", "ready", "arrived"]:
			active_jobs[String(id)] = {"state": state, "phase": row.get("cw_phase", "")}
	var reason: String = "eligible_at_sample"
	if not enabled:
		reason = "workshop_system_off"
	elif not open_now and forced_due == 0:
		reason = "outside_work_hours"
	elif npc == null or not ready or not files_ready:
		reason = "npc_or_car_files_not_ready"
	elif not house_on:
		reason = "native_house_switch_off"
	elif arriving:
		reason = "another_customer_arriving"
	elif held and forced_due == 0:
		reason = "tutorial_hold"
	elif due == 0:
		reason = "no_due_customer"
	elif free <= 0:
		reason = "no_free_stall_or_lane_busy"
	elif not held and unfinished >= cap and forced_due == 0:
		reason = "unfinished_job_cap"
	print("[CJM DIAG] house ", JSON.stringify({
		"plot": plot, "native_house_on": house_on, "reason": reason,
		"queued": total, "due": due, "forced_due": forced_due, "next_due_h": next_due,
		"unfinished": unfinished, "capacity": cap, "first_free_stall": free,
		"arriving": arriving, "lane_busy": ws.call("house_lane_busy", plot),
		"repair_reroute_target": repair_target,
		"reroute_possible": not held and (not house_on or unfinished >= cap) and repair_target != "",
		"job_states": states, "active_jobs": active_jobs
	}))

func _diag_dict(value: Variant) -> Dictionary:
	return value if value is Dictionary else {}

func _diag_array(value: Variant) -> Array:
	return value if value is Array else []
