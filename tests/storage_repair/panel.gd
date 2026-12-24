extends CanvasLayer
var _panel = VBoxContainer.new()
var _chest_bar = Control.new()
var _expand = Button.new()
var _cars_view = Control.new()
var _chest
var _book
var _player
func _ready():
	add_child(_panel)
	_panel.add_child(_chest_bar)
	_panel.add_child(_expand)
	_cars_view.hide()
	_panel.add_child(_cars_view)
	add_to_group("storage_panel")
func _fit_height(): pass
func _storage(): return _book if _book != null else _chest.inventory
