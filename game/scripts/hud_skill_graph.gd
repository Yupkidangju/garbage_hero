extends RefCounted

const S = preload("res://scripts/hud_style.gd")
const PLACES = {"hook":Vector2(0.5,0),"spin":Vector2(0.24,0.46),"volley":Vector2(0.76,0.46),"slam":Vector2(0.0,1.0),"rush":Vector2(0.5,1.0),"nova":Vector2(1.0,1.0)}

static func render(hud, parent: Control, catalog: Array, selected: String) -> void:
	var ts := float(hud.prefs.prefs.text_scale)
	var label_h := roundi(19.0 * ts)
	var card_w := 92.0
	var card_h := float(roundi(84.0 + label_h))
	var graph := Control.new()
	graph.name = "SkillGraph"
	graph.custom_minimum_size.y = roundi(348.0 + 42.0 * (ts - 1.0))
	graph.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(graph)
	var cards := {}
	for entry in catalog:
		var id := str(entry.id)
		var rank := int(entry.rank)
		var max_rank := maxi(1, int(entry.get("max_rank", 5)))
		var button: Button = hud._button(graph,"",_select.bind(hud,id),"Skill"+id,id==selected)
		button.custom_minimum_size = Vector2(card_w, card_h)
		button.icon = S.skill_art(id)
		button.expand_icon = true
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.add_theme_constant_override("icon_max_width",48)
		button.tooltip_text = "%s · %s\n%s"%[entry.name,S.t("skill_rank")%[rank,max_rank],entry.description]
		button.accessibility_name = str(entry.name)+" · "+S.t("skill_rank")%[rank,max_rank]
		if rank==0: button.add_theme_color_override("icon_normal_color",Color(0.55,0.64,0.61))
		var style := S.box(S.RAISED if id==selected else S.DEEP,S.GOLD if id==selected else (S.MINT if bool(entry.can_learn) else S.LINE),2 if id==selected else 1,6)
		style.content_margin_bottom = label_h + 12
		style.content_margin_top = 4
		for state in ["normal","hover","pressed","disabled"]:
			var surface := style.duplicate() as StyleBoxFlat
			if state=="hover": surface.bg_color = S.RAISED
			button.add_theme_stylebox_override(state,surface)
		var caption: Label = hud._label(button,S.t("short_"+id),12,S.GOLD if id==selected else S.PAPER,id==selected)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		caption.offset_top = -(label_h + 11)
		caption.offset_bottom = -10
		button.draw.connect(func():
			var span := float(max_rank - 1) * 8.0
			var start_x := button.size.x * 0.5 - span * 0.5
			for mark in max_rank:
				button.draw_circle(Vector2(start_x + mark * 8.0, button.size.y - 6.0), 2.2, S.GOLD if mark < rank else S.LINE, true, -1, true)
			if rank==0 and not bool(entry.can_learn): button.draw_texture_rect(S.glyph("lock"),Rect2(button.size.x-21,4,16,16),false)
		)
		cards[id] = button
	graph.draw.connect(func():
		for entry in catalog:
			var before := str(entry.prerequisite)
			if before.is_empty() or not cards.has(before): continue
			var source: Button = cards[before]
			var target: Button = cards[str(entry.id)]
			var a := source.position+Vector2(source.size.x/2,source.size.y)
			var b := target.position+Vector2(target.size.x/2,0)
			var mid := lerpf(a.y,b.y,0.45)
			var tone := S.MINT if int(entry.rank)>0 else S.LINE
			graph.draw_polyline(PackedVector2Array([a,Vector2(a.x,mid),Vector2(b.x,mid),b]),tone,2,true)
	)
	var arrange := func():
		var half_w := card_w * 0.5
		var half_h := card_h * 0.5
		var pad_x := half_w + 4.0
		var pad_y := half_h + 2.0
		for id in cards:
			var at: Vector2 = PLACES.get(id,Vector2(0.5,0.5))
			var button: Button = cards[id]
			button.position = Vector2(pad_x+at.x*maxf(0,graph.size.x-pad_x*2.0),pad_y+at.y*maxf(0,graph.size.y-pad_y*2.0))-button.custom_minimum_size/2
		graph.queue_redraw()
	graph.resized.connect(arrange)
	arrange.call_deferred()

static func _select(hud, id: String) -> void:
	hud.selected_skill = id
	hud._render()
