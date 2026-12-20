extends Control

const S = preload("res://scripts/hud_style.gd")
const Monsters = preload("res://data/monsters.gd")
const SKILLS = ["attack", "dodge", "hook", "spin", "slam", "skill_4"]
const CONSUMABLES = ["use_potion", "use_item_2", "use_item_3"]
const ACTION_GAP := 4.0
var info: Dictionary = {}
var text_scale := 1.0
var message := ""
var keys: Dictionary = {}
var body_font: Font
var title_font: FontVariation
var factor := 1.0
var view := Vector2.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	body_font = S.font_weight(get_theme_default_font(),460)
	title_font = S.font_weight(get_theme_default_font(),730)
	rebuild_keys()

func rebuild_keys() -> void:
	for action in SKILLS + CONSUMABLES + ["inventory","skills","interact","move_left","move_right","move_up","move_down"]:
		keys[action] = S.binding(action)
	queue_redraw()

func _type(value: String, x: float, y: float, points: int, tint: Color, width := -1.0, align := HORIZONTAL_ALIGNMENT_LEFT, bold := false) -> void:
	var font: Font = title_font if bold else body_font
	var px := maxi(10,roundi(points * text_scale))
	if width > 0 and font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x > width:
		while value.length() > 1 and font.get_string_size(value+"…",HORIZONTAL_ALIGNMENT_LEFT,-1,px).x > width:
			value = value.left(-1)
		value += "…"
	draw_string(font, Vector2(x,y+font.get_ascent(px)), value, align, width, px, tint)

func _plate(r: Rect2, bg: Color, edge: Color, cut := 7.0) -> void:
	var a := r.position
	var b := r.end
	var p := PackedVector2Array([a+Vector2(cut,0),Vector2(b.x,a.y),b-Vector2(0,cut),b-Vector2(cut,0),Vector2(a.x,b.y),a+Vector2(0,cut)])
	draw_colored_polygon(p,bg)
	p.append(p[0])
	draw_polyline(p,edge,1.3,true)

func _rule(a: Vector2, b: Vector2, color: Color) -> void:
	draw_line(a,b,color,1.2,true)

func _draw() -> void:
	if not body_font or size.x < 1: return
	factor = clampf(size.y / 720.0, 0.86, 1.35)
	view = size / factor
	draw_set_transform(Vector2.ZERO,0,factor*Vector2.ONE)
	var margin := clampf(view.x * 0.023,16,38)
	var narrow := view.x < 1020
	_hero(margin, margin)
	_location(margin,narrow)
	_boss(margin)
	_skills()
	_controls(margin, narrow)
	var service := str(info.get("service",""))
	if not service.is_empty():
		var label := "%s   %s" % [keys.get("interact","F"),S.t("service_"+service)]
		if info.get("service_blocked",false):
			label = S.t("waypoint_service_wait" if service == "waypoint" else "field_service_wait")
		var w := maxf(160.0,body_font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,roundi(17*text_scale)).x+50)
		var r := Rect2((view.x-w)*0.5,view.y-143*text_scale,w,37*text_scale)
		_plate(r,S.INK,S.GOLD,5)
		_type(label,r.position.x,r.position.y+5,17,S.PAPER,w,HORIZONTAL_ALIGNMENT_CENTER,true)
	if not message.is_empty():
		var lines := message.split("\n",false)
		var w := 220.0
		for line in lines:
			w = maxf(w,body_font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,roundi(17*text_scale)).x+38)
		w = minf(view.x-40,w)
		var row_height := 26.0*text_scale
		var y := view.y - (199 if not service.is_empty() else 146)*text_scale - row_height*(lines.size()-1)
		_plate(Rect2((view.x-w)*0.5,y,w,37*text_scale+row_height*(lines.size()-1)),S.DEEP,S.BRASS)
		for i in range(lines.size()):
			_type(lines[i],(view.x-w)*0.5+14,y+4+i*row_height,17,S.GOLD,w-28,HORIZONTAL_ALIGNMENT_CENTER)

const MAX_STATUS_ROWS := 2

func _hero_width(v_size: Vector2) -> float:
	return minf(304.0 + (text_scale - 1.0) * 78.0, v_size.x * 0.43)

func _status_pill_layout(x: float, y: float, w: float) -> Dictionary:
	var statuses: Array = info.get("active_statuses", [])
	var items: Array[Dictionary] = []
	if statuses.is_empty():
		return {"items": items, "rows": 0, "overflow": 0}
	var pill_h := 22.0 * text_scale
	var row_gap := 4.0 * text_scale
	var max_x := x + w - 10.0
	var font_px := maxi(10, roundi(11.0 * text_scale))
	var px := x + 10.0
	var row := 0
	var overflow := 0
	for i in statuses.size():
		var st: Dictionary = statuses[i]
		var rem := float(st.get("remaining", 0.0))
		var st_txt := ("%ds" % ceili(rem)) if int(st.get("shield", 0)) <= 0 else str(int(st.get("shield", 0)))
		var tw := body_font.get_string_size(st_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, font_px).x if body_font else float(st_txt.length() * 8)
		var pw := 20.0 * text_scale + tw + 8.0
		var has_more_after := (i + 1) < statuses.size()
		var more_txt := "+%d" % (statuses.size() - i)
		var more_w := 14.0 + (body_font.get_string_size(more_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, font_px).x if body_font else 20.0)
		var limit_x := (max_x - more_w - 4.0) if (row == MAX_STATUS_ROWS - 1 and has_more_after) else max_x
		if px + pw > limit_x:
			if row + 1 < MAX_STATUS_ROWS and px > x + 10.0:
				row += 1
				px = x + 10.0
				limit_x = (max_x - more_w - 4.0) if (row == MAX_STATUS_ROWS - 1 and has_more_after) else max_x
			else:
				overflow = statuses.size() - i
				var ov_txt := "+%d" % overflow
				var ov_tw := body_font.get_string_size(ov_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, font_px).x if body_font else 20.0
				var ov_w := minf(max_x - px, ov_tw + 14.0)
				items.append({"overflow": true, "rect": Rect2(px, y + 142.0 * text_scale + float(row) * (pill_h + row_gap), maxf(24.0, ov_w), pill_h), "text": ov_txt, "color": S.GOLD, "glyph": ""})
				break
		items.append({"overflow": false, "rect": Rect2(px, y + 142.0 * text_scale + float(row) * (pill_h + row_gap), pw, pill_h), "text": st_txt, "color": st.get("color", S.GOLD), "glyph": str(st.get("glyph", "status_shield"))})
		px += pw + 4.0
	return {"items": items, "rows": row + 1, "overflow": overflow}

func hero_height() -> float:
	var statuses: Array = info.get("active_statuses", [])
	if statuses.is_empty():
		return 144.0 * text_scale
	var frame := size if size.x >= 1.0 else Vector2(1280.0, 720.0)
	var f := clampf(frame.y / 720.0, 0.86, 1.35)
	var v := frame / f
	var margin := clampf(v.x * 0.023, 16.0, 38.0)
	var layout := _status_pill_layout(margin, margin, _hero_width(v))
	var rows := int(layout.rows)
	if rows >= 2:
		return 198.0 * text_scale
	return 172.0 * text_scale

func hero_rect(frame: Vector2) -> Rect2:
	var f := clampf(frame.y / 720.0, 0.86, 1.35)
	var v := frame / f
	var margin := clampf(v.x * 0.023, 16.0, 38.0)
	var w := _hero_width(v)
	var statuses: Array = info.get("active_statuses", [])
	var h := 144.0 * text_scale
	if not statuses.is_empty():
		var rows := int(_status_pill_layout(margin, margin, w).rows)
		h = (198.0 if rows >= 2 else 172.0) * text_scale
	return Rect2(Vector2(margin, margin) * f, Vector2(w, h) * f)

func _hero(x: float, y: float) -> void:
	var h := hero_height()
	var w := _hero_width(view)
	_plate(Rect2(x,y,w,h),S.DEEP,S.LINE)
	_rule(Vector2(x+10,y),Vector2(x+w*0.5,y),S.GOLD)
	var center := Vector2(x+37,y+42*text_scale)
	var outer := PackedVector2Array([center+Vector2(0,-26),center+Vector2(24,-12),center+Vector2(21,14),center+Vector2(0,27),center+Vector2(-21,14),center+Vector2(-24,-12)])
	draw_colored_polygon(outer,S.RAISED)
	outer.append(outer[0])
	draw_polyline(outer,S.BRASS,2,true)
	var portrait := S.texture("res://assets/ui/portraits/hero.png")
	if portrait:
		draw_texture_rect(portrait,Rect2(center-Vector2(21,23),Vector2(42,46)),false)
	else:
		S.icon(self,"attack",center-Vector2(17,17),34,S.GOLD)
	var left := x+72
	var width := w-88
	var growth: Dictionary = info.get("progression",{})
	_type(preload("res://data/progression.gd").caption("JOB_"+str(growth.get("job","warrior"))),left,y+4,21,S.PAPER,width*0.70,HORIZONTAL_ALIGNMENT_LEFT,true)
	_type(S.t("level")%int(growth.get("level",1)),x+3,center.y+27,12,S.GOLD,68,HORIZONTAL_ALIGNMENT_CENTER,true)
	var gold_text := str(info.get("coins",0))
	var gw := body_font.get_string_size(gold_text,HORIZONTAL_ALIGNMENT_LEFT,-1,roundi(16*text_scale)).x
	if gw < width*0.5:
		S.icon(self,"coin",Vector2(x+w-gw-36,y+13),15,S.GOLD)
		_type(gold_text,x+w-gw-16,y+7,16,S.GOLD)
	var hp := int(info.get("hp",100))
	var maximum := maxi(1,int(info.get("max_hp",100)))
	var shield := int(info.get("shield",0))
	var bar_y := y+55*text_scale
	draw_rect(Rect2(left,bar_y,width,7),S.RAISED)
	draw_rect(Rect2(left,bar_y,width*clampf(float(hp)/maximum,0,1),7),S.MINT if hp > maximum*0.3 else S.HOT)
	if shield > 0:
		var sh_w := width * clampf(float(shield) / float(maximum), 0.0, 1.0)
		draw_rect(Rect2(left, bar_y, sh_w, 3), Color("#6ed0d8"))
	for n in range(1,5):
		_rule(Vector2(left+width*n/5.0,bar_y+1),Vector2(left+width*n/5.0,bar_y+7),S.DEEP)
	_type(S.t("hp"),left,y+32*text_scale,14,S.MUTED)
	var hp_txt := ("%d (+%d) / %d" % [hp, shield, maximum]) if shield > 0 else ("%d / %d" % [hp, maximum])
	_type(hp_txt,left,y+32*text_scale,14,Color("#9ef0f7") if shield > 0 else S.PAPER,width,HORIZONTAL_ALIGNMENT_RIGHT,true)
	var xp := int(growth.get("xp",0))
	var xp_next := int(growth.get("xp_next",0))
	var mp_now := int(info.get("mp",0))
	var mp_max := maxi(1,int(info.get("max_mp",30)))
	var mp_y := y+94*text_scale
	_type(preload("res://data/progression.gd").caption("MANA"),left,y+68*text_scale,14,S.MUTED)
	_type("%d / %d"%[mp_now,mp_max],left,y+68*text_scale,14,S.PAPER,width,HORIZONTAL_ALIGNMENT_RIGHT,true)
	draw_rect(Rect2(left,mp_y,width,4),S.RAISED)
	draw_rect(Rect2(left,mp_y,width*clampf(float(mp_now)/mp_max,0,1),4),Color("#80c5e3"))
	var xp_y := y+127*text_scale
	_type(S.t("xp"),left,y+101*text_scale,14,S.MUTED)
	_type("%d / %d" % [xp,xp_next],left,y+101*text_scale,14,S.GOLD,width,HORIZONTAL_ALIGNMENT_RIGHT,true)
	draw_rect(Rect2(left,xp_y,width,4),S.RAISED)
	draw_rect(Rect2(left,xp_y,width*clampf(float(xp)/maxi(xp_next,1),0,1),4),S.GOLD)
	var pill_layout := _status_pill_layout(x, y, w)
	for entry: Dictionary in pill_layout.items:
		var pr: Rect2 = entry.rect
		var col: Color = entry.color
		var is_ov := bool(entry.overflow)
		_plate(pr, S.INK, col, 3.0)
		if is_ov:
			_type(str(entry.text), pr.position.x, pr.position.y + 2.0, 11, col, pr.size.x, HORIZONTAL_ALIGNMENT_CENTER, true)
		else:
			var icon_tex := S.glyph(str(entry.glyph))
			if icon_tex:
				draw_texture_rect(icon_tex, Rect2(pr.position.x + 3.0, pr.position.y + 3.0, pr.size.y - 6.0, pr.size.y - 6.0), false)
			_type(str(entry.text), pr.position.x + pr.size.y - 1.0, pr.position.y + 2.0, 11, col, pr.size.x - pr.size.y, HORIZONTAL_ALIGNMENT_LEFT, true)

func _location(margin: float, narrow: bool) -> void:
	var region := int(info.get("region",-1))
	var diff := int(info.get("difficulty",0))
	var interior_name := str(info.get("interior_name",""))
	var in_interior := region < 0 and not interior_name.is_empty()
	var buff_id := str(info.get("inn_buff",{}).get("id",""))
	var has_buff := not buff_id.is_empty()
	var w := minf(304+(text_scale-1)*150,view.x*(0.48 if narrow else 0.42))
	var x := view.x-margin-w
	var y := margin
	var world: Dictionary = info.get("world",{})
	var h := _location_height()
	var accent: Color = S.GOLD if region < 0 else S.GEO[clampi(region,0,5)]
	_plate(Rect2(x,y,w,h),S.DEEP,S.LINE)
	_rule(Vector2(x+w*0.55,y),Vector2(x+w,y),accent)
	S.icon(self,"door" if in_interior else ("town" if region < 0 else ("forest" if region == 0 else "pin")),Vector2(x+13,y+13),25,accent)
	var title := interior_name if in_interior else (S.t("town") if region < 0 else S.t("region%d"%region))
	var status := S.t("interior_sub") if in_interior else (S.t("town_sub") if region < 0 else S.t("diff%d"%diff))
	var status_w := body_font.get_string_size(status,HORIZONTAL_ALIGNMENT_LEFT,-1,maxi(10,roundi(14*text_scale))).x
	_type(title,x+47,y+8,21,S.PAPER,maxf(64.0,w-status_w-70.0),HORIZONTAL_ALIGNMENT_LEFT,true)
	_type(status,x+8,y+13,14,accent,w-23,HORIZONTAL_ALIGNMENT_RIGHT)
	var quests: Array = info.get("quests",[])
	var first: Dictionary = quests[0] if not quests.is_empty() else {}
	var hint := S.t("accept_first_hint")
	if first.get("claimed",false):
		hint = S.t("ending") if info.get("ending",false) else S.t("depart_hint")
	elif first.get("accepted",false):
		hint = S.t("claim_hint") if first.get("eligible",false) else S.t("first_hint")
	if region < 0:
		_rule(Vector2(x+13,y+42*text_scale),Vector2(x+w-14,y+42*text_scale),S.LINE)
		S.icon(self,"track",Vector2(x+14,y+50*text_scale),17,accent)
		_type(hint,x+40,y+44*text_scale,16,S.PAPER,w-53)
		if has_buff:
			S.icon(self,"inn",Vector2(x+14,y+76*text_scale),16,S.MINT)
			_type(S.t("inn_buff_badge") % S.t("inn_buff_" + buff_id),x+38,y+72*text_scale,13,S.MINT,w-51,HORIZONTAL_ALIGNMENT_LEFT,true)
		return
	var phase := str(world.get("phase","hunt"))
	var wave_info: Dictionary = info.get("wave", {})
	if not wave_info.is_empty():
		hint = S.t("wave_badge") % [int(wave_info.get("wave", 1)), int(wave_info.get("total", 2))]
	elif phase == "mini":
		var mini_name := str(Monsters.NAMES.get_message(Monsters.display_key(region,"mini",int(world.get("minis",0)))))
		if mini_name.is_empty(): mini_name = S.t("mini%d"%region)
		hint = S.t("mini_hint") % mini_name
	elif phase == "boss": hint = S.t("boss_hint") % S.t("boss%d"%region)
	elif phase == "rest": hint = S.t("rest_hint") % int(world.get("rest",0))
	else: hint = S.t("collect_hint") if region==0 and first.get("accepted",false) and not info.get("first_merge",false) else S.t("hunt_hint")
	_type(hint,x+14,y+43*text_scale,15,S.PAPER,w-28)
	var trace := clampi(int(world.get("trace",0)),0,12)
	var marks := clampi(int(world.get("minis",0)),0,2)
	_type("%s %d/12" % [S.t("track"),trace],x+14,y+68*text_scale,13,S.MUTED,w*0.55)
	_type("%s %d/2" % [S.t("mini_marks"),marks],x+w*0.5,y+68*text_scale,13,accent,w*0.5-14,HORIZONTAL_ALIGNMENT_RIGHT)
	var surface: Dictionary = info.get("terrain",{})
	var terrain := str(surface.get("kind","ground"))
	var blocked := str(surface.get("blocked_kind",""))=="deep"
	if blocked: terrain = "deep"
	var ground_label := S.t("terrain_"+terrain)
	var district := str(info.get("district",""))
	if not district.is_empty(): ground_label = district+"  ·  "+ground_label
	_type(ground_label,x+14,y+95*text_scale,13,S.HOT if blocked else (S.MINT if float(surface.get("speed",1.0))>=1 else S.GOLD),w-28)
	if has_buff:
		S.icon(self,"inn",Vector2(x+14,y+122*text_scale),15,S.MINT)
		_type(S.t("inn_buff_badge") % S.t("inn_buff_" + buff_id),x+36,y+119*text_scale,13,S.MINT,w-50,HORIZONTAL_ALIGNMENT_LEFT,true)
	var seg := (w-38)/12
	for i in range(12):
		draw_rect(Rect2(x+14+i*seg,y+h-10,seg-2.2,3.0),accent if i < trace else S.LINE)

func _location_height() -> float:
	var region := int(info.get("region", -1))
	var has_buff := not str(info.get("inn_buff", {}).get("id", "")).is_empty()
	return ((104.0 if has_buff else 79.0) if region < 0 else (158.0 if has_buff else 135.0)) * text_scale

func _fit_title_px(text: String, max_w: float, base_pt: int, min_px := 11) -> int:
	var font: Font = title_font if title_font != null else body_font
	var px := maxi(min_px, roundi(float(base_pt) * text_scale))
	if font == null or max_w <= 0.0:
		return px
	while px > min_px and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > max_w:
		px -= 1
	return px

func boss_title_fit_px(title: String, frame: Vector2) -> int:
	var ui_scale := clampf(frame.y / 720.0, 0.86, 1.35)
	var virtual_size := frame / ui_scale
	var margin := clampf(virtual_size.x * 0.023, 16.0, 38.0)
	var r := _boss_box(virtual_size, margin)
	return _fit_title_px(title, r.size.x - 14.0, 16, 11)

func _boss_box(vsize: Vector2, margin: float) -> Rect2:
	var width := clampf(vsize.x * 0.29, 235.0, 460.0)
	var x := (vsize.x - width) * 0.5
	var right_edge := vsize.x - margin - minf(304.0 + (text_scale - 1.0) * 150.0, vsize.x * 0.48)
	var y := margin if x >= margin + 318.0 + (text_scale - 1.0) * 78.0 and x + width + 10.0 <= right_edge else margin + maxf(hero_height(), _location_height()) + 8.0
	var h := 47.0 * text_scale
	return Rect2(x, y, width, h)

func boss_rect(frame: Vector2) -> Rect2:
	var boss: Dictionary = info.get("boss", {})
	if boss.is_empty():
		return Rect2()
	var ui_scale := clampf(frame.y / 720.0, 0.86, 1.35)
	var virtual_size := frame / ui_scale
	var margin := clampf(virtual_size.x * 0.023, 16.0, 38.0)
	var r := _boss_box(virtual_size, margin)
	return Rect2(r.position * ui_scale, r.size * ui_scale)

func _boss(margin: float) -> void:
	var boss: Dictionary = info.get("boss",{})
	if boss.is_empty(): return
	var r := _boss_box(view, margin)
	var x := r.position.x
	var y := r.position.y
	var width := r.size.x
	var h := r.size.y
	var is_named := bool(boss.get("is_named", false))
	var phase_num := int(boss.get("phase", 1))
	var affix_txt := str(boss.get("affix", ""))
	var edge := Color("#e2a8ff") if is_named else (Color("#ff6b52") if phase_num >= 2 else S.BRASS)
	_plate(r,S.DEEP,edge)
	var title := str(boss.get("name",""))
	if is_named:
		title = "[%s%s] %s" % [S.t("named_tag"), (" · " + affix_txt) if not affix_txt.is_empty() else "", title]
	elif phase_num >= 2:
		title = "%s · %s" % [title, S.t("boss_phase2")]
	var title_font_use: Font = title_font if title_font != null else body_font
	var title_px := _fit_title_px(title, width - 14.0, 16, 11)
	var draw_title := title
	if title_font_use != null and title_font_use.get_string_size(draw_title, HORIZONTAL_ALIGNMENT_LEFT, -1, title_px).x > width - 14.0:
		while draw_title.length() > 1 and title_font_use.get_string_size(draw_title + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, title_px).x > width - 14.0:
			draw_title = draw_title.left(-1)
		draw_title += "…"
	if title_font_use != null:
		var ty := y + maxf(3.0, (h - 14.0 - float(title_px)) * 0.5)
		draw_string(title_font_use, Vector2(x + 7.0, ty + title_font_use.get_ascent(title_px)), draw_title, HORIZONTAL_ALIGNMENT_CENTER, width - 14.0, title_px, Color("#e8bdff") if is_named else S.GOLD)
	var max_hp := maxf(1.0, float(boss.get("max_hp", 1)))
	var ratio := clampf(float(boss.get("hp", 0)) / max_hp, 0.0, 1.0)
	var shield_val := float(boss.get("shield", 0))
	var bar_w := width - 22.0
	var bar_y := y + h - 12.0
	draw_rect(Rect2(x+11,bar_y,bar_w,6.0),S.RAISED)
	draw_rect(Rect2(x+11,bar_y,bar_w*ratio,6.0),Color("#c988f5") if is_named else (Color("#ff5d47") if phase_num >= 2 else S.HOT))
	if shield_val > 0.0:
		var s_ratio := clampf(shield_val / max_hp, 0.0, 1.0)
		draw_rect(Rect2(x+11,bar_y,bar_w*s_ratio,2.5),Color("#6ed0d8"))

func location_rect(frame: Vector2) -> Rect2:
	var ui_scale := clampf(frame.y / 720.0, 0.86, 1.35)
	var virtual_size := frame / ui_scale
	var margin := clampf(virtual_size.x * 0.023, 16.0, 38.0)
	var narrow := virtual_size.x < 1020.0
	var w := minf(304.0 + (text_scale - 1.0) * 150.0, virtual_size.x * (0.48 if narrow else 0.42))
	var h := _location_height()
	return Rect2(Vector2(virtual_size.x - margin - w, margin) * ui_scale, Vector2(w, h) * ui_scale)

func skill_row_rect(frame: Vector2) -> Rect2:
	var ui_scale := clampf(frame.y / 720.0, 0.86, 1.35)
	var virtual_size := frame/ui_scale
	var slots := SKILLS.size() + CONSUMABLES.size()
	var gaps := ACTION_GAP * (slots - 1)
	var max_tile := 96.0 + 36.0 * (text_scale - 1.0)
	var width := minf((virtual_size.x - 26.0 - gaps) / float(slots), max_tile)
	var w := width * float(slots) + gaps
	var h := 74.0 + 28.0*(text_scale-1)
	return Rect2(Vector2((virtual_size.x-w)*0.5,virtual_size.y-h-18)*ui_scale,Vector2(w,h)*ui_scale)

func _fit_font_px(text: String, max_w: float, base_pt: int) -> int:
	var px := maxi(10, roundi(float(base_pt) * text_scale))
	if body_font == null or max_w <= 0.0:
		return px
	while px > 10 and body_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > max_w:
		px -= 1
	return px

func _draw_fitted_label(value: String, x: float, y: float, base_pt: int, tint: Color, width: float) -> void:
	var px := _fit_font_px(value, width, base_pt)
	var out := value
	if body_font != null and body_font.get_string_size(out, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > width:
		while out.length() > 1 and body_font.get_string_size(out + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > width:
			out = out.left(-1)
		out += "…"
	draw_string(body_font, Vector2(x, y + body_font.get_ascent(px)), out, HORIZONTAL_ALIGNMENT_CENTER, width, px, tint)

func skill_slot_metrics(frame: Vector2, index: int) -> Dictionary:
	var ui_scale := clampf(frame.y / 720.0, 0.86, 1.35)
	var rect := skill_row_rect(frame)
	var total_slots := SKILLS.size() + CONSUMABLES.size()
	var width := (rect.size.x / ui_scale - ACTION_GAP * float(total_slots - 1)) / float(total_slots)
	var h := rect.size.y / ui_scale
	var y := rect.position.y / ui_scale
	var start := rect.position.x / ui_scale
	var x := start + float(index) * (width + ACTION_GAP)
	var action: String = SKILLS[index] if index < SKILLS.size() else CONSUMABLES[index - SKILLS.size()]
	var key: String = str(keys.get(action, str(index - SKILLS.size() + 1) if index >= SKILLS.size() else ""))
	var cap_px := roundi(11.0 * minf(text_scale, 1.25))
	var cap_tw := body_font.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, cap_px).x if body_font else float(key.length() * 7)
	var cap_w := minf(width * 0.46, maxf(17.0, cap_tw + 6.0))
	var cap_h := float(cap_px + 5)
	var keycap := Rect2(x + 4.0, y + 4.0, cap_w, cap_h)
	var label_y := y + h - roundi(22.0 * text_scale) - 5.0
	var cd_y := y + 4.0 + cap_h + 2.0
	var cd_h := maxf(16.0, label_y - cd_y - 2.0)
	var cd_w := minf(width - 8.0, maxf(42.0, 36.0 * text_scale))
	var cd := Rect2(x + (width - cd_w) * 0.5, cd_y, cd_w, cd_h)
	var label_pt := 14 if width < 92.0 else 15
	return {"tile": Rect2(x, y, width, h), "keycap": keycap, "cd": cd, "label_y": label_y, "label_w": width - 6.0, "label_pt": label_pt, "cap_px": cap_px, "key": key}

func _skills() -> void:
	var rect := skill_row_rect(size)
	var total_slots := SKILLS.size() + CONSUMABLES.size()
	var width := (rect.size.x / factor - ACTION_GAP * float(total_slots - 1)) / float(total_slots)
	var h := rect.size.y/factor
	var y := rect.position.y/factor
	var start := rect.position.x/factor
	var cds: Dictionary = info.get("cooldowns",{})
	var loadout: Array = info.get("progression",{}).get("loadout",["hook","","",""])
	var locked_hint := ""
	for i in range(SKILLS.size()):
		var action: String = SKILLS[i]
		var id := str(loadout[i-2]) if (i>=2 and i-2 < loadout.size()) else (action if i < 2 else "")
		var m := skill_slot_metrics(size, i)
		var x: float = (m.tile as Rect2).position.x
		var locked := id.is_empty()
		var cd := float(cds.get(action,0))
		var tint := S.MUTED if locked else (S.GOLD if i==0 else S.MINT)
		_plate(m.tile,S.INK if locked else S.DEEP,S.LINE if locked else S.BRASS,5)
		if not locked:
			_rule(Vector2(x+6,y),Vector2(x+width-5,y),tint)
		var keycap: Rect2 = m.keycap
		var cap_px: int = int(m.cap_px)
		var cap_h: float = keycap.size.y
		var illustration := S.skill_art(id) if not locked else null
		var icon_sz := minf(36.0, width - 16.0)
		var icon_y := y+6
		if illustration:
			draw_texture_rect(illustration,Rect2(x+(width-icon_sz)*0.5,icon_y,icon_sz,icon_sz),false)
		else:
			var glyph_sz := minf(22.0, width - 16.0)
			var glyph_y := y + cap_h + 6.0
			S.icon(self,"skills" if locked else id,Vector2(x+(width-glyph_sz)*0.5,glyph_y),glyph_sz,tint.darkened(0.35) if locked else tint)
		if locked:
			if (m.tile as Rect2).has_point(get_local_mouse_position()/factor): locked_hint = S.t("empty_skill_hint")%keys.get("skills","K")
		if cd > 0.01 and not locked:
			var cd_rect: Rect2 = m.cd
			draw_rect(cd_rect,Color(S.INK, 0.72))
			var cd_txt := "%.1f" % cd
			var cd_px := _fit_font_px(cd_txt, cd_rect.size.x - 4.0, 14)
			var cd_ty := cd_rect.position.y + (cd_rect.size.y + body_font.get_ascent(cd_px) - body_font.get_descent(cd_px)) * 0.5
			draw_string(title_font, Vector2(cd_rect.position.x, cd_ty), cd_txt, HORIZONTAL_ALIGNMENT_CENTER, cd_rect.size.x, cd_px, S.GOLD)
		draw_rect(keycap,S.RAISED)
		draw_string(body_font,Vector2(keycap.position.x,keycap.position.y+body_font.get_ascent(cap_px)),str(m.key),HORIZONTAL_ALIGNMENT_CENTER,keycap.size.x,cap_px,S.PAPER)
		var skill_name := S.t("empty_slot" if locked else id)
		if i>=2 and not locked:
			var short_name := S.skill_label(id)
			if body_font.get_string_size(skill_name,HORIZONTAL_ALIGNMENT_LEFT,-1,roundi(int(m.label_pt)*text_scale)).x > width-6:
				skill_name = short_name
		_draw_fitted_label(skill_name, x+3, float(m.label_y), int(m.label_pt), tint if not locked else S.MUTED, width-6)
	for c_idx in range(CONSUMABLES.size()):
		var cx := start + float(SKILLS.size() + c_idx) * (width + ACTION_GAP)
		_consumable_slot(Rect2(cx, y, width, h), c_idx)

	if locked_hint!="" and message=="" and str(info.get("service","")).is_empty():
		var hint_width := body_font.get_string_size(locked_hint,HORIZONTAL_ALIGNMENT_LEFT,-1,roundi(16*text_scale)).x+26
		var hint_y := y-44*text_scale
		_plate(Rect2((view.x-hint_width)*0.5,hint_y,hint_width,34*text_scale),S.DEEP,S.BRASS)
		_type(locked_hint,(view.x-hint_width)*0.5+13,hint_y+3,16,S.GOLD,hint_width-26)

func _consumable_slot(rect: Rect2, slot_idx: int) -> void:
	var cons: Dictionary = info.get("consumables", {})
	var slots: Array = cons.get("slots", [])
	var items: Dictionary = cons.get("items", {})
	var item_id := ""
	if slot_idx < slots.size():
		item_id = str(slots[slot_idx])
	elif slot_idx == 0:
		var legacy_p: Dictionary = info.get("potion", {})
		item_id = "hp_potion" if bool(legacy_p.get("assigned", false)) else ""
	var entry: Dictionary = items.get(item_id, {})
	if item_id == "hp_potion" and entry.is_empty():
		var lp: Dictionary = info.get("potion", {})
		entry = {"id":"hp_potion","name":S.t("potion_tab"),"count":int(lp.get("count",0)),"remaining":float(info.get("potion_cooldown",0.0))}
	var assigned := not item_id.is_empty()
	var count := int(entry.get("count", 0))
	var cooldown := float(entry.get("remaining", 0.0))
	var m := skill_slot_metrics(size, SKILLS.size() + slot_idx)
	var x := rect.position.x
	var y := rect.position.y
	var width := rect.size.x
	var tint := S.GOLD if assigned and count > 0 else S.MUTED
	_plate(rect, S.DEEP if assigned else S.INK, S.BRASS if assigned else S.LINE, 5)
	if assigned:
		var picture := S.consumable_glyph(item_id)
		var icon_sz := minf(36.0, width - 16.0)
		if picture:
			draw_texture_rect(picture, Rect2(x + (width - icon_sz) * 0.5, y + 6, icon_sz, icon_sz), false,
				Color.WHITE if count > 0 else Color(1, 1, 1, 0.45))
	var keycap: Rect2 = m.keycap
	var cap_px: int = int(m.cap_px)
	if assigned and cooldown > 0.01:
		var cd_rect: Rect2 = m.cd
		draw_rect(cd_rect, Color(S.INK, 0.72))
		var cd_txt := "%.1f" % cooldown
		var cd_px := _fit_font_px(cd_txt, cd_rect.size.x - 4.0, 14)
		var cd_ty := cd_rect.position.y + (cd_rect.size.y + body_font.get_ascent(cd_px) - body_font.get_descent(cd_px)) * 0.5
		draw_string(title_font, Vector2(cd_rect.position.x, cd_ty), cd_txt, HORIZONTAL_ALIGNMENT_CENTER, cd_rect.size.x, cd_px, S.GOLD)
	draw_rect(keycap, S.RAISED)
	draw_string(body_font, Vector2(keycap.position.x, keycap.position.y + body_font.get_ascent(cap_px)), str(m.key), HORIZONTAL_ALIGNMENT_CENTER, keycap.size.x, cap_px, S.PAPER)
	var title := ("×%d" % count) if assigned else S.t("empty_slot")
	_draw_fitted_label(title, x + 3, float(m.label_y), int(m.label_pt), tint, width - 6)

func _controls(margin: float, narrow: bool) -> void:
	if narrow: return
	var move_keys := "%s%s%s%s" % [keys.get("move_up","W"),keys.get("move_left","A"),keys.get("move_down","S"),keys.get("move_right","D")]
	var w := minf(skill_row_rect(size).position.x / factor - margin - 12,239*text_scale)
	if w < 136: return
	var y := view.y-51*text_scale
	var guide := "%s  %s   ·   %s" % [move_keys,S.t("move"),S.t("aim")]
	if body_font.get_string_size(guide,HORIZONTAL_ALIGNMENT_LEFT,-1,roundi(16*text_scale)).x+20>w:
		guide = "%s  %s" % [move_keys,S.t("move")]
	w = minf(w,body_font.get_string_size(guide,HORIZONTAL_ALIGNMENT_LEFT,-1,roundi(16*text_scale)).x+22)
	_plate(Rect2(margin,y,w,30*text_scale),S.DEEP,S.LINE,4)
	_type(guide,margin+10,y+2,16,S.MUTED,w-20)
