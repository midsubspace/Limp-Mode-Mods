extends "res://systems/pc/os/hub/pc_hub.gd"

const CRS_TEAM := preload("res://systems/career/career_team.gd")
const CRS_SHOPS := preload("res://systems/career/career_npc_shops.gd")
const CRS_DEEDS := preload("res://systems/career/tutorial/career_deeds.gd")
const CRS_RULES := preload("res://systems/career/workshop/career_workshop_rules.gd")
const CRS_DIAG := preload("res://systems/career/workshop/career_diagnosis.gd")
const CRS_ROLL := preload("res://systems/quests/workshop_job_roll.gd")
const CRS_VIEW := preload("res://systems/career/workshop/career_job_view.gd")
const CRS_WORK := preload("res://systems/career/workshop/career_work_log.gd")
const CRS_LIMIT := 50
const CRS_PAGE_SIZE := 80
var _crs_panel: MarginContainer
var _crs_picker: OptionButton
var _crs_category: OptionButton
var _crs_vehicle: OptionButton
var _crs_job: OptionButton
var _crs_sort: OptionButton
var _crs_search: LineEdit
var _crs_list: VBoxContainer
var _crs_count: Label
var _crs_summary: Label
var _crs_status: Label
var _crs_controls: Control
var _crs_toggle: Button
var _crs_checkout: Button
var _crs_specs: Array = []
var _crs_rows: Array = []
var _crs_cart: Dictionary = {}
var _crs_need: Dictionary = {}
var _crs_missing: Dictionary = {}
var _crs_cheapest: Dictionary = {}
var _crs_queue: Array = []
var _crs_busy: bool = false
var _crs_cart_view: bool = false
var _crs_cart_checkout: bool = false
var _crs_reason: String = ""
var _crs_last_diag: String = ""
var _crs_completed: int = 0
var _crs_spent: int = 0
var _crs_cancel: bool = false
var _crs_generation: int = 0
var _crs_page_index: int = 0
var _crs_prev: Button
var _crs_more: Button

func _draw_rail() -> void:
	super()
	if not CRS_TEAM.on() or MAP.is_counter(ctx):
		return
	var b := Button.new()
	b.custom_minimum_size.y = 36
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var active: bool = is_instance_valid(_crs_panel)
	for state in ["normal", "hover", "pressed"]:
		var bg: Color = UI.RAIL_ON if active or state == "pressed" else (UI.RAIL_HOVER if state == "hover" else Color.TRANSPARENT)
		b.add_theme_stylebox_override(state, UI.box(bg, 8))
	var row := UI.hbox(9)
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 9
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(UI.icon_tile("cart", UI.area("web"), 28))
	var title := UI.label("Shopping", UI.S_TEXT, UI.RAIL_TEXT, UI.F_BOLD if active else UI.F_TEXT)
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(title)
	b.add_child(row)
	b.pressed.connect(_crs_open)
	_rail.add_child(b)

func goto(entry_id: String, tab_id: String = "") -> void:
	if _crs_busy:
		return
	_crs_close()
	super(entry_id, tab_id)

func shut() -> void:
	_crs_cancel = true
	_crs_close(true)
	super()

func step_back() -> bool:
	if is_instance_valid(_crs_panel):
		_crs_close()
		return true
	return super()

func _redraw(force: bool) -> void:
	super(force)
	if is_instance_valid(_crs_panel):
		_band.hide()
		_tab_bar.hide()

func _crs_style_picker(p: OptionButton) -> void:
	p.custom_minimum_size = Vector2(180, 34)
	p.add_theme_font_override("font", UI.F_TEXT)
	p.add_theme_font_size_override("font_size", UI.S_TEXT)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		p.add_theme_color_override(state, UI.TEXT)
	for state in ["normal", "hover", "pressed", "focus"]:
		p.add_theme_stylebox_override(state, UI.box(UI.CARD, 6, 10, 5, UI.FIELD_LINE, 1))
	var popup := p.get_popup()
	popup.add_theme_stylebox_override("panel", UI.box(UI.CARD, 6, 6, 6, UI.FIELD_LINE, 1))
	popup.add_theme_stylebox_override("hover", UI.box(UI.TABLE_STRIPE, 4))
	popup.add_theme_color_override("font_color", UI.TEXT)
	popup.add_theme_color_override("font_hover_color", UI.INK)
	popup.add_theme_font_override("font", UI.F_TEXT)

func _crs_open() -> void:
	if is_instance_valid(_crs_panel) or not CRS_TEAM.on() or _crs_busy:
		return
	_crs_generation += 1
	_crs_cart_view = false
	_crs_panel = MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		_crs_panel.add_theme_constant_override("margin_" + side, 12)
	var col := UI.vbox(7)
	_crs_panel.add_child(col)
	var head := UI.card(UI.area("web"), 14, 8)
	var hr := UI.hbox(8)
	UI.body(head).add_child(hr)
	var titles := UI.vbox(2)
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.add_child(UI.label("Local shopping", UI.S_H1, Color.WHITE, UI.F_BOLD))
	titles.add_child(UI.label("All local NPC vendor catalogues", UI.S_TEXT, Color.WHITE))
	hr.add_child(titles)
	_crs_toggle = UI.button("Cart", "plain", _crs_switch)
	hr.add_child(_crs_toggle)
	hr.add_child(UI.button("Back", "plain", _crs_close))
	col.add_child(head)
	var controls := UI.card()
	_crs_controls = controls
	var bar := UI.hbox(6)
	UI.body(controls).add_child(bar)
	_crs_picker = _crs_select(bar, "Store")
	_crs_category = _crs_select(bar, "Category")
	_crs_search = UI.field("", 120, false)
	_crs_search.placeholder_text = "Search product or model"
	_crs_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(_crs_search)
	bar.add_child(UI.button("Refresh", "plain", _crs_load))
	var second := UI.hbox(6)
	UI.body(controls).add_child(second)
	_crs_vehicle = _crs_select(second, "Vehicle")
	_crs_job = _crs_select(second, "Job")
	_crs_sort = _crs_select(second, "Sort")
	for mode in ["Name A–Z", "Price low to high", "Price high to low", "Store", "Needed first", "Needed only", "Missing only", "Cheapest per item", "Missing – cheapest"]:
		_crs_sort.add_item(mode)
	_crs_count = UI.hint("")
	_crs_count.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var paging := UI.hbox(5)
	_crs_count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	paging.add_child(_crs_count)
	_crs_prev = UI.button("Previous", "plain", _crs_page_move.bind(-1))
	_crs_more = UI.button("Next", "plain", _crs_page_move.bind(1))
	paging.add_child(_crs_prev)
	paging.add_child(_crs_more)
	UI.body(controls).add_child(paging)
	col.add_child(controls)
	var sc := UI.scroller()
	_crs_list = UI.vbox(4)
	_crs_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(_crs_list)
	col.add_child(sc)
	var footer := UI.card()
	var f := UI.hbox(8)
	UI.body(footer).add_child(f)
	_crs_summary = UI.hint("")
	_crs_summary.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f.add_child(_crs_summary)
	_crs_checkout = UI.button("Checkout", "pri", _crs_checkout_cart)
	f.add_child(_crs_checkout)
	_crs_status = UI.hint("Ready")
	_crs_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UI.body(footer).add_child(_crs_status)
	col.add_child(footer)
	for picker in [_crs_picker, _crs_category, _crs_vehicle, _crs_sort]:
		picker.item_selected.connect(_crs_changed)
	_crs_job.item_selected.connect(_crs_job_changed)
	_crs_search.text_changed.connect(_crs_search_changed)
	if is_instance_valid(_page):
		_page.hide()
	_band.hide()
	_tab_bar.hide()
	_host.add_child(_crs_panel)
	_draw_rail()
	_crs_load()
	print("[CRS 0.3.0] Shopping opened; vendors=", _crs_specs.size())

func _crs_select(parent: Control, label_text: String) -> OptionButton:
	var v := UI.vbox(1)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(UI.hint(label_text))
	var picker := OptionButton.new()
	_crs_style_picker(picker)
	picker.custom_minimum_size.x = 110
	picker.fit_to_longest_item = false
	picker.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	v.add_child(picker)
	parent.add_child(v)
	return picker

func _crs_meta(picker: OptionButton) -> String:
	if picker.selected < 0:
		return ""
	return String(picker.get_item_metadata(picker.selected))

func _crs_option(picker: OptionButton, label_text: String, value: String) -> void:
	picker.add_item(label_text)
	picker.set_item_metadata(picker.item_count - 1, value)

func _crs_restore(picker: OptionButton, value: String) -> void:
	picker.select(0)
	for i in picker.item_count:
		if String(picker.get_item_metadata(i)) == value:
			picker.select(i)
			return

func _crs_brand(spec: Resource) -> String:
	var brand := String(spec.get("brand"))
	return brand if not brand.is_empty() else CRS_SHOPS.spec_id(spec)

func _crs_key(plot: String, id: String) -> String:
	return "%s|%s" % [plot, id]

func _crs_active(e: Dictionary) -> bool:
	return (e.has(CRS_RULES.SHOP_KEY) or bool(e.get(CRS_RULES.HOUSE_KEY, false))) and String(e.get("state", "")) == "open"

func _crs_load() -> void:
	if _crs_busy:
		return
	var shop := _crs_meta(_crs_picker)
	var category := _crs_meta(_crs_category)
	var vehicle := _crs_meta(_crs_vehicle)
	var job := _crs_meta(_crs_job)
	_crs_specs = []
	_crs_rows = []
	_crs_cheapest = {}
	var categories: Array[String] = []
	var denied: Dictionary = {}
	_crs_picker.clear()
	_crs_option(_crs_picker, "All stores", "")
	for spec in CRS_SHOPS.vendor_specs():
		var plot: String = CRS_SHOPS.plot_id_of(spec)
		if not CRS_SHOPS.is_vendor_plot(plot):
			continue
		_crs_specs.append(spec)
		var brand: String = _crs_brand(spec)
		_crs_option(_crs_picker, brand, plot)
		for offer in _crs_catalogue(spec):
			var id: String = String(offer[0])
			var cat: String = ItemCategory.of(id).replace("_", " ").capitalize()
			if cat.is_empty():
				cat = "Other"
			if not categories.has(cat):
				categories.append(cat)
			var q := _crs_quote(id, plot)
			var price: int = int(q.get("price", offer[1]))
			var row := {"id": id, "name": ItemNames.of(id), "cat": cat, "plot": plot, "brand": brand, "price": price, "eligible": not q.is_empty(), "why": _crs_reason}
			_crs_rows.append(row)
			if not q.is_empty():
				_crs_cheapest[id] = mini(int(_crs_cheapest.get(id, price)), price)
			else:
				denied[_crs_reason] = int(denied.get(_crs_reason, 0)) + 1
	print("[CRS] catalog offers=", _crs_rows.size(), " vendors=", _crs_specs.size(), " ineligible=", denied)
	_crs_category.clear()
	_crs_option(_crs_category, "All categories", "")
	categories.sort()
	for cat in categories:
		_crs_option(_crs_category, cat, cat)
	_crs_job.clear()
	_crs_option(_crs_job, "All active jobs", "")
	var models: Dictionary = {}
	var priority: Dictionary = {}
	var owned: Array = []
	if RunSave.rp_bank != null:
		var fleet: Dictionary = RunSave.rp_bank.team_fleet()
		for uid in fleet:
			var rec: Dictionary = fleet[uid]
			var vid: String = String(rec.get("vid", ""))
			if not vid.is_empty():
				models[vid] = ItemNames.vehicle_name(vid)
				priority[vid] = "Owned model · " + String(models[vid])
				var nick := String(rec.get("name", ""))
				var label_text := String(models[vid]) if nick.is_empty() or nick == String(models[vid]) else "%s (%s)" % [nick, models[vid]]
				owned.append(["My car · %s #%s" % [label_text, uid], "owned:%s|%s" % [uid, vid]])
	var jobs: Dictionary = RunSave.job_book()
	for jid in jobs:
		var e: Dictionary = jobs[jid]
		if not _crs_active(e):
			continue
		var vid: String = String(e.get("vehicle_id", ""))
		if not vid.is_empty():
			models[vid] = ItemNames.vehicle_name(vid)
			if not priority.has(vid): priority[vid] = "Job · " + String(models[vid])
		_crs_option(_crs_job, "%s – %s" % [String(e.get("career_name", jid)), ItemNames.vehicle_name(vid)], String(jid))
	_crs_vehicle.clear()
	_crs_option(_crs_vehicle, "All vehicles", "")
	for rec in owned:
		_crs_option(_crs_vehicle, String(rec[0]), String(rec[1]))
	var vids: Array = ContentRegistry.list_ids("vehicles")
	for vid in vids:
		if not models.has(String(vid)):
			models[String(vid)] = ItemNames.vehicle_name(String(vid))
	var keys: Array = models.keys()
	keys.sort_custom(func(a: String, b: String) -> bool: return String(models[a]).naturalnocasecmp_to(String(models[b])) < 0)
	for vid in keys:
		if priority.has(vid): _crs_option(_crs_vehicle, String(priority[vid]), String(vid))
	for vid in keys:
		if not priority.has(vid): _crs_option(_crs_vehicle, String(models[vid]), String(vid))
	_crs_restore(_crs_picker, shop)
	_crs_restore(_crs_category, category)
	_crs_restore(_crs_vehicle, vehicle)
	_crs_restore(_crs_job, job)
	_crs_changed(0)

# The native competition catalogue does not include supplemental mod/career offers.
func _crs_catalogue(spec: Resource) -> Array:
	var out: Array = CRS_SHOPS.trader_offers(spec).duplicate(true)
	var seen: Dictionary = {}
	for offer in out: seen[String(offer[0])] = true
	for tid_v in spec.get("trader_ids"):
		var tid := String(tid_v)
		var base := ContentRegistry.get_resource_or_null("traders", tid) as TraderSpec
		if base == null: continue
		var extra: Array = []
		var kinds: Array = Trader.mod_offer_kinds(base)
		if not kinds.is_empty(): extra.append_array(ContentRegistry.mod_offers(kinds))
		extra.append_array(Trader.career_offers(base))
		for offer in extra:
			var id := String(offer.get("item", ""))
			var price := int(offer.get("price", 0))
			if id.is_empty() or price <= 0 or seen.has(id): continue
			seen[id] = true
			out.append([id, price])
	return out

func _crs_search_changed(query: String) -> void:
	_crs_page_index = 0
	_crs_filter(query)

func _crs_page_move(delta: int) -> void:
	_crs_page_index = maxi(0, _crs_page_index + delta)
	_crs_filter(_crs_search.text)

func _crs_job_changed(_i: int) -> void:
	if _crs_busy: return
	if _crs_meta(_crs_job) != "":
		var entry: Dictionary = RunSave.job_book().get(_crs_meta(_crs_job), {})
		var model := String(entry.get("vehicle_id", ""))
		_crs_restore(_crs_vehicle, model)
		_crs_sort.select(4)
	_crs_changed(_i)

func _crs_changed(_i: int) -> void:
	if _crs_busy:
		return
	_crs_page_index = 0
	_crs_requirements()
	_crs_filter(_crs_search.text)

func _crs_inventory() -> Inventory:
	var buyer := get_tree().get_first_node_in_group("players") as PlayerCharacter
	return buyer.inventory if buyer != null and buyer.get_multiplayer_authority() == 1 else null

func _crs_budget() -> int:
	var inv := _crs_inventory()
	if inv == null or RunSave.rp_bank == null:
		return 0
	return int(RunSave.rp_bank.spend_budget()) if RunSave.rp_bank.career_minus_on() else int(RunSave.rp_bank.money_of(inv))

# Only use revealed order posts or explicitly chosen diagnostic work.
func _crs_job_need(jid: String, e: Dictionary) -> Dictionary:
	if not bool(e.get(CRS_RULES.REVEALED_KEY, true)) or e.get("cw_paper_work") is Dictionary:
		return {}
	if CRS_WORK.is_free(e) and (String(e.get(CRS_RULES.ORDER_KEY, "")) == CRS_RULES.ORDER_COMPLAINT or e.get(CRS_WORK.BILL_KEY) is Array):
		return {}
	var car: CarController = RunSave.job_car(jid, false)
	var posts: Array = []
	if e.get(CRS_DIAG.STEPS_KEY) is Array:
		posts = e[CRS_DIAG.STEPS_KEY]
	elif CRS_DIAG.diagnosed(e):
		if car == null or not e.get(CRS_DIAG.WAYS_KEY) is Array:
			return {}
		posts = CRS_DIAG.steps_of(e, car)
	else:
		posts = (e.get("posts", []) as Array).duplicate()
		posts.append_array(CRS_VIEW._x_steps(e, car))
	var remaining: Array = []
	var b: Resource = CRS_VIEW._ws_balance()
	for p in posts:
		if car != null:
			var type: String = String(p.get("type", ""))
			var strict_repair: bool = type == CRS_ROLL.TYPE_REPAIR and (e.get(CRS_DIAG.STEPS_KEY) is Array or CRS_DIAG.diagnosed(e))
			var done: bool = CRS_DIAG.step_done(car, p) if type == CRS_DIAG.TYPE_STEP or strict_repair else (CRS_ROLL.post_done(car, p, b) if b != null else false)
			if done:
				continue
		remaining.append(p)
	var ws: Script = load("res://systems/career/workshop/career_workshop.gd") as Script
	return ws.call("parts_need", {"posts": remaining}) as Dictionary

func _crs_model() -> String:
	var choice := _crs_meta(_crs_vehicle)
	return choice.get_slice("|", 1) if choice.begins_with("owned:") else choice

func _crs_own_uid() -> int:
	var choice := _crs_meta(_crs_vehicle)
	return int(choice.get_slice("|", 0).trim_prefix("owned:")) if choice.begins_with("owned:") else 0

func _crs_requirements() -> void:
	_crs_need = {}
	_crs_missing = {}
	var groups: Dictionary = {}
	var jobs: Dictionary = RunSave.job_book()
	var selected := _crs_meta(_crs_job)
	var model := _crs_model()
	var own_uid := _crs_own_uid()
	for jid in jobs:
		var e: Dictionary = jobs[jid]
		if not _crs_active(e) or (selected != "" and selected != String(jid)) or (model != "" and model != String(e.get("vehicle_id", ""))):
			continue
		if own_uid > 0 and int(e.get("cw_own_uid", 0)) != own_uid:
			continue
		var n: Dictionary = _crs_job_need(String(jid), e)
		var plot: String = "" if bool(e.get(CRS_RULES.HOUSE_KEY, false)) else String(e.get(CRS_RULES.SHOP_KEY, ""))
		var group: Dictionary = groups.get(plot, {})
		for id in n:
			group[id] = int(group.get(id, 0)) + int(n[id])
			_crs_need[id] = int(_crs_need.get(id, 0)) + int(n[id])
		groups[plot] = group
	var storage_script: Script = load("res://systems/career/stock/career_storage.gd") as Script
	var storage: Node = storage_script.call("node") as Node
	for plot in groups:
		var stock: Dictionary = storage.call("items_of", plot) if storage != null and String(plot) != "" else {}
		for id in groups[plot]:
			var missing: int = maxi(0, int(groups[plot][id]) - int(stock.get(id, 0)))
			_crs_missing[id] = int(_crs_missing.get(id, 0)) + missing
	var inv := _crs_inventory()
	for id in _crs_missing:
		_crs_missing[id] = maxi(0, int(_crs_missing[id]) - (inv.count(String(id)) if inv != null else 0))

func _crs_compatible(id: String, model: String) -> bool:
	if model.is_empty() or int(_crs_need.get(id, 0)) > 0:
		return true
	if ItemNames.fits_car(id, model): return true
	var part := ItemNames._part_of(id)
	if part != null and part.needs_own_look: return false
	return ItemNames.fits_list(id).is_empty() and ItemNames.fits_classes_of(id).is_empty()

func _crs_compare(a: Dictionary, b: Dictionary) -> bool:
	match _crs_sort.selected:
		1:
			if a.price != b.price: return a.price < b.price
		2:
			if a.price != b.price: return a.price > b.price
		3:
			if a.brand != b.brand: return String(a.brand).naturalnocasecmp_to(String(b.brand)) < 0
		4, 5, 6, 8:
			var ma: int = int(_crs_missing.get(a.id, 0))
			var mb: int = int(_crs_missing.get(b.id, 0))
			if ma != mb: return ma > mb
			var na: int = int(_crs_need.get(a.id, 0))
			var nb: int = int(_crs_need.get(b.id, 0))
			if na != nb: return na > nb
	if a.name != b.name: return String(a.name).naturalnocasecmp_to(String(b.name)) < 0
	if a.price != b.price: return a.price < b.price
	return String(a.plot) < String(b.plot)

func _crs_filter(query: String) -> void:
	if not is_instance_valid(_crs_list):
		return
	for child in _crs_list.get_children():
		_crs_list.remove_child(child)
		child.queue_free()
	_crs_controls.visible = not _crs_cart_view
	if _crs_cart_view:
		_crs_draw_cart()
		_crs_footer()
		return
	var rows: Array = _crs_rows.duplicate()
	rows.sort_custom(_crs_compare)
	var matched: Array = []
	var shop := _crs_meta(_crs_picker)
	var cat := _crs_meta(_crs_category)
	var model := _crs_model()
	var search := query.strip_edges().to_lower()
	for row in rows:
		var id: String = row.id
		if (shop != "" and row.plot != shop) or (cat != "" and row.cat != cat):
			continue
		if not _crs_compatible(id, model):
			continue
		if search != "" and not ("%s %s %s %s" % [row.name, row.brand, id, ItemNames.fits_label(id)]).to_lower().contains(search):
			continue
		if _crs_sort.selected == 5 and int(_crs_need.get(id, 0)) <= 0: continue
		if _crs_sort.selected in [6, 8] and int(_crs_missing.get(id, 0)) <= 0: continue
		if _crs_sort.selected in [7, 8] and (not row.eligible or int(row.price) != int(_crs_cheapest.get(id, -1))): continue
		matched.append(row)
	var pages: int = maxi(1, ceili(float(matched.size()) / CRS_PAGE_SIZE))
	_crs_page_index = mini(_crs_page_index, pages - 1)
	var start: int = _crs_page_index * CRS_PAGE_SIZE
	for i in range(start, mini(start + CRS_PAGE_SIZE, matched.size())):
		_crs_draw_product(matched[i])
	_crs_prev.disabled = _crs_page_index <= 0
	_crs_more.disabled = _crs_page_index >= pages - 1
	_crs_count.text = "%d offers · %d stores · Page %d/%d · %d required types" % [matched.size(), _crs_specs.size(), _crs_page_index + 1, pages, _crs_need.size()]
	var unavailable: PackedStringArray = []
	for id in _crs_need:
		if int(_crs_missing.get(id, 0)) > 0 and not _crs_cheapest.has(id):
			unavailable.append("%s ×%d" % [ItemNames.of(String(id)), int(_crs_missing[id])])
	_crs_count.tooltip_text = "Refresh after repairs. Missing estimates subtract player inventory and workshop chest stock. * = unavailable catalogue price."
	if not unavailable.is_empty():
		_crs_count.text += " · %d unavailable" % unavailable.size()
		_crs_count.tooltip_text += "\nNo eligible local offer: " + ", ".join(unavailable)
	if matched.is_empty():
		_crs_list.add_child(UI.hint("No matching offers. Unknown faults and unchosen repair plans are excluded."))
	_crs_footer()

func _crs_draw_product(row: Dictionary) -> void:
	var card := UI.card(UI.CARD, 8, 4)
	var line := UI.hbox(7)
	UI.body(card).add_child(line)
	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(28, 28)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var spec: Resource = ContentRegistry.get_resource_or_null("items", row.id)
	if spec != null:
		var path: String = String(spec.get("icon_path"))
		if not path.is_empty() and ResourceLoader.exists(path):
			icon.texture = load(path) as Texture2D
	line.add_child(icon)
	var labels := UI.vbox(1)
	labels.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var title := UI.strong(row.name)
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title.tooltip_text = row.name
	labels.add_child(title)
	var inv := _crs_inventory()
	var have: int = inv.count(row.id) if inv != null else 0
	var needed: int = int(_crs_need.get(row.id, 0))
	var missing: int = int(_crs_missing.get(row.id, 0))
	var detail: String = "%s · %s · Have %d" % [row.brand, row.cat, have]
	if needed > 0:
		detail += " · Need %d / missing %d" % [needed, missing]
	if row.eligible and int(row.price) == int(_crs_cheapest.get(row.id, -1)):
		detail += " · Lowest price"
	var sub := UI.hint(detail)
	sub.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	sub.tooltip_text = detail + "
" + ItemNames.fits_label(row.id)
	labels.add_child(sub)
	line.add_child(labels)
	line.add_child(UI.strong("$%d%s" % [int(row.price), "" if row.eligible else "*"], UI.S_H2, UI.MONEY))
	var qty := SpinBox.new()
	qty.min_value = 1
	qty.max_value = CRS_LIMIT
	qty.value = 1
	qty.custom_minimum_size.x = 68
	qty.editable = not _crs_busy and row.eligible
	line.add_child(qty)
	var add := UI.button("Add", "plain", _crs_add.bind(row, qty))
	var buy := UI.button("Buy now", "plain", _crs_direct.bind(row, qty))
	for button in [add, buy]:
		button.disabled = _crs_busy or not row.eligible
		button.tooltip_text = row.why if not row.eligible else "Purchase from " + String(row.brand)
		line.add_child(button)
	_crs_list.add_child(card)

func _crs_cart_count() -> int:
	var n: int = 0
	for key in _crs_cart:
		n += int(_crs_cart[key].qty)
	return n

func _crs_add(row: Dictionary, qty: SpinBox) -> void:
	if _crs_busy:
		return
	var n: int = int(qty.value)
	if _crs_cart_count() + n > CRS_LIMIT:
		_crs_notice("Cart limit: %d purchase units" % CRS_LIMIT)
		return
	var q := _crs_quote(row.id, row.plot)
	if q.is_empty():
		_crs_notice(_crs_reason)
		return
	var key := _crs_key(row.plot, row.id)
	var existing: Dictionary = _crs_cart.get(key, {"row": row, "qty": 0})
	existing.qty = int(existing.qty) + n
	_crs_cart[key] = existing
	_crs_notice("Added %dx %s from %s" % [n, row.name, row.brand])
	_crs_footer()

func _crs_switch() -> void:
	if _crs_busy: return
	_crs_cart_view = not _crs_cart_view
	_crs_requirements()
	_crs_filter(_crs_search.text)

func _crs_adjust(key: String, delta: int) -> void:
	if _crs_busy or not _crs_cart.has(key): return
	if delta > 0 and _crs_cart_count() >= CRS_LIMIT: return
	_crs_cart[key].qty = int(_crs_cart[key].qty) + delta
	if int(_crs_cart[key].qty) <= 0:
		_crs_cart.erase(key)
	_crs_filter(_crs_search.text)

func _crs_draw_cart() -> void:
	if _crs_cart.is_empty():
		_crs_list.add_child(UI.hint("Cart is empty. Add products from the catalogue."))
	for key in _crs_cart:
		var entry: Dictionary = _crs_cart[key]
		var row: Dictionary = entry.row
		var q := _crs_quote(row.id, row.plot)
		var card := UI.card()
		var line := UI.hbox(8)
		UI.body(card).add_child(line)
		var labels := UI.vbox(2)
		labels.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		labels.add_child(UI.strong(row.name))
		labels.add_child(UI.hint("%s · %s" % [row.brand, "Unavailable" if q.is_empty() else "$%d each" % int(q.price)]))
		line.add_child(labels)
		line.add_child(UI.strong("×%d" % int(entry.qty)))
		line.add_child(UI.strong("—" if q.is_empty() else "$%d" % (int(q.price) * int(entry.qty))))
		for action in [["−", -1], ["+", 1], ["Remove", -int(entry.qty)]]:
			var button := UI.button(action[0], "plain", _crs_adjust.bind(key, action[1]))
			button.disabled = _crs_busy
			line.add_child(button)
		_crs_list.add_child(card)

func _crs_footer() -> void:
	if not is_instance_valid(_crs_summary): return
	var total: int = 0
	var valid: bool = true
	for entry in _crs_cart.values():
		var q := _crs_quote(entry.row.id, entry.row.plot)
		if q.is_empty(): valid = false
		else: total += int(q.price) * int(entry.qty)
	_crs_summary.text = "Cart: %d · %s · Available $%d" % [_crs_cart_count(), "$%d" % total if valid else "unavailable offer(s)", _crs_budget()]
	_crs_toggle.text = "Catalogue" if _crs_cart_view else "Cart (%d)" % _crs_cart_count()
	_crs_toggle.disabled = _crs_busy
	_crs_checkout.text = "Stop after current" if _crs_busy else "Checkout"
	_crs_checkout.disabled = _crs_cancel if _crs_busy else (_crs_cart.is_empty() or not valid)

func _crs_close(force: bool = false) -> void:
	if _crs_busy and not force:
		_crs_notice("Checkout pending. Wait for the current purchase.")
		return
	if not is_instance_valid(_crs_panel): return
	_crs_panel.hide()
	_host.remove_child(_crs_panel)
	_crs_panel.queue_free()
	_crs_panel = null
	if is_instance_valid(_page): _page.show()
	_band.show()
	_draw_tabs(MAP.entry(_entry))
	_draw_rail()

func _crs_direct(row: Dictionary, qty: SpinBox) -> void:
	if _crs_busy: return
	var q := _crs_quote(row.id, row.plot)
	if q.is_empty():
		_crs_notice(_crs_reason)
		return
	var queue: Array = []
	for i in int(qty.value):
		queue.append(q.duplicate(true))
	_crs_confirm_queue(queue, false)

func _crs_checkout_cart() -> void:
	if _crs_busy:
		_crs_cancel = true
		_crs_checkout.disabled = true
		_crs_notice("Stopping after current purchase")
		return
	var queue: Array = []
	for entry in _crs_cart.values():
		var q := _crs_quote(entry.row.id, entry.row.plot)
		if q.is_empty():
			_crs_notice("Cart has an unavailable offer. Remove it or refresh.")
			return
		for i in int(entry.qty):
			queue.append(q.duplicate(true))
	_crs_confirm_queue(queue, true)

func _crs_confirm_queue(queue: Array, from_cart: bool) -> void:
	if queue.is_empty() or queue.size() > CRS_LIMIT: return
	var total: int = 0
	for q in queue: total += int(q.price)
	if total > _crs_budget():
		_crs_notice("Insufficient available funds")
		return
	var dialog := ConfirmationDialog.new()
	dialog.title = "Confirm checkout"
	dialog.dialog_text = "Buy %d offer units for $%d? Purchases go into your inventory. Stops on the first refusal or insufficient space." % [queue.size(), total]
	dialog.confirmed.connect(_crs_begin.bind(queue, from_cart, _crs_generation))
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	_crs_panel.add_child(dialog)
	dialog.popup_centered()

func _crs_begin(queue: Array, from_cart: bool, generation: int) -> void:
	if _crs_busy or not is_instance_valid(_crs_panel) or generation != _crs_generation: return
	_crs_busy = true
	_crs_cancel = false
	_crs_cart_checkout = from_cart
	_crs_queue = queue
	_crs_completed = 0
	_crs_spent = 0
	_crs_filter(_crs_search.text)
	_crs_next.call_deferred()

func _crs_next() -> void:
	if not _crs_busy: return
	if _crs_cancel or not is_instance_valid(_crs_panel):
		_crs_stop("Checkout stopped after current purchase")
		return
	if _crs_queue.is_empty():
		_crs_stop("Checkout complete")
		return
	var q: Dictionary = _crs_queue.pop_front()
	_crs_buy(q)

func _crs_quote(id: String, plot: String) -> Dictionary:
	_crs_reason = ""
	if not CRS_TEAM.on() or not Net.active or not Net.is_host() or not multiplayer.get_peers().is_empty() or not RunSave.server_holds_players():
		return _crs_denied("Session gate: career=%s net=%s host=%s peers=%s server_inventory=%s" % [CRS_TEAM.on(), Net.active, Net.is_host(), multiplayer.get_peers().size(), RunSave.server_holds_players()])
	if RunSave.rp_bank == null:
		return _crs_denied("Bank unavailable")
	var spec: Resource = CRS_SHOPS.spec_of_plot(plot)
	if spec == null or not CRS_SHOPS.is_vendor_plot(plot):
		return _crs_denied("Vendor inactive: " + plot)
	var town: Variant = RunSave.rp_bank.call("_town_of_figure", 1)
	if town == null or (not String(town).is_empty() and String(town) != String(spec.get("town_id"))):
		return _crs_denied("Town mismatch: player=%s shop=%s" % [str(town), str(spec.get("town_id"))])
	for tid_v in spec.get("trader_ids"):
		var tid: String = String(tid_v)
		var trader := ContentRegistry.get_resource_or_null("traders", tid) as TraderSpec
		if trader == null or trader.consume_on_buy:
			continue
		var offer: Dictionary = RunSave.rp_bank.trader_offer(tid, String(town), id)
		var local_offer: Dictionary = RunSave.rp_bank.trader_offer(tid, String(spec.get("town_id")), id)
		if offer.is_empty() or offer != local_offer or int(offer.get("price", 0)) <= 0:
			continue
		if ContentRegistry.get_resource_or_null("items", id) == null or ContentRegistry.get_resource_or_null("weapons", id) != null:
			continue
		var goods: Dictionary = TraderPanel._purchase_items(id, TraderPanel._offer_extras(offer))
		var price: int = int(RunSave.rp_bank.call("_host_price", "trader_buy", int(offer["price"]), tid))
		if price > 0:
			return {"plot": plot, "trader": tid, "town": String(town), "item": id, "price": price, "goods": goods}
	return _crs_denied("No matching native offer for current location")

func _crs_denied(reason: String) -> Dictionary:
	_crs_reason = reason
	if _crs_busy and reason != _crs_last_diag:
		_crs_last_diag = reason
		print("[CRS] Buy disabled: ", reason)
	return {}

func _crs_buy(q: Dictionary) -> void:
	if not _crs_busy or not is_instance_valid(_crs_panel):
		return
	var current: Dictionary = _crs_quote(String(q["item"]), String(q["plot"]))
	if current != q:
		_crs_stop("Offer changed. Review prices and try again.")
		return
	var buyer: PlayerCharacter = get_tree().get_first_node_in_group("players") as PlayerCharacter
	if buyer == null or buyer.inventory == null or buyer.get_multiplayer_authority() != 1:
		_crs_stop("Player inventory unavailable")
		return
	var inv: Inventory = buyer.inventory
	var price: int = int(q["price"])
	var budget: int = int(RunSave.rp_bank.spend_budget()) if RunSave.rp_bank.career_minus_on() else int(RunSave.rp_bank.money_of(inv))
	if budget < price:
		_crs_stop("Insufficient funds")
		return
	var goods: Dictionary = q["goods"]
	var need: float = 0.0
	for id in goods:
		if inv.free_units(String(id)) < int(goods[id]):
			_crs_stop("Not enough inventory space")
			return
		need += inv.cost_of(String(id)) * float(goods[id])
	if inv.capacity_total() >= 0.0 and inv.capacity_used() + need > inv.capacity_total() + 0.0001:
		_crs_stop("Not enough inventory space")
		return
	var added: Dictionary = {}
	for id in goods:
		var n: int = inv.try_add(String(id), int(goods[id]))
		if n > 0:
			added[id] = n
		if n != int(goods[id]):
			_crs_rollback(buyer, added)
			_crs_stop("Inventory refused purchase")
			return
	var sent: bool = RunSave.rp_bank.ask("trader_buy", {"trader": q["trader"], "town": q["town"], "item": q["item"]}, RunSave.rp_bank.cash_est(price), _crs_answer.bind(buyer, added, q))
	if not sent:
		_crs_rollback(buyer, added)
		_crs_stop("Native purchase request not sent")
		return
	_crs_notice("Waiting for native purchase confirmation")
	print("[CRS] native purchase requested: ", q)

func _crs_rollback(buyer: PlayerCharacter, goods: Dictionary) -> void:
	if is_instance_valid(buyer) and buyer.inventory != null:
		for id in goods:
			buyer.inventory.remove(String(id), mini(int(goods[id]), buyer.inventory.count(String(id))))

func _crs_answer(verdict: Dictionary, buyer: PlayerCharacter, goods: Dictionary, q: Dictionary) -> void:
	print("[CRS] native purchase verdict: ", verdict)
	if bool(verdict.get("ok", false)):
		for id in goods:
			CRS_DEEDS.note(CRS_DEEDS.ITEMS_BOUGHT, String(id))
		AudioDirector.play("kaching")
		_crs_completed += 1
		_crs_spent += int(verdict.get("amount", q.price))
		if _crs_cart_checkout:
			var key := _crs_key(q.plot, q.item)
			if _crs_cart.has(key):
				_crs_cart[key].qty = int(_crs_cart[key].qty) - 1
				if int(_crs_cart[key].qty) <= 0: _crs_cart.erase(key)
		_crs_notice("Confirmed %d purchase units · $%d spent" % [_crs_completed, _crs_spent])
		_crs_next.call_deferred()
	else:
		_crs_rollback(buyer, goods)
		if RunSave.rp_bank != null:
			RunSave.hud_notice.emit(RunSave.rp_bank.notice_of(verdict))
		_crs_stop("Purchase refused; items rolled back")

func _crs_stop(message: String) -> void:
	_crs_queue.clear()
	_crs_busy = false
	_crs_notice("%s · %d confirmed · $%d spent" % [message, _crs_completed, _crs_spent])
	if is_instance_valid(_crs_panel):
		_crs_requirements()
		_crs_filter(_crs_search.text)

func _crs_notice(message: String) -> void:
	if is_instance_valid(_crs_status):
		_crs_status.text = message
	print("[CRS] ", message)
