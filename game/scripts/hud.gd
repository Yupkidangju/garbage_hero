extends CanvasLayer

signal command(action: String, args: Dictionary)
signal panel_changed(opened: bool)
signal panel_switched(kind: String)
signal celebrated(kind: String)

const S = preload("res://scripts/hud_style.gd")
const Art = preload("res://scripts/hud_art.gd")
const AreaMap = preload("res://scripts/area_map.gd")
const Minimap = preload("res://scripts/minimap.gd")
const TravelStamp = preload("res://scripts/hud_travel_stamp.gd")
const Preferences = preload("res://scripts/hud_settings.gd")
const GrowthMenu = preload("res://scripts/hud_growth.gd")
const Equipment = preload("res://scripts/equipment.gd")
const Loot = preload("res://data/loot_rules.gd")
const InventoryMenu = preload("res://scripts/hud_inventory.gd")
const PotionMenu = preload("res://scripts/hud_potion.gd")
const Preview = preload("res://scripts/hud_hero_preview.gd")
const Workshop = preload("res://scripts/hud_workshop.gd")
const Shell = preload("res://scripts/hud_shell.gd")
const Catalog = preload("res://scripts/hud_catalog.gd")
const Monsters = preload("res://data/monsters.gd")
const Difficulty = preload("res://data/difficulty_rules.gd")
const InnRules = preload("res://data/inn_rules.gd")
const ITEM_FILTERS = ["all","sword","bow","mace","staff","spear","armor","shield","boots","helmet","ring","necklace"]

var info: Dictionary = {}
var prefs := Preferences.new()
var art: Control
var minimap: Control
var screen: Control
var shade: ColorRect
var modal: PanelContainer
var quick: HBoxContainer
var active := ""
var transitioning := false
var section := ""
var selected := -1
var selected_skill := "hook"
var materials: Array = []
var route := 0
var difficulty := 0
var quest := 0
var binding_target := ""
var return_to := ""
var notice_clock := 0.0
var notice_frame := -1
var wallet_state := -1
var feedback: Label
var body: VBoxContainer
var foot: VBoxContainer
var menu_scroll: ScrollContainer
var title_font: FontVariation
var body_font: FontVariation
var focus_after := ""
var last_size := Vector2.ZERO
var render_scheduled := false
var inventory_filter := "all"
var selected_slot := "weapon"
var error_modal_active := false
var _preview_cache: Dictionary = {}
var _search_refresh: Callable = Callable()
var _search_refresh_scheduled := false
var last_level := -1
var merge_signature := 0
var celebration: PanelContainer
var celebration_clock := 0.0
var service_context := ""
var service_allowed: Callable
var appraisal_result_id := -1
const FIELD_PANELS := ["coach","elder","shop","traveler","chest","healer","field_merchant","waypoint","inn"]
var query := ""
var detail_expanded := false
var view_states: Dictionary = {}
var history: Array[String] = []
var pending_scroll := Vector2i.ZERO
var focus_hint: Label
var map_filters := {"waypoints": true, "caches": true, "landmarks": true, "services": true}
var _minimap_world = null
var _minimap_player = null
var _minimap_director = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 10
	screen = Control.new()
	screen.name = "Interface"
	add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_font = S.font_weight(screen.get_theme_default_font(),700)
	body_font = S.font_weight(screen.get_theme_default_font(),460)
	art = Art.new()
	screen.add_child(art)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	minimap = Minimap.new()
	screen.add_child(minimap)
	quick = _row(screen,5)
	quick.name = "Shortcuts"
	shade = ColorRect.new()
	shade.name = "MenuBackdrop"
	shade.color = Color("#091117b8")
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	screen.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.hide()
	get_viewport().size_changed.connect(_layout)
	prefs.start()
	_apply_settings()
	command.emit.call_deferred("settings", prefs.prefs.duplicate())
	_layout.call_deferred()

func _exit_tree() -> void:
	_minimap_world = null
	_minimap_player = null
	_minimap_director = null
	_free_previews()

func _wallet_stamp() -> int:
	var state := [info.get("coins"),info.get("bag"),info.get("chest"),info.get("equipment"),info.get("progression"),info.get("auto"),info.get("quests"),info.get("offers"),info.get("traveler"),info.get("cleared"),info.get("unlocked"),info.get("last_merge"),info.get("potion"),info.get("consumables"),info.get("difficulty_selected"),info.get("inn_buff")]
	if active == "inventory" and section == "potion":
		state.append(info.get("potion_cooldown", 0.0))
		state.append(info.get("hp", 0))
		state.append(info.get("max_hp", 100))
		state.append(info.get("mp", 0))
		state.append(info.get("max_mp", 30))
		state.append(info.get("active_statuses", []))
		state.append(info.get("in_combat", false))
	elif active == "inn":
		state.append(info.get("hp", 0))
		state.append(info.get("max_hp", 100))
		state.append(info.get("mp", 0))
		state.append(info.get("max_mp", 30))
	return hash(state)

func _stash_previews() -> void:
	if not is_instance_valid(modal): return
	for pair in [["hero","CharacterPreview"],["skill","SkillPreview"]]:
		var node := modal.find_child(pair[1],true,false)
		if is_instance_valid(node) and node.get_parent() != null:
			node.get_parent().remove_child(node)
			if _preview_cache.has(pair[0]) and is_instance_valid(_preview_cache[pair[0]]) and _preview_cache[pair[0]] != node:
				_preview_cache[pair[0]].queue_free()
			_preview_cache[pair[0]] = node

func _free_previews() -> void:
	for key in _preview_cache:
		var node = _preview_cache[key]
		if is_instance_valid(node):
			node.queue_free()
	_preview_cache.clear()

func take_preview(key: String, build_data: Dictionary, skill_id := ""):
	if _preview_cache.has(key) and is_instance_valid(_preview_cache[key]):
		var cached = _preview_cache[key]
		_preview_cache.erase(key)
		cached.update_build(build_data, skill_id)
		return cached
	var preview = Preview.new()
	preview.skill = skill_id
	preview.build = build_data
	return preview

func _clear_children(parent: Control) -> void:
	if not is_instance_valid(parent): return
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()

func _register_search_refresh(cb: Callable) -> void:
	_search_refresh = cb

func _schedule_search_refresh() -> void:
	if not _search_refresh.is_valid():
		focus_after = "CatalogSearch"
		_schedule()
		return
	if not _search_refresh_scheduled:
		_search_refresh_scheduled = true
		_run_search_refresh.call_deferred()

func _run_search_refresh() -> void:
	_search_refresh_scheduled = false
	if not panel_open() or not is_instance_valid(modal): return
	if _search_refresh.is_valid():
		_search_refresh.call()
		_link_focus()

func _has_open_popup() -> bool:
	if not is_instance_valid(modal): return false
	for node in modal.find_children("*","OptionButton",true,false):
		var popup := (node as OptionButton).get_popup()
		if is_instance_valid(popup) and popup.visible:
			return true
	return false

func panel_open() -> bool:
	return not active.is_empty()

func refresh(data: Dictionary) -> void:
	var had_region := info.has("region")
	var previous_region := int(info.get("region",-1))
	var previous_interior := str(info.get("interior_id",""))
	var previous_buff := str(info.get("inn_buff",{}).get("id",""))
	var previous_hero_h: float = art.hero_height() if art != null else 0.0
	var previous_has_boss := not (info.get("boss", {}) as Dictionary).is_empty()
	var level := int(data.get("progression",{}).get("level",1))
	var merged: Dictionary = data.get("last_merge",{})
	var signature := hash(merged)
	info = data
	if art != null:
		art.info = info
	if last_level>=0 and level>last_level: _celebrate("level_up",{"levels":level-last_level,"level":level})
	if last_level>=0 and signature!=merge_signature and merged.has("item"): _celebrate("fusion",merged.item)
	last_level = level
	merge_signature = signature
	if art == null: return
	art.queue_redraw()
	var next_region := int(info.get("region",-1))
	var next_interior := str(info.get("interior_id",""))
	var next_buff := str(info.get("inn_buff",{}).get("id",""))
	var next_hero_h: float = art.hero_height()
	var next_has_boss := not (info.get("boss", {}) as Dictionary).is_empty()
	var region_changed := (not had_region) or (previous_region != next_region) or (previous_interior != next_interior) or (previous_buff != next_buff) or not is_equal_approx(previous_hero_h, next_hero_h)
	if panel_open():
		if previous_region != next_region or previous_interior != next_interior:
			close_panel()
			_layout()
			return
		var stamp := _wallet_stamp()
		if is_instance_valid(modal) and stamp != wallet_state:
			wallet_state = stamp
			_schedule()
	else:
		if region_changed:
			_layout()
		if previous_has_boss != next_has_boss and is_instance_valid(celebration):
			_position_celebration()

func open_panel(kind: String, remember_parent := true) -> void:
	if transitioning: return
	if kind not in ["inventory","skills","map","pause","settings"] and kind not in FIELD_PANELS: return
	if not panel_open() and int(info.get("hp", 1)) <= 0: return
	var was_open := panel_open()
	_remember_view()
	if not was_open:
		history.clear()
		service_context = str(info.get("service",""))
		if service_context not in FIELD_PANELS: service_context = ""
		if service_context in ["field_merchant","healer","waypoint"] and service_allowed.is_valid() and not service_allowed.call(service_context):
			service_context = ""
	elif remember_parent and kind!=active and (kind=="settings" or active=="pause" or (kind=="skills" and active=="inventory")):
		history.append(active)
		if history.size()>8: history.pop_front()
	if kind in FIELD_PANELS: service_context = kind
	appraisal_result_id = -1
	return_to = history.back() if not history.is_empty() else ""
	active = kind
	var state: Dictionary = view_states.get(kind,{})
	section = str(state.get("section","take" if kind=="chest" and info.get("bag",[]).is_empty() and not info.get("chest",[]).is_empty() else ""))
	selected = int(state.get("selected",-1))
	selected_skill = str(state.get("selected_skill",selected_skill))
	inventory_filter = str(state.get("inventory_filter","all"))
	selected_slot = str(state.get("selected_slot","weapon"))
	query = str(state.get("query",""))
	detail_expanded = bool(state.get("detail_expanded",false))
	materials = state.get("materials",[]).duplicate()
	binding_target = ""
	focus_after = str(state.get("focus",""))
	pending_scroll = Vector2i(int(state.get("scroll",0)),int(state.get("list_scroll",0)))
	difficulty = int(info.get("difficulty_selected", 0))
	route = clampi(int(state.get("route",info.get("region",0))),0,5)
	quest = int(state.get("quest",0))
	if kind == "map" and state.has("filters") and state.filters is Dictionary:
		for fkey: String in ["waypoints","caches","landmarks","services"]:
			if state.filters.has(fkey):
				map_filters[fkey] = bool(state.filters[fkey])
	if kind=="elder" and state.is_empty():
		var quests: Array = info.get("quests",[])
		for entry in quests:
			if not entry.get("claimed",false):
				quest = int(entry.get("id",0))
				break
	art.message = ""
	notice_clock = 0
	art.hide()
	if is_instance_valid(minimap): minimap.hide()
	if is_instance_valid(celebration): celebration.hide()
	quick.hide()
	shade.show()
	if not was_open: panel_changed.emit(true)
	else:
		_drop_modal()
		panel_switched.emit(active)
	wallet_state = _wallet_stamp()
	_render()

func _remember_view() -> void:
	if not panel_open(): return
	var focused := get_viewport().gui_get_focus_owner()
	var list := modal.find_child("GearList",true,false) as ScrollContainer if is_instance_valid(modal) else null
	view_states[active] = {"section":section,"selected":selected,"selected_skill":selected_skill,"inventory_filter":inventory_filter,"selected_slot":selected_slot,"query":query,"materials":materials.duplicate(),"route":route,"difficulty":difficulty,"quest":quest,"scroll":menu_scroll.scroll_vertical if is_instance_valid(menu_scroll) else 0,"list_scroll":list.scroll_vertical if list else 0,"focus":str(focused.name) if is_instance_valid(focused) and is_instance_valid(modal) and modal.is_ancestor_of(focused) else "","filters":map_filters.duplicate()}
	view_states[active].detail_expanded = detail_expanded

func navigate(kind: String) -> void:
	if kind==active: return
	if kind in FIELD_PANELS and kind!=service_context: return
	if active=="settings" and not history.is_empty() and history.back()!="pause": history.pop_back()
	var ancestor := history.find(kind)
	if ancestor>=0: history.resize(ancestor)
	open_panel(kind,kind=="settings")

func close_panel() -> void:
	if not panel_open(): return
	_remember_view()
	active = ""
	binding_target = ""
	return_to = ""
	history.clear()
	service_context = ""
	_drop_modal()
	_free_previews()
	quick.show()
	art.show()
	if is_instance_valid(minimap):
		var show_mini: bool = bool(prefs.prefs.get("show_minimap",true))
		minimap.visible = show_mini
		if show_mini and is_instance_valid(_minimap_world) and is_instance_valid(_minimap_player):
			minimap.update_state(_minimap_world, _minimap_player, _minimap_director)
	art.queue_redraw()
	shade.hide()
	_layout()
	if is_instance_valid(celebration) and celebration_clock > 0.0:
		celebration.show()
		_position_celebration()
	panel_changed.emit(false)

func toast(message: String) -> void:
	if art == null: return
	var frame := Engine.get_process_frames()
	var lines := PackedStringArray()
	if notice_frame == frame and not message.is_empty() and not str(art.message).is_empty():
		lines = str(art.message).split("\n",false)
	if message != "" and not lines.has(message): lines.append(message)
	while lines.size()>3: lines.remove_at(0)
	art.message = "\n".join(lines)
	notice_frame = frame
	notice_clock = 4.3 if lines.size()<=1 else 6.0
	art.queue_redraw()
	if is_instance_valid(feedback):
		feedback.text = art.message
		feedback.visible = not lines.is_empty()

func _process(dt: float) -> void:
	if is_instance_valid(celebration):
		celebration_clock -= dt
		celebration.modulate.a = clampf(celebration_clock/0.35,0,1)
		if celebration_clock<=0:
			celebration.queue_free()
			celebration = null
	if notice_clock <= 0: return
	notice_clock -= dt
	if notice_clock <= 0:
		art.message = ""
		art.queue_redraw()
		if is_instance_valid(feedback): feedback.hide()

func _input(event: InputEvent) -> void:
	if error_modal_active or not panel_open(): return
	if binding_target != "":
		if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
			binding_target = ""
			toast("")
			_render()
		else:
			var result := prefs.remap(binding_target,event)
			if result=="ok":
				focus_after = "Bind"+binding_target
				binding_target = ""
				toast("")
				_save_settings()
				_render()
			elif not result.is_empty():
				toast(S.t(result))
		get_viewport().set_input_as_handled()
		return
	if get_viewport().gui_get_focus_owner() is LineEdit and not event.is_action_pressed("ui_cancel"): return
	for kind in ["inventory","skills","map"]:
		if active!=kind and InputMap.has_action(kind) and event.is_action_pressed(kind):
			navigate(kind)
			get_viewport().set_input_as_handled()
			return
	var shortcut_closed := active in ["map","inventory","skills"] and InputMap.has_action(active) and event.is_action_pressed(active)
	var close_key := event.is_action_pressed("ui_cancel") or shortcut_closed
	if close_key:
		if event.is_action_pressed("ui_cancel") and _has_open_popup():
			return
		get_viewport().set_input_as_handled()
		_back()

func _back() -> void:
	if binding_target != "":
		binding_target = ""
		_render()
	elif not history.is_empty():
		var target: String = history.pop_back()
		open_panel(target,false)
	else:
		close_panel()

func _apply_settings() -> void:
	art.text_scale = prefs.prefs.text_scale
	art.rebuild_keys()
	if is_instance_valid(minimap):
		minimap.text_scale = prefs.prefs.text_scale
		minimap.visible = not panel_open() and bool(prefs.prefs.get("show_minimap",true))
		minimap.queue_redraw()
	_rebuild_quick()
	_layout()

func toggle_minimap() -> void:
	prefs.prefs["show_minimap"] = not bool(prefs.prefs.get("show_minimap",true))
	_save_settings()
	if is_instance_valid(minimap) and minimap.visible and is_instance_valid(_minimap_world) and is_instance_valid(_minimap_player):
		minimap.update_state(_minimap_world, _minimap_player, _minimap_director)

func sync_minimap(world, player, director) -> void:
	_minimap_world = world
	_minimap_player = player
	_minimap_director = director
	if not is_instance_valid(minimap): return
	var should_show: bool = not panel_open() and bool(prefs.prefs.get("show_minimap",true))
	minimap.visible = should_show
	if not should_show:
		return
	minimap.update_state(world, player, director)

func _save_settings() -> void:
	var result := prefs.save()
	_apply_settings()
	command.emit("settings",prefs.prefs.duplicate())
	if result != OK: toast(S.t("key_settings_failed"))

func _layout() -> void:
	if not is_instance_valid(screen): return
	var win := get_window()
	if is_instance_valid(win) and win.size.x >= 640 and win.size.y >= 480:
		var target_scale := win.size if (win.size.x < 1280 or win.size.y < 720) else Vector2i(1280, 720)
		if win.content_scale_size != target_scale:
			win.content_scale_size = target_scale
	var frame := screen.size
	if frame.x < 1: frame = get_viewport().get_visible_rect().size
	if is_instance_valid(minimap):
		var hud_factor := clampf(frame.y / 720.0, 0.86, 1.35)
		var hud_view := frame / hud_factor
		var hud_margin := clampf(hud_view.x * 0.023, 16.0, 38.0)
		var loc_rect: Rect2 = art.location_rect(frame)
		var mini_sz := clampf(minf(frame.x * 0.145, frame.y * 0.215), 116.0, 176.0)
		var mini_top := loc_rect.end.y + 8.0 * hud_factor
		var mini_max_top := maxf(8.0, frame.y - mini_sz - 120.0 * hud_factor)
		minimap.position = Vector2(frame.x - hud_margin * hud_factor - mini_sz, minf(mini_top, mini_max_top))
		minimap.size = Vector2(mini_sz, mini_sz)
		minimap.queue_redraw()
	if is_instance_valid(celebration):
		_position_celebration()
	if is_instance_valid(quick):
		var qs := quick.get_combined_minimum_size()
		var slots: Rect2 = art.skill_row_rect(frame)
		if frame.x - 20 - qs.x >= slots.end.x + 12:
			quick.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
			quick.offset_left = -20-qs.x
			quick.offset_right = -20
			quick.offset_bottom = -18
			quick.offset_top = quick.offset_bottom-qs.y
		else:
			var hud_factor := clampf(frame.y/720.0,0.86,1.35)
			var margin := clampf(frame.x*0.023,16* hud_factor,38* hud_factor)
			quick.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
			quick.position = Vector2(margin, margin+(art.hero_height()+8)*hud_factor)
			quick.size = qs
	if not is_instance_valid(modal): return
	var available := Vector2(maxf(180,frame.x-32),maxf(150,frame.y-32))
	var target := Vector2(minf(900 if active=="pause" else 1220,available.x),minf(820,available.y))
	modal.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	modal.offset_left = -target.x/2
	modal.offset_right = target.x/2
	modal.offset_top = -target.y/2
	modal.offset_bottom = target.y/2
	if last_size != frame:
		last_size = frame
		if panel_open(): _schedule()

func content_width() -> float:
	var frame: Vector2 = screen.size
	return minf(900 if active=="pause" else 1220,frame.x-32)-24-(86 if frame.x>=1050 and frame.y>=620 else 0)

func sidebar_mode() -> bool:
	return screen.size.x>=1050 and screen.size.y>=620

func _schedule() -> void:
	if not render_scheduled:
		render_scheduled = true
		_deferred_render.call_deferred()

func _deferred_render() -> void:
	render_scheduled = false
	if panel_open(): _render()

func _drop_modal() -> void:
	_stash_previews()
	_search_refresh = Callable()
	feedback = null
	focus_hint = null
	if is_instance_valid(modal):
		shade.remove_child(modal)
		modal.queue_free()
	modal = null
	menu_scroll = null

func _render() -> void:
	var opening := not is_instance_valid(modal)
	var focus_name := focus_after
	focus_after = ""
	var scroll_pos := pending_scroll.x
	var item_scroll := pending_scroll.y
	pending_scroll = Vector2i.ZERO
	var caret := -1
	if is_instance_valid(modal):
		var old_focus := get_viewport().gui_get_focus_owner()
		if focus_name.is_empty() and is_instance_valid(old_focus) and modal.is_ancestor_of(old_focus):
			focus_name = str(old_focus.name)
		if old_focus is LineEdit: caret = old_focus.caret_column
		if is_instance_valid(menu_scroll): scroll_pos = menu_scroll.scroll_vertical
		var old_list := modal.find_child("GearList",true,false) as ScrollContainer
		if old_list: item_scroll = old_list.scroll_vertical
	_drop_modal()
	modal = PanelContainer.new()
	modal.name = "Menu"
	modal.add_theme_stylebox_override("panel",S.box(S.INK,S.BRASS,2,6))
	shade.add_child(modal)
	var trim := Workshop.new()
	trim.name = "WorkshopTrim"
	trim.text_scale = float(prefs.prefs.text_scale)
	modal.add_child(trim)
	var frame: Dictionary = Shell.build(self)
	trim.header_node = frame.top
	trim.footer_node = frame.foot
	frame.top.resized.connect(trim.queue_redraw)
	frame.foot.resized.connect(trim.queue_redraw)
	frame.foot.item_rect_changed.connect(trim.queue_redraw)
	menu_scroll = frame.scroll
	body = frame.body
	foot = frame.foot
	focus_hint = frame.hint
	var x: Button = frame.close
	match active:
		"pause": _pause_menu()
		"map":
			var map_text: Translation = preload("res://data/map_ko.tres")
			var is_field := int(info.get("region",-1))>=0
			var chart := AreaMap.new()
			chart.map_data = info.get("area_map",{})
			chart.text_scale = prefs.prefs.text_scale
			chart.filters = map_filters.duplicate() if is_field else {"waypoints": true, "caches": true, "landmarks": true, "services": true}
			chart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var bar := HFlowContainer.new()
			bar.name = "MapToolbar"
			bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			bar.add_theme_constant_override("h_separation",6)
			bar.add_theme_constant_override("v_separation",4)
			body.add_child(bar)
			var zoom_out := _button(bar,"−",func(): chart.zoom_by(0.8),"MapZoomOut")
			zoom_out.custom_minimum_size.x = 44
			zoom_out.tooltip_text = map_text.get_message("map_zoom_out")
			zoom_out.accessibility_name = map_text.get_message("map_zoom_out_a11y")
			var zoom_reset := _button(bar,"100%",func(): chart.reset_view(),"MapZoomReset")
			zoom_reset.custom_minimum_size.x = 68
			zoom_reset.tooltip_text = map_text.get_message("map_zoom_reset")
			zoom_reset.accessibility_name = map_text.get_message("map_zoom_reset_a11y")
			var zoom_in := _button(bar,"+",func(): chart.zoom_by(1.25),"MapZoomIn")
			zoom_in.custom_minimum_size.x = 44
			zoom_in.tooltip_text = map_text.get_message("map_zoom_in")
			zoom_in.accessibility_name = map_text.get_message("map_zoom_in_a11y")
			chart.view_changed.connect(func():
				if is_instance_valid(zoom_reset):
					zoom_reset.text = "%d%%" % roundi(chart.zoom * 100.0))
			if is_field:
				for cat: String in ["waypoints","caches","landmarks","services"]:
					var label_txt := map_text.get_message("map_filter_" + cat)
					var initial_on := chart.get_filter(cat)
					var fb := _button(bar,label_txt,Callable(),"Filter" + cat,initial_on)
					if not initial_on:
						fb.add_theme_color_override("font_color",S.MUTED)
					fb.tooltip_text = map_text.get_message("map_filter_toggle") % label_txt
					fb.accessibility_name = map_text.get_message("map_filter_a11y") % label_txt
					fb.pressed.connect(func():
						var nxt := not chart.get_filter(cat)
						map_filters[cat] = nxt
						chart.set_filter(cat,nxt)
						fb.add_theme_stylebox_override("normal",S.box(S.RAISED if nxt else S.PANEL,S.GOLD if nxt else S.LINE))
						fb.add_theme_color_override("font_color",S.GOLD if nxt else S.MUTED))
				var fog_pct := roundi(float(chart.map_data.get("fog_progress",0.0)) * 100.0)
				var fog_lbl := _label(bar,map_text.get_message("map_fog_progress") % fog_pct,14,S.MINT,true)
				fog_lbl.name = "MapFogLabel"
			chart.waypoint_clicked.connect(func(wp_id: String): _act("map_waypoint_travel",{"id":wp_id}))
			body.add_child(chart)
			if is_field:
				var hint := _label(body,S.t("map_surface_hint") % S.binding("minimap"),14,S.MUTED,false,true)
				hint.name = "MapSurfaceHint"
				hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				hint.custom_minimum_size.x = 120.0
		"settings": _options()
		"skills": GrowthMenu.render(self)
		"inventory": _inventory()
		"coach": _coach()
		"elder": _elder()
		"shop", "traveler", "field_merchant": _shop()
		"healer": _healer()
		"chest": _chest()
		"waypoint": _waypoint()
		"inn": _inn()
	feedback = _label(foot,art.message,16,S.GOLD,false,true)
	feedback.visible = not art.message.is_empty()
	_layout()
	menu_scroll.set_deferred("scroll_vertical",scroll_pos)
	var gear_list := modal.find_child("GearList",true,false) as ScrollContainer
	if gear_list: gear_list.set_deferred("scroll_vertical",item_scroll)
	var first: Control = modal.find_child(focus_name,true,false) if not focus_name.is_empty() else null
	if first == null or first.focus_mode==Control.FOCUS_NONE or (first is BaseButton and first.disabled):
		if active=="pause": first = modal.find_child("Resume",true,false)
		elif active=="coach": first = modal.find_child("Route%d"%route,true,false)
		else: first = x
	_link_focus()
	if is_instance_valid(first): _focus_if_current.call_deferred(first,caret)
	if opening and not bool(prefs.prefs.reduced_flash):
		modal.modulate.a = 0.72
		create_tween().tween_property(modal,"modulate:a",1.0,0.12)

func _focus_if_current(node: Control, caret := -1) -> void:
	if is_instance_valid(node) and node.is_inside_tree() and node.is_visible_in_tree():
		node.grab_focus()
		if node is LineEdit and caret>=0: node.caret_column = caret

func _show_hint(node: Control) -> void:
	if not is_instance_valid(focus_hint) or not is_instance_valid(node): return
	var full := node.tooltip_text if not node.tooltip_text.is_empty() else (node.accessibility_name if not node.accessibility_name.is_empty() else S.t("menu_help"))
	focus_hint.text = full.replace("\n"," · ")
	focus_hint.tooltip_text = full

func _link_focus() -> void:
	var controls: Array[Control] = []
	for node in modal.find_children("*","Control",true,false):
		if node.get_viewport()!=get_viewport(): continue
		if node is BaseButton:
			if node.accessibility_name.is_empty(): node.accessibility_name = node.tooltip_text if not node.tooltip_text.is_empty() else node.text
			node.accessibility_description = node.tooltip_text
		if node.focus_mode==Control.FOCUS_ALL and node.is_visible_in_tree() and not (node is BaseButton and node.disabled): controls.append(node)
	for index in controls.size():
		var node := controls[index]
		node.focus_next = node.get_path_to(controls[(index+1)%controls.size()])
		node.focus_previous = node.get_path_to(controls[posmod(index-1,controls.size())])

func _row(parent: Control, gap: int = 8) -> HBoxContainer:
	var node := HBoxContainer.new()
	node.add_theme_constant_override("separation",gap)
	parent.add_child(node)
	return node

func _col(parent: Control, gap: int = 8) -> VBoxContainer:
	var node := VBoxContainer.new()
	node.add_theme_constant_override("separation",gap)
	parent.add_child(node)
	return node

func _line(parent: Control) -> void:
	var line := ColorRect.new()
	line.color = S.LINE
	line.custom_minimum_size.y = 1
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(line)

func _image(parent: Control, path: String, minimum: Vector2) -> TextureRect:
	var picture := TextureRect.new()
	picture.texture = S.texture(path)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = minimum
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(picture)
	return picture

func _portrait(parent: Control, id: String, title: String, caption: String) -> void:
	var banner := PanelContainer.new()
	banner.add_theme_stylebox_override("panel",S.box(S.DEEP,S.BRASS.darkened(0.3),1,6))
	parent.add_child(banner)
	var row := _row(banner,16)
	_image(row,"res://assets/ui/portraits/%s.png"%id,Vector2(104,104)).name = "Portrait"+id
	var copy := _col(row,2)
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_label(copy,title,21,S.GOLD,true,true)
	_label(copy,caption,14,S.MUTED,false,true)

func _pause_menu() -> void:
	_portrait(body,"hero",S.t("hero"),S.t("pause_caption"))
	Shell.stats(self,body,info.get("stats",{}))
	var grid := GridContainer.new()
	grid.columns = 2 if content_width()>=650 else 1
	grid.add_theme_constant_override("h_separation",10)
	grid.add_theme_constant_override("v_separation",10)
	body.add_child(grid)
	for entry in [["Resume","resume","play"],["OpenInventory","open_bag","inventory"],["OpenSkills","skills","skills"],["OpenMap","map","map"],["OpenSettings","open_settings","settings"],["Title","to_title","back"],["Quit","exit","quit"]]:
		var callback: Callable = open_panel.bind(str(entry[2]))
		match entry[0]:
			"Resume": callback = close_panel
			"Title": callback = _act.bind("title", {})
			"Quit": callback = _act.bind("quit", {})
		var button := _button(grid,S.t(entry[1]),callback,entry[0],entry[0]=="Resume")
		button.icon = S.glyph(entry[2])
		button.add_theme_constant_override("icon_max_width",46)
		button.custom_minimum_size.y = 86
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _preview_build() -> Dictionary:
	var result := info.duplicate(true)
	result.reduced_flash = bool(prefs.prefs.reduced_flash)
	return result

func _celebrate(kind: String, item: Dictionary) -> void:
	if not is_instance_valid(screen): return
	if is_instance_valid(celebration): celebration.queue_free()
	celebration = PanelContainer.new()
	celebration.name = "SuccessIllustration"
	celebration.mouse_filter = Control.MOUSE_FILTER_IGNORE
	celebration.z_index = 40
	celebration.add_theme_stylebox_override("panel",S.box(S.DEEP,S.GOLD if kind=="level_up" else S.MINT,2,5))
	screen.add_child(celebration)
	var row := _row(celebration,12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var picture := _image(row,"res://assets/ui/portraits/hero.png" if kind=="level_up" else "",Vector2(70,70))
	if kind=="fusion": picture.texture = S.item_art(item)
	var ts := float(prefs.prefs.text_scale)
	var copy := _col(row,2)
	copy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_label(copy,(S.t("level")%int(item.get("level",1))+" · "+S.t("level_success")) if kind=="level_up" else S.t("fusion_success"),22,S.GOLD if kind=="level_up" else S.MINT,true,true)
	var levels := int(item.get("levels",1))
	_label(copy,S.t("level_success_detail")%[3*levels,levels] if kind=="level_up" else _weapon_name(item),16,S.PAPER,false,true)
	_position_celebration()
	celebration_clock = 2.6 if not bool(prefs.prefs.reduced_flash) else 1.8
	celebrated.emit(kind)

func poi_avoid_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	if not is_instance_valid(screen):
		return rects
	var frame := screen.size
	if frame.x < 1.0:
		frame = get_viewport().get_visible_rect().size
	if art != null:
		rects.append(art.hero_rect(frame))
		rects.append(art.location_rect(frame))
		var br: Rect2 = art.boss_rect(frame)
		if br.size.x > 0.0 and br.size.y > 0.0:
			rects.append(br)
	if is_instance_valid(quick) and quick.visible:
		rects.append(quick.get_global_rect())
	if is_instance_valid(minimap) and minimap.visible:
		rects.append(Rect2(minimap.position, minimap.size))
	return rects

func _position_celebration() -> void:
	if not is_instance_valid(celebration) or not is_instance_valid(screen):
		return
	var ts := float(prefs.prefs.text_scale)
	var frame := screen.size
	if frame.x < 1.0:
		frame = get_viewport().get_visible_rect().size
	var banner_h := maxf(88.0, 74.0 * ts + 22.0)
	if panel_open():
		var hw_modal := minf(maxf(205.0, 200.0 * ts), maxf(160.0, frame.x * 0.42))
		celebration.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
		celebration.offset_left = -hw_modal
		celebration.offset_right = hw_modal
		celebration.offset_bottom = -20.0
		celebration.offset_top = -(banner_h + 20.0)
		return
	var hr: Rect2 = art.hero_rect(frame) if art != null else Rect2()
	var lr: Rect2 = art.location_rect(frame) if art != null else Rect2()
	var br: Rect2 = art.boss_rect(frame) if art != null else Rect2()
	var qr := quick.get_global_rect() if is_instance_valid(quick) and quick.visible else Rect2()
	var mr := Rect2(minimap.position, minimap.size) if is_instance_valid(minimap) and minimap.visible else Rect2()
	var slots_top: float = art.skill_row_rect(frame).position.y if art != null else frame.y - 96.0
	var desired_hw := minf(maxf(205.0, 200.0 * ts), maxf(140.0, frame.x * 0.42))
	var top_y := (br.end.y + 8.0) if br.size.y > 0.0 and br.position.y < 18.0 + banner_h else 18.0
	var gap_left := hr.end.x + 8.0
	var gap_right := lr.position.x - 8.0
	if mr.size.x > 0.0 and mr.position.y < top_y + banner_h and mr.end.y > top_y:
		gap_right = minf(gap_right, mr.position.x - 8.0)
	var gap_w := gap_right - gap_left
	if gap_w >= 270.0 and top_y + banner_h <= slots_top - 10.0:
		var hw := minf(desired_hw, gap_w * 0.5)
		var cx := clampf(frame.x * 0.5, gap_left + hw, gap_right - hw)
		var eff_h := maxf(banner_h, celebration.get_combined_minimum_size().y)
		var cand := Rect2(cx - hw, top_y, hw * 2.0, eff_h)
		if (br.size.y <= 0.0 or not cand.intersects(br)) and not cand.intersects(hr) and not cand.intersects(lr) and (mr.size.y <= 0.0 or not cand.intersects(mr)) and cand.end.y <= slots_top - 10.0:
			celebration.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
			celebration.offset_left = cand.position.x
			celebration.offset_right = cand.end.x
			celebration.offset_top = cand.position.y
			celebration.offset_bottom = cand.position.y + banner_h
			return
	# 상단 카드 사이가 좁은 저해상도/고배율에서는 하단 영웅 카드·단축 버튼·위치 패널·보스 바 아래로 배치한다.
	var lower_y := maxf(hr.end.y, lr.end.y) + 8.0
	if br.size.y > 0.0:
		lower_y = maxf(lower_y, br.end.y + 8.0)
	if qr.size.y > 0.0 and qr.position.y < frame.y * 0.5:
		lower_y = maxf(lower_y, qr.end.y + 8.0)
	var max_right := frame.x - 16.0
	if mr.size.x > 0.0 and mr.position.y < lower_y + banner_h and mr.end.y > lower_y:
		max_right = minf(max_right, mr.position.x - 10.0)
	var usable_w := maxf(160.0, max_right - 16.0)
	var hw2 := minf(desired_hw, usable_w * 0.5)
	var cx2 := clampf(frame.x * 0.5, 16.0 + hw2, max_right - hw2)
	var min_lower := (br.end.y + 4.0) if br.size.y > 0.0 and br.position.y < lower_y + banner_h else 16.0
	lower_y = minf(lower_y, maxf(min_lower, slots_top - banner_h - 10.0))
	if br.size.y > 0.0 and Rect2(cx2 - hw2, lower_y, hw2 * 2.0, banner_h).intersects(br):
		lower_y = br.end.y + 6.0
	celebration.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	celebration.offset_left = cx2 - hw2
	celebration.offset_right = cx2 + hw2
	celebration.offset_top = lower_y
	celebration.offset_bottom = lower_y + banner_h

func _item_filter(parent: Control, items: Array) -> void:
	var row := _row(parent,8)
	var previous := _button(row,"‹",_cycle_filter.bind(-1),"FilterPrevious")
	previous.tooltip_text = S.t("filter_previous")
	previous.accessibility_name = previous.tooltip_text
	previous.text = ""
	previous.custom_minimum_size.x = 44
	var filter := OptionButton.new()
	filter.name = "ItemFilter"
	filter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	filter.add_theme_font_size_override("font_size",roundi(16*float(prefs.prefs.text_scale)))
	filter.add_theme_stylebox_override("normal",S.box(S.PANEL,S.LINE))
	filter.add_theme_stylebox_override("focus",S.box(S.PANEL,S.MINT,2))
	filter.custom_minimum_size = Vector2(120, 44)
	filter.fit_to_longest_item = false
	filter.clip_text = true
	filter.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	filter.expand_icon = true
	filter.add_theme_constant_override("icon_max_width",24)
	var popup := filter.get_popup()
	popup.add_theme_font_override("font",body_font)
	popup.add_theme_font_size_override("font_size",roundi(16*float(prefs.prefs.text_scale)))
	popup.add_theme_color_override("font_color",S.PAPER)
	popup.add_theme_color_override("font_hover_color",S.GOLD)
	popup.add_theme_stylebox_override("panel",S.box(S.DEEP,S.BRASS,1,4))
	var ids := ITEM_FILTERS
	for id in ids:
		var count := items.size() if id=="all" else items.filter(func(item): return _item_category(item)==id).size()
		var caption := S.t("filter_all") if id=="all" else Loot.caption(("TYPE_" if id in ["sword","bow","mace","staff","spear"] else "SLOT_")+str(id).to_upper())
		filter.add_icon_item(S.glyph(str(id)),"%s  ·  %d"%[caption,count])
		popup.set_item_icon_max_width(filter.item_count - 1, 24)
		filter.set_item_metadata(filter.item_count-1,id)
	filter.select(maxi(0,ids.find(inventory_filter)))
	filter.item_selected.connect(func(index):
		inventory_filter = str(filter.get_item_metadata(index))
		selected = -1
		_render()
	)
	row.add_child(filter)
	var next := _button(row,"›",_cycle_filter.bind(1),"FilterNext")
	next.tooltip_text = S.t("filter_next")
	next.accessibility_name = next.tooltip_text
	next.text = ""
	next.custom_minimum_size.x = 44
	next.icon = S.glyph("forward")
	filter.accessibility_name = S.t("filter")
	filter.tooltip_text = S.t("filter")
	filter.focus_entered.connect(_show_hint.bind(filter))
	_search(parent)

func _search(parent: Control) -> void:
	var edit := LineEdit.new()
	edit.name = "CatalogSearch"
	edit.text = query
	edit.placeholder_text = S.t("search_items")
	edit.clear_button_enabled = true
	edit.right_icon = S.glyph("search_field")
	edit.custom_minimum_size.y = 44
	edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	edit.accessibility_name = S.t("search_items")
	edit.tooltip_text = S.t("search_hint")
	edit.add_theme_font_size_override("font_size",roundi(15*float(prefs.prefs.text_scale)))
	edit.add_theme_stylebox_override("normal",S.box(S.DEEP,S.LINE))
	edit.add_theme_stylebox_override("focus",S.box(S.DEEP,S.MINT,2))
	edit.add_theme_color_override("font_color",S.PAPER)
	edit.add_theme_color_override("font_placeholder_color",S.MUTED)
	edit.focus_entered.connect(_show_hint.bind(edit))
	edit.text_changed.connect(func(value: String):
		query = value
		_schedule_search_refresh()
	)
	parent.add_child(edit)

func _cycle_filter(step: int) -> void:
	var index := maxi(0,ITEM_FILTERS.find(inventory_filter))
	inventory_filter = ITEM_FILTERS[posmod(index+step,ITEM_FILTERS.size())]
	selected = -1
	_render()

func _item_category(item: Dictionary) -> String:
	return str(item.get("weapon_type",Loot.kind(int(item.get("design",0))))) if item.get("slot","weapon")=="weapon" else str(item.get("slot","armor"))

func _filtered_items(items: Array) -> Array:
	var filtered := items if inventory_filter=="all" else items.filter(func(item): return _item_category(item)==inventory_filter)
	var term := query.strip_edges().to_lower()
	if term.is_empty(): return filtered
	return filtered.filter(func(item): return (str(item.get("name",""))+" "+str(item.get("type_name",""))+" "+str(item.get("slot_name",""))+" "+str(item.get("role",""))).to_lower().contains(term))

func _meter(parent: Control, current: float, maximum: float, tone: Color) -> void:
	var bar := ProgressBar.new()
	bar.max_value = maxf(1,maximum)
	bar.value = current
	bar.show_percentage = false
	bar.custom_minimum_size.y = 6
	var track := StyleBoxFlat.new()
	track.bg_color = S.RAISED
	var fill := StyleBoxFlat.new()
	fill.bg_color = tone
	bar.add_theme_stylebox_override("background",track)
	bar.add_theme_stylebox_override("fill",fill)
	parent.add_child(bar)

func _scroll_list(parent: Control, height: int) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = "GearList"
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_RESERVE
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size.y = height
	parent.add_child(scroll)
	var rows := _col(scroll,5)
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return rows

func _label(parent: Control, value: String, points: int = 17, tint: Color = S.PAPER, strong := false, wrap := false) -> Label:
	var node := Label.new()
	node.text = value
	node.accessibility_name = value
	node.add_theme_color_override("font_color",tint)
	node.add_theme_font_size_override("font_size",roundi(points*float(prefs.prefs.text_scale)))
	node.add_theme_font_override("font",title_font if strong else body_font)
	if wrap: node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(node)
	return node

func _button(parent: Control, value: String, callback: Callable, node_name: String, highlight := false, disabled := false) -> Button:
	var node := Button.new()
	node.name = node_name
	node.text = value
	node.disabled = disabled
	node.add_theme_font_override("font",body_font)
	node.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	node.add_theme_font_size_override("font_size",roundi(16*float(prefs.prefs.text_scale)))
	node.add_theme_stylebox_override("normal",S.box(S.RAISED if highlight else S.PANEL,S.GOLD if highlight else S.LINE))
	node.add_theme_stylebox_override("hover",S.box(Color("#34504d"),S.MINT))
	node.add_theme_stylebox_override("pressed",S.box(S.INK,S.GOLD))
	node.add_theme_stylebox_override("disabled",S.box(S.INK,S.LINE))
	var ring := S.box(Color.TRANSPARENT,S.MINT,2)
	ring.draw_center = false
	node.add_theme_stylebox_override("focus",ring)
	node.add_theme_color_override("font_color",S.GOLD if highlight else S.PAPER)
	node.add_theme_color_override("font_disabled_color",S.MUTED.darkened(0.16))
	node.add_theme_color_override("font_hover_color",S.PAPER)
	node.custom_minimum_size.y = maxf(44,31*float(prefs.prefs.text_scale))
	node.expand_icon = true
	node.add_theme_constant_override("icon_max_width",24)
	var glyph := S.control_glyph(node_name)
	if not glyph.is_empty():
		node.icon = S.glyph(glyph)
		node.add_theme_constant_override("h_separation",8)
	node.focus_entered.connect(_show_hint.bind(node))
	node.mouse_entered.connect(_show_hint.bind(node))
	if callback.is_valid(): node.pressed.connect(callback)
	parent.add_child(node)
	return node

func _rebuild_quick() -> void:
	for old in quick.get_children():
		quick.remove_child(old)
		old.queue_free()
	for id in ["inventory","skills","map","pause"]:
		var shortcut := "Esc" if id=="pause" else S.binding(id)
		var b := _button(quick,shortcut,open_panel.bind(id),"Quick"+id)
		b.icon = S.glyph(id)
		b.tooltip_text = S.t(id)+" · "+shortcut
		b.accessibility_name = b.tooltip_text
		b.focus_mode = Control.FOCUS_NONE

func _act(action: String, args: Dictionary) -> void:
	command.emit(action,args)

func _section_change(value: String) -> void:
	section = value
	selected = -1
	wallet_state = _wallet_stamp()
	if menu_scroll: menu_scroll.scroll_vertical = 0
	_render()

func _tabs(labels: Array, ids: Array, current: String) -> void:
	var tabs := _row(body)
	for i in range(ids.size()):
		var tab := _button(tabs,labels[i],_section_change.bind(ids[i]),"Tab"+str(ids[i]),current==ids[i])
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL

func _balance() -> void:
	if is_instance_valid(modal) and modal.find_child("MenuWallet",true,false): return
	var wallet := _row(body)
	var space := _label(wallet,S.t("capacity") % [info.get("bag",[]).size(),info.get("chest",[]).size()],16,S.MUTED)
	space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_label(wallet,S.t("gold_fmt") % int(info.get("coins",0)),19,S.GOLD,true)

func _columns() -> Array:
	if content_width()<650 or (float(prefs.prefs.text_scale)>=1.5 and content_width()<850):
		return [body,body]
	var sides := _row(body,20)
	var first := _col(sides)
	var second := _col(sides)
	first.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	second.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return [first,second]

func _weapon_name(item: Dictionary) -> String:
	return "%s  %s" % [S.t("grade%d"%int(item.get("grade",0))),str(item.get("name",""))]

func _stats(item: Dictionary) -> String:
	return str(item.get("stat_text",S.t("gear_stats")%[int(item.get("atk",0)),int(item.get("crit",0))]))

func _selected_in(items: Array) -> Dictionary:
	for item in items:
		if int(item.id)==selected: return item
	return {}

func _choose(id: int) -> void:
	selected = id
	_render()

func _item_rows(parent: Control, items: Array, prefix: String, empty: String) -> Dictionary:
	_item_filter(parent,items)
	return Catalog.render(self,parent,_filtered_items(items),prefix,"filter_empty" if not items.is_empty() else empty)

func _details(parent: Control, item: Dictionary) -> void:
	var grade := clampi(int(item.get("grade",0)),0,6)
	var display := _row(parent,12)
	var picture := _image(display,"",Vector2(104,112))
	picture.texture = S.item_art(item)
	picture.name = "SelectedItemArtwork"
	var copy := _col(display,4)
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_label(copy,_weapon_name(item),21,S.GRADE[grade],true,true)
	var category := _type_name(item)
	var affinity := Equipment.affinity_label(item, str(info.get("progression",{}).get("job","warrior")))
	if not affinity.is_empty():
		category += " · " + affinity
	_label(copy,category,15,S.GOLD,false,true)
	if not Loot.is_identified(item):
		_label(parent,Loot.caption("APPRAISAL_REQUIRED"),16,S.GOLD,false,true)
		return
	var offer := not item.has("id")
	if offer:
		var bounds: Array = Loot._ranges(int(item.design),grade)
		Shell.stats(self,parent,bounds[0],false,bounds[1]).name = "SelectedStats"
	else:
		Shell.stats(self,parent,item,false).name = "SelectedStats"
	var description := str(item.get("description",item.get("role","")))
	var effect := str(item.get("effect_text",""))
	if not effect.is_empty(): _label(parent,effect,15,S.MINT,false,true).name = "ItemUniqueEffect"
	var set_id := str(item.get("set_id", ""))
	if not set_id.is_empty():
		var equipped_count := 0
		var worn_map: Dictionary = info.get("equipment", {})
		for s_val in worn_map.values():
			if s_val is Dictionary and str((s_val as Dictionary).get("set_id", "")) == set_id:
				equipped_count += 1
		var set_box := _col(parent, 2)
		set_box.name = "ItemSetInfo"
		_label(set_box, S.t("set_header") % [str(item.get("set_name", set_id)), equipped_count], 14, S.GOLD, true, true)
		var b2 := str(item.get("set_bonus2_text", ""))
		var b4 := str(item.get("set_bonus4_text", ""))
		if not b2.is_empty():
			_label(set_box, b2, 13, S.MINT if equipped_count >= 2 else S.MUTED, false, true)
		if not b4.is_empty():
			_label(set_box, b4, 13, S.MINT if equipped_count >= 4 else S.MUTED, false, true)
	var profile := str(item.get("combat_profile_text",""))
	var source := str(item.get("source_text",""))
	var worn: Dictionary = info.get("equipment",{})
	var progression: Dictionary = info.get("progression", {})
	var comparison := "" if offer else Equipment.compare_text(item,worn,progression)
	var blocked: bool = item.get("slot","weapon")=="shield" and worn.get("weapon",{}).get("two_handed",false)
	_label(parent,S.t("merchant_roll") if offer else (comparison if blocked else S.t("worn_delta")%comparison),14,S.GOLD if blocked else S.MUTED,false,true)
	if not offer and not blocked:
		var after := Equipment.compared_stats(item, worn, progression)
		if not after.is_empty():
			var summary := Loot.caption("AFTER_EQUIP") % [after.atk, after.get("spell_power",0), after.defense, after.speed]
			_label(parent,summary,14,S.MINT,false,true).name = "EffectiveGearStats"
	var inspect := _button(parent,S.t("item_less" if detail_expanded else "item_more"),_toggle_details,"ItemInformation")
	inspect.icon = S.glyph("search")
	inspect.tooltip_text = "\n".join(PackedStringArray([description,profile,source]))
	if detail_expanded:
		if not description.is_empty(): _label(parent,description,15,S.MUTED,false,true)
		if not profile.is_empty(): _label(parent,profile,14,S.MUTED,false,true).name = "ItemCombatProfile"
		if not source.is_empty(): _label(parent,source,14,S.GOLD,false,true).name = "ItemSource"

func _toggle_details() -> void:
	detail_expanded = not detail_expanded
	_render()

func _type_name(item: Dictionary) -> String:
	var category := str(item.get("type_name",item.get("slot_name","")))
	return category+"   ·   "+S.t("two_handed") if item.get("two_handed",false) else category

func _inventory() -> void:
	InventoryMenu.render(self)

func _worn_slots(worn: Dictionary) -> void:
	_label(body,GrowthMenu.stats_text(info.get("stats",{})),16,S.MINT,false,true)
	_line(body)
	var list := _col(body,4)
	for id in Equipment.SLOTS:
		var item: Dictionary = worn.get(id,{})
		var row := _row(list,12)
		var caption := _label(row,Loot.caption("SLOT_"+id.to_upper()),15,S.GOLD,true)
		caption.custom_minimum_size.x = 55*float(prefs.prefs.text_scale)
		var col := _col(row,0)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if item.is_empty():
			var blocked: bool = id=="shield" and worn.get("weapon",{}).get("two_handed",false)
			_label(col,S.t("shield_blocked" if blocked else "empty_slot"),16,S.MUTED,false,true)
		else:
			_label(col,_weapon_name(item),18,S.GRADE[clampi(int(item.grade),0,6)],true,true)
			var bonuses := _stats(item)
			if id=="weapon": bonuses = _type_name(item)+"   ·   "+bonuses
			_label(col,bonuses,15,S.MUTED,false,true)
			_button(row,S.t("unequip"),_act.bind("unequip",{"id":item.id}),"Unequip" if id=="weapon" else "Unequip"+id)
		_line(list)

func _material_reason(item: Dictionary, items: Array) -> String:
	if item.is_empty() or materials.has(selected): return ""
	if not Loot.is_identified(item): return "fusion_unidentified"
	if item.locked: return "fusion_protect"
	if int(item.grade)>=6: return "fusion_max"
	if materials.size()>=3: return "fusion_help"
	if not materials.is_empty():
		for candidate in items:
			if int(candidate.id)==int(materials[0]) and (candidate.grade!=item.grade or candidate.design!=item.design):
				return "fusion_mismatch"
	return ""

func _toggle_material(id: int) -> void:
	if materials.has(id): materials.erase(id)
	elif materials.size()<3: materials.append(id)
	_render()

func _route_select(index: int) -> void:
	route = index
	_render()

func _route_flag(key: String, region: int, level: int) -> bool:
	var flags: Array = info.get(key,[])
	var index := Difficulty.route_index(region, level)
	return bool(flags[index]) if index >= 0 and index < flags.size() else key == "unlocked" and region == 0

func _coach() -> void:
	difficulty = int(info.get("difficulty_selected", 0))
	_label(body, S.t("difficulty_current") % Difficulty.caption(difficulty), 19, S.GOLD, true)
	_label(body, S.t("coach_difficulty"), 14, S.MUTED, false, true)
	_line(body)
	var sides := _columns()
	var list: Control = sides[0]
	var detail: Control = sides[1]
	_label(list,S.t("coach_routes"),16,S.GOLD,true)
	var cards := GridContainer.new()
	cards.name = "RouteCards"
	cards.columns = 2
	cards.add_theme_constant_override("h_separation",8)
	cards.add_theme_constant_override("v_separation",8)
	list.add_child(cards)
	for i in Difficulty.REGION_COUNT:
		var status := "cleared" if _route_flag("cleared",i,difficulty) else ("open" if _route_flag("unlocked",i,difficulty) else "closed")
		var b := _button(cards,"",_route_select.bind(i),"Route%d"%i,i==route)
		b.icon = S.region_art(i)
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.add_theme_constant_override("icon_max_width",200)
		b.custom_minimum_size = Vector2(160,126)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.tooltip_text = "%s · %s"%[S.t("region%d"%i),S.t(status)]
		b.accessibility_name = b.tooltip_text
		for state in ["normal","hover","pressed"]:
			var style := b.get_theme_stylebox(state).duplicate() as StyleBoxFlat
			style.content_margin_bottom = 28
			b.add_theme_stylebox_override(state,style)
		var name_label := _label(b,S.t("region%d"%i),13,S.GEO[i],true)
		name_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		name_label.offset_top = -29
		name_label.offset_bottom = -5
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var badge := _image(b,"res://assets/ui/glyphs/%s.svg"%("lock" if status=="closed" else ("check" if status=="cleared" else "coach")),Vector2(23,23))
		badge.position = Vector2(5,5)
	var stamp := TravelStamp.new()
	stamp.region = route
	detail.add_child(stamp)
	var unlocked := _route_flag("unlocked",route,difficulty)
	_label(detail,S.t("region%d"%route),24,S.GEO[route],true,true)
	_label(detail,S.t("route_level") % Difficulty.region_level(route),17,S.MUTED)
	var mini_a := str(Monsters.NAMES.get_message(Monsters.display_key(route,"mini",0)))
	var mini_b := str(Monsters.NAMES.get_message(Monsters.display_key(route,"mini",1)))
	var mini_names := "%s, %s" % [mini_a, mini_b] if not mini_b.is_empty() else S.t("mini%d"%route)
	_label(detail,"%s   ·   %s"%[S.t("mini_marks"),mini_names],17,S.PAPER,false,true)
	_label(detail,S.t("quest_boss_goal")%[S.t("region%d"%route),S.t("boss%d"%route)],17,S.PAPER,false,true)
	if not unlocked:
		var before := route - 1
		_label(detail,S.t("unlock_route") % [S.t("region%d" % before), S.t("boss%d" % before)],16,S.GOLD,false,true)
	_button(detail,S.t("depart"),_act.bind("travel",{"region":route}),"Depart",true,not unlocked)

func _quest_select(index: int) -> void:
	quest = index
	_render()

func _quest_status(entry: Dictionary) -> String:
	if entry.claimed: return "claimed"
	if entry.eligible: return "eligible"
	if entry.accepted: return "ongoing"
	return "quest_available" if str(entry.prerequisite).is_empty() else "quest_locked"

func _elder() -> void:
	if not sidebar_mode(): _portrait(body,"elder",S.t("elder_greeting"),S.t("elder_caption"))
	var choosing := section == "difficulty"
	_tabs([S.t("quest_list"), S.t("difficulty_title")], ["quests", "difficulty"], "difficulty" if choosing else "quests")
	if choosing:
		_elder_difficulty()
		return
	var quests: Array = info.get("quests",[])
	if quests.is_empty():
		_label(body,S.t("quest_goal"),17,S.PAPER,false,true)
		return
	var sides := _columns()
	var list: Control = sides[0]
	var detail: Control = sides[1]
	_label(list,S.t("quest_list"),16,S.GOLD,true)
	if quests.size()>6: list = _scroll_list(list,roundi(255*float(prefs.prefs.text_scale)))
	var entry: Dictionary = quests[0]
	for candidate in quests:
		if candidate.id == quest or (candidate.repeatable and quest >= 24 and (quest - 24) % 6 == candidate.region):
			entry = candidate
			break
	quest = entry.id
	for group in range(-1, 6):
		_label(list,S.t("quest_common" if group < 0 else "region%d" % group),16,S.MUTED,true)
		for candidate: Dictionary in quests:
			if candidate.region != group: continue
			var id: int = candidate.id
			var title: String = candidate.name
			var b := _button(list,title,_quest_select.bind(id),"Quest%d"%id,id==quest)
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			var status := _quest_status(candidate)
			var glyph := {"claimed":"check","eligible":"check","ongoing":"ongoing","quest_locked":"lock","quest_available":"elder"}
			b.icon = S.glyph(glyph[status])
			b.add_theme_color_override("icon_normal_color",S.MINT if status=="eligible" else (S.MUTED if status in ["claimed","quest_locked"] else S.GOLD))
			b.tooltip_text = "%s · %s\n%d / %d"%[title,S.t(status),int(candidate.progress),int(candidate.target)]
			b.accessibility_name = b.tooltip_text
	var claimed := bool(entry.get("claimed",false))
	var eligible := bool(entry.get("eligible",false))
	_image(detail,"res://assets/ui/glyphs/%s.svg"%("check" if claimed or eligible else "elder"),Vector2(76,76))
	_label(detail,str(entry.name),21,S.PAPER,true,true)
	_label(detail,str(entry.description),17,S.PAPER,false,true)
	_label(detail,S.t("quest_progress")%[entry.progress,entry.target],16,S.MINT)
	_meter(detail,entry.progress,entry.target,S.MINT)
	_label(detail,S.t("reward")%int(entry.get("reward",12 if quest==0 else 20)),18,S.GOLD)
	if not str(entry.prerequisite).is_empty():
		_label(detail,entry.prerequisite,16,S.MUTED,false,true)
	var status := _quest_status(entry)
	if status == "quest_available":
		_button(detail,S.t("quest_accept"),_act.bind("accept_quest",{"quest":entry.id}),"AcceptQuest",true)
	else:
		_button(detail,S.t(status),_act.bind("claim",{"quest":entry.id}),"Claim",true,not eligible or claimed)

func _elder_difficulty() -> void:
	var current := int(info.get("difficulty_selected", 0))
	_label(body, S.t("difficulty_current") % Difficulty.caption(current), 19, S.GOLD, true).name = "CurrentDifficulty"
	_label(body, S.t("difficulty_town_detail"), 15, S.MUTED, false, true)
	for rank in Difficulty.COUNT:
		var caption := Difficulty.caption(rank) + "  ·  " + S.difficulty_effects(rank)
		var button := _button(body, caption, _act.bind("set_difficulty", {"difficulty":rank}),
			"Difficulty%d" % rank, rank == current)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.icon = S.glyph("check" if rank == current else "shield")

func _bag_has_room(incoming: Dictionary) -> bool:
	return Equipment.can_receive(info.get("bag", []), info.get("auto", true), incoming)

func _shop() -> void:
	var visit := active in ["traveler","field_merchant"]
	var vendor: Dictionary = info.get("field_merchant" if active=="field_merchant" else "traveler",{})
	if not sidebar_mode(): _portrait(body,"traveler" if visit else "shop",S.t("traveler_greeting" if visit else "shop_greeting"),S.t("traveler_caption" if visit else "shop_caption"))
	_balance()
	if visit and not vendor.get("available",false):
		_label(body,S.t("absent"),19,S.MUTED,false,true)
		return
	if active != "traveler":
		_tabs([S.t("tab_buy"),S.t("tab_sell"),S.t("tab_appraise"),S.t("potion_tab")],
			["buy","sell","appraise","potion"],section if section in ["sell","appraise","potion"] else "buy")
	_line(body)
	if section == "potion" and active != "traveler":
		PotionMenu.shop(self, active)
		return
	if section=="appraise" and active!="traveler":
		_appraisal()
		return
	if section=="sell" and active!="traveler":
		var sides := _columns()
		var list: Control = sides[0]
		var detail: Control = sides[1]
		_label(list,S.t("col_title"),16,S.GOLD,true)
		var bag: Array = info.get("bag",[])
		_item_filter(list,bag)
		var list_host := _col(list,8)
		var detail_host := _col(detail,8)
		_register_search_refresh(_render_sell_results.bind(list_host,detail_host))
		_render_sell_results(list_host,detail_host)
		return
	var vendor_id := active
	var all_offers: Array = info.get("offers",{}).get(vendor_id,[])
	if all_offers.is_empty(): return
	_item_filter(body,all_offers)
	var results_host := _col(body,8)
	_register_search_refresh(_render_shop_results.bind(results_host,vendor_id,visit,vendor))
	_render_shop_results(results_host,vendor_id,visit,vendor)

func _appraisal() -> void:
	var sides := _columns()
	var pending := []
	var result: Dictionary = {}
	for item: Dictionary in info.get("bag", []):
		if not item.get("identified",true):
			pending.append(item)
		elif item.id == appraisal_result_id:
			result = item
	var target := Catalog.render(self,sides[0],pending,"AppraiseItem","appraise_empty")
	if not result.is_empty():
		_label(sides[1],S.t("appraise_result"),17,S.MINT,true)
		_details(sides[1],result)
	if target.is_empty():
		return
	_label(sides[1],_weapon_name(target),18,S.GOLD,true,true)
	var cost := int(target.appraisal_cost)
	_button(sides[1],S.t("appraise_price") % cost,_request_appraisal.bind(int(target.id)),
		"Appraise",true,int(info.coins)<cost)
	if int(info.coins)<cost: _label(sides[1],S.t("no_funds"),15,S.GOLD,false,true)

func _request_appraisal(id: int) -> void:
	appraisal_result_id = id
	_act("appraise",{"id":id})

func _waypoint() -> void:
	var list: Array = info.get("waypoints", [])
	var current_id := str(info.get("nearby_waypoint", ""))
	if list.is_empty():
		_label(body, S.t("waypoint_inactive"), 16, S.MUTED, false, true)
		return
	for wp: Dictionary in list:
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", S.box(S.RAISED if wp.id == current_id else S.DEEP, S.MINT if wp.active else S.LINE, 1, 5))
		body.add_child(card)
		var row := _row(card, 12)
		var col := _col(row, 2)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_label(col, str(wp.name), 19, S.PAPER if wp.active else S.MUTED, true)
		var status := S.t("waypoint_here") if wp.id == current_id else (S.t("open") if wp.active else S.t("waypoint_inactive"))
		_label(col, status, 14, S.MINT if wp.active else S.MUTED)
		var disabled: bool = (not bool(wp.active)) or str(wp.id) == current_id
		_button(row, S.t("waypoint_travel"), _act.bind("waypoint_travel", {"id":wp.id}), "Waypoint_%s" % str(wp.slug), wp.active and wp.id != current_id, disabled)

func _healer() -> void:
	_balance()
	_label(body,S.t("heal_info"),17,S.PAPER,false,true)
	var price := preload("res://data/field_services.gd").heal_cost(int(info.hp),int(info.max_hp))
	_label(body,S.t("heal_hp") % [int(info.hp),int(info.max_hp)],19,S.MINT,true)
	_button(body,S.t("heal_full") if price==0 else S.t("heal_price") % price,
		_act.bind("heal",{}),"Heal",true,price==0 or int(info.coins)<price)
	if price>int(info.coins): _label(body,S.t("no_funds"),15,S.GOLD,false,true)

func _inn() -> void:
	_balance()
	_label(body,S.t("inn_info"),17,S.PAPER,false,true)
	var hp_now := int(info.get("hp",100))
	var hp_max := int(info.get("max_hp",100))
	var mp_now := int(info.get("mp",30))
	var mp_max := int(info.get("max_mp",30))
	var coins_now := int(info.get("coins",0))
	_label(body,S.t("inn_status") % [hp_now,hp_max,mp_now,mp_max],18,S.MINT,true)
	var is_full: bool = hp_now >= hp_max and mp_now >= mp_max
	var rest_cost := InnRules.REST_COST
	var rest_btn := _button(body,S.t("inn_rest_full") if is_full else (S.t("inn_rest_price") % rest_cost),
		_act.bind("inn_rest",{}),"InnRest",not is_full and coins_now >= rest_cost,is_full or coins_now < rest_cost)
	rest_btn.icon = S.glyph("inn")
	if not is_full and coins_now < rest_cost:
		_label(body,S.t("no_funds"),15,S.GOLD,false,true)
	_line(body)
	_label(body,S.t("inn_buff_title"),18,S.GOLD,true,true)
	_label(body,S.t("inn_buff_sub"),14,S.MUTED,false,true)
	var active_buff: String = str(info.get("inn_buff",{}).get("id",""))
	var grid := GridContainer.new()
	grid.name = "InnBuffCards"
	grid.columns = 1 if (content_width() < 680 or float(prefs.prefs.text_scale) >= 1.5 and content_width() < 900) else 3
	grid.add_theme_constant_override("h_separation",10)
	grid.add_theme_constant_override("v_separation",10)
	body.add_child(grid)
	for buff_id: String in InnRules.BUFF_ORDER:
		var is_active := buff_id == active_buff
		var b_cost := InnRules.cost(buff_id)
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel",S.box(S.RAISED if is_active else S.DEEP,S.MINT if is_active else S.LINE,1,6))
		grid.add_child(card)
		var col := _col(card,6)
		_label(col,S.t("inn_buff_" + buff_id),17,S.MINT if is_active else S.PAPER,true,true)
		var desc := _label(col,S.t("inn_buff_" + buff_id + "_desc"),14,S.MUTED,false,true)
		desc.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var btn_label := S.t("inn_buff_active") if is_active else (S.t("inn_buff_buy") % b_cost)
		var btn := _button(col,btn_label,_act.bind("inn_buff",{"buff":buff_id}),"InnBuff_" + buff_id,is_active,is_active or coins_now < b_cost)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL

func _render_sell_results(list_host: VBoxContainer, detail_host: VBoxContainer) -> void:
	_clear_children(list_host)
	_clear_children(detail_host)
	var bag: Array = info.get("bag",[])
	var item := Catalog.render(self,list_host,_filtered_items(bag),"SellItem","filter_empty" if not bag.is_empty() else "sell_empty")
	if item.is_empty(): return
	_details(detail_host,item)
	var price := Equipment.sell_price(int(item.grade))
	_button(detail_host,S.t("sell")%price,_act.bind("sell",{"id":item.id}),"Sell",true,bool(item.get("locked",false)))
	if item.get("locked",false): _label(detail_host,S.t("locked_sell"),15,S.GOLD,false,true)

func _render_shop_results(host: VBoxContainer, vendor_id: String, visit: bool, vendor: Dictionary) -> void:
	_clear_children(host)
	var offers: Array = _filtered_items(info.get("offers",{}).get(vendor_id,[]))
	if offers.is_empty():
		_label(host,S.t("search_empty" if not query.is_empty() else "filter_empty"),17,S.MUTED,false,true)
		return
	var sides: Array
	if content_width()<650 or (float(prefs.prefs.text_scale)>=1.5 and content_width()<850):
		sides = [host,host]
	else:
		var split := _row(host,20)
		var first := _col(split)
		var second := _col(split)
		first.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		second.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sides = [first,second]
	var list: Control = sides[0]
	var detail: Control = sides[1]
	if visit:
		_label(list,S.t("region_stock")%S.t("region%d"%int(vendor.get("region",0))),16,S.GOLD,true,true)
	else:
		_label(list,S.t("shop_stock")%offers.size(),16,S.GOLD,true)
	var offer := Catalog.render(self,list,offers,"Offer","filter_empty",true)
	var price := int(offer.price)
	var sold := bool(offer.sold)
	_details(detail,offer)
	var owned := 0
	for item in info.get("bag",[]):
		if item.design==offer.design: owned += 1
	for piece in info.get("equipment",{}).values():
		if not piece.is_empty() and int(piece.get("design",-1))==int(offer.design): owned += 1
	for stored in info.get("chest",[]):
		if int(stored.get("design",-1))==int(offer.design): owned += 1
	_label(detail,S.t("shop_owned")%owned,15,S.MINT)
	if visit: _label(detail,S.t("visit_stock")%int(offer.stock),15,S.MUTED,false,true)
	var reason := ""
	if sold: reason = "sold"
	elif int(info.get("coins",0)) < price: reason = "no_funds"
	elif not _bag_has_room(offer): reason = "bag_full"
	_button(detail,S.t("sold") if sold else S.t("buy")%price,_act.bind("buy",{"vendor":vendor_id,"design":selected}),"Buy",true,reason!="")
	if reason!="" and not sold: _label(detail,S.t(reason),16,S.GOLD,false,true)

func _chest() -> void:
	_balance()
	var take := section=="take"
	_tabs([S.t("tab_send"),S.t("tab_take")],["send","take"],"take" if take else "send")
	var sides := _columns()
	var list: Control = sides[0]
	var detail: Control = sides[1]
	_label(list,S.t("stash_tab" if take else "bag_tab"),16,S.GOLD,true)
	var items: Array = info.get("chest" if take else "bag",[])
	_item_filter(list,items)
	var list_host := _col(list,8)
	var detail_host := _col(detail,8)
	_register_search_refresh(_render_chest_results.bind(list_host,detail_host,take))
	_render_chest_results(list_host,detail_host,take)

func _render_chest_results(list_host: VBoxContainer, detail_host: VBoxContainer, take: bool) -> void:
	_clear_children(list_host)
	_clear_children(detail_host)
	var items: Array = info.get("chest" if take else "bag",[])
	var item := Catalog.render(self,list_host,_filtered_items(items),"ChestItem","filter_empty" if not items.is_empty() else ("stash_empty" if take else "bag_empty"))
	if item.is_empty(): return
	_details(detail_host,item)
	var full: bool = not _bag_has_room(item) if take else info.get("chest",[]).size()>=120
	var transfer := _button(detail_host,S.t("withdraw" if take else "store"),_act.bind("withdraw" if take else "store",{"id":item.id}),"Transfer",true,full)
	transfer.icon = S.glyph("withdraw" if take else "store")
	if full: _label(detail_host,S.t("bag_full" if take else "stash_full"),15,S.GOLD,false,true)

func _set_pref(id: String, value: Variant) -> void:
	prefs.prefs[id] = value
	_save_settings()
	_render()

func _capture_key(id: String) -> void:
	binding_target = id
	focus_after = "Bind"+id
	toast(S.t("set_key"))
	_render()

func _reset_keys() -> void:
	prefs.reset()
	_save_settings()
	_render()

func _options() -> void:
	_tabs([S.t("screen"),S.t("controls")],["display","controls"],"controls" if section=="controls" else "display")
	_line(body)
	if section=="controls":
		if not binding_target.is_empty(): _label(body,S.t("set_key"),16,S.GOLD,false,true)
		var grid := GridContainer.new()
		grid.columns = 2
		grid.add_theme_constant_override("h_separation",16)
		grid.add_theme_constant_override("v_separation",4)
		body.add_child(grid)
		for id in Preferences.ACTIONS:
			var slot_index := GrowthMenu.SLOT_ACTIONS.find(id)
			var desc := _label(grid,S.t("slot_%d"%slot_index if slot_index>=0 else id),16,S.PAPER)
			desc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_button(grid,S.binding(id),_capture_key.bind(id),"Bind"+id,binding_target==id)
		_button(body,S.t("reset_keys"),_reset_keys,"ResetKeys")
		return
	_label(body,S.t("type_scale"),18,S.PAPER,true)
	var sizes := _row(body)
	for val in [1.0,1.25,1.5]:
		var b := _button(sizes,"%d%%"%roundi(val*100),_set_pref.bind("text_scale",val),"Scale%d"%roundi(val*100),is_equal_approx(float(prefs.prefs.text_scale),val))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for item in [["screen_shake","shake"],["reduced_flash","flash"],["show_minimap","show_minimap"]]:
		var row := _row(body)
		_image(row,"res://assets/ui/glyphs/%s.svg"%("screen" if item[0]=="screen_shake" else ("experience" if item[0]=="reduced_flash" else "map")),Vector2(32,32))
		var label := _label(row,S.t(item[1]),18)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var enabled := bool(prefs.prefs[item[0]])
		var toggle := _button(row,S.t("on" if enabled else "off"),_set_pref.bind(item[0],not enabled),str(item[0]),enabled)
		toggle.icon = S.glyph("check" if enabled else "ongoing")
