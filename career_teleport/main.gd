extends Node
const SPEC = preload("res://systems/ui/phone/phone_app_spec.gd")
var previous: Vector3 = Vector3.ZERO
var has_previous := false
var previous_world: Node = null
func _ready() -> void:
	add_to_group("ctp_service")
	var api = ModAPI.for_mod(self)
	if api == null:
		print("[CTP] API unavailable")
		return
	var spec = SPEC.new()
	spec.display_name_key = "Teleport"
	spec.scene_path = "mod://apps/teleport.tscn"
	spec.visible_in = "story"
	spec.tile_color = Color("205d75")
	var img := Image.create(64,64,false,Image.FORMAT_RGBA8)
	img.fill(Color.TRANSPARENT)
	img.fill_rect(Rect2i(12,29,40,6),Color.WHITE)
	img.fill_rect(Rect2i(29,12,6,40),Color.WHITE)
	print("[CTP] registered: ",api.register_phone_app("teleport",spec,ImageTexture.create_from_image(img)))

func refusal() -> String:
	if not RunSave.career_world():
		return "Career Mode only."
	if Net.dedicated or not (multiplayer.multiplayer_peer is OfflineMultiplayerPeer) or Net.has_guests():
		return "Close multiplayer before travelling."
	var p = ModAPI.local_player()
	if not is_instance_valid(p) or not p.is_multiplayer_authority() or p.is_in_car():
		return "Stand on foot first."
	if p.is_holding_for_ground():
		return "Wait for terrain to load."
	var gen = HighwayGenerator.current
	if not is_instance_valid(gen):
		return "World not ready."
	var m = RunSave.story.get("rp_map", {})
	if not (m is Dictionary) or m.get("fp", "") != "1d243ceb146d9d2792549d99e7de2915" or m.get("format",0) != 4 or m.get("size",0) != 45960:
		return "Unsupported world map."
	return ""

func travel(target: Vector3) -> String:
	var why := refusal()
	if why != "":
		return why
	if not target.is_finite():
		return "Invalid destination."
	var p = ModAPI.local_player()
	var gen = HighwayGenerator.current
	var old := RunSave.world_abs(p.global_position)
	gen.rebase_for_absolute(target)
	var loc := RunSave.world_local(target)
	gen.prime_to_position(loc)
	p.teleport_arrive(loc)
	previous = old
	previous_world = gen
	has_previous = true
	print("[CTP] arrival requested: ",target," ground ready: ",gen.has_ground_at(loc))
	return ""

func can_return() -> bool:
	return has_previous and is_instance_valid(previous_world) and previous_world == HighwayGenerator.current
