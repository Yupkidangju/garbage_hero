extends "ui_030.gd"

# 상위 준비 슬롯을 재사용하며 모든 조작은 실제 키·마우스 이벤트로 전달한다.
func check(result: bool, label: String) -> void:
	checks += 1
	print("WORKSHOP_CHECK %d %s %s"%[checks,"PASS" if result else "FAIL",label])
	if not result:
		failures += 1
		push_error("WORKSHOP "+label)

func _finish_test() -> void:
	await game.prepare_shutdown()
	game.queue_free()
	await process_frame
	await process_frame
	print("WORKSHOP_UI %d checks, %d failures, %d actual clicks; prepared isolated fixture"%[checks,failures,successful_clicks])
	quit(1 if failures else 0)

func _type_text(value: String) -> void:
	for index in value.length():
		var event := InputEventKey.new()
		event.unicode = value.unicode_at(index)
		event.keycode = KEY_I if value[index]=="I" else KEY_NONE
		event.pressed = true
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		event = event.duplicate()
		event.pressed = false
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await _settle(3)

func _focus_search() -> LineEdit:
	var edit := game.hud.find_child("CatalogSearch",true,false) as LineEdit
	check(edit!=null,"catalog search exists")
	if not edit: return null
	_aim(edit.get_global_rect().get_center())
	await _settle(1)
	_mouse(true)
	await _settle(1)
	_mouse(false)
	await _settle()
	return edit

func _check_layout(label: String) -> void:
	var viewport := root.get_visible_rect()
	print("WORKSHOP_LAYOUT ",label," viewport=",viewport," window=",root.size," modal=",game.hud.modal.get_global_rect()," minimum=",game.hud.modal.get_combined_minimum_size())
	check(viewport.encloses(game.hud.modal.get_global_rect()),"modal remains inside viewport "+label)
	check(game.hud.body.size.x<=game.hud.menu_scroll.size.x+1,"no horizontal content overflow "+label)
	var empty_names := 0
	for node in game.hud.modal.find_children("*","Button",true,false):
		if node.text.is_empty() and node.accessibility_name.is_empty(): empty_names+=1
	check(empty_names==0,"graphic controls have accessible names "+label)

func _verify() -> void:
	watchdog_deadline = Time.get_ticks_msec()+240000
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	game = current_scene
	root.size = Vector2i(1280,720)
	await _settle(8)
	await _press(KEY_I)
	check(game.hud.find_child("Navskills",true,false)!=null,"shared graphic menu navigation is available")
	if not game.hud.find_child("Navskills",true,false):
		await _finish_test()
		return
	var position: Vector3 = game.player.position
	var hp: float = game.player.hp
	var saved: int = game.snapshot.coins
	await _click("FilterNext")
	var preview_before: Node = game.hud.find_child("CharacterPreview",true,false)
	var preview_id: int = preview_before.get_instance_id() if preview_before else -1
	var selected_id: int = fixture_items[0][1]
	await _click("BagItem%d"%selected_id)
	var preview_after: Node = game.hud.find_child("CharacterPreview",true,false)
	check(preview_id != -1 and preview_after != null and preview_after.get_instance_id() == preview_id, "3D character preview is reused across bag item clicks")
	var before_scroll: int = game.hud.menu_scroll.scroll_vertical
	await _click("Navskills")
	check(game.hud.active=="skills" and paused,"cross-menu navigation retains game pause")
	await _click("Skillnova")
	await _click("Navsettings")
	await _click("Close")
	check(game.hud.active=="skills" and game.hud.selected_skill=="nova","settings returns to selected skill")
	await _click("Navinventory")
	check(game.hud.inventory_filter=="sword" and game.hud.selected==selected_id,"inventory filter and selection survive a menu round trip")
	check(game.hud.menu_scroll.scroll_vertical==before_scroll,"inventory scroll survives a menu round trip")
	check(game.player.position==position and game.player.hp==hp and game.snapshot.coins==saved,"menu navigation does not advance combat or transact")
	for slot in game.hud.Equipment.SLOTS:
		var button := game.hud.find_child("Slot"+str(slot),true,false) as Button
		check(button!=null and button.icon!=null,"equipment slot uses meaningful artwork "+str(slot))
	await _click("FilterPrevious")
	var edit := await _focus_search()
	if edit:
		var edit_id := edit.get_instance_id()
		await _type_text("I")
		check(game.hud.active=="inventory" and paused,"inventory shortcut is text while searching")
		check(is_instance_valid(edit) and game.hud.find_child("CatalogSearch",true,false).get_instance_id() == edit_id, "search LineEdit is preserved while typing")
		await _press(KEY_BACKSPACE)
		var name: String = game.snapshot.bag[0].name
		await _type_text(name)
		var grid = game.hud.find_child("BagGrid",true,false)
		var matching := 0
		if grid:
			for node in grid.get_children():
				var id := str(node.name).trim_prefix("BagItem").to_int()
				for item in game.snapshot.bag:
					if item.id==id and str(item.name).contains(name): matching+=1
		check(grid!=null and matching>0 and matching==grid.get_child_count(),"typed item name filters the actual item tiles")
		await _click("Navmap")
		await _click("Navinventory")
		edit = game.hud.find_child("CatalogSearch",true,false) as LineEdit
		check(edit!=null and edit.text==name,"search text is remembered per screen")
		await _focus_search()
		for index in name.length(): await _press(KEY_BACKSPACE)
	await _click("BagItem%d"%selected_id)
	await _capture("menu-workshop-inventory")
	_check_layout("720p inventory")
	await _press(KEY_M)
	var switched_map: Control = game.hud.modal.find_child("AreaMap",true,false) if is_instance_valid(game.hud.modal) else null
	check(game.hud.active=="map" and paused and switched_map != null and switched_map._map_texture != null and not switched_map.map_data.is_empty(),"map shortcut switches directly from inventory with live map texture (DBG-F026)")
	await _press(KEY_ESCAPE)
	await _service("shop")
	check(game.hud.find_child("OfferGrid",true,false)!=null,"merchant goods use an illustrated catalog grid")
	await _click("Offer7")
	var price := 10
	for offer in game.snapshot.offers.shop:
		if int(offer.design)==7: price=int(offer.price)
	var coins: int = game.snapshot.coins
	var count: int = game.snapshot.bag.size()
	await _click("Buy")
	check(game.snapshot.coins==coins-price and game.snapshot.bag.size()==count+1,"graphic purchase commits once at the quoted price")
	var purchased_id: int = game.snapshot.bag[-1].id
	await _click("Navinventory")
	check(game.hud.find_child("NavContext",true,false)!=null,"nearby service remains available during global navigation")
	await _click("NavContext")
	check(game.hud.active=="shop" and game.hud.selected==7,"returning to merchant restores selected product")
	await _capture("menu-workshop-shop")
	await _press(KEY_ESCAPE)
	await _service("chest")
	await _click("ChestItem%d"%purchased_id)
	await _click("Transfer")
	check(game.snapshot.chest.size()==1,"illustrated storage deposits selected item")
	await _click("Tabtake")
	await _click("ChestItem%d"%purchased_id)
	await _click("Transfer")
	check(game.snapshot.chest.is_empty() and game.snapshot.bag.size()==count+1,"illustrated storage withdraws the same item")
	await _capture("menu-workshop-chest")
	await _click("Navskills")
	await _click("Skillvolley")
	await _click("LearnSkill")
	await _click("Assign1")
	check(game.snapshot.progression.loadout[1]=="volley","graphic skill tree learns and equips an actual skill")
	await _capture("menu-workshop-skills")
	await _click("Navsettings")
	await _click("Scale150")
	await _click("Close")
	check(game.hud.active=="skills","large type settings preserve the parent menu")
	await _capture("menu-workshop-skills-150")
	await _press(KEY_ESCAPE)
	if game.hud.panel_open(): await _press(KEY_ESCAPE)
	await _service("elder")
	var quest_button := game.hud.find_child("Quest0",true,false) as Button
	check(quest_button!=null and quest_button.icon!=null,"quest journal uses graphic status marks")
	await _capture("menu-workshop-elder-150")
	await _press(KEY_ESCAPE)
	await _service("coach")
	await _click("Route5")
	await _capture("menu-workshop-coach-150")
	await _click("Navmap")
	var nav_map: Control = game.hud.modal.find_child("AreaMap",true,false) if is_instance_valid(game.hud.modal) else null
	check(nav_map != null and nav_map._map_texture != null and not nav_map.map_data.is_empty(),"Navmap from coach renders live map texture without blank screen (DBG-F026)")
	var trim_node: Control = game.hud.modal.find_child("WorkshopTrim",true,false) if is_instance_valid(game.hud.modal) else null
	check(trim_node != null and trim_node.header_extent() >= 76.0,"150% workshop header divider tracks actual container height (IMP-F013)")
	await _capture("menu-workshop-map-150")
	await _click("Navinventory")
	await _capture("menu-workshop-inventory-150")
	root.size = Vector2i(800,600)
	await _settle(8)
	check(not game.hud.sidebar_mode(), "real 800x600 window enters narrow layout without content_scale_size override")
	for kind in ["inventory","skills","map","settings","pause"]:
		await _click("Nav"+kind)
		_check_layout("800x600 150% "+kind)
	await _click("Navinventory")
	for step in 22:
		await _press(KEY_TAB)
		var focus := root.gui_get_focus_owner()
		check(focus!=null and focus.is_visible_in_tree(),"keyboard focus remains on an available control")
	await _capture("menu-workshop-small-150")
	await _finish_test()
