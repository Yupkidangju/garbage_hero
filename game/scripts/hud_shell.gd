extends RefCounted

const S = preload("res://scripts/hud_style.gd")
const Growth = preload("res://data/progression.gd")
const Loot = preload("res://data/loot_rules.gd")

static func build(hud) -> Dictionary:
	var stack: VBoxContainer = hud._col(hud.modal,10)
	stack.z_index = 1
	var top: HBoxContainer = hud._row(stack,12)
	var crest: String = {"healer":"heart","field_merchant":"traveler","waypoint":"pin","inn":"inn"}.get(hud.active,hud.active)
	hud._image(top,"res://assets/ui/glyphs/%s.svg"%crest,Vector2(38,38)).name = "MenuCrest"
	var title: VBoxContainer = hud._col(top,0)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hud._label(title,S.t(hud.active),24,S.PAPER,true)
	hud._label(title,S.t("subtitle_"+hud.active),12,S.MUTED)
	_wallet(hud,top)
	var caption: String = S.t("back") if not hud.return_to.is_empty() else S.t("close")
	var close: Button = hud._button(top,caption,hud._back,"Close")
	close.text = ""
	close.icon = S.glyph("back" if not hud.return_to.is_empty() else "close")
	close.custom_minimum_size = Vector2(44,44)
	close.tooltip_text = caption+" · Esc"
	hud._line(stack)
	var rail: bool = hud.sidebar_mode()
	var content: Control = stack
	if rail:
		var row: HBoxContainer = hud._row(stack,14)
		row.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_navigation(hud,row,true)
		content = row
	else:
		_navigation(hud,stack,false)
	var scroll := ScrollContainer.new()
	scroll.name = "PanelScroll"
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(scroll)
	var body: VBoxContainer = hud._col(scroll,12)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var foot: VBoxContainer = hud._col(stack,3)
	var hint: HBoxContainer = hud._row(foot,8)
	hud._image(hint,"res://assets/ui/glyphs/keyboard.svg",Vector2(20,20))
	var help: Label = hud._label(hint,S.t("menu_help"),13,S.MUTED,false,true)
	help.name = "FocusHint"
	help.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	help.autowrap_mode = TextServer.AUTOWRAP_OFF
	help.clip_text = true
	help.max_lines_visible = 1
	help.custom_minimum_size.y = roundi(24.0 * float(hud.prefs.prefs.text_scale))
	help.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	if hud.screen.size.x<1050:
		for entry in [["inventory",hud.info.get("bag",[]).size(),30],["chest",hud.info.get("chest",[]).size(),120]]:
			hud._image(hint,"res://assets/ui/glyphs/%s.svg"%entry[0],Vector2(18,18))
			hud._label(hint,"%d/%d"%[entry[1],entry[2]],12,S.MUTED)
	return {"scroll":scroll,"body":body,"foot":foot,"close":close,"hint":help,"top":top}

static func _wallet(hud, parent: Control) -> void:
	var row: HBoxContainer = hud._row(parent,12)
	row.name = "MenuWallet"
	var entries := [["coin",str(hud.info.get("coins",0)),S.t("wallet")],["inventory","%d/30"%hud.info.get("bag",[]).size(),S.t("bag_tab")],["chest","%d/120"%hud.info.get("chest",[]).size(),S.t("stash_tab")]]
	for index in entries.size():
		if index>0 and hud.screen.size.x<1050: continue
		var entry: Array = entries[index]
		var chip: HBoxContainer = hud._row(row,4)
		chip.tooltip_text = str(entry[2])
		hud._image(chip,"res://assets/ui/glyphs/%s.svg"%entry[0],Vector2(22,22))
		hud._label(chip,entry[1],17,S.GOLD if index==0 else S.MUTED,index==0)

static func _navigation(hud, parent: Control, rail: bool) -> void:
	var nav: BoxContainer = VBoxContainer.new() if rail else HBoxContainer.new()
	nav.name = "MenuNavigation"
	nav.add_theme_constant_override("separation",5)
	parent.add_child(nav)
	for kind in ["inventory","skills","map","settings","pause"]:
		_nav_button(hud,nav,kind,"Nav"+kind,rail)
	var context: String = hud.service_context
	if not context.is_empty():
		_nav_button(hud,nav,context,"NavContext",rail)
	if rail:
		var spring := Control.new()
		spring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		spring.size_flags_vertical = Control.SIZE_EXPAND_FILL
		nav.add_child(spring)
		var person: String = {"field_merchant":"traveler","healer":"elder"}.get(hud.active,hud.active if hud.active in ["shop","traveler","elder"] else "hero")
		if hud.active == "inn":
			var badge := PanelContainer.new()
			badge.custom_minimum_size = Vector2(64,64)
			badge.add_theme_stylebox_override("panel",S.box(S.DEEP,S.GOLD,6))
			badge.mouse_filter = Control.MOUSE_FILTER_PASS
			badge.tooltip_text = S.t("inn_greeting")+"\n"+S.t("inn_info")
			nav.add_child(badge)
			var emblem: TextureRect = hud._image(badge,"res://assets/ui/glyphs/inn.svg",Vector2(44,44))
			emblem.name = "Portraitinn"
			emblem.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			emblem.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			emblem.mouse_filter = Control.MOUSE_FILTER_PASS
			emblem.tooltip_text = badge.tooltip_text
		else:
			var portrait: TextureRect = hud._image(nav,"res://assets/ui/portraits/%s.png"%person,Vector2(64,80 if person!="hero" else 64))
			portrait.name = "Portrait"+person
			portrait.tooltip_text = S.t(person+"_greeting")+"\n"+S.t(person+"_caption") if person!="hero" else S.t("hero")

static func _nav_button(hud, parent: Control, kind: String, id: String, rail: bool) -> void:
	var label := S.t("nav_"+kind)
	var node: Button = hud._button(parent,S.t(kind),hud.navigate.bind(kind),id,hud.active==kind)
	node.text = ""
	node.icon = null
	node.custom_minimum_size = Vector2(72 if rail else 62,70 if rail else 58)
	node.tooltip_text = S.t(kind)+(" · "+S.binding(kind) if kind in ["inventory","skills","map"] else "")
	node.accessibility_name = node.tooltip_text
	var content: VBoxContainer = hud._col(node,1)
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.offset_top = 5
	content.offset_bottom = -4
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var symbol: String = {"healer":"heart","field_merchant":"traveler","waypoint":"pin","inn":"inn"}.get(kind,kind)
	var icon: TextureRect = hud._image(content,"res://assets/ui/glyphs/%s.svg"%symbol,Vector2(30,30))
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var title: Label = hud._label(content,label,12,S.GOLD if hud.active==kind else S.MUTED,hud.active==kind)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if kind=="skills":
		var progression: Dictionary = hud.info.get("progression",{})
		var points: int = int(progression.get("skill_points",0))
		if points>0 and Growth.has_learnable_skill(progression):
			var badge: Label = hud._label(node,str(points),11,S.MINT,true)
			badge.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
			badge.offset_left = -21
			badge.offset_right = -3
			badge.offset_top = 2
			badge.mouse_filter = Control.MOUSE_FILTER_IGNORE

static func stats(hud, parent: Control, values: Dictionary, show_zero := true, maxima: Dictionary = {}) -> HFlowContainer:
	var flow := HFlowContainer.new()
	flow.name = "StatIllustrations"
	flow.add_theme_constant_override("h_separation",6)
	flow.add_theme_constant_override("v_separation",6)
	parent.add_child(flow)
	for id in ["atk","defense","max_hp","crit","speed"]:
		var force_crit := false
		if id == "crit" and not show_zero and values.has("design"):
			var bounds: Array = Loot._ranges(int(values.design), clampi(int(values.get("grade",0)),0,6))
			force_crit = int(bounds[1].get("crit",0)) > 0
		if not show_zero and not force_crit and is_zero_approx(float(values.get(id,0))) and is_zero_approx(float(maxima.get(id,0))): continue
		var plate := PanelContainer.new()
		plate.tooltip_text = S.t("stat_"+str(id))
		plate.add_theme_stylebox_override("panel",S.box(S.DEEP,S.LINE,1,3))
		flow.add_child(plate)
		var row: HBoxContainer = hud._row(plate,6)
		var picture: TextureRect = hud._image(row,"",Vector2(23,23))
		picture.texture = S.glyph(id)
		var amount := _stat_number(float(values.get(id,0)),id)
		if maxima.has(id) and not is_equal_approx(float(values.get(id,0)),float(maxima[id])):
			amount += "–"+_stat_number(float(maxima[id]),id)
		if id=="crit": amount += "%"
		if id=="speed": amount = S.t("speed_units")%amount
		hud._label(row,amount,17,S.MINT,true).name = "StatValue"+str(id)
	if show_zero:
		var effects: Dictionary = values.get("effects", {})
		for key: String in Loot.EFFECT_KEYS:
			var val := float(effects.get(key, 0.0))
			if is_zero_approx(val): continue
			var text := _effect_badge(key, val)
			if text.is_empty(): continue
			var plate := PanelContainer.new()
			plate.add_theme_stylebox_override("panel",S.box(S.DEEP,S.MINT.darkened(0.35),1,3))
			flow.add_child(plate)
			var row: HBoxContainer = hud._row(plate,4)
			plate.tooltip_text = text
			hud._label(row,text,14,S.GOLD,true).name = "StatEffect"+key
		for s_entry: Dictionary in values.get("active_sets", []):
			if int(s_entry.get("count", 0)) < 2: continue
			var sid := str(s_entry.get("id", ""))
			var s_text := S.t("set_header") % [str(s_entry.get("name", sid)), int(s_entry.get("count", 0))]
			var s_plate := PanelContainer.new()
			s_plate.add_theme_stylebox_override("panel", S.box(S.DEEP, S.GOLD.darkened(0.25), 1, 3))
			flow.add_child(s_plate)
			var s_row: HBoxContainer = hud._row(s_plate, 4)
			if bool(s_entry.get("active_4", false)):
				s_plate.tooltip_text = str(s_entry.get("bonus2_text", "")) + "\n" + str(s_entry.get("bonus4_text", ""))
			else:
				s_plate.tooltip_text = str(s_entry.get("bonus2_text", ""))
			hud._label(s_row, s_text, 14, S.MINT, true).name = "StatSet_" + sid
	return flow

static func _effect_badge(key: String, val: float) -> String:
	if not Loot.EFFECT_CAPS.has(key):
		return ""
	var cap := float(Loot.EFFECT_CAPS[key])
	if key in Loot.EFFECT_INT_KEYS:
		return S.t("effect_badge_" + key) % [roundi(val), roundi(cap)]
	return S.t("effect_badge_" + key) % [roundi(val * 100.0), roundi(cap * 100.0)]

static func _stat_number(value: float, id: String) -> String:
	return ("%.2f"%value) if id=="speed" else str(roundi(value))

static func rank_marks(hud, parent: Control, rank: int, maximum: int) -> void:
	var row: HBoxContainer = hud._row(parent,5)
	row.tooltip_text = S.t("skill_rank")%[rank,maximum]
	for index in maximum:
		var mark: TextureRect = hud._image(row,"res://assets/ui/glyphs/skill_point.svg",Vector2(18,18))
		mark.modulate = S.GOLD if index<rank else Color(0.38,0.48,0.47)
	hud._label(row,"%d/%d"%[rank,maximum],14,S.MINT,true)
