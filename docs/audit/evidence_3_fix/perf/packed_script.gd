extends SceneTree

func _initialize() -> void:
	var hashes := []
	for pack in OS.get_cmdline_user_args():
		if not ProjectSettings.load_resource_pack(pack,true):
			quit(1)
			return
		var redirect := ConfigFile.new()
		if redirect.load("res://scripts/enemy.gd.remap") != OK:
			quit(2)
			return
		var path: String = redirect.get_value("remap","path")
		var digest := FileAccess.get_sha256(path)
		if digest.is_empty():
			quit(3)
			return
		hashes.append(digest)
		print("PACKED_SCRIPT ",path," ",digest)
	quit(0 if hashes.size()==2 and hashes[0]==hashes[1] else 4)
