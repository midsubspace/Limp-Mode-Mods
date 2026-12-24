extends "res://systems/career/workshop/career_job_window.gd"

const CCC_UI_KEY := "ccc_pickup_h"
var _ccc_call: Button
var _ccc_extend_button: Button
var _ccc_last_status: String = ""

func _ready() -> void:
	super()
	_ccc_call = Button.new()
	_ccc_call.name = "CallCustomer"
	_ccc_call.theme_type_variation = _close.theme_type_variation
	_ccc_call.text = "CALL CUSTOMER"
	_ccc_call.tooltip_text = "Ask the customer to collect the finished car in 3 in-game minutes."
	_ccc_call.visible = false
	_close.get_parent().add_child(_ccc_call)
	_close.get_parent().move_child(_ccc_call, _close.get_index())
	_ccc_call.pressed.connect(_ccc_pressed)
	_ccc_extend_button = Button.new()
	_ccc_extend_button.name = "ExtendCustomerDeadline"
	_ccc_extend_button.theme_type_variation = _close.theme_type_variation
	_ccc_extend_button.text = "CALL CUSTOMER (+24H)"
	_ccc_extend_button.tooltip_text = "Contact the customer to extend the promised pickup deadline by 24 in-game hours."
	_ccc_extend_button.visible = false
	_close.get_parent().add_child(_ccc_extend_button)
	_close.get_parent().move_child(_ccc_extend_button, _close.get_index())
	_ccc_extend_button.pressed.connect(_ccc_extend_pressed)

func _ccc_view_entry(e: Dictionary) -> Dictionary:
	# Only the clipboard shows the earlier pickup appointment. The original
	# deadline in the actual job book still controls rewards and reviews.
	if not e.has(CCC_UI_KEY) or String(e.get("state", "")) != "ready":
		return e
	var view: Dictionary = e.duplicate()
	view[RULES.WANT_KEY] = minf(float(e.get(RULES.WANT_KEY, e[CCC_UI_KEY])), float(e[CCC_UI_KEY]))
	return view

func _pickup(e: Dictionary) -> String:
	return super(_ccc_view_entry(e))

func _bottom(e: Dictionary) -> void:
	super(_ccc_view_entry(e))
	if is_instance_valid(_ccc_extend_button):
		_ccc_extend_button.visible = false
		if _kind == KIND_CAR and not e.is_empty() and is_instance_valid(_book) and _book.has_method("ccc_extend_status"):
			_ccc_extend_button.visible = String(_book.call("ccc_extend_status", _job_id)) == "available"
	if _ccc_call == null:
		return
	_ccc_call.visible = false
	_ccc_call.disabled = true
	if _kind != KIND_CAR or e.is_empty() or _book == null or not is_instance_valid(_book):
		return
	if not _book.has_method("ccc_call_status"):
		_ccc_log_status("workshop_patch_missing")
		return
	var status: String = String(_book.call("ccc_call_status", _job_id))
	_ccc_log_status(status)
	_ccc_call.visible = status in ["available", "scheduled", "soon"]
	_ccc_call.disabled = status != "available"
	match status:
		"scheduled":
			_ccc_call.text = "CUSTOMER CALLED"
		"soon":
			_ccc_call.text = "PICKUP SOON"
		_:
			_ccc_call.text = "CALL CUSTOMER"

func _ccc_pressed() -> void:
	if _book == null or not is_instance_valid(_book) or not _book.has_method("ccc_request_call"):
		return
	if bool(_book.call("ccc_request_call", _job_id)):
		_render()
		_close.grab_focus()

func _ccc_log_status(status: String) -> void:
	var signature: String = _job_id + "|" + status
	if signature == _ccc_last_status:
		return
	_ccc_last_status = signature
	print("[CCC] order ", _job_id, " status=", status,
		" net=", Net.active, " host=", (not Net.active or Net.is_host()))

func _ccc_extend_pressed() -> void:
	if not is_instance_valid(_book) or not _book.has_method("ccc_request_extension"):
		return
	if bool(_book.call("ccc_request_extension", _job_id)):
		_render()
		_close.grab_focus()
