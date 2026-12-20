extends RefCounted

const S = preload("res://scripts/hud_style.gd")
const Graph = preload("res://scripts/hud_skill_graph.gd")
const Growth = preload("res://data/progression.gd")
const SLOT_ACTIONS = ["hook", "spin", "slam", "skill_4"]
const ATTRIBUTES = Growth.ATTRIBUTES

static func stats_text(stats: Dictionary) -> String:
	return S.t("hero_stats") % [int(stats.get("atk", 0)), int(stats.get("defense", 0)), int(stats.get("max_hp", 100)), int(stats.get("crit", 0)), float(stats.get("speed", 0))]

static func render(hud) -> void:
	var growth: Dictionary = hud.info.get("progression", {})
	var summary: HBoxContainer = hud._row(hud.body, 14)
	hud._image(summary, "res://assets/ui/glyphs/experience.svg", Vector2(28, 28))
	var level: Label = hud._label(summary, Growth.caption("JOB_" + str(growth.get("job", "warrior"))) + " · " + S.t("level") % int(growth.get("level", 1)), 23, S.GOLD, true)
	level.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var current := int(growth.get("xp", 0))
	var next := int(growth.get("xp_next", 0))
	hud._label(summary, "%d / %d" % [current, next], 16, S.PAPER).tooltip_text = S.t("xp_progress") % [current, next]
	hud._meter(hud.body, current, next, S.GOLD)
	var points := int(growth.get("skill_points", 0))
	var stat_points := int(growth.get("stat_points", 0))
	var cur_tab := str(hud.section)
	if cur_tab not in ["tree", "job", "attributes"]:
		cur_tab = "tree"
	hud._tabs(
		[S.t("skill_tab_shared") % points, S.t("skill_tab_job"), S.t("attributes_tab") % stat_points],
		["tree", "job", "attributes"],
		cur_tab
	)
	if cur_tab == "attributes":
		_attributes(hud, growth, stat_points)
	else:
		_tree(hud, growth, "job" if cur_tab == "job" else "shared")

static func _attributes(hud, growth: Dictionary, points: int) -> void:
	var totals: Dictionary = hud.info.get("stats", {})
	for id in ATTRIBUTES:
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", S.box(S.DEEP, S.LINE, 1, 5))
		hud.body.add_child(card)
		var row: HBoxContainer = hud._row(card, 14)
		var image: TextureRect = hud._image(row, "", Vector2(52, 52))
		image.texture = S.glyph("staff" if id == "intelligence" else id)
		var col: VBoxContainer = hud._col(row, 1)
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var value := int(growth.get("attributes", {}).get(id, 0))
		hud._label(col, "%s   %d" % [Growth.caption(id) if id == "intelligence" else S.t(id), value], 21, S.PAPER, true)
		hud._label(col, S.t("vitality_gain") if id == "vitality" else Growth.caption(id + "_gain"), 16, S.MUTED, false, true)
		hud._button(row, S.t("allocate"), hud._act.bind("allocate_stat", {"stat": id}), "Allocate" + id, false, points < 1)
	hud._label(hud.body, S.t("combat_stats"), 17, S.GOLD, true)
	hud.Shell.stats(hud, hud.body, totals)
	hud._label(hud.body, Growth.caption("MAGIC_TOTALS") % [int(totals.get("spell_power", 0)), int(totals.get("max_mp", 30))], 16, S.MUTED)

static func _select(hud, id: String) -> void:
	hud.selected_skill = id
	hud._render()

static func _tree(hud, growth: Dictionary, tab: String) -> void:
	var full_catalog: Array = growth.get("catalog", [])
	if full_catalog.is_empty():
		return
	var catalog: Array = []
	var by_id := {}
	for entry: Dictionary in full_catalog:
		by_id[str(entry.id)] = entry
		if str(entry.get("tab", "shared")) == tab:
			catalog.append(entry)
	if catalog.is_empty():
		return
	var selected: Dictionary = catalog[0]
	for entry: Dictionary in catalog:
		if str(entry.id) == str(hud.selected_skill):
			selected = entry
			break
	hud.selected_skill = str(selected.id)
	var sides: Array = [hud.body, hud.body] if hud.content_width() < 780 else hud._columns()
	var list: Control = sides[0]
	var detail: Control = sides[1]
	Graph.render(hud, list, catalog, str(selected.id), tab)
	_loadout(hud, list, growth, selected)
	var header: HBoxContainer = hud._row(detail, 10)
	var id := str(selected.id)
	var name_label: Label = hud._label(header, selected.name, 23, S.PAPER, true, true)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var rank := int(selected.rank)
	var maximum := int(selected.max_rank)
	hud.Shell.rank_marks(hud, detail, rank, maximum)
	if rank < maximum:
		var caption := S.t("learn" if rank == 0 else "upgrade") % int(selected.cost)
		hud._button(detail, caption, hud._act.bind("learn_skill", {"skill": id}), "LearnSkill", true, not bool(selected.can_learn))
	var demonstration: HBoxContainer = hud._row(detail, 8)
	var crest: TextureRect = hud._image(demonstration, "", Vector2(146, 196))
	crest.texture = S.skill_art(id)
	crest.name = "SkillIllustration"
	var build: Dictionary = hud._preview_build()
	var ranks: Dictionary = build.get("progression", {}).get("ranks", {}).duplicate()
	ranks[id] = maxi(1, int(selected.rank))
	build.progression.ranks = ranks
	var preview = hud.take_preview("skill", build, id)
	preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	demonstration.add_child(preview)
	hud._label(detail, S.t("preview_unlearned" if int(selected.rank) == 0 else "preview_caption"), 14, S.MUTED, false, true)
	hud._button(detail, S.t("preview_cast"), preview.replay, "ReplaySkill")
	hud._label(detail, str(selected.description), 16, S.PAPER, false, true)
	if rank < maximum:
		var damage := S.t("rank_first") % int(selected.next_damage_percent) if rank == 0 else S.t("rank_gain") % [int(selected.damage_percent), int(selected.next_damage_percent)]
		hud._label(detail, damage, 15, S.MUTED, false, true)
		var requirement := S.t("learn_level") % int(selected.level_required)
		var parent_id := str(selected.prerequisite)
		if not parent_id.is_empty() and by_id.has(parent_id):
			requirement += "   ·   " + S.t("learn_parent") % str(by_id[parent_id].name)
		hud._label(detail, requirement, 15, S.MUTED, false, true)
	elif maximum > 1:
		hud._label(detail, S.t("rank_max") % int(selected.damage_percent), 16, S.MINT, false, true)

static func _loadout(hud, parent: Control, growth: Dictionary, selected: Dictionary) -> void:
	hud._label(parent, S.t("assign_slot"), 15, S.GOLD, true)
	var loadout: Array = growth.get("loadout", ["", "", "", ""])
	var slots: HBoxContainer = hud._row(parent, 5)
	var id := str(selected.id)
	var ts := float(hud.prefs.prefs.text_scale)
	var label_h := roundi(20.0 * ts)
	for index in SLOT_ACTIONS.size():
		var key := S.binding(SLOT_ACTIONS[index])
		var assigned := str(loadout[index]) if index < loadout.size() else ""
		var b: Button = hud._button(slots, "", hud._act.bind("equip_skill", {"slot": index, "skill": id}), "Assign%d" % index, assigned == id, int(selected.rank) == 0)
		b.icon = S.skill_art(assigned) if not assigned.is_empty() else S.glyph("skill_point")
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.add_theme_constant_override("icon_max_width", 36)
		b.custom_minimum_size = Vector2(64, roundi(70.0 + label_h))
		for state in ["normal", "hover", "pressed", "disabled"]:
			var style := b.get_theme_stylebox(state).duplicate() as StyleBoxFlat
			style.content_margin_bottom = label_h + 6
			b.add_theme_stylebox_override(state, style)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.tooltip_text = S.t("assign_hint") % [key, selected.name]
		b.accessibility_name = b.tooltip_text
		var badge: Label = hud._label(b, key, 12, S.GOLD, true)
		badge.position = Vector2(6, 2)
		var name_label: Label = hud._label(b, S.skill_label(assigned) if not assigned.is_empty() else S.t("empty_slot"), 11, S.PAPER)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.clip_text = true
		name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		name_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		name_label.offset_top = -(label_h + 4)
		name_label.offset_bottom = -3
	var worn_index := loadout.find(id)
	if worn_index >= 0 and worn_index < SLOT_ACTIONS.size():
		hud._button(parent, S.t("clear_slot") % S.binding(SLOT_ACTIONS[worn_index]), hud._act.bind("equip_skill", {"slot": worn_index, "skill": ""}), "ClearSkill")
