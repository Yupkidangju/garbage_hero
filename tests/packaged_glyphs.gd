extends SceneTree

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
	if ResourceLoader.exists("res://.mcp/mcp_bridge.gd") or DirAccess.dir_exists_absolute("res://.mcp"):
		failures += 1
		push_error("MCP runtime files entered a game package")
	print("PACKED_GLYPHS ",config.target," ",config.glyphs.size()," loaded, ",failures," failures; isolated resource root")
	quit(1 if failures else 0)
