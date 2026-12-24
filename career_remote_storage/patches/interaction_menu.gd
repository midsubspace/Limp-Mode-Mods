extends "res://systems/ui/interaction_menu.gd"

# The normal workshop candidate builder consults the menu for new parts.
# A detached preview supplies only explicitly selected replacement item IDs.
func spares_for(part_type: String) -> Array:
	var out: Array = super(part_type)
	if not has_meta("crstorage_preview_items_v1"):
		return out
	var ids: Array = get_meta("crstorage_preview_items_v1")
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
