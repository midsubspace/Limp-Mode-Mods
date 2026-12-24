extends Node

const CAREER_TEAM := preload("res://systems/career/career_team.gd")
const HOURS := preload("res://systems/career/career_work_hours.gd")
var _balance: Resource
var _previous_enabled: bool = true

func _ready() -> void:
	print("[C247 0.1.1] loaded")

func _on_world_ready(_world: Node) -> void:
	if not Net.active or not Net.is_host() or not CAREER_TEAM.on():
		return
	if _balance != null:
		return
	_balance = HOURS.bal()
	if _balance == null:
		push_warning("[C247] work-hours balance unavailable")
		return
	_previous_enabled = bool(_balance.get("enabled"))
	_balance.set("enabled", false)
	print("[C247] 24/7 enabled; open_now=", HOURS.open_now())

func _on_world_exit() -> void:
	if _balance != null:
		_balance.set("enabled", _previous_enabled)
		_balance = null
		print("[C247] original work-hours setting restored")
