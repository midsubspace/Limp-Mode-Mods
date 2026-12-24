extends "res://systems/ui/workshop_panel.gd"

const RST := preload("mod://stock.gd")

func _fingerprint_inventory(out: PackedStringArray) -> void:
	super(out)
	if RST.allowed(self) and _crane == null and is_instance_valid(_menu) \
			and _menu.has_method("crstorage_transaction_ready_v011"):
		out.append("remote:%s" % str(hash(RST.snapshots(self))))

func _slot_rows(slot: String) -> Array:
	var rows: Array = super(slot)
	if _crane != null or _menu == null or not is_instance_valid(_car) or not _car.is_books_authority() or not RST.allowed(self):
		return rows
	var bag: Inventory = _player.inventory
	if not RST.valid_bag(bag) or not _menu.has_method("crstorage_transaction_ready_v011") \
			or not _menu.call("crstorage_transaction_ready_v011", _car, bag):
		return rows
	var part_type: String = _car.parts.slot_part_type(slot)
	var new_items: Dictionary = {}
	var new_sources: Dictionary = {}
	var used: Array[Dictionary] = []
	var used_sources: Array[Dictionary] = []
	for snap in RST.snapshots(self):
		var src: Dictionary = snap["source"]
		for raw in snap["items"]:
			var id := String(raw)
			if int(snap["items"][id]) <= 0 or bag.count(id) > 0 or new_items.has(id) or not RST.item_ok(id):
				continue
			var item := ContentRegistry.get_resource_or_null("items", id) as ItemSpec
			var part := ContentRegistry.get_resource_or_null("parts", item.part_id) as PartSpec
			if part.part_type != part_type:
				continue
			new_items[id] = int(snap["items"][id])
			new_sources[id] = src
		for raw in snap["used"]:
			if not raw is Dictionary or RST.normalized_used(raw).is_empty():
				continue
			var part := ContentRegistry.get_resource_or_null("parts", String(raw.get("part_id", ""))) as PartSpec
			if part == null or part.part_type != part_type or RST.find_exact(bag.used_parts(), raw) >= 0:
				continue
			used.append(raw.duplicate(true))
			used_sources.append(src)
	if new_items.is_empty() and used.is_empty():
		return rows
	var preview: Inventory = RST.preview(bag, new_items, used)
	_menu.set_meta(RST.PREVIEW, new_items.keys())
	var extra: Array = ACTIONS.for_slot(_menu, _car, preview, slot)
	_menu.remove_meta(RST.PREVIEW)
	var shown_used: Array = preview.used_parts()
	preview.free()
	var additions: Array = []
	for row in extra:
		var a: Dictionary = row.get("action", {})
		if String(a.get("type", "")) not in ["install_new", "install_used", "replace"]:
			continue
		var marker: Dictionary = {}
		if a.has("used_index"):
			var idx := int(a["used_index"])
			if idx < 0 or idx >= shown_used.size():
				continue
			var entry: Dictionary = shown_used[idx]
			var orig: int = RST.find_exact(used, entry)
			if orig < 0:
				continue
			marker = {"source": used_sources[orig], "entry": entry.duplicate(true)}
		elif new_sources.has(String(a.get("item", ""))):
			marker = {"source": new_sources[String(a["item"])]}
		if marker.is_empty():
			continue
		a[RST.KEY] = marker
		if not RST.legal_action(a):
			continue
		row["label"] = String(row["label"]) + " [Storage]"
		additions.append(row)
	if not additions.is_empty():
		# Native 'no part' placeholder is obsolete once a valid option exists.
		rows = rows.filter(func(r): return String(r.get("kind", "")) != "missing")
		rows.append_array(additions)
	return rows

# Native choices keep their normal conditions and fit checks. Actual bag
# options appear before remote options, even if the remote part is newer.
func _choice_action(rows: Array, title: String, id: String, slot: String) -> Dictionary:
	var result: Dictionary = super(rows, title, id, slot)
	var options: Array = result["action"]["options"]
	var handlers: Dictionary = result["handlers"]
	var personal: Array = []
	var remote: Array = []
	for option in options:
		var action: Dictionary = handlers.get(String(option["id"]), {})
		if action.has(RST.KEY):
			remote.append(option)
		else:
			personal.append(option)
	personal.append_array(remote)
	result["action"]["options"] = personal
	return result

# Batch counts and queued jobs are deliberately native-only in v0.1.1.
func _rows_for(slot: String, wheel: bool) -> Array:
	if not wheel and _crane == null:
		return ACTIONS.for_slot(_menu, _car, _player.inventory, slot)
	return super(slot, wheel)

# A previously drawn row is not permission to start. In particular, do not
# pass a marked action to a native-only menu if the hook is unavailable.
func _run(action: Dictionary) -> void:
	if action.has(RST.KEY):
		if not is_instance_valid(_menu) or not is_instance_valid(_car) \
				or not _menu.has_method("crstorage_transaction_ready_v011") \
				or not _menu.call("crstorage_transaction_ready_v011", _car, _player.inventory):
			print(RST.TAG, " blocked stale remote UI selection")
			RunSave.hud_notice.emit("UI_NEEDS_PART")
			return
	super(action)
