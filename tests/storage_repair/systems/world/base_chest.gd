extends Node
var keeps_everything = true
var inventory = preload("res://inv.gd").new()
func _ready(): add_child(inventory)
