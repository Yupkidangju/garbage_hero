extends SceneTree

const Store = preload("res://scripts/slot_store.gd")
const Growth = preload("res://data/progression.gd")
const Main = preload("res://scenes/main.tscn")
var temporary: DirAccess
var folder := ""
var game
var failures := 0
var verify_layout := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, detail: String) -> bool:
	if not ok:
		failures += 1
		push_error(detail)
	return ok

func open_title() -> void:
	if is_instance_valid(game):
		root.remove_child(game)
		game.free()
	game = Main.instantiate()
	root.add_child(game)
	current_scene = game
	await process_frame

func click(id: String, scope: Node = null) -> bool:
	if scope == null:
		scope = game.title_screen
	var button: Button = scope.find_child(id, true, false) if scope else null
	if not check(button != null and not button.disabled, "title action available: " + id):
		return false
	button.grab_focus()
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_ENTER
		event.pressed = down
		root.push_input(event, true)
		await process_frame
	return true

func press(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = down
		root.push_input(event, true)
		await process_frame
	for i in 3:
		await physics_frame

func open_service(id: String) -> void:
	if game.region < 0 and game.world.is_interior() and not game.world.service_points().has(id):
		game.player.global_position = game.world.service_points()["exit"]
		for i in 6:
			await physics_frame
		await press(KEY_F)
	if game.region < 0 and not game.world.service_points().has(id) and game.world.service_points().has("door_" + id):
		game.player.global_position = game.world.service_points()["door_" + id]
		for i in 6:
			await physics_frame
		await press(KEY_F)
	game.player.global_position = game.world.service_points()[id]
	for i in 10:
		await physics_frame
	await press(KEY_F)
	if id == "return":
		check(game.region < 0, "F at the stone returns to town")
	else:
		check(game.hud.active == id, "F opens %s" % id)

func run() -> void:
	temporary = DirAccess.create_temp("garbagehero-title-")
	folder = temporary.get_current_dir().path_join("save")
	OS.set_environment("GARBAGEHERO_SAVE_DIR", folder)
	OS.set_environment("GARBAGEHERO_SETTINGS_PATH", temporary.get_current_dir().path_join("settings.cfg"))
	verify_layout = "--verify-layout" in OS.get_cmdline_user_args()
	if verify_layout:
		root.size = Vector2i(800, 600)
		root.content_scale_size = root.size
		var settings := ConfigFile.new()
		settings.set_value("display", "text_scale", 1.5)
		check(settings.save(OS.get_environment("GARBAGEHERO_SETTINGS_PATH")) == OK, "large text saved")
	if "--legacy-boundary" in OS.get_cmdline_user_args():
		await legacy_level_boundaries()
		quit(1 if failures else 0)
		return
	var starting_ranks := [0, 2, 4]
	for i in 3:
		await open_title()
		if i == 0:
			check(not DirAccess.dir_exists_absolute(folder) and game.player == null, "idle title has no world or slot")
			check(game.title_screen.find_child("ContinueGame", true, false).disabled, "empty title disables Continue")
		for id in ["NewGame", "Slot%d" % (i + 1), ["ClassWarrior", "ClassMage", "ClassArcher"][i]]:
			if not await click(id):
				quit(1)
				return
		check(game.title_screen.step == "difficulty" and game.player == null, "class choice waits for difficulty")
		check(root.gui_get_focus_owner().name == "StartDifficulty0", "Normal receives default focus")
		if verify_layout:
			var bounds := root.get_visible_rect()
			for node in game.title_screen.body.get_children():
				check(bounds.encloses(node.get_global_rect()), "800×600 at 150%% keeps %s fully visible" % node.name)
		await click("StartDifficulty%d" % starting_ranks[i])
		check(game.player != null and game.region == -1 and game.session._data.progression.job == ["warrior","mage","archer"][i], "selected class and village")
		check(game.snapshot.difficulty_selected == starting_ranks[i], "new profile uses chosen difficulty")
	await open_title()
	var store := Store.new(Store.profile_path(folder, 2))
	var old := store.load_slot()
	var untouched := Store.new(Store.profile_path(folder, 3)).load_slot()
	for id in ["NewGame", "Slot2", "ClassArcher", "StartDifficulty4", "CancelReplace"]:
		await click(id)
	check(store.load_slot() == old, "canceled replace keeps both slot identity and balance")
	await click("StartDifficulty1")
	var obstacle := store._path(1 - store.active_bank) + ".tmp"
	DirAccess.make_dir_absolute(obstacle)
	await click("ConfirmReplace")
	check(game.title_screen.step == "error" and game.player == null and store.load_slot() == old, "failed replacement preserves the previous playable slot")
	DirAccess.remove_absolute(obstacle)
	for id in ["Retry", "Slot2", "ClassArcher", "StartDifficulty2", "ConfirmReplace"]:
		await click(id)
	check(game.player != null and store.load_slot().progression.job == "archer", "successful replacement changes just selected slot")
	await open_title()
	await click("ContinueGame")
	await click("Slot2")
	check(game.session._data.progression.job == "archer" and game.region == -1, "resume saved class through title")
	check(game.snapshot.difficulty_selected == 2, "resuming a profile keeps its previous difficulty")
	await difficulty_from_elder()
	await open_title()
	await click("ContinueGame")
	await click("Slot2")
	check(game.snapshot.difficulty_selected == 4, "resuming a profile keeps the last elder choice")
	check(Store.new(Store.profile_path(folder, 3)).load_slot() == untouched, "other slot stays byte-equivalent in payload")
	await open_title()
	# 직업 선택을 취소한 뒤 기존 은행을 그대로 두는지, 같은 슬롯을 다시 선택해 이관되는지 확인한다.
	var base_store := Store.new(folder)
	var legacy: Dictionary = base_store.load_slot()
	legacy.schema = 3
	legacy.routes.resize(24)
	legacy.erase("difficulty_selected")
	var p: Dictionary = legacy.progression
	p.erase("job")
	p.attributes.erase("intelligence")
	for key in p.ranks.keys():
		if key not in ["hook","spin","slam","volley","nova","rush"]:
			p.ranks.erase(key)
	p.loadout = ["hook", "", ""]
	var legacy_dir := temporary.get_current_dir().path_join("legacy")
	DirAccess.make_dir_absolute(legacy_dir)
	var path := legacy_dir.path_join("slot-v3-0.sav")
	var payload := var_to_bytes(legacy)
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_buffer("GH01".to_ascii_buffer() + base_store._digest(payload) + payload)
	file.close()
	var fingerprint := FileAccess.get_sha256(path)
	OS.set_environment("GARBAGEHERO_SAVE_DIR", legacy_dir)
	await open_title()
	for id in ["ContinueGame", "Slot1", "Back"]:
		await click(id)
	check(not FileAccess.file_exists(Store.new(legacy_dir)._path(0)), "legacy class cancellation has no migration write")
	await click("Slot1")
	await click("ClassMage")
	check(game.player != null and game.session._data.progression.job == "mage" and fingerprint == FileAccess.get_sha256(path), "legacy import preserves source bytes and commits selected class")
	await open_title()
	await click("ContinueGame")
	await click("Slot1")
	check(game.player != null and game.session._data.progression.job == "mage", "migrated save resumes without asking class a second time")
	game.hud.open_panel("pause")
	for i in 3:
		await process_frame
	var leave: Button = game.hud.find_child("Title", true, false)
	leave.grab_focus()
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = KEY_ENTER
		key.pressed = down
		root.push_input(key, true)
		await process_frame
	for i in 5:
		await process_frame
	game = current_scene
	check(is_instance_valid(game.title_screen) and game.player == null and not paused, "pause menu returns to an interactive title")
	root.remove_child(game)
	game.free()
	await legacy_level_boundaries()
	print("Title and three profile flows: %d failures" % failures)
	quit(1 if failures else 0)

func difficulty_from_elder() -> void:
	await open_service("elder")
	await click("Tabdifficulty", game.hud)
	var selected_ranks := [0, 1, 2, 3, 4]
	for rank in selected_ranks:
		await click("Difficulty%d" % rank, game.hud)
		check(game.snapshot.difficulty_selected == rank, "elder updates the saved difficulty")
		check(Store.new(Store.profile_path(folder, 2)).load_slot().difficulty_selected == rank, "elder choice is durable")
		var current: Label = game.hud.find_child("CurrentDifficulty", true, false)
		check(is_instance_valid(current) and current.text.ends_with(game.hud.Difficulty.caption(rank)), "elder shows the saved choice")
	await press(KEY_ESCAPE)
	await open_service("coach")
	check(game.hud.difficulty == 4, "coach reflects the elder's last choice")
	check(not game.hud.find_child("Difficulty0", true, false), "coach only chooses a destination")
	await click("Route0", game.hud)
	await click("Depart", game.hud)
	for i in 12:
		await process_frame
	check(game.region == 0 and game.difficulty == 4, "actual departure enters Inferno Forest")
	check(not game.session.act("set_difficulty", {"difficulty":0}), "field cannot change difficulty")
	await open_service("return")
	check(game.region < 0 and game.snapshot.difficulty_selected == 4, "return preserves departure difficulty")
	print("DIFFICULTY_UI five saved elder choices, inferno departure and return, new profiles normal/very hard/inferno")

func legacy_level_boundaries() -> void:
	var archive := ZIPReader.new()
	var path := ProjectSettings.globalize_path("res://../docs/audit/evidence_3_fix/save/legacy-banks.zip")
	if not check(archive.open(path) == OK, "actual v0.3.0 writer fixtures"):
		return
	legacy_invalid_controls(archive.read_file("1000/slot-v3-1.sav"))
	for level: int in [999, 1000]:
		var base := temporary.get_current_dir().path_join("v030-%d" % level)
		DirAccess.make_dir_absolute(base)
		var fingerprints := {}
		var old: Dictionary
		for bank in 2:
			var name_key := "slot-v3-%d.sav" % bank
			var bytes := archive.read_file("%d/%s" % [level, name_key])
			var target := base.path_join(name_key)
			var file := FileAccess.open(target, FileAccess.WRITE)
			file.store_buffer(bytes)
			file.close()
			fingerprints[target] = FileAccess.get_sha256(target)
			if bank == 1:
				old = bytes_to_var(bytes.slice(36)).progression
		OS.set_environment("GARBAGEHERO_SAVE_DIR", base)
		await open_title()
		var state: String = game.title_screen.slots[0].state
		print("DBG-F025 original level=%d xp=%d title=%s" % [level, old.xp, state])
		if not check(state == "legacy", "title must offer legacy inheritance at level %d" % level):
			continue
		for action in ["ContinueGame", "Slot1", "ClassMage"]:
			await click(action)
		var expected := old.duplicate(true)
		expected.xp = 0
		expected.job = "mage"
		expected.attributes.intelligence = 0
		expected.ranks.ember = 1
		Growth.migrate_v5(expected)
		if not check(game.player != null and game.session._data.progression == expected, "inherit spent/unspent points, skills and custom bar"):
			continue
		check(game.session.act("depart", {"region":0, "difficulty":0}), "depart with restored hero")
		game._enter(0, 0)
		var enemy = game.director.enemies[0]
		var id: String = enemy.spawn_id
		var before: int = game.session._data.coins
		enemy.take_hit(enemy.max_hp * 100)
		check(game.session._data.coins == before + 1 and game.session._data.routes[0].trace == 1, "scene enemy death commits currency and hunt trace")
		check(not game.session.record_kill(0, 0, "normal", id, Vector3.ZERO), "duplicate of actual death is refused")
		await open_title()
		await click("ContinueGame")
		await click("Slot1")
		check(game.player != null and game.region == -1 and game.session._data.coins == before + 1 and game.session._data.progression == expected, "reopen at original level and balances with normalized XP")
		var sha := []
		for bank_path: String in fingerprints:
			var digest := FileAccess.get_sha256(bank_path)
			check(digest == fingerprints[bank_path], "original bank SHA-256 is unchanged")
			sha.append(digest)
		print("DBG-F025 resume level=%d xp=%d points=%d/%d ranks=%s loadout=%s enemy_receipt=%s both_original_sha256=%s" % [level, game.session._data.progression.xp, expected.stat_points, expected.skill_points, expected.ranks, expected.loadout, id, sha])
	archive.close()
	root.remove_child(game)
	game.free()

func legacy_invalid_controls(source: PackedByteArray) -> void:
	for fault in ["hash", "attributes", "ranks", "xp", "level_overflow", "skill_overflow"]:
		var base := temporary.get_current_dir().path_join(fault)
		DirAccess.make_dir_absolute(base)
		var bank := base.path_join("slot-v3-0.sav")
		var data: Dictionary = bytes_to_var(source.slice(36))
		var p: Dictionary = data.progression
		match fault:
			"attributes": p.stat_points += 1
			"ranks": p.ranks.volley += 1
			"xp": p.xp = 30 + 15 * (p.level - 1)
			"level_overflow": p.level = 9223372036854775807
			"skill_overflow": p.skill_points = 9223372036854775807
		var bytes := var_to_bytes(data)
		var digest := Store.new(base)._digest(bytes)
		if fault == "hash":
			digest[0] ^= 1
		var file := FileAccess.open(bank, FileAccess.WRITE)
		file.store_buffer("GH01".to_ascii_buffer() + digest + bytes)
		file.close()
		var detected: String = Store.new(base).summary().state
		check(detected == "damaged", "reject isolated legacy corruption: " + fault)
		print("DBG-F025 corruption=%s title=%s" % [fault, detected])
