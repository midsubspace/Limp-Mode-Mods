extends Node
signal hud_notice(s)
var rp_plots = Plots.new()
var states = {}
var career = true
func career_world(): return career
func house_storage(id): return states.get(id, {}).duplicate(true)
func set_house_storage(id, state): states[id] = state.duplicate(true)
class Plots extends RefCounted:
	var records = {"home":{"owner":"career_team","type":"house"},"shop":{"owner":"career_team","type":"workshop_repair"},"other":{"owner":"npc","type":"house"}}
	func owned_ids(): return records.keys()
	func record(id): return records.get(id, {})
