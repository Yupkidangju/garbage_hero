extends RefCounted

const S = preload("res://scripts/hud_style.gd")

static func render(hud, parent: Control, items: Array, prefix: String, empty: String, offers := false, searchable := false) -> Dictionary:
	if searchable: hud._search(parent)
	var shown: Array = hud._filtered_items(items) if searchable else items
	if shown.is_empty():
		hud._label(parent,S.t("search_empty" if not hud.query.is_empty() else empty),16,S.MUTED,false,true)
		return {}
	var selected: Dictionary = shown[0]
	for item in shown:
		if int(item.get("design" if offers else "id",-2))==hud.selected: selected = item
	hud.selected = int(selected.get("design" if offers else "id",-1))
	var listing: VBoxContainer = hud._scroll_list(parent,250 if offers else 220)
	var scroll := listing.get_parent() as ScrollContainer
	var grid := GridContainer.new()
	grid.name = "OfferGrid" if offers else ("BagGrid" if prefix=="BagItem" else "ItemGrid")
	grid.columns = 1
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation",6)
	grid.add_theme_constant_override("v_separation",6)
	listing.add_child(grid)
	var ts := float(hud.prefs.prefs.text_scale)
	var price_h := roundi(22.0 * ts)
	var tile_width := roundi((86 if offers else 66) * (1.0 + 0.35 * (ts - 1.0)))
	var tile_height := roundi(82.0 + price_h) if offers else 70
	for item in shown:
		var id := int(item.get("design" if offers else "id",-1))
		var grade := clampi(int(item.get("grade",0)),0,6)
		var button: Button = hud._button(grid,"",hud._choose.bind(id),prefix+str(id),id==hud.selected)
		button.icon = S.item_art(item)
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width",62 if offers else 52)
		button.custom_minimum_size = Vector2(tile_width, tile_height)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.tooltip_text = "%s\n%s\n%s"%[hud._weapon_name(item),hud._type_name(item),hud._stats(item)]
		if item.get("locked",false): button.tooltip_text += "\n"+S.t("locked")
		button.accessibility_name = hud._weapon_name(item)
		for state in ["normal","hover","pressed","disabled"]:
			var style := S.box(S.RAISED if id==hud.selected else S.DEEP,S.MINT if id==hud.selected else S.GRADE[grade].darkened(0.25),2 if id==hud.selected else 1,4)
			style.content_margin_left = 5
			style.content_margin_right = 5
			style.content_margin_top = 5
			style.content_margin_bottom = (price_h + 7) if offers else 8
			if state=="hover": style.bg_color = S.RAISED
			button.add_theme_stylebox_override(state,style)
		var locked: bool = item.get("locked",false)
		var material: bool = hud.materials.has(id) and not offers
		button.draw.connect(func():
			for mark in grade+1:
				button.draw_circle(Vector2(7+mark*5,button.size.y-4),1.4,S.GRADE[grade],true,-1,true)
			if locked or material:
				button.draw_texture_rect(S.glyph("lock" if locked else "merge"),Rect2(button.size.x-20,3,16,16),false)
		)
		if offers:
			var caption: String = S.t("sold") if bool(item.get("sold",false)) else str(int(item.get("price",0)))
			var price: Label = hud._label(button,caption,13,S.MUTED if bool(item.get("sold",false)) else S.GOLD,true)
			price.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			price.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
			price.offset_left = 6
			price.offset_right = -8
			price.offset_top = -(price_h + 6)
			price.offset_bottom = -7
			price.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var reflow := func():
		if is_instance_valid(grid) and is_instance_valid(scroll):
			var available := scroll.size.x - scroll.get_v_scroll_bar().get_combined_minimum_size().x
			var columns := maxi(1, floori((available + 6) / float(tile_width + 6)))
			if grid.columns!=columns: grid.columns = columns
	scroll.resized.connect(reflow)
	reflow.call_deferred()
	return selected
