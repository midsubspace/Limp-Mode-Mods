extends "res://systems/ui/registration_panel.gd"

var _crg_car: CarController
var _crg_old: Transform3D

func _crg_allowed(car: CarController) -> bool:
	if not CAREER_TEAM.on() or not Net.active or not Net.is_host() or not multiplayer.get_peers().is_empty():
		return false
	if car == null or not is_instance_valid(car) or car.is_queued_for_deletion() or not car.is_multiplayer_authority():
		return false
	if car.occupied or car.spec == null or not CAREER_TEAM.car_ours(car.owner_uid) or car.sale_locked or car.listed_frozen:
		return false
	if RunSave.rp_cars == null or RunSave.job_blocks_claim(car):
		return false
	if String(RunSave.rp_cars.trade_refusal(car)) != "" or String(RunSave.rp_cars.holder_of(car.car_uid)) != "":
		return false
	if not (RunSave.rp_cars.listing_of(car.car_uid) as Dictionary).is_empty():
		return false
	for seat in car.seats:
		if int(car.seats[seat]) != 0:
			return false
	return car.linear_velocity.length() < 0.5 and car.angular_velocity.length() < 0.5

func _team_row(uid: int, my_slot: int, stored_all: Dictionary, fleet: Dictionary) -> Control:
	var row: Control = super(uid, my_slot, stored_all, fleet)
	if stored_all.has(uid) or _rp_garage_busy or is_instance_valid(_crg_car):
		return row
	var live: CarController = _live_car(uid)
	if not _crg_allowed(live) or _office == null or not is_instance_valid(_office) or bool(_office.call("car_in_reach", live)):
		return row
	var line: Node = row.get_child(0)
	var btn := line.get_child(line.get_child_count() - 1) as Button
	if btn == null or not btn.disabled:
		return row
	btn.text = "SEND TO GARAGE"
	btn.disabled = false
	_paint_button(btn, LOOK.INK)
	btn.pressed.connect(_ask_garage.bind(uid))
	return row

func _rp_store(uid: int) -> void:
	var car: CarController = _live_car(uid)
	if car == null or _office == null or not is_instance_valid(_office) or bool(_office.call("car_in_reach", car)):
		super(uid)
		return
	if _rp_garage_busy or is_instance_valid(_crg_car) or not _crg_allowed(car):
		_say("Remote storage unavailable", false)
		return
	var facts: Dictionary = _rp_garage_facts()
	var station: Dictionary = RP_GARAGE.station_of(Net.player_key(1), {"station": facts})
	if not bool(station.get("ok", false)):
		_say("Garage station unavailable", false)
		return
	var spot: Variant = RP_GARAGE._free_spot(get_tree(), station["spot"], car.spec, station["offsets"], station["pos"])
	if not spot is Transform3D:
		_say("No free garage parking spot", false)
		return
	var gen: Node = HighwayGenerator.current
	var landing: Transform3D = spot
	if gen == null or not gen.has_ground_at(landing.origin):
		_say("Garage ground not loaded", false)
		return
	_crg_old = RunSave.world_abs_t(car.global_transform)
	_crg_car = car
	car.global_transform = landing
	car.linear_velocity = Vector3.ZERO
	car.angular_velocity = Vector3.ZERO
	car.reset_physics_interpolation()
	print("[CRG] relocated uid=", uid, " for native storage")
	super(uid)
	if not _rp_garage_busy:
		_crg_restore()

func _on_rp_garage_answer(reason: String, car_name: String, verdict: Dictionary) -> void:
	if reason == RP_GARAGE.ASK_STORE and is_instance_valid(_crg_car):
		if not bool(verdict.get("ok", false)):
			_crg_restore()
		else:
			_crg_car = null
			print("[CRG] native storage accepted")
	super(reason, car_name, verdict)

func _crg_restore() -> void:
	if is_instance_valid(_crg_car) and not _crg_car.is_queued_for_deletion():
		_crg_car.global_transform = RunSave.world_local_t(_crg_old)
		_crg_car.reset_physics_interpolation()
		print("[CRG] storage refused; restored original position")
	_crg_car = null
