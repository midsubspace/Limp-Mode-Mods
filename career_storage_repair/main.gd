extends Node
## Standalone UI extension; no script replacements or proprietary assets.
const TAG := "[StorageRepair 0.1.0]"
const BUTTON := "CSRRepairAllParts"
const RIGHTS := preload("res://systems/drift/drift_rights.gd")
const TEAM := preload("res://systems/career/career_team.gd")
const CHESTS := [
	"res://systems/world/rp_house_chest.gd",
	"res://systems/world/placed_chest.gd",
	"res://systems/world/house_chest.gd",
	"res://systems/world/base_chest.gd",
]
var _elapsed := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	print(TAG, " loaded; solo Career host only")

func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed < 0.15:
		return
	_elapsed = 0.0
	for panel in get_tree().get_nodes_in_group("storage_panel"):
		_attach(panel)

func _session_ok() -> bool:
	return RunSave.career_world() and (not Net.active or (
		Net.is_host() and multiplayer.is_server() and multiplayer.get_peers().is_empty()))

func _eligible(panel: Node) -> Dictionary:
	if not _session_ok() or not is_instance_valid(panel) or not panel.is_inside_tree():
		return {}
	var window = panel.get("_panel")
	if not is_instance_valid(window) or not window.is_visible_in_tree():
		return {}
	var cars = panel.get("_cars_view")
	if is_instance_valid(cars) and cars.visible:
		return {}
	if panel.get_viewport().gui_is_dragging():
		return {}
	var player = panel.get("_player")
	if not is_instance_valid(player):
		return {}
	var inv = panel.call("_storage")
	if not is_instance_valid(inv) or inv == player.get("inventory") or inv.call("awaiting_keeper_state"):
		return {}
	var book = panel.get("_book")
	if is_instance_valid(book):
		var store = book.get("_store")
		var sid := String(book.get("sid"))
		if inv != book or not is_instance_valid(store) or sid.is_empty():
			return {}
		if not store.call("is_host") or not store.call("is_storage", sid) or not store.call("takes_used", sid):
			return {}
		return {"inv": inv, "store": store, "sid": sid}
	# Never touch profile-central storage, bags, car trunks, dumpster/corpse,
	# or unverified chest subclasses. Only the live native keeper may write.
	var chest = panel.get("_chest")
	if not is_instance_valid(chest) or chest.get("inventory") != inv or not chest.get("keeps_everything"):
		return {}
	var script = chest.get_script()
	if script == null or not CHESTS.has(script.resource_path):
		return {}
	if not inv.is_inside_tree() or inv.call("_is_mirror") or not inv.is_multiplayer_authority():
		return {}
	if not RIGHTS.may_operate(chest):
		return {}
	var plot: String = RIGHTS.rp_plot_of(chest)
	if not plot.is_empty():
		var plots = RunSave.get("rp_plots")
		if plots == null or not TEAM.same(String(plots.record(plot).get("owner", "")), TEAM.KEY):
			return {}
	if script.resource_path == CHESTS[0] and plot.is_empty():
		return {}
	if script.resource_path == CHESTS[1]:
		if chest.call("book_blocked") or not chest.get("_loaded") or String(chest.call("book_key")).is_empty():
			return {}
	if script.resource_path == CHESTS[2] and not RunSave.is_lock_open("buy_house:" + String(chest.get("lot_id"))):
		return {}
	return {"inv": inv}

func _attach(panel: Node) -> void:
	if not panel.has_method("_storage") or not panel.has_method("_fit_height"):
		return
	var bar = panel.get("_chest_bar")
	if not is_instance_valid(bar):
		return
	var column: Node = bar.get_parent()
	if not is_instance_valid(column):
		return
	var button := column.get_node_or_null(BUTTON) as Button
	if button == null:
		button = Button.new()
		button.name = BUTTON
		button.text = "REPAIR ALL PARTS (FREE)"
		button.tooltip_text = "Restore parts in this storage to 100% and fully charge batteries. No cost."
		button.custom_minimum_size.y = 36
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.hide()
		var sample = panel.get("_expand")
		if sample is Button:
			button.theme = sample.theme
			button.theme_type_variation = sample.theme_type_variation
		column.add_child(button)
		column.move_child(button, bar.get_index() + 1)
		button.pressed.connect(_pressed.bind(panel, button))
		print(TAG, " attached storage button at ", column.get_path())
	var show := not _eligible(panel).is_empty()
	if button.visible != show:
		button.visible = show
		panel.call_deferred("_fit_height")

# Restore parts to full raw condition, clearing the old repair-share so the
# native invariant condition + repair_share <= 1 remains true.
# Only recognized part IDs are touched; children can be stored in packages.
static func repair_entries(entries: Array, resolve: Callable) -> int:
	var changed := 0
	for entry in entries:
		if not entry is Dictionary:
			continue
		var id := String(entry.get("part_id", ""))
		var kind: String = resolve.call(id)
		if not kind.is_empty() and (entry.get("condition") is float or entry.get("condition") is int):
			var different: bool = float(entry["condition"]) != 1.0 or float(entry.get("repair_share", 0.0)) != 0.0
			if different:
				entry["condition"] = 1.0
				if entry.has("repair_share"):
					entry["repair_share"] = 0.0
			if kind == "battery" and float(entry.get("charge", -1.0)) != 1.0:
				entry["charge"] = 1.0
				different = true
			if different:
				changed += 1
		var children = entry.get("children")
		if children is Array:
			changed += repair_entries(children, resolve)
	return changed

func _part_kind(id: String, inv: Object) -> String:
	if id.is_empty():
		return ""
	var res = inv.call("used_part_res", id)
	if res == null:
		return ""
	# Native storage tiles identify batteries by part_type. Non-batteries keep charge=-1.
	if res is PartSpec and String(res.part_type) == "battery":
		return "battery"
	return "part"

func _pressed(panel: Node, button: Button) -> void:
	var ctx := _eligible(panel)
	if ctx.is_empty():
		print(TAG, " repair refused: session or storage changed")
		return
	var inv = ctx["inv"]
	var entries: Array
	if ctx.has("store"):
		entries = ctx["store"].call("used_of", ctx["sid"])
	else:
		entries = inv.call("used_parts").duplicate(true)
	var count := repair_entries(entries, _part_kind.bind(inv))
	if count > 0:
		if ctx.has("store"):
			var store = ctx["store"]
			var sid: String = ctx["sid"]
			store.call("_host_write", sid, store.call("items_of", sid), entries)
		else:
			# Keep every non-part inventory field intact. Native notification
			# versions, persists through the chest signal and syncs the UI.
			var live: Array = inv.get("_used_parts")
			live.assign(entries)
			inv.call("_after_change")
		print(TAG, " restored ", count, " part(s); native storage update sent")
	else:
		print(TAG, " no damaged parts or discharged batteries found")
	if is_instance_valid(button):
		button.text = "REPAIRED %d PART(S)" % count if count > 0 else "ALL PARTS ALREADY REPAIRED"
		get_tree().create_timer(2.0).timeout.connect(func():
			if is_instance_valid(button):
				button.text = "REPAIR ALL PARTS (FREE)")
