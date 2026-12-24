extends Node
## UI only: the native workshop book already accepts loose used parts.
## Refill the native grids without the outdated items-only display flag.
const GRID := preload("res://systems/ui/transfer_grid.gd")
const TEAM := preload("res://systems/career/career_team.gd")
const TAG := "[WorkshopStorageFix 0.1.0]"
const MARK := &"cwsf_rendered_v1"
var _elapsed := 0.0
var _pending: Dictionary = {}
var _rendering := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	print(TAG, " loaded; native workshop used-part view only")

func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed < 0.15:
		return
	_elapsed = 0.0
	for panel in get_tree().get_nodes_in_group("storage_panel"):
		_watch(panel)
		_sync(panel)

func _watch(panel: Node) -> void:
	if not is_instance_valid(panel):
		return
	# The original panel rebuilds both grids on every native bag/book change.
	# Defer and coalesce redraws so we never modify a grid during its fill.
	for key in ["_bag_grid", "_chest_grid"]:
		var grid = panel.get(key)
		if not grid is GridContainer:
			continue
		var cb := _grid_child.bind(panel)
		if not grid.child_entered_tree.is_connected(cb):
			grid.child_entered_tree.connect(cb)
	var open_cb := _queue.bind(panel)
	if panel.has_signal("opened") and not panel.is_connected("opened", open_cb):
		panel.connect("opened", open_cb)

func _grid_child(_child: Node, panel: Node) -> void:
	if not _rendering:
		_queue(panel)

func _queue(panel: Node) -> void:
	if not is_instance_valid(panel):
		return
	var id := panel.get_instance_id()
	if _pending.has(id):
		return
	_pending[id] = true
	_deferred_sync.call_deferred(id)

func _deferred_sync(id: int) -> void:
	_pending.erase(id)
	var panel = instance_from_id(id)
	if is_instance_valid(panel) and panel is Node:
		_sync(panel)

func _context(panel: Node) -> Dictionary:
	if not is_instance_valid(panel) or not panel.is_inside_tree():
		return {}
	if not RunSave.career_world() or (Net.active and (
			not Net.is_host() or not multiplayer.is_server() or not multiplayer.get_peers().is_empty())):
		return {}
	var window = panel.get("_panel")
	if not window is Control or not window.is_visible_in_tree() or panel.get_viewport().gui_is_dragging():
		return {}
	var player = panel.get("_player")
	var book = panel.get("_book")
	if not is_instance_valid(player) or not book is Inventory or not is_instance_valid(book):
		return {}
	var bag = player.get("inventory")
	if not bag is Inventory or not is_instance_valid(bag) or not bag.is_inside_tree() 			or not bag.is_multiplayer_authority() or bag.awaiting_keeper_state():
		return {}
	if not panel.has_method("_storage") or panel.call("_storage") != book or book.get("bag") != bag:
		return {}
	if not book.has_method("book_put_used") or not book.has_method("book_take_used") or book.awaiting_keeper_state():
		return {}
	var sid := String(book.get("sid"))
	var store = book.get("_store")
	var plots = RunSave.get("rp_plots")
	if sid.is_empty() or not is_instance_valid(store) or plots == null:
		return {}
	if not store.has_method("takes_used") or not store.call("is_host") 			or not store.call("is_storage", sid) or not store.call("takes_used", sid):
		return {}
	var rec: Dictionary = plots.record(sid)
	if not String(rec.get("type", "")).begins_with("workshop") 			or not TEAM.same(String(rec.get("owner", "")), TEAM.KEY):
		return {}
	var left = panel.get("_bag_grid")
	var right = panel.get("_chest_grid")
	var styles = panel.get("_styles")
	var menu = panel.get("_xfer")
	if not left is GridContainer or not right is GridContainer or not styles is Dictionary 			or not is_instance_valid(menu) or not panel.has_method("_drag_tile"):
		return {}
	return {"bag": bag, "book": book, "left": left, "right": right, "styles": styles, "menu": menu, "sid": sid}

func _marked(grid: GridContainer, stamp: String) -> bool:
	return is_instance_valid(grid) and grid.get_child_count() > 0 and String(grid.get_child(0).get_meta(MARK, "")) == stamp

func _mark(grid: GridContainer, stamp: String) -> void:
	if grid.get_child_count() > 0:
		grid.get_child(0).set_meta(MARK, stamp)

func _sync(panel: Node) -> void:
	if _rendering or not is_instance_valid(panel):
		return
	var ctx := _context(panel)
	if ctx.is_empty():
		# A native refresh normally clears our marks. If the live session
		# becomes ineligible while open, restore the native display instead.
		var window = panel.get("_panel")
		var grid = panel.get("_bag_grid")
		if window is Control and window.is_visible_in_tree() and grid is GridContainer 				and grid.get_child_count() > 0 and grid.get_child(0).has_meta(MARK) 				and not panel.get_viewport().gui_is_dragging() and panel.has_method("_refresh"):
			_rendering = true
			panel.call("_refresh")
			_rendering = false
		return
	var left: GridContainer = ctx["left"]
	var right: GridContainer = ctx["right"]
	var bag: Inventory = ctx["bag"]
	var book: Inventory = ctx["book"]
	# Native refresh removes all children, including the marker. This
	# distinguishes a fresh normal-items-only render from our last pass.
	var stamp := "%s:%s:%s" % [ctx["sid"], bag.get_instance_id(), book.get_instance_id()]
	if _marked(left, stamp) and _marked(right, stamp):
		return
	_rendering = true
	var drag := Callable(panel, "_drag_tile")
	var menu := Callable(ctx["menu"], "open_for")
	# Use the actual game's tiles and native transfer callbacks. Do not
	# create, remove, repair or move any item in this mod.
	GRID.fill(left, bag, book, ctx["styles"], 8, drag, false, false, menu)
	GRID.fill(right, book, bag, ctx["styles"], 12, drag, false, false, menu, Callable(), "chest.slot:")
	_mark(left, stamp)
	_mark(right, stamp)
	_rendering = false
	if panel.has_method("_fit_height"):
		panel.call_deferred("_fit_height")
	print(TAG, " restored used-part display at ", ctx["sid"], "; bag=", bag.used_parts().size(), " workshop=", book.used_parts().size())
