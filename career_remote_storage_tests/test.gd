extends Node
const RST = preload("res://stock.gd")
const CAR = preload("res://systems/vehicle/car_controller.gd")
const PANEL = preload("res://patches/workshop_panel.gd")
const MENU = preload("res://patches/interaction_menu.gd")
var failures := 0
func check(ok: bool, line: String):
	if ok: print("PASS ",line)
	else:
		failures += 1
		printerr("FAIL ",line)
func _ready():
	var bank = Node.new()
	bank.name = "RpBank"
	RunSave.add_child(bank)
	var store = preload("res://store.gd").new()
	store.name = "CareerStorage"
	bank.add_child(store)
	var id = "player_house:home:career_team"
	var entry = {"part_id":"radiator","condition":0.63,"charge":-1.0,"repair_share":0.1,"life_mult":0.8,"fluids":{"oil":2.0}}
	RunSave.states[id] = {"items":{"spare_radiator":3,"toolbox":1},"used":[entry.duplicate(true)],"containers":[{"fill":{"oil":2.0}}]}
	var car = CAR.new()
	add_child(car)
	var bag = Inventory.new()
	add_child(bag)
	bag.items = {"toolbox":1}
	car.bag = bag
	var menu = MENU.new()
	add_child(menu)
	menu._car = car
	menu._inventory = bag
	var panel = PANEL.new()
	panel._menu = menu
	panel._car = car
	panel._player = Player.new()
	panel._player.inventory = bag
	add_child(panel)
	var plain = preload("res://systems/ui/interaction_menu.gd").new()
	add_child(plain)
	panel._menu = plain
	check(panel._slot_rows("radiator").size()==1 and panel._slot_rows("radiator")[0].kind=="missing","no transaction hook: UI fails closed")
	panel._menu = menu
	var rows = panel._slot_rows("radiator")
	check(rows.size()==3,"new and two used remote candidates, missing placeholder gone")
	check(bag.count("spare_radiator")==0 and bag.used_parts().is_empty(),"preview never changes bag")
	check(store.items.spare_radiator==2 and RunSave.states[id].items.spare_radiator==3,"preview never changes storage")
	check(not menu.has_meta(RST.PREVIEW),"preview context cleared")
	var new_action: Dictionary = rows[0].action
	panel._menu=plain
	panel._run(new_action)
	check(plain._active.is_empty(),"stale visible option cannot dispatch without transaction hook")
	panel._menu=menu
	var bad_entry=entry.duplicate(true)
	bad_entry["unknown_metadata"]=1
	check(RST.normalized_used(bad_entry).is_empty(),"unknown used metadata fails closed")
	menu._start_action(new_action)
	check(menu._active.has(RST.KEY) and store.items.spare_radiator==2,"start does not debit")
	menu._cancel_action()
	check(store.items.spare_radiator==2 and bag.count("spare_radiator")==0,"cancel does not debit")
	menu._discard_paused()
	menu._start_action(new_action)
	bag.items.erase("toolbox")
	menu._finish_timed()
	check(car.native_calls==0 and store.items.spare_radiator==2 and menu._active.is_empty(),"missing tool at completion: no debit or native dispatch")
	bag.items["toolbox"]=1
	menu._start_action(new_action)
	menu.context_ok=false
	menu._finish_timed()
	check(car.native_calls==0 and store.items.spare_radiator==2,"context lost: no debit")
	menu.context_ok=true
	menu._start_action(new_action)
	Net.host=false
	menu._finish_timed()
	check(car.native_calls==0 and store.items.spare_radiator==2,"authority lost during timer: no debit")
	Net.host=true
	bag.items["spare_radiator"]=1
	var paid: Dictionary = finish(menu,new_action)
	check(not paid.is_empty() and bag.count("spare_radiator")==0 and store.items.spare_radiator==2,"personal first at completion")
	paid=finish(menu,new_action)
	check(not paid.is_empty() and store.items.spare_radiator==1 and not paid.has(RST.KEY),"workshop debit exactly once")
	var used_action: Dictionary = {}
	for row in rows:
		if row.action.has("used_index") and row.action[RST.KEY].source.kind=="house":
			used_action=row.action
	check(not used_action.is_empty(),"unloaded owned house candidates")
	paid=finish(menu,used_action)
	check(paid.get("entry",{})==entry and RunSave.states[id].used.is_empty(),"exact used entry w/ condition life and fluids")
	check(RunSave.states[id].containers[0].fill.oil==2.0 and RunSave.states[id].items.spare_radiator==3,"unrelated house state unchanged")
	check(finish(menu,used_action).is_empty(),"stale used action cannot duplicate")
	car.denied="denied"
	check(finish(menu,new_action).is_empty() and store.items.spare_radiator==1,"native denial before debit")
	car.denied=""
	Net.host=false
	check(finish(menu,new_action).is_empty() and store.items.spare_radiator==1,"guest blocked")
	Net.host=true
	RunSave.career=false
	check(finish(menu,new_action).is_empty(),"non-Career blocked")
	RunSave.career=true
	var house_action = new_action.duplicate(true)
	house_action[RST.KEY].source = {"kind":"house","id":id,"plot":"home"}
	var chest = Chest.new()
	chest.lot_id = id
	chest.plot = "home"
	add_child(chest)
	chest.add_to_group("rp_house_chests")
	chest.inventory.items = {"spare_radiator":2}
	chest.inventory.locked = true
	check(finish(menu,house_action).is_empty() and RunSave.states[id].items.spare_radiator==3,"locked live house never falls back to saved copy")
	chest.inventory.locked = false
	check(not finish(menu,house_action).is_empty() and chest.inventory.count("spare_radiator")==1 and RunSave.states[id].items.spare_radiator==3,"live chest debited instead of saved copy")
	chest.free()
	check(not finish(menu,house_action).is_empty() and RunSave.states[id].items.spare_radiator==2,"unloaded house new-part debit")
	var placed = Chest.new()
	placed.lot_id = "placed-key"
	placed.plot = "shop"
	add_child(placed)
	placed.add_to_group("placed_chests")
	placed.inventory.items = {"spare_radiator":2}
	var placed_action = new_action.duplicate(true)
	placed_action[RST.KEY].source = {"kind":"placed","id":"placed-key","plot":"shop"}
	check(not finish(menu,placed_action).is_empty() and placed.inventory.count("spare_radiator")==1,"loaded owned placed chest debit")
	placed.blocked = true
	check(finish(menu,placed_action).is_empty() and placed.inventory.count("spare_radiator")==1,"blocked placed chest unchanged")
	bag.used.append(entry.duplicate(true))
	check(finish(menu,used_action).get("entry",{})==entry and bag.used.is_empty(),"exact used copy in personal inventory wins")
	RunSave.rp_plots.records.shop.owner="npc"
	check(finish(menu,new_action).is_empty() and store.items.spare_radiator==1,"lost ownership blocked")
	RunSave.rp_plots.records.shop.owner="career_team"
	car.reject_after_stage = true
	check(finish(menu,new_action).is_empty() and store.items.spare_radiator==0 and bag.count("spare_radiator")==1,"native failure after staging leaves one real part in bag")
	car.reject_after_stage = false
	check(not finish(menu,new_action).is_empty() and store.items.spare_radiator==0 and bag.count("spare_radiator")==0,"retry consumes carried copy without second remote debit")
	check(finish(menu,new_action).is_empty() and store.items.spare_radiator==0,"depleted stock cannot duplicate")
	bag.items["spare_radiator"]=1
	var ordinary = new_action.duplicate(true)
	ordinary.erase(RST.KEY)
	check(not finish(menu,ordinary).is_empty() and bag.count("spare_radiator")==0,"unmarked native action still uses normal completion")
	get_tree().quit(failures)
func finish(menu, action: Dictionary) -> Dictionary:
	menu.completed = {}
	menu._start_action(action)
	if not menu._active.is_empty():
		menu._finish_timed()
	return menu.completed
class Player extends RefCounted:
	var inventory: Inventory

class Chest extends Node:
	var plot: String
	var allowed = true
	var lot_id: String
	var _loaded = true
	var blocked = false
	var inventory = Inventory.new()
	func _ready(): add_child(inventory)
	func book_key(): return lot_id
	func book_blocked(): return blocked
