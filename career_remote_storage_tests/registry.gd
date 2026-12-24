extends Node
func get_resource_or_null(kind,id):
	if kind == "items" and id == "spare_radiator": return ItemSpec.new()
	if kind == "parts" and id == "radiator": return PartSpec.new()
	return null
