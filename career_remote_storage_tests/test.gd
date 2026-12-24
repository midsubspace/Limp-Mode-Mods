extends Node
const RST = preload("res://stock.gd")
const CAR = preload("res://patches/car_controller.gd")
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
	var menu = MENU.new()
	add_child(menu)
	var panel = PANEL.new()
	panel._menu = menu
	panel._car = car
	panel._player = Player.new()
	panel._player.inventory = bag
	add_child(panel)
	var rows = panel._slot_rows("radiator")
	check(rows.size()==3,"new and two used remote candidates, missing placeholder gone")
	check(bag.count("spare_radiator")==0 and bag.used_parts().is_empty(),"preview never changes bag")
	check(store.items.spare_radiator==2 and RunSave.states[id].items.spare_radiator==3,"preview never changes storage")
	check(not menu.has_meta(RST.PREVIEW),"preview context cleared")
	var new_action: Dictionary = rows[0].action
	check(car._work_missing(new_action,bag)=="","native preflight accepts remote")
	bag.items["spare_radiator"]=1
	var paid: Dictionary = car._pay_work(new_action,bag)
	check(not paid.is_empty() and bag.count("spare_radiator")==0 and store.items.spare_radiator==2,"personal first at completion")
	paid=car._pay_work(new_action,bag)
	check(not paid.is_empty() and store.items.spare_radiator==1 and not paid.has(RST.KEY),"workshop debit exactly once")
	var used_action: Dictionary = {}
	for row in rows:
		if row.action.has("used_index") and row.action[RST.KEY].source.kind=="house":
			used_action=row.action
	check(not used_action.is_empty(),"unloaded owned house candidates")
	paid=car._pay_work(used_action,bag)
	check(paid.get("entry",{})==entry and RunSave.states[id].used.is_empty(),"exact used entry w/ condition life and fluids")
	check(RunSave.states[id].containers[0].fill.oil==2.0 and RunSave.states[id].items.spare_radiator==3,"unrelated house state unchanged")
	check(car._pay_work(used_action,bag).is_empty(),"stale used action cannot duplicate")
	car.denied="denied"
	check(car._pay_work(new_action,bag).is_empty() and store.items.spare_radiator==1,"native denial before debit")
	car.denied=""
	Net.host=false
	check(car._pay_work(new_action,bag).is_empty() and store.items.spare_radiator==1,"guest blocked")
	Net.host=true
	RunSave.career=false
	check(car._pay_work(new_action,bag).is_empty(),"non-Career blocked")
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
	check(car._pay_work(house_action,bag).is_empty() and RunSave.states[id].items.spare_radiator==3,"locked live house never falls back to saved copy")
	chest.inventory.locked = false
	check(not car._pay_work(house_action,bag).is_empty() and chest.inventory.count("spare_radiator")==1 and RunSave.states[id].items.spare_radiator==3,"live chest debited instead of saved copy")
	chest.free()
	check(not car._pay_work(house_action,bag).is_empty() and RunSave.states[id].items.spare_radiator==2,"unloaded house new-part debit")
	var placed = Chest.new()
	placed.lot_id = "placed-key"
	placed.plot = "shop"
	add_child(placed)
	placed.add_to_group("placed_chests")
	placed.inventory.items = {"spare_radiator":2}
	var placed_action = new_action.duplicate(true)
	placed_action[RST.KEY].source = {"kind":"placed","id":"placed-key","plot":"shop"}
	check(not car._pay_work(placed_action,bag).is_empty() and placed.inventory.count("spare_radiator")==1,"loaded owned placed chest debit")
	placed.blocked = true
	check(car._pay_work(placed_action,bag).is_empty() and placed.inventory.count("spare_radiator")==1,"blocked placed chest unchanged")
	bag.used.append(entry.duplicate(true))
	check(car._pay_work(used_action,bag).get("entry",{})==entry and bag.used.is_empty(),"exact used copy in personal inventory wins")
	RunSave.rp_plots.records.shop.owner="npc"
	check(car._pay_work(new_action,bag).is_empty() and store.items.spare_radiator==1,"lost ownership blocked")
	get_tree().quit(failures)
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
