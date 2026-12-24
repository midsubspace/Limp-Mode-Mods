extends "res://systems/ui/interaction_menu.gd"

# The normal workshop candidate builder consults the menu for new parts.
# A detached preview supplies only explicitly selected replacement item IDs.
func spares_for(part_type: String) -> Array:
	var out: Array = super(part_type)
	if not has_meta("crstorage_preview_items_v011"):
		return out
	var ids: Array = get_meta("crstorage_preview_items_v011")
	for raw in ids:
		var id := String(raw)
		if out.has(id):
			continue
		var item := ContentRegistry.get_resource_or_null("items", id) as ItemSpec
		if item == null:
			continue
		var part := ContentRegistry.get_resource_or_null("parts", item.part_id) as PartSpec
		if part != null and part.part_type == part_type:
			out.append(id)
	return out

const RST := preload("mod://stock.gd")

# The panel asks the actual menu instance for this version-specific
# capability, not the loader's requested/installed status.
func crstorage_transaction_ready_v011(car: Node, bag: Inventory) -> bool:
	return RST.allowed(self) and RST.valid_bag(bag) and is_instance_valid(car) \
		and not car.is_queued_for_deletion() and car == _car and bag == _inventory \
		and car.has_method("_local_inventory") and car.call("_local_inventory") == bag \
		and car.has_method("is_books_authority") and car.call("is_books_authority") \
		and car.has_method("_work_missing") and car.has_method("_work_denied_reason") \
		and car.has_method("request_work")

func _start_action(action: Dictionary) -> void:
	if action.has(RST.KEY):
		if not crstorage_transaction_ready_v011(_car, _inventory) or not RST.available(self, action, _inventory):
			_crstorage_refuse("selection unavailable")
			return
	super(action)

# Native timer/cancel/resume stays intact. Pay only when the real timer
# finishes. Native request_work consumes the actual staged part, not a
# virtual balance. No controller inheritance or duplicate work dispatch.
func _finish_timed() -> void:
	if not _active.has(RST.KEY):
		super()
		return
	var action: Dictionary = _active.duplicate(true)
	if not crstorage_transaction_ready_v011(_car, _inventory) \
			or not _action_context_ok() or not RST.available(self, action, _inventory):
		_crstorage_abort("source, context or authority changed")
		return
	var native: Dictionary = RST.stage_for_native(self, _car, action, _inventory)
	if native.is_empty():
		_crstorage_abort("native preflight or withdrawal refused")
		return
	_active = native
	# No await or frame boundary between withdrawal, staging and native
	# completion. Native request_work still performs all its guards/debit.
	super()

func _crstorage_refuse(reason: String) -> void:
	print(RST.TAG, " refused: ", reason)
	RunSave.hud_notice.emit("UI_NEEDS_PART")

func _crstorage_abort(reason: String) -> void:
	_cancel_action()
	# A blocked completed action must not be resumed with stale provenance.
	if _paused.has(RST.KEY):
		_discard_paused()
	_crstorage_refuse(reason)
