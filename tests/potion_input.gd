extends "ui_030.gd"

const Potions = preload("res://data/potions.gd")
var shortcut: Key = KEY_1

func _initialize() -> void:
	super()
	if "--legacy-digit" in OS.get_cmdline_user_args():
		var cfg := ConfigFile.new()
		cfg.set_value("input", "move_right", ["key", KEY_1])
		if cfg.save(OS.get_environment("GARBAGEHERO_SETTINGS_PATH")) != OK:
			_failure("prepare old key binding")
		shortcut = KEY_2

func _verify() -> void:
	watchdog_deadline = Time.get_ticks_msec() + 120000
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	game = current_scene
	await _settle(8)
	var events := InputMap.action_get_events("use_potion")
	check(events.size() == 1 and events[0].physical_keycode == shortcut, "potion key avoids a legacy digit collision")
	if shortcut == KEY_2:
		check(InputMap.action_get_events("move_right")[0].physical_keycode == KEY_1, "old movement binding retains 1")
		# Actual input helpers use D to walk. Restore it after verifying the old import.
		var move_right := InputEventKey.new()
		move_right.pressed = true
		move_right.physical_keycode = KEY_D
		check(game.hud.prefs.remap("move_right", move_right) == "ok", "walking helper can restore its movement key")
	await _service("shop")
	await _click("Tabpotion")
	var coins: int = game.snapshot.coins
	var equipment: Array = game.snapshot.bag.duplicate(true)
	for i in 3:
		await _click("BuyPotion")
	check(game.snapshot.potion.count == 3 and game.snapshot.coins == coins - 3 * Potions.PRICE, "three actual purchases charge the quoted price")
	check(game.snapshot.bag == equipment, "potion purchasing preserves equipment slots")
	await _capture("shop-potion")
	await _press(KEY_ESCAPE)
	await _service("coach")
	await _click("Route0")
	await _click("Depart")
	await _settle(10)
	check(game.region == 0 and not paused, "departed through the actual coach menu")
	var hero = game.player
	var entry: Vector3 = game.world.entry_point()
	var combat_spot := entry.move_toward(game.world.boss_point(), 5.3)
	hero.global_position = combat_spot
	check(not hero._in_entry_safe_zone(), "damage fixture is in the live field outside the safe entrance")
	check(hero.take_damage(82) and game.has_field_threat(), "a landed hit enters combat")
	var wounded: int = hero.hp
	await _press(shortcut)
	check(hero.hp == wounded + Potions.recovery(hero.max_hp) and game.snapshot.potion.count == 2,
		"the assigned key heals in combat and spends exactly one potion")
	await _press(shortcut)
	check(game.snapshot.potion.count == 2 and game.session.potion_cooldown() > 0.0, "repeat key during cooldown is rejected")
	await _capture_combat()
	hero.global_position = entry

	await _press(KEY_ESCAPE)
	await _click("OpenSettings")
	await _click("Tabcontrols")
	await _click("Binduse_potion")
	await _press(KEY_3)
	var cfg := ConfigFile.new()
	check(cfg.load(OS.get_environment("GARBAGEHERO_SETTINGS_PATH")) == OK
		and cfg.get_value("input", "use_potion") == ["key", KEY_3], "actual remap persists 3 to settings")
	await _press(KEY_ESCAPE)
	await _press(KEY_ESCAPE)
	for frame in 495:
		await physics_frame
	check(game.session.potion_cooldown() <= 0.0, "cooldown elapses in field physics time")
	await _press(KEY_I)
	await _click("Tabpotion")
	check(paused and game.hud.find_child("PotionCount", true, false).text.contains("2"), "bag has a visible independent potion stack")
	await _capture("inventory-potion")
	await _click("AssignPotion")
	check(not game.snapshot.potion.assigned, "the bag can unassign the potion")
	await _press(KEY_I)
	await _press(KEY_3)
	check(game.snapshot.potion.count == 2, "the unassigned key cannot spend the stack")

	await _press(KEY_I)
	wounded = hero.hp
	await _click("DrinkPotion")
	check(hero.hp == mini(hero.max_hp, wounded + Potions.recovery(hero.max_hp))
		and game.snapshot.potion.count == 1 and paused, "inventory drinks while paused without an assigned key")
	check(is_equal_approx(game.session.potion_cooldown(), Potions.COOLDOWN), "the potion timer is paused inside the bag")
	await _click("AssignPotion")
	check(game.snapshot.potion.assigned, "the bag assigns the remapped shortcut")
	await _press(KEY_I)
	for frame in 495:
		await physics_frame
	hero.global_position = combat_spot
	check(hero.take_damage(46) and game.has_field_threat(), "hero can use the new binding during a second combat window")
	wounded = hero.hp
	await _press(shortcut)
	check(game.snapshot.potion.count == 1, "the previous key no longer consumes a potion")
	await _press(KEY_3)
	check(hero.hp == mini(hero.max_hp, wounded + Potions.recovery(hero.max_hp))
		and game.snapshot.potion.count == 0, "the new assigned key heals and consumes the last potion")

	hero.global_position = entry
	for frame in 305:
		await physics_frame
	hero.global_position = game.world.service_points().field_merchant
	await _settle(8)
	await _press(KEY_F)
	await _click("Tabpotion")
	coins = game.snapshot.coins
	await _click("BuyPotion")
	check(game.snapshot.potion.count == 1 and game.snapshot.coins == coins - Potions.PRICE, "the field merchant's actual potion button charges once")
	print("POTION_INPUT %d checks, %d failures, %d clicks" % [checks, failures, successful_clicks])
	await game.prepare_shutdown()
	game.queue_free()
	await _settle(2)
	quit(1 if failures else 0)

func _capture_combat() -> void:
	if capture_dir.is_empty():
		return
	await _settle(2)
	RenderingServer.force_draw(false)
	var image := root.get_texture().get_image()
	check(image != null and image.save_png(capture_dir.path_join("combat-potion.png")) == OK,
		"combat capture records the potion slot and cooldown")
