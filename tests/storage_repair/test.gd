extends Node
const MOD = preload("res://main.gd")
var fails := 0
func check(ok: bool, msg: String):
	if not ok:
		fails += 1
		printerr("FAIL ", msg)
	else: print("PASS ", msg)
func _ready():
	var mod = MOD.new()
	add_child(mod)
	var chest = preload("res://systems/world/base_chest.gd").new()
	add_child(chest)
	var p = preload("res://panel.gd").new()
	p._chest = chest
	p._player = Player.new()
	add_child(p._player)
	add_child(p)
	var inv = chest.inventory
	inv._used_parts.assign([
		{"part_id":"battery","condition":0.4,"charge":0.3,"repair_share":0.1},
		{"part_id":"engine","condition":0.5,"charge":-1.0,"fluids":{"oil":2.0},"life_mult":0.8,"children":[{"part_id":"tire","condition":0.6,"repair_share":0.2}]},
		{"part_id":"unknown","condition":0.2,"charge":0.2},
	])
	mod._attach(p)
	var b = p._panel.get_node_or_null("CSRRepairAllParts")
	check(b != null and b.visible, "button visible for active solo hosted career")
	check(b.get_index() == p._chest_bar.get_index()+1, "button in storage column")
	b.pressed.emit()
	check(inv.writes == 1 and inv.saved.used.size()==3, "native write and same item count")
	check(inv.saved.used[0].condition==1.0 and inv.saved.used[0].charge==1.0 and inv.saved.used[0].repair_share==0.0, "battery restore")
	check(inv.saved.used[1].condition==1.0 and inv.saved.used[1].children[0].condition==1.0 and inv.saved.used[1].charge==-1.0, "engine and child restore")
	check(inv.saved.used[1].fluids.oil==2.0 and inv.saved.used[1].life_mult==0.8 and inv.saved.items.new_part==7 and inv.saved.containers[0].liters==2.5, "fluids, life, quantities unchanged")
	check(inv.saved.used[2].condition==0.2 and p._player.inventory.writes==0, "unknown and bag unchanged")
	b.pressed.emit()
	check(inv.writes==1, "idempotence")
	Net.host=false
	mod._attach(p)
	check(not b.visible, "guest button hidden")
	b.pressed.emit()
	check(inv.writes==1, "guest click denied")
	Net.host=true
	RunSave.career=false
	mod._attach(p)
	check(not b.visible, "outside Career hidden")
	RunSave.career=true
	inv.locked=true
	mod._attach(p)
	check(not b.visible, "locked inventory hidden")
	inv.locked=false
	p._cars_view.show()
	mod._attach(p)
	check(not b.visible, "cars tab hidden")
	p._cars_view.hide()
	p._panel.hide()
	mod._attach(p)
	check(not b.visible, "closed panel hidden")
	p._panel.show()
	var store = preload("res://store.gd").new()
	add_child(store)
	var book = preload("res://book.gd").new()
	add_child(book)
	book._store = store
	p._book = book
	mod._attach(p)
	check(b.visible, "owned workshop storage button")
	b.pressed.emit()
	check(store.writes==1 and store.used[0].condition==1.0 and store.used[0].charge==1.0 and store.items.new_part==4, "workshop native book path")
	store.owned=false
	mod._attach(p)
	check(not b.visible, "non-team workshop refused")
	b.pressed.emit()
	check(store.writes==1, "non-team workshop no writes")
	get_tree().quit(fails)
class Player extends Node:
	var inventory = preload("res://inv.gd").new()
	func _ready(): add_child(inventory)
