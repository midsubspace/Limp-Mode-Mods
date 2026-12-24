extends RefCounted
# Stand-in for the native display and native used-part transfer dispatch.
static func fill(grid, from, to, _styles, _minimum, _drag=Callable(), _readonly=false, items_only=false, _menu=Callable(), _pallet=Callable(), _prefix=""):
	for child in grid.get_children():
		grid.remove_child(child)
		child.queue_free()
	var ordinary = Button.new()
	ordinary.text="Stack"
	grid.add_child(ordinary)
	if not items_only:
		for i in from.used.size():
			var tile = Button.new()
			tile.text = str(from.used[i])
			tile.pressed.connect(func(): 
				if from._store!=null: from.book_take_used(to,i)
				elif to._store!=null: to.book_put_used(from,i))
			grid.add_child(tile)
