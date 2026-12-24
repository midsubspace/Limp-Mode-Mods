extends Node
const FIX = preload("res://main.gd")
const PANEL = preload("res://panel.gd")
var failures = 0
func check(ok: bool, name_: String):
	if ok: print("PASS ",name_)
	else:
		failures+=1
		printerr("FAIL ",name_)
func _ready():
	var fix = FIX.new()
	add_child(fix)
	fix.set_process(false)
	var panel = PANEL.new()
	add_child(panel)
	var player=Player.new()
	add_child(player)
	var bag=Inventory.new()
	player.add_child(bag)
	player.inventory=bag
	var book=Inventory.new()
	var store=preload("res://store.gd").new()
	add_child(store)
	book._store=store
	book.bag=bag
	panel._book=book
	panel._player=player
	var a={"part_id":"battery","condition":0.4,"charge":0.8}
	var b={"part_id":"radiator","condition":0.63,"charge":-1.0}
	bag.used.append(a.duplicate(true))
	book.used.append(b.duplicate(true))
	panel._refresh()
	check(panel._bag_grid.get_child_count()==1 and panel._chest_grid.get_child_count()==1,"native items-only mock hides used")
	fix._watch(panel)
	fix._sync(panel)
	check(panel._bag_grid.get_child_count()==2 and panel._chest_grid.get_child_count()==2,"used parts visible both sides")
	check(bag.used==[a] and book.used==[b] and book.moves==0,"render does not change any goods")
	var first=panel._bag_grid.get_child(0)
	fix._sync(panel)
	check(panel._bag_grid.get_child(0)==first,"repeat sync does not redraw marked grids")
	panel._bag_grid.get_child(1).pressed.emit()
	check(bag.used.is_empty() and book.used==[b,a] and book.moves==1,"native click deposits one exact used entry")
	panel._refresh()
	await get_tree().process_frame
	check(panel._bag_grid.get_child_count()==1 and panel._chest_grid.get_child_count()==3,"native re-render re-exposes used")
	panel._chest_grid.get_child(2).pressed.emit()
	check(book.used==[b] and bag.used==[a] and book.moves==2,"native click retrieves exact condition and charge")
	panel._refresh()
	fix._sync(panel)
	store.takes=false
	fix._sync(panel)
	check(panel._bag_grid.get_child_count()==1 and panel._chest_grid.get_child_count()==1,"non-used chest restores old display")
	store.takes=true
	fix._sync(panel)
	RunSave.rp_plots.owner="npc"
	fix._sync(panel)
	check(panel._bag_grid.get_child_count()==1,"unowned blocked")
	RunSave.rp_plots.owner="career_team"
	Net.host=false
	fix._sync(panel)
	check(panel._bag_grid.get_child_count()==1,"guest blocked")
	Net.host=true
	RunSave.career=false
	fix._sync(panel)
	check(panel._bag_grid.get_child_count()==1,"non-career blocked")
	RunSave.career=true
	bag.locked=true
	fix._sync(panel)
	check(panel._bag_grid.get_child_count()==1,"unready bag blocked")
	bag.locked=false
	book.locked=true
	fix._sync(panel)
	check(panel._bag_grid.get_child_count()==1,"unready book blocked")
	book.locked=false
	store.host=false
	fix._sync(panel)
	check(panel._bag_grid.get_child_count()==1,"non-authoritative keeper blocked")
	store.host=true
	var other = Inventory.new()
	book.bag=other
	fix._sync(panel)
	check(panel._bag_grid.get_child_count()==1,"mismatched bag identity blocked")
	book.bag=bag
	other.free()
	book.limit=1
	fix._sync(panel)
	panel._bag_grid.get_child(1).pressed.emit()
	check(bag.used==[a] and book.used==[b] and book.moves==2,"native capacity refusal leaves goods untouched")
	book.limit=99
	book.refusal=true
	panel._bag_grid.get_child(1).pressed.emit()
	check(bag.used==[a] and book.used==[b],"native rule refusal leaves goods untouched")
	book.refusal=false
	panel._panel.hide()
	fix._sync(panel)
	check(book.moves==2,"closed panel no mutation")
	book.free()
	get_tree().quit(failures)
class Player extends Node:
	var inventory: Inventory
