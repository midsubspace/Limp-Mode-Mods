extends Node
signal opened
const GRID = preload("res://systems/ui/transfer_grid.gd")
var _panel = Control.new()
var _bag_grid = GridContainer.new()
var _chest_grid = GridContainer.new()
var _book: Inventory
var _player: Node
var _styles = {}
var _xfer = Node.new()
var refreshed = 0
var fitted = 0
func _ready():
	add_child(_panel)
	_panel.add_child(_bag_grid)
	_panel.add_child(_chest_grid)
	add_child(_xfer)
	add_to_group("storage_panel")
func _storage(): return _book
func _drag_tile(_data): pass
func _fit_height(): fitted += 1
func _refresh():
	refreshed+=1
	GRID.fill(_bag_grid,_player.inventory,_book,{},8,Callable(),false,true)
	GRID.fill(_chest_grid,_book,_player.inventory,{},12,Callable(),false,true)
