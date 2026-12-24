extends RefCounted
## Owned source resolution and one-piece withdrawals. Never modify a live
## inventory through its saved backing record.
const TEAM := preload("res://systems/career/career_team.gd")
const RIGHTS := preload("res://systems/drift/drift_rights.gd")
const TAG := "[RemoteStorage 0.1.1]"
const KEY := "crstorage_source_v011"
const PREVIEW := "crstorage_preview_items_v011"

static func allowed(node: Node) -> bool:
	return is_instance_valid(node) and node.is_inside_tree() and RunSave.career_world() and (
		not Net.active or (Net.is_host() and node.multiplayer.is_server()
		and node.multiplayer.get_peers().is_empty()))

static func valid_bag(inv: Inventory) -> bool:
	return is_instance_valid(inv) and inv.is_inside_tree() and not inv.is_queued_for_deletion() and inv.is_multiplayer_authority() and not inv.awaiting_keeper_state()

static func owned(plot: String) -> bool:
	var plots = RunSave.get("rp_plots")
	if plots == null or plot.is_empty():
		return false
	return TEAM.same(String(plots.record(plot).get("owner", "")), TEAM.KEY)

static func book(node: Node) -> Node:
	return node.get_node_or_null("/root/RunSave/RpBank/CareerStorage")

static func source_list(node: Node) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not allowed(node):
		return out
	var plots = RunSave.get("rp_plots")
	if plots == null:
		return out
	var seen: Dictionary = {}
	# The native workshop book remains available without a loaded scene.
	# Never use stale unowned records returned by storage_ids().
	var store = book(node)
	if is_instance_valid(store) and store.call("is_host"):
		for sid in store.call("storage_ids"):
			var plot := String(sid)
			if owned(plot) and store.call("is_storage", plot):
				out.append({"kind": "workshop", "id": plot})
	# House inventory has a stable key derived from the owned plot record.
	# When a live chest exists it always wins, even if temporarily locked.
	for raw in plots.owned_ids():
		var plot := String(raw)
		if not owned(plot):
			continue
		var rec: Dictionary = plots.record(plot)
		var owner := String(rec.get("owner", ""))
		if owner.is_empty() or String(rec.get("type", "")) != "house":
			continue
		var id := "player_house:" + plot + ":" + owner
		out.append({"kind": "house", "id": id, "plot": plot})
	# Placed chests use position keys. Only currently loaded, verified owned
	# plot chests are supported; never guess the owner of an unloaded key.
	for chest in node.get_tree().get_nodes_in_group("placed_chests"):
		var plot: String = RIGHTS.rp_plot_of(chest)
		if not owned(plot) or not RIGHTS.may_operate(chest):
			continue
		if chest.call("book_blocked") or not chest.get("_loaded"):
			continue
		var id := String(chest.call("book_key"))
		if id.is_empty() or seen.has(id):
			continue
		seen[id] = true
		out.append({"kind": "placed", "id": id, "plot": plot})
	return out

# Resolve fresh each time: existing but inaccessible live chests must NOT
# fall back to an offline copy. Ambiguous live duplicates fail closed.
static func live(node: Node, source: Dictionary) -> Dictionary:
	var kind := String(source.get("kind", ""))
	var id := String(source.get("id", ""))
	var group := "rp_house_chests" if kind == "house" else "placed_chests"
	var found: Array = []
	for chest in node.get_tree().get_nodes_in_group(group):
		var candidate := String(chest.get("lot_id")) if kind == "house" else String(chest.call("book_key"))
		if candidate == id:
			found.append(chest)
	if found.is_empty():
		return {"absent": true}
	if found.size() != 1:
		return {}
	var chest = found[0]
	if chest.is_queued_for_deletion() or not owned(String(source.get("plot", ""))) or RIGHTS.rp_plot_of(chest) != source.get("plot") or not RIGHTS.may_operate(chest):
		return {}
	var inv = chest.get("inventory")
	if not inv is Inventory or not valid_bag(inv):
		return {}
	if kind == "placed" and (chest.call("book_blocked") or not chest.get("_loaded")):
		return {}
	return {"inv": inv}

static func resolve(node: Node, source: Dictionary) -> Dictionary:
	if not allowed(node):
		return {}
	var kind := String(source.get("kind", ""))
	var id := String(source.get("id", ""))
	if kind == "workshop":
		var store = book(node)
		if not owned(id) or not is_instance_valid(store) or not store.call("is_host") or not store.call("is_storage", id):
			return {}
		return {"store": store, "items": store.call("items_of", id), "used": store.call("used_of", id)}
	if kind not in ["house", "placed"] or not owned(String(source.get("plot", ""))):
		return {}
	if kind == "house":
		var rec: Dictionary = RunSave.get("rp_plots").record(String(source["plot"]))
		if String(rec.get("type", "")) != "house" or id != "player_house:" + String(source["plot"]) + ":" + String(rec.get("owner", "")):
			return {}
	var l := live(node, source)
	if l.has("inv"):
		var inv: Inventory = l["inv"]
		return {"inv": inv, "items": inv.all(), "used": inv.used_parts()}
	if kind == "house" and l.get("absent", false):
		var state: Dictionary = RunSave.house_storage(id)
		# Old flat formats are deliberately skipped; only confirmed trio.
		if not state.get("items") is Dictionary:
			return {}
		return {"offline": state, "items": state["items"], "used": state.get("used", [])}
	return {}

static func item_ok(id: String) -> bool:
	var item := ContentRegistry.get_resource_or_null("items", id) as ItemSpec
	return item != null and item.item_type == "spare_part" and not item.part_id.is_empty() and ContentRegistry.get_resource_or_null("parts", item.part_id) is PartSpec

static func used_ok(entry: Dictionary) -> bool:
	return (entry.get("condition") is float or entry.get("condition") is int) and float(entry["condition"]) >= 0.0 and float(entry["condition"]) <= 1.0 and entry.get("children", []) is Array

static func snapshots(node: Node) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for source in source_list(node):
		var data := resolve(node, source)
		if data.is_empty():
			continue
		out.append({"source": source, "items": data["items"], "used": data["used"]})
	return out

static func find_exact(entries: Array, expected: Dictionary) -> int:
	for i in entries.size():
		if entries[i] == expected:
			return i
	return -1

# A detached, disposable inventory provides native filters with actual tools
# and chosen stock. No actual bag, save, or storage gets a preview addition.
static func preview(bag: Inventory, items: Dictionary, used: Array) -> Inventory:
	var inv := Inventory.new()
	var item_copy: Dictionary = bag.all()
	item_copy.erase("money")
	for id in items:
		item_copy[id] = int(items[id])
	inv.apply_save_state({"items": item_copy, "used": used.duplicate(true)})
	return inv

static func legal_action(action: Dictionary) -> bool:
	if String(action.get("type", "")) not in ["install_new", "install_used", "replace"] or action.has("crane"):
		return false
	var marker = action.get(KEY)
	if not marker is Dictionary or not marker.get("source") is Dictionary:
		return false
	var part := String(action.get("part_id", ""))
	if action.has("used_index"):
		if String(action["type"]) == "install_new" or action.has("item"):
			return false
		var entry = marker.get("entry")
		if not entry is Dictionary or not used_ok(entry) or String(entry.get("part_id", "")) != part:
			return false
		if not ContentRegistry.get_resource_or_null("parts", part) is PartSpec:
			return false
		var children: Array = entry.get("children", [])
		if not children.is_empty() and not children[0] is Dictionary:
			return false
		var child: String = String(children[0].get("part_id", "")) if not children.is_empty() else ""
		return child == String(action.get("child_part_id", ""))
	var id := String(action.get("item", ""))
	if String(action["type"]) == "install_used" or not item_ok(id):
		return false
	var item := ContentRegistry.get_resource_or_null("items", id) as ItemSpec
	return item.part_id == part and item.child_part_id() == String(action.get("child_part_id", ""))

# Availability only, for native _work_missing. Used identity is the entire
# selected dictionary, never a live list index retained over the work timer.
static func available(node: Node, action: Dictionary, bag: Inventory) -> bool:
	if not allowed(node) or not valid_bag(bag) or not legal_action(action):
		return false
	var marker: Dictionary = action[KEY]
	if action.has("used_index"):
		if find_exact(bag.used_parts(), marker["entry"]) >= 0:
			return true
	else:
		if bag.count(String(action["item"])) > 0:
			return true
	var data := resolve(node, marker["source"])
	if data.is_empty():
		return false
	if action.has("used_index"):
		return find_exact(data["used"], marker["entry"]) >= 0
	return int(data["items"].get(String(action["item"]), 0)) > 0

# Native keeper APIs debit the exact source. For an unloaded owned house,
# the host's world book is the authority; preserve all other fields exactly.
# Return a paid action consumable by the unchanged native car work path.
static func take(node: Node, action: Dictionary) -> Dictionary:
	if not allowed(node) or not legal_action(action):
		return {}
	var marker: Dictionary = action[KEY]
	var source: Dictionary = marker["source"]
	var data := resolve(node, source)
	if data.is_empty():
		return {}
	var paid: Dictionary = action.duplicate(true)
	paid.erase(KEY)
	var id := String(source["id"])
	if action.has("used_index"):
		var expected: Dictionary = marker["entry"]
		var idx := find_exact(data["used"], expected)
		if idx < 0:
			return {}
		var entry: Dictionary
		if data.has("store"):
			entry = data["store"].call("host_take_used", id, idx, "remote part install")
		elif data.has("inv"):
			entry = data["inv"].take_used_part(idx)
		else:
			var state: Dictionary = data["offline"]
			var list: Array = state["used"]
			entry = list.pop_at(idx)
			RunSave.set_house_storage(id, state)
		if entry.is_empty():
			return {}
		paid["entry"] = entry
	else:
		var item := String(action["item"])
		if int(data["items"].get(item, 0)) <= 0:
			return {}
		if data.has("store"):
			if not data["store"].call("host_take", id, item, 1, "remote part install"):
				return {}
		elif data.has("inv"):
			if not data["inv"].remove(item, 1):
				return {}
		else:
			var state: Dictionary = data["offline"]
			var items: Dictionary = state["items"]
			var left := int(items[item]) - 1
			if left == 0:
				items.erase(item)
			else:
				items[item] = left
			RunSave.set_house_storage(id, state)
	print(TAG, " withdrew ", action.get("part_id"), " from ", source["kind"], " ", id)
	return paid

# Known native used-entry fields. Allow absent default fields, but refuse
# unknown or malformed metadata rather than silently dropping it.
static func normalized_used(entry: Dictionary) -> Dictionary:
	if not used_ok(entry):
		return {}
	for key in entry:
		if key not in ["part_id", "condition", "charge", "repair_share", "children", "fluids", "life_mult"]:
			return {}
	for key in ["charge", "repair_share", "life_mult"]:
		if entry.has(key) and not (entry[key] is float or entry[key] is int):
			return {}
	if not entry.get("fluids", {}) is Dictionary:
		return {}
	var canon := entry.duplicate(true)
	canon["charge"] = float(entry.get("charge", -1.0))
	canon["repair_share"] = float(entry.get("repair_share", 0.0))
	if canon["repair_share"] < 0.0 or canon["repair_share"] > 1.0:
		return {}
	if canon.get("children", []).is_empty():
		canon.erase("children")
	if canon.get("fluids", {}).is_empty():
		canon.erase("fluids")
	if absf(float(canon.get("life_mult", 1.0)) - 1.0) <= 0.000001:
		canon.erase("life_mult")
	return canon

# Stage only after all preflight checks and an exact authoritative debit.
# Native add/add_used_entry is intentionally unconditional (also used for
# native refunds); consumption occurs synchronously immediately afterward.
# If native refuses later, the real part remains in, or is refunded to,
# the bag by the game's ordinary logic. Never fabricate a source refund.
static func stage_for_native(node: Node, car: Node, action: Dictionary, bag: Inventory) -> Dictionary:
	if not allowed(node) or not valid_bag(bag) or not is_instance_valid(car) \
			or not car.call("is_books_authority") or car.call("_local_inventory") != bag \
			or not available(node, action, bag):
		return {}
	var native := action.duplicate(true)
	native.erase(KEY)
	var is_used := action.has("used_index")
	var local_index := -1
	var expected: Dictionary = {}
	var canon: Dictionary = {}
	var items: Dictionary = {}
	var used: Array = []
	if is_used:
		expected = action[KEY]["entry"]
		canon = normalized_used(expected)
		if canon.is_empty():
			return {}
		local_index = find_exact(bag.used_parts(), expected)
		used.append(expected)
		native["used_index"] = 0
	else:
		items[String(action["item"])] = 1
	var dummy := preview(bag, items, used)
	var reason: String = car.call("_work_missing", native, dummy)
	dummy.free()
	if not reason.is_empty():
		print(TAG, " native preflight: ", reason)
		RunSave.hud_notice.emit(reason)
		return {}
	var worker: int = node.multiplayer.get_unique_id() if Net.active else 0
	reason = car.call("_work_denied_reason", native, worker)
	if not reason.is_empty():
		print(TAG, " native denial: ", reason)
		RunSave.hud_notice.emit(reason)
		return {}
	if is_used and local_index >= 0:
		native["used_index"] = local_index
		return native
	if not is_used and bag.count(String(action["item"])) > 0:
		return native
	# Verify native used-entry normalization on a detached bag before
	# withdrawing. Exact source matching still uses the original entry.
	if is_used:
		var trial := Inventory.new()
		trial.add_used_entry(expected)
		var result: Array = trial.used_parts()
		trial.free()
		if result.size() != 1 or normalized_used(result[0]) != canon:
			return {}
	var paid := take(node, action)
	if paid.is_empty():
		return {}
	if is_used:
		var index: int = bag.used_parts().size()
		bag.add_used_entry(paid["entry"])
		var actual: Array = bag.used_parts()
		if index >= actual.size() or normalized_used(actual[index]) != canon:
			printerr(TAG, " unexpected native bag change; no installation, inspect bag")
			return {}
		native["used_index"] = index
	else:
		var id := String(action["item"])
		var before: int = bag.count(id)
		bag.add(id, 1)
		if bag.count(id) != before + 1:
			printerr(TAG, " unexpected native bag quantity; no installation, inspect bag")
			return {}
	print(TAG, " staged one real part for native payment")
	return native
