extends Control

const MapText=preload("res://data/map_ko.tres")
var hero: Node3D
var director
var world
var text_scale := 1.0
var avoid_control: Control = null
var avoid_rects_provider: Callable

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _process(_delta: float) -> void:
	if visible and is_instance_valid(director) and is_instance_valid(hero):
		queue_redraw()

func _draw() -> void:
	if not is_instance_valid(director) or not is_instance_valid(hero):
		return
	var camera:=get_viewport().get_camera_3d()
	if not camera: return
	var home:Vector3=world.entry_point()
	if hero.global_position.distance_to(home)>12.0:
		_arrow(camera,home,MapText.get_message("return_marker"),Color("#a9dfc9"),.24)
	if director.boss_key.is_empty():
		if is_instance_valid(director.get("named_boss")):
			var nb: Node3D = director.named_boss
			if hero.global_position.distance_to(nb.global_position) >= 5.0:
				_arrow(camera, nb.global_position, tr("FIELD_TARGET_NAMED"), Color("#e2a8ff"), 0.33)
		return
	var target:Vector3=director.boss.global_position if is_instance_valid(director.boss) else world.boss_point()
	if hero.global_position.distance_to(target)>=5:
		var title:=tr("FIELD_TARGET_MINI") if director.state.phase=="mini" else tr("FIELD_TARGET_BOSS")
		_arrow(camera,target,title,Color("#ffe5a0"),.33)

func compute_arrow_layout(direction: Vector2, title: String, distance: int, reach: float) -> Dictionary:
	var dir := direction.normalized()
	if dir.length_squared() < 0.001:
		dir = Vector2.UP
	var font := get_theme_default_font()
	var px := roundi(13.0 * text_scale)
	var radius := 12.0 * minf(text_scale, 1.3)
	var caption := "%s  %dm" % [title, distance]
	var width := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var origin := size * 0.5
	var center := origin + dir * minf(size.y * reach, 640.0 * reach)
	var min_x := maxf(width * 0.5 + 16.0, radius + 14.0)
	var max_x := maxf(min_x, size.x - min_x)
	var min_y := maxf(135.0 * text_scale, radius + 16.0)
	var max_y := maxf(min_y, size.y - (108.0 * text_scale + px))
	center = Vector2(clampf(center.x, min_x, max_x), clampf(center.y, min_y, max_y))
	var desc := font.get_descent(px) if font != null else 3.0
	var make_box := func(pt: Vector2) -> Dictionary:
		var b_pos := pt + Vector2(-width * 0.5, radius + px + 4.0)
		var l := minf(pt.x - radius, b_pos.x - 4.0)
		var r := maxf(pt.x + radius, b_pos.x + width + 4.0)
		var t := pt.y - radius
		var bt := b_pos.y + desc + 2.0
		return {"base": b_pos, "box": Rect2(l, t, r - l, bt - t)}
	var geom: Dictionary = make_box.call(center)
	var base: Vector2 = geom.base
	var box: Rect2 = geom.box
	var avoid_list: Array[Rect2] = []
	if avoid_rects_provider.is_valid():
		var provided: Variant = avoid_rects_provider.call()
		if provided is Array:
			for item in provided:
				if item is Rect2 and (item as Rect2).size.x > 0.0 and (item as Rect2).size.y > 0.0:
					avoid_list.append((item as Rect2).grow(6.0))
	elif is_instance_valid(avoid_control) and avoid_control.visible:
		avoid_list.append(avoid_control.get_global_rect().grow(6.0))
	var half_ext := maxf(radius + 2.0, width * 0.5 + 4.0)
	var hits_any := func(r: Rect2) -> bool:
		for other: Rect2 in avoid_list:
			if r.intersects(other):
				return true
		return false
	for _pass in 6:
		var moved := false
		for ar: Rect2 in avoid_list:
			if not box.intersects(ar):
				continue
			moved = true
			var centered := absf(ar.get_center().x - size.x * 0.5) < 40.0
			var try_x := center.x
			var got_h := false
			if centered:
				var left_try := ar.position.x - half_ext
				var right_try := ar.end.x + half_ext
				var cands: Array = [left_try, right_try] if center.x <= ar.get_center().x else [right_try, left_try]
				for raw_cx in cands:
					var cx := float(raw_cx)
					if cx >= min_x and cx <= max_x:
						var cg: Dictionary = make_box.call(Vector2(cx, center.y))
						if not hits_any.call(cg.box):
							try_x = cx
							got_h = true
							break
			elif ar.get_center().x >= size.x * 0.5:
				var lshift := clampf(ar.position.x - half_ext, min_x, max_x)
				var lg: Dictionary = make_box.call(Vector2(lshift, center.y))
				if not hits_any.call(lg.box):
					try_x = lshift
					got_h = true
			else:
				var right_shift := ar.end.x + half_ext
				if right_shift <= max_x:
					var rg: Dictionary = make_box.call(Vector2(right_shift, center.y))
					if not hits_any.call(rg.box):
						try_x = right_shift
						got_h = true
			if got_h:
				center.x = try_x
			# DBG-F088: 수평 이동 직후 box를 재계산해 불필요한 수직 하향 점프를 차단한다.
			geom = make_box.call(center)
			base = geom.base
			box = geom.box
			if box.intersects(ar):
				var down_try := ar.end.y + radius + 4.0
				var up_try := ar.position.y - (box.end.y - center.y) - 4.0
				if down_try <= max_y:
					center.y = down_try
				elif up_try >= radius + 8.0:
					center.y = up_try
				geom = make_box.call(center)
				base = geom.base
				box = geom.box
		if not moved:
			break
	return {"center": center, "base": base, "rect": box, "direction": dir, "width": width, "px": px, "radius": radius, "caption": caption}

func _arrow(camera:Camera3D,target:Vector3,title:String,tint:Color,reach:float) -> void:
	var direction:=(camera.unproject_position(target)-camera.unproject_position(hero.global_position)).normalized()
	var distance:=roundi(hero.global_position.distance_to(target))
	var l := compute_arrow_layout(direction, title, distance, reach)
	var center: Vector2 = l.center
	var radius: float = l.radius
	var dir: Vector2 = l.direction
	var font := get_theme_default_font()
	var px: int = l.px
	var caption: String = l.caption
	var base: Vector2 = l.base
	draw_circle(center, radius + 1.0, Color("#23332fee"), true, -1, true)
	draw_arc(center, radius, 0, TAU, 28, tint, 1.3, true)
	var normal := dir.orthogonal()
	draw_colored_polygon(PackedVector2Array([center + dir * (radius * 0.58), center - dir * (radius * 0.34) + normal * (radius * 0.34), center - dir * (radius * 0.34) - normal * (radius * 0.34)]), tint)
	draw_string_outline(font, base, caption, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 4, Color("#25312b"))
	draw_string(font, base, caption, HORIZONTAL_ALIGNMENT_LEFT, -1, px, tint)
