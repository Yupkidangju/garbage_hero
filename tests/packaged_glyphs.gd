extends SceneTree

func _scan_forbidden_blend(dir_path: String, require_readable: bool = false) -> int:
	var leaks := 0
	var d := DirAccess.open(dir_path)
	if d == null:
		if require_readable:
			push_error("Could not open package directory for blend scan: " + dir_path)
			return 1
		return 0
	d.list_dir_begin()
	var name := d.get_next()
	while not name.is_empty():
		if name != "." and name != "..":
			var full := dir_path.path_join(name)
			if d.current_is_dir():
				leaks += _scan_forbidden_blend(full, false)
			else:
				var lower := name.to_lower()
				if lower.contains(".blend"):
					push_error("Blend source file leaked into package: " + full)
					leaks += 1
		name = d.get_next()
	d.list_dir_end()
	return leaks

func _initialize() -> void:
	var manifest := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--manifest="): manifest = arg.trim_prefix("--manifest=")
	var config: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(manifest))
	if not ProjectSettings.load_resource_pack(str(config.pack)):
		push_error("Could not mount isolated UI resource pack")
		quit(1)
		return
	var failures := 0
	for id: String in config.glyphs:
		var path := "res://assets/ui/glyphs/"+id
		var texture: Texture2D = load(path)
		if texture==null or texture.get_width()<=0 or texture.get_height()<=0:
			failures += 1
			push_error("Packed glyph did not load: "+id)
	# IMP-F024 / SEC-F016: verify hud_shell static glyph references from raw source (not empty .gdc)
	var shell_path := str(config.get("hud_shell_source", "res://scripts/hud_shell.gd"))
	var shell_src := FileAccess.get_file_as_string(shell_path)
	if shell_src.is_empty():
		failures += 1
		push_error("hud_shell.gd source empty or unreadable: " + shell_path)
	var rx := RegEx.new()
	rx.compile("assets/ui/glyphs/([a-z_]+)\\.svg")
	var checked_refs := {"pin": true, "inn": true, "door": true,
		"mp_potion": true, "atk_elixir": true, "swift_elixir": true, "guard_elixir": true, "return_scroll": true,
		"status_burn": true, "status_chill": true, "status_poison": true, "status_stun": true, "status_shield": true, "status_berserk": true,
		"skill_ignite_slash": true, "skill_frost_wave": true, "skill_venom_dart": true, "skill_shock_stomp": true,
		"skill_aegis_ward": true, "skill_war_cry": true, "skill_iron_cleave": true, "skill_fortress_roar": true,
		"skill_glacial_lance": true, "skill_arcane_tempest": true, "skill_viper_shot": true, "skill_rain_of_scrap": true}
	var rx_matches := rx.search_all(shell_src)
	if rx_matches.is_empty():
		failures += 1
		push_error("hud_shell.gd static glyph regex matched 0 entries: " + shell_path)
	for m in rx_matches:
		checked_refs[m.get_string(1)] = true
	print("PACKED_SHELL ", config.target, " shell_len=", shell_src.length(), " rx_hits=", rx_matches.size(), " checked=", checked_refs.size())
	for ref_name: String in checked_refs:
		var ref_path := "res://assets/ui/glyphs/%s.svg" % ref_name
		var ref_tex: Texture2D = load(ref_path) if ResourceLoader.exists(ref_path) else null
		if ref_tex == null or ref_tex.get_width() <= 0 or ref_tex.get_height() <= 0:
			failures += 1
			push_error("Static hud_shell glyph missing in pack: " + ref_path)
	if ResourceLoader.exists("res://.mcp/mcp_bridge.gd") or ResourceLoader.exists("res://.mcp/config.json") or DirAccess.dir_exists_absolute("res://.mcp"):
		failures += 1
		push_error("MCP runtime files entered a game package")
	var tests_leaks := 0
	if DirAccess.dir_exists_absolute("res://tests"):
		tests_leaks += 1
		failures += 1
		push_error("tests/ directory entered a game package")
	for leak_path: String in ["res://tests/session_test.gd", "res://tests/world_test.gd"]:
		if ResourceLoader.exists(leak_path):
			tests_leaks += 1
			failures += 1
			push_error("Test script entered a game package: " + leak_path)
	var blend_leaks := 0
	for scan_root: String in ["res://assets", "res://scripts", "res://data", "res://scenes"]:
		blend_leaks += _scan_forbidden_blend(scan_root, true)
	blend_leaks += _scan_forbidden_blend("res://.godot/imported", false)
	failures += blend_leaks
	var map_specs := [["town", Vector2i(768, 604)]]
	for r_i in 6:
		map_specs.append(["field_%d" % r_i, Vector2i(1024, 896)])
	for iid: String in ["shop", "inn", "elder", "chest", "house_1", "house_2", "house_3", "house_4"]:
		map_specs.append(["interior_" + iid, Vector2i(512, 448)])
	var maps_loaded := 0
	for spec: Array in map_specs:
		var mp := "res://assets/maps/%s.png" % str(spec[0])
		var mtex: Texture2D = load(mp) if ResourceLoader.exists(mp) else null
		if mtex != null and Vector2i(mtex.get_size()) == spec[1]:
			maps_loaded += 1
		else:
			failures += 1
			push_error("Packed prebaked map missing or wrong size: " + mp)
	for glb_path: String in ["res://assets/models/hero.glb", "res://assets/models/field/field_waypoint.glb", "res://assets/models/village/village_inn.glb", "res://assets/models/items/item_134.glb"]:
		if not ResourceLoader.exists(glb_path):
			failures += 1
			push_error("Required GLB missing in package: " + glb_path)
	print("PACKED_GLYPHS ",config.target," ",config.glyphs.size()," loaded, ",failures," failures; isolated resource root")
	print("PACKED_ASSETS ",config.target," maps=",maps_loaded," blend_leaks=",blend_leaks," tests_leaks=",tests_leaks)
	quit(1 if failures else 0)
