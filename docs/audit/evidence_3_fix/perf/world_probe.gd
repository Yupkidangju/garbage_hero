extends "res://scripts/world.gd"

var probe

func _ready() -> void:
	probe = Engine.get_singleton("CombatFrameProbe")
	super()

func movement_surface_at(pos:Vector3) -> Dictionary:
	var start := Time.get_ticks_usec()
	var info := super(pos)
	probe.surface_us += Time.get_ticks_usec()-start
	return info
