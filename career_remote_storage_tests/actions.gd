extends RefCounted
static func for_slot(menu, _car, inv, slot):
	var rows = []
	for id in menu.spares_for("radiator"):
		rows.append({"label":"New","kind":"install","action":{"type":"install_new","slot":slot,"part_id":"radiator","item":id}})
	for i in inv.used_parts().size():
		rows.append({"label":"Used","kind":"install","action":{"type":"install_used","slot":slot,"part_id":"radiator","used_index":i}})
	return rows
