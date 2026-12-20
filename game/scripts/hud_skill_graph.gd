extends RefCounted

const S = preload("res://scripts/hud_style.gd")

static func render(hud, parent: Control, catalog: Array, selected: String, tab: String = "shared") -> void:
	var ts := float(hud.prefs.prefs.text_scale)
	var label_h := roundi(19.0 * ts)
	var cols := 3 if tab == "job" else 4
	var rows := 1 if tab == "job" else 3
	var card_h := float(roundi(76.0 + label_h))
	var gap_y := 18.0
	var graph := Control.new()
	graph.name = "SkillGraph"
	graph.custom_minimum_size.y = roundi(float(rows) * card_h + float(rows - 1) * gap_y + 12.0)
	graph.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(graph)
	var cards := {}
	var positions := {}
	for entry: Dictionary in catalog:
		var id := str(entry.id)
		var rank := int(entry.rank)
		var max_rank := maxi(1, int(entry.get("max_rank", 5)))
		positions[id] = Vector2i(int(entry.get("col", 0)), int(entry.get("row", 0)))
		var button: Button = hud._button(graph, "", _select.bind(hud, id), "Skill" + id, id == selected)
		button.custom_minimum_size = Vector2(72.0, card_h)
		button.icon = S.skill_art(id)
		button.expand_icon = true
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.add_theme_constant_override("icon_max_width", 40)
		button.tooltip_text = "%s · %s\n%s" % [entry.name, S.t("skill_rank") % [rank, max_rank], entry.description]
		button.accessibility_name = str(entry.name) + " · " + S.t("skill_rank") % [rank, max_rank]
		if rank == 0:
			button.add_theme_color_override("icon_normal_color", Color(0.55, 0.64, 0.61))
		var style := S.box(S.RAISED if id == selected else S.DEEP, S.GOLD if id == selected else (S.MINT if bool(entry.can_learn) else S.LINE), 2 if id == selected else 1, 6)
		style.content_margin_bottom = label_h + 12
		style.content_margin_top = 4
		style.content_margin_left = 4
		style.content_margin_right = 4
		for state in ["normal", "hover", "pressed", "disabled"]:
			var surface := style.duplicate() as StyleBoxFlat
			if state == "hover":
				surface.bg_color = S.RAISED
			button.add_theme_stylebox_override(state, surface)
		var caption: Label = hud._label(button, S.skill_label(id), 11, S.GOLD if id == selected else S.PAPER, id == selected)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.clip_text = true
		caption.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		caption.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		caption.offset_top = -(label_h + 11)
		caption.offset_bottom = -10
		button.draw.connect(func():
			var span := float(max_rank - 1) * 8.0
			var start_x := button.size.x * 0.5 - span * 0.5
			for mark in max_rank:
				button.draw_circle(Vector2(start_x + mark * 8.0, button.size.y - 6.0), 2.1, S.GOLD if mark < rank else S.LINE, true, -1, true)
			if rank == 0 and not bool(entry.can_learn):
				button.draw_texture_rect(S.glyph("lock"), Rect2(button.size.x - 19, 4, 15, 15), false)
		)
		cards[id] = button
	graph.draw.connect(func():
		var band_parents := {}
		for entry: Dictionary in catalog:
			var before := str(entry.prerequisite)
			if before.is_empty() or not cards.has(before):
				continue
			var sp: Vector2i = positions.get(before, Vector2i.ZERO)
			var tp: Vector2i = positions.get(str(entry.id), Vector2i.ZERO)
			if sp.y == tp.y or sp.x == tp.x:
				continue
			var band := "%d:%d" % [sp.y, tp.y]
			if not band_parents.has(band):
				band_parents[band] = []
			if before not in band_parents[band]:
				band_parents[band].append(before)
		for band in band_parents:
			band_parents[band].sort_custom(func(a_id, b_id): return int(positions[a_id].x) < int(positions[b_id].x))
		for entry: Dictionary in catalog:
			var before := str(entry.prerequisite)
			if before.is_empty() or not cards.has(before):
				continue
			var source: Button = cards[before]
			var target: Button = cards[str(entry.id)]
			var sc := source.position + source.size * 0.5
			var tc := target.position + target.size * 0.5
			var tone := S.MINT if int(entry.rank) > 0 else S.LINE
			if absf(tc.y - sc.y) < 12.0:
				var a := Vector2(source.position.x + source.size.x, sc.y) if tc.x > sc.x else Vector2(source.position.x, sc.y)
				var b := Vector2(target.position.x, tc.y) if tc.x > sc.x else Vector2(target.position.x + target.size.x, tc.y)
				graph.draw_line(a, b, tone, 2.0, true)
			else:
				var a := Vector2(sc.x, source.position.y + source.size.y) if tc.y > sc.y else Vector2(sc.x, source.position.y)
				var b := Vector2(tc.x, target.position.y) if tc.y > sc.y else Vector2(tc.x, target.position.y + target.size.y)
				if absf(tc.x - sc.x) < 12.0:
					graph.draw_line(a, b, tone, 2.0, true)
				else:
					var sp: Vector2i = positions.get(before, Vector2i.ZERO)
					var tp: Vector2i = positions.get(str(entry.id), Vector2i.ZERO)
					var band := "%d:%d" % [sp.y, tp.y]
					var plist: Array = band_parents.get(band, [before])
					var lane_idx := maxi(0, plist.find(before))
					var t := float(lane_idx + 1) / float(plist.size() + 1)
					var mid := lerpf(a.y, b.y, t)
					graph.draw_polyline(PackedVector2Array([a, Vector2(a.x, mid), Vector2(b.x, mid), b]), tone, 2.0, true)
	)
	var arrange := func():
		var gap_x := 8.0
		var usable_w := maxf(float(cols) * 68.0, graph.size.x - 8.0)
		var card_w := clampf((usable_w - gap_x * float(cols - 1)) / float(cols), 66.0, 112.0)
		var total_w := card_w * float(cols) + gap_x * float(cols - 1)
		var ox := maxf(0.0, (graph.size.x - total_w) * 0.5)
		for id in cards:
			var grid_pos: Vector2i = positions.get(id, Vector2i.ZERO)
			var button: Button = cards[id]
			button.size = Vector2(card_w, card_h)
			button.custom_minimum_size = Vector2(card_w, card_h)
			button.position = Vector2(ox + float(grid_pos.x) * (card_w + gap_x), 4.0 + float(grid_pos.y) * (card_h + gap_y))
		graph.queue_redraw()
	graph.resized.connect(arrange)
	arrange.call_deferred()

static func _select(hud, id: String) -> void:
	hud.selected_skill = id
	hud._render()
