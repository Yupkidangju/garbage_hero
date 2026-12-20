extends SceneTree
## v0.6.0 Phase 6 (DBG-F064) — Deterministically pre-bake all 15 AreaMap cartography charts to res://assets/maps/.

const World = preload("res://scripts/world.gd")
const AreaMap = preload("res://scripts/area_map.gd")
const OUT_DIR := "res://assets/maps"
const INTERIORS := ["shop", "inn", "elder", "chest", "house_1", "house_2", "house_3", "house_4"]


func _initialize() -> void:
	_run.call_deferred()


func _save_chart(name: String, img: Image, expected: Vector2i) -> void:
	if img == null or img.get_size() != expected:
		push_error("Invalid baked chart for %s: %s" % [name, str(img.get_size() if img != null else Vector2i.ZERO)])
		quit(1)
		return
	var target := OUT_DIR.path_join(name + ".png")
	var err := img.save_png(target)
	if err != OK:
		push_error("Failed saving %s (err=%d)" % [target, err])
		quit(1)
		return
	print("BAKED_CHART ", target, " ", img.get_size())


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	AreaMap.use_prebaked = false
	var w := World.new()
	root.add_child(w)
	# Town
	w.build(-1)
	var town_data: Dictionary = w.map_data().duplicate()
	town_data["region"] = -1
	_save_chart("town", AreaMap.bake_chart_image(town_data), AreaMap.TOWN_CHART_SIZE)
	# Fields 0..5
	for r in 6:
		w.build(r)
		var field_data: Dictionary = w.map_data().duplicate()
		field_data["region"] = r
		_save_chart("field_%d" % r, AreaMap.bake_chart_image(field_data), AreaMap.FIELD_CHART_SIZE)
	# Interiors 8
	for id: String in INTERIORS:
		if not w.build_interior(id):
			push_error("Failed to build interior: " + id)
			quit(1)
			return
		var int_data: Dictionary = w.map_data().duplicate()
		int_data["region"] = -1
		_save_chart("interior_" + id, AreaMap.bake_chart_image(int_data), AreaMap.INTERIOR_CHART_SIZE)
	w.queue_free()
	await process_frame
	print("BAKED_ALL_CHARTS count=15")
	quit(0)
