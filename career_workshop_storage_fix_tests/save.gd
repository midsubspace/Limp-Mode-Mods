extends Node
var career = true
var rp_plots = Plots.new()
func career_world(): return career
class Plots extends RefCounted:
	var owner = "career_team"
	var type = "workshop"
	func record(_id): return {"owner":owner,"type":type}
