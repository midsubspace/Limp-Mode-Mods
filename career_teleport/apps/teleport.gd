extends "res://systems/ui/phone/phone_app.gd"
const DATA = preload("destinations.gd")
var rows: VBoxContainer
var first: Control
var status: Label
var service: Node
func title_key() -> String:
	return "Teleport"
func first_focus() -> Control:
	return first
func app_opened() -> void:
	service = get_tree().get_first_node_in_group("ctp_service")
	if rows == null:
		var scroll := ScrollContainer.new()
		add_child(scroll)
		scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.follow_focus = true
		rows = VBoxContainer.new()
		rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.add_child(rows)
	show_groups()
func clear_rows() -> void:
	for c in rows.get_children():
		rows.remove_child(c)
		c.queue_free()
	first = null
	status = Label.new()
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rows.add_child(status)
func button(label: String, action: Callable) -> void:
	var b := Button.new()
	b.text = label
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size.y = 42
	rows.add_child(b)
	b.pressed.connect(action)
	if first == null:
		first = b
func focus_first() -> void:
	if is_instance_valid(first):
		first.grab_focus()
func show_groups() -> void:
	clear_rows()
	if service == null:
		status.text = "Teleport service unavailable."
		return
	status.text = service.refusal()
	for group in ["Coms Camdem", "Steelem Hills"]:
		button(group, show_group.bind(group))
	if service.can_return():
		button("Return to previous location", confirm_target.bind("Previous location",service.previous))
	focus_first()
func show_group(group: String) -> void:
	clear_rows()
	status.text = group
	button("Back", show_groups)
	for d in DATA.DESTINATIONS:
		if d[0] == group:
			button(d[1],confirm_target.bind(d[1],d[2]))
	focus_first()
func confirm_target(label: String, target: Vector3) -> void:
	clear_rows()
	status.text = "Travel to " + label + "?"
	button("Cancel", show_groups)
	button("Confirm teleport", execute.bind(target))
	focus_first()
func execute(target: Vector3) -> void:
	var why: String = service.travel(target)
	if why != "":
		status.text = why
		return
	if is_instance_valid(phone):
		phone.close()
