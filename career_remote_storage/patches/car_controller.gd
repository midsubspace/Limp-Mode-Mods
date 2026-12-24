extends "res://systems/vehicle/car_controller.gd"

const RST := preload("mod://stock.gd")

func _work_missing(action: Dictionary, inv: Inventory) -> String:
	if not action.has(RST.KEY):
		return super(action, inv)
	if not is_books_authority() or not RST.available(self, action, inv):
		print(RST.TAG, " declined at completion: stock/authority changed")
		return "UI_NEEDS_PART"
	# Native preflight still sees actual carried tools and native fit/place
	# guards. The selected remote part is present only in this preview.
	var check := action.duplicate(true)
	var items: Dictionary = {}
	var used: Array = []
	if action.has("used_index"):
		used.append(action[RST.KEY]["entry"])
		check["used_index"] = 0
	else:
		items[String(action["item"])] = 1
	var virtual := RST.preview(inv, items, used)
	var reason: String = super(check, virtual)
	virtual.free()
	return reason

func _pay_work(action: Dictionary, inv: Inventory) -> Dictionary:
	if not action.has(RST.KEY):
		return super(action, inv)
	if not is_books_authority() or not RST.available(self, action, inv):
		return {}
	# A personal copy that appeared during the work timer takes priority.
	var local := action.duplicate(true)
	local.erase(RST.KEY)
	if action.has("used_index"):
		var idx: int = RST.find_exact(inv.used_parts(), action[RST.KEY]["entry"])
		if idx >= 0:
			local["used_index"] = idx
			return super(local, inv)
	elif inv.count(String(action["item"])) > 0:
		return super(local, inv)
	# Already verified in standard request_work. Revalidate the keeper-side
	# denial before debiting remote storage; native _run_work still repeats it.
	var worker: int = multiplayer.get_unique_id() if Net.active else 0
	var reason: String = _work_denied_reason(action, worker)
	if not reason.is_empty():
		RunSave.hud_notice.emit(reason)
		print(RST.TAG, " declined before debit: ", reason)
		return {}
	# Exact one-part debit; native action is what runs on the car. A native
	# installation rejection refunds via its standard bag yield, never by
	# creating another part in storage.
	return RST.take(self, action)
