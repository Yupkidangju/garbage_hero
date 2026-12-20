extends "res://scripts/world/props.gd"

const CharacterInk = preload("res://scripts/character_ink.gd")
const VillageInk = preload("res://scripts/world/village_ink.gd")
const VillageLayout = preload("res://scripts/world/village_layout.gd")

const TEAL_ROOF = ["376767","4c827a","528b81","447c77","5d9084","60958b"]
const RED_ROOF = ["9e5446","be7057","cc805e","ba6955","c57659","d18a67"]
const BLUE_ROOF = ["536782","637a91","778ca0","6f829c","5e788f"]
const LEAVES = ["658351","739448","8fa653","a5b85b"]

const NPC_MODELS := [
	"res://assets/models/village/npc_elder.glb",
	"res://assets/models/village/npc_shop.glb",
	"res://assets/models/village/npc_traveler.glb",
	"res://assets/models/village/npc_coach.glb",
	"res://assets/models/village/npc_innkeeper.glb",
	"res://assets/models/village/npc_villager_a.glb",
	"res://assets/models/village/npc_villager_b.glb",
]
const HOUSE_MODELS := {
	"red":        "res://assets/models/village/village_house_red.glb",
	"teal":       "res://assets/models/village/village_house_teal.glb",
	"teal_plain": "res://assets/models/village/village_house_teal_plain.glb",
	"blue":       "res://assets/models/village/village_house_blue.glb",
	"wheel":      "res://assets/models/village/village_house_wheel.glb",
	"inn":        "res://assets/models/village/village_inn.glb",
	"hall":       "res://assets/models/village/village_hall.glb",
}
static var _scene_cache: Dictionary = {}


func _place_glb(path: String, pos: Vector3, yaw := 0.0, sc := Vector3.ONE,
		can_occlude := true, use_char_ink := false, play_idle := false) -> Node3D:
	if not ResourceLoader.exists(path):
		return null
	if not _scene_cache.has(path):
		_scene_cache[path] = load(path)
	var packed := _scene_cache[path] as PackedScene
	if packed == null:
		return null
	var model := packed.instantiate() as Node3D
	if model == null:
		return null
	g.at(pos, yaw, 1.0, can_occlude)
	model.transform = Transform3D(Basis(Vector3.UP, yaw).scaled(sc), g.frame.origin)
	g.node.add_child(model)
	if use_char_ink:
		CharacterInk.apply(model)
	else:
		VillageInk.apply(model, can_occlude, g.extra_fade)
	if play_idle:
		var players := model.find_children("*", "AnimationPlayer", true, false)
		if not players.is_empty():
			var ap := players[0] as AnimationPlayer
			for key in ap.get_animation_list():
				if str(key).to_lower().ends_with("idle"):
					var clip := ap.get_animation(key)
					clip.loop_mode = Animation.LOOP_LINEAR
					ap.play(key)
					break
	return model


func village_house(pos: Vector3, yaw: float, w: float, d: float, h: float,
		variant: String, wall: String, tiles: Array, kind: int) -> void:
	g.at(pos, yaw, 1.0, true)
	g.shadow(.1, .25, w * .70, d * .77, .39)
	g.solid(Vector3(0, h * .5, 0), Vector3(w, h, d))
	var path: String = HOUSE_MODELS.get(variant, "")
	var sc := Vector3.ONE if variant in ["inn", "hall"] else Vector3(w / 4.0, h / 3.0, d / 3.4)
	if _place_glb(path, pos, yaw, sc, true, false, false) == null:
		house(pos, yaw, w, d, h, wall, tiles, kind)


func village_fountain(pos: Vector3) -> void:
	g.at(pos, 0.0, 1.0, true)
	g.shadow(0.0, 0.0, 2.2, 2.2, 0.38)
	g.solid(Vector3(0, 1.0, 0), Vector3(3.4, 2.0, 3.4))
	_place_glb("res://assets/models/village/village_fountain.glb", pos, 0.0, Vector3.ONE, false, false, false)


func village_bridge(pos: Vector3) -> void:
	g.at(pos, 0.0, 1.0, false)
	_place_glb("res://assets/models/village/village_bridge.glb", pos, 0.0, Vector3.ONE, false, false, false)
	var half_x := 3.85
	var half_z := VillageLayout.BRIDGE_DECK_HALF_Z
	var segs := 24
	var tris := PackedVector3Array()
	for i in segs:
		var x0 := lerpf(-half_x, half_x, float(i) / float(segs))
		var x1 := lerpf(-half_x, half_x, float(i + 1) / float(segs))
		var y0 := VillageLayout.bridge_height_at(Vector2(pos.x + x0, pos.z))
		var y1 := VillageLayout.bridge_height_at(Vector2(pos.x + x1, pos.z))
		var a := Vector3(x0, y0, -half_z)
		var b := Vector3(x1, y1, -half_z)
		var c := Vector3(x1, y1, half_z)
		var d := Vector3(x0, y0, half_z)
		tris.append_array(PackedVector3Array([a, c, b, a, d, c]))
	var deck_shape := ConcavePolygonShape3D.new()
	deck_shape.backface_collision = true
	deck_shape.set_faces(tris)
	var deck_body := StaticBody3D.new()
	deck_body.name = "VillageBridgeCollider"
	deck_body.collision_layer = 1
	deck_body.collision_mask = 0
	deck_body.position = pos
	deck_body.set_meta("boundary_wall", true)
	deck_body.set_meta("village_prop", "bridge_deck")
	var deck_col := CollisionShape3D.new()
	deck_col.shape = deck_shape
	deck_body.add_child(deck_col)
	g.node.add_child(deck_body)
	for side: float in [-1.0, 1.0]:
		var rail := g.solid(Vector3(0.0, 0.9, side * 1.82), Vector3(6.4, 1.8, 0.28))
		rail.set_meta("boundary_wall", true)
		rail.set_meta("village_prop", "bridge_rail")


func village_well(pos: Vector3) -> void:
	g.at(pos, 0.25, 1.0, true)
	g.shadow(0.0, 0.0, 1.25, 1.25, 0.36)
	g.solid(Vector3(0, 0.9, 0), Vector3(1.85, 1.8, 1.85))
	_place_glb("res://assets/models/village/village_well.glb", pos, 0.25, Vector3.ONE, false, false, false)


func village_signboard(pos: Vector3, yaw := -0.25) -> void:
	g.at(pos, yaw, 1.0, false)
	g.shadow(0.0, 0.0, 1.05, 0.45, 0.32)
	g.solid(Vector3(0, 0.95, 0), Vector3(1.7, 1.9, 0.38))
	_place_glb("res://assets/models/village/village_signboard.glb", pos, yaw, Vector3.ONE, false, false, false)


func door_mat(pos: Vector3, yaw: float) -> void:
	g.at(pos, yaw, 1.0, false)
	g.block(Vector3(0, 0.025, 0), Vector3(1.8, 0.05, 1.1), "d9a95e")
	g.block(Vector3(0, 0.032, 0), Vector3(1.46, 0.04, 0.82), "6b4832")


func carriage(pos: Vector3) -> void:
	g.at(pos, -.14, 1.0, true)
	g.shadow(.19, .15, 2.10, 1.36, .40)
	g.solid(Vector3(0, 1.0, 0), Vector3(3.0, 2.0, 1.49))
	if _place_glb("res://assets/models/village/village_carriage.glb", pos, -.14, Vector3.ONE, true, false, false) != null:
		return
	# Fallback if GLB missing
	g.block(Vector3(0, .97, 0), Vector3(3.05, .35, 1.52), "815436")


func pack_animal(pos: Vector3) -> void:
	g.at(pos, -.1, .86, true)
	g.shadow(.12, .02, .95, .46, .38)
	_place_glb("res://assets/models/village/village_donkey.glb", pos, -.1, Vector3.ONE * .86, true, true, true)


func npc(pos: Vector3, kind: int, angle := 0.0) -> void:
	g.at(pos, angle, 1.0, true)
	g.shadow(0, .02, .41, .30, .36)
	var path: String = NPC_MODELS[clampi(kind, 0, NPC_MODELS.size() - 1)]
	# Rigged character GLBs face -Z locally; rotate +PI to match village.gd's +Z forward facing.
	_place_glb(path, pos, angle + PI, Vector3.ONE, false, true, true)


func shop_stall(pos: Vector3, yaw: float, travel: bool) -> void:
	g.at(pos, yaw, 1.0, true)
	g.shadow(.08, .12, 1.77, 1.04, .40)
	g.solid(Vector3(0, .51, .1), Vector3(2.31, 1.02, .78))
	var path := "res://assets/models/village/village_stall_traveler.glb" if travel else "res://assets/models/village/village_stall_shop.glb"
	_place_glb(path, pos, yaw, Vector3.ONE, true, false, false)
	if not travel:
		var b_pos := pos + Basis(Vector3.UP, yaw) * Vector3(-1.56, 0, -.05)
		village_barrel(b_pos, yaw, .83)


func treasure(pos: Vector3) -> void:
	g.at(pos, -.36, 1.1, true)
	g.shadow(.06, .06, .90, .60, .42)
	g.solid(Vector3(0, .43, 0), Vector3(1.24, .86, .79))
	_place_glb("res://assets/models/village/village_chest.glb", pos, -.36, Vector3.ONE * 1.1, true, false, false)


func village_tree(pos: Vector3, sc: float) -> void:
	var yaw := g.rng.randf() * TAU
	g.at(pos, yaw, sc, true)
	g.shadow(.18, .13, 1.91, 1.57, .33)
	if absf(pos.x) < 46.0 and absf(pos.z) < 38.0:
		g.solid(Vector3(.02, .90, 0), Vector3(.45, 1.80, .43))
	if _place_glb("res://assets/models/village/village_tree_broadleaf.glb", pos, yaw, Vector3.ONE * sc, true, false, false) == null:
		broadleaf(pos, sc, LEAVES)


func village_barrel(pos: Vector3, yaw := 0.0, sc := 1.0) -> void:
	g.at(pos, yaw, sc, true)
	g.shadow(0, 0, .48, .46, .36)
	if _place_glb("res://assets/models/village/village_barrel.glb", pos, yaw, Vector3.ONE * sc, false, false, false) == null:
		barrel(Vector3.ZERO, sc)


func village_crate(pos: Vector3, yaw := 0.0, sc := 0.64) -> void:
	g.at(pos, yaw, sc, true)
	if pos.y < .08:
		g.shadow(0, 0, .82, .68, .27)
	if _place_glb("res://assets/models/village/village_crate.glb", pos, yaw, Vector3.ONE * sc, false, false, false) == null:
		crate(Vector3.ZERO, sc)


func fence(a: Vector3, b: Vector3, n: int) -> void:
	g.at(Vector3.ZERO)
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		g.column(p.x, p.z, 0, .92, .103, .085, EDGE, 8)
		g.column(p.x, p.z, .91, .10, .102, .05, "c49a6b", 8)
		if i < n:
			var q := a.lerp(b, float(i + 1) / n)
			for h: float in [.35, .68]:
				g.tube(p + Vector3.UP * h, q + Vector3.UP * h, .056, .063, "ae875c", 6)
	var mid := (a + b) * 0.5
	var seg := b - a
	var seg_len := Vector2(seg.x, seg.z).length()
	if seg_len > 0.1:
		g.at(Vector3(mid.x, 0.0, mid.z), atan2(seg.x, seg.z))
		var body := g.solid(Vector3(0.0, 0.48, 0.0), Vector3(0.25, 0.96, seg_len + 0.2))
		body.set_meta("boundary_wall", true)
		body.set_meta("village_prop", "fence")


func bench(pos: Vector3, angle: float) -> void:
	g.at(pos, angle)
	g.shadow(0, .1, .96, .51, .33)
	g.solid(Vector3(0, .27, 0), Vector3(1.37, .54, .45))
	_place_glb("res://assets/models/village/village_bench.glb", pos, angle, Vector3.ONE, false, false, false)


func front_garden(pos: Vector3, angle: float) -> void:
	g.at(pos, angle)
	g.patch(0, 0, 2.25, .90, "8b9368", .030, 16, .13)
	for j in 15:
		var a := TAU * j / 15
		var v := Vector3(cos(a) * 2.15, .06, sin(a) * .85)
		g.blob(v, Vector3(.23, .12, .15), ["b6b49a", "c3baa0", "a5a88c"][j % 3], 7, .11)
	for j in 19:
		var a := g.rng.randf() * TAU
		var f := sqrt(g.rng.randf())
		var origin := Vector3(cos(a) * 1.82 * f, .04, sin(a) * .68 * f)
		var s := g.rng.randf_range(.13, .30)
		g.blob(origin + Vector3.UP * s * .5, Vector3(s * 1.4, s, s * 1.33), ["7d9557", "839953", "98a55d"][j % 3], 7)
		for k in 3:
			var bud := origin + Vector3(s * cos(k * 2), s * 1.44, s * sin(k * 2))
			g.blob(bud, Vector3(.066, .061, .065), ["e9b975", "edcd97", "d99d88", "eedaaa"][j % 4], 6)


func town_crest() -> void:
	front_garden(Vector3(5.0, 0, 5.45), -.27)
	front_garden(Vector3(-3.99, 0, 6.15), .35)
	bench(Vector3(2.70, 0, 5.0), -2.9)
	g.at(Vector3(-4.60, 0, -3.61), .24)
	for j in 5:
		var x := float(j % 3) * .30
		var y := .14 + int(j / 3) * .25
		g.tube(Vector3(x, y, -.33), Vector3(x, y, .40), .151, .138, "996c48", 8, .06)
		g.tube(Vector3(x, y, .401), Vector3(x, y, .41), .122, .116, "d7ac71", 8)
	g.at(Vector3(8.59, 0, 1.25), -.35)
	wheel(Vector3(0, .49, .34), .48, Vector3.BACK)
	village_crate(Vector3(-7.88, 0, .95), .33, .65)
	village_crate(Vector3(-7.88, 0, .95) + Basis(Vector3.UP, .33) * Vector3(.57, 0, -.33), .33, .50)
	village_barrel(Vector3(7.61, 0, -4.02), -.13, .92)
	village_crate(Vector3(7.61, 0, -4.02) + Basis(Vector3.UP, -.13) * Vector3(.52, 0, -.15), -.13, .56)
	for p: Vector3 in [Vector3(-9.7, 0, 5.7), Vector3(-9.0, 0, 5.3), Vector3(-4.9, 0, 7.1),
			Vector3(-2.1, 0, 6.3), Vector3(4.9, 0, 6.7), Vector3(7.7, 0, 5.2),
			Vector3(8.2, 0, 5.1), Vector3(10.1, 0, 1.2), Vector3(-5.4, 0, -4.7)]:
		grasses(p, g.rng.randf_range(.72, 1.08), "849b58")


func build() -> void:
	# 1. 중앙 광장 분수대 · 게시판 · 벤치 · 가로등 · 만국기
	village_fountain(Vector3(VillageLayout.FOUNTAIN_POS.x, 0.0, VillageLayout.FOUNTAIN_POS.y))
	village_signboard(Vector3(VillageLayout.SIGNBOARD_POS.x, 0.0, VillageLayout.SIGNBOARD_POS.y), -0.35)
	bench(Vector3(-4.8, 0.0, -0.8), 1.35)
	bench(Vector3(4.8, 0.0, -0.8), -1.35)
	bench(Vector3(-4.5, 0.0, 9.2), 0.35)
	bench(Vector3(4.5, 0.0, 9.2), -0.35)
	front_garden(Vector3(-7.6, 0.0, -4.6), 0.25)
	front_garden(Vector3(7.6, 0.0, -4.6), -0.25)
	front_garden(Vector3(-6.2, 0.0, 12.6), 0.15)
	front_garden(Vector3(6.2, 0.0, 12.6), -0.15)
	for j in 2:
		var px: float = -6.8 + 13.6 * j
		g.at(Vector3(px, 0, -6.5))
		g.column(0, 0, 0, 3.6, .10, .078, EDGE, 8)
		g.column(0, 0, 3.38, .32, .10, .035, BRASS, 6)
	g.at(Vector3.ZERO)
	pennants(Vector3(-6.8, 3.45, -6.5), Vector3(6.8, 3.45, -6.5), 18, ["e8ba6a", "d87b5b", "6f9f92", "f2dda8"])
	# 2. 입장 가능 건물 8채 + 출입구 매트
	var roof_pal := {"red": RED_ROOF, "teal": TEAL_ROOF, "blue": BLUE_ROOF, "amber": RED_ROOF}
	for b: Dictionary in VillageLayout.BUILDINGS:
		var bp: Vector2 = b.pos
		var bsz: Vector3 = b.size
		var rk: String = str(b.roof_kind)
		var kind_i := 2 if b.model == "wheel" else (1 if b.model == "teal" else 0)
		village_house(Vector3(bp.x, 0.0, bp.y), float(b.yaw), bsz.x, bsz.z, bsz.y, str(b.model), str(b.wall), roof_pal.get(rk, RED_ROOF), kind_i)
		var dp: Vector2 = b.door_pos
		door_mat(Vector3(dp.x, 0.0, dp.y), float(b.yaw))
	# 3. 야외 서비스: 마차 정거장(coach) · 떠돌이 상인 노점(traveler)
	var coach_p: Vector2 = VillageLayout.OUTDOOR_SERVICES.coach
	carriage(Vector3(coach_p.x + 2.9, 0.0, coach_p.y - 2.4))
	pack_animal(Vector3(coach_p.x + 5.7, 0.0, coach_p.y - 1.8))
	npc(Vector3(coach_p.x + 0.7, 0.0, coach_p.y - 0.8), 3, -0.22)
	var trav_p: Vector2 = VillageLayout.OUTDOOR_SERVICES.traveler
	shop_stall(Vector3(trav_p.x - 2.2, 0.0, trav_p.y + 1.2), 0.92, true)
	# 4. 동쪽 개울 교량 2개 · 주거 우물 · 광장 주민
	for br: Dictionary in VillageLayout.bridges():
		var brp: Vector2 = br.pos
		village_bridge(Vector3(brp.x, 0.0, brp.y))
	village_well(Vector3(VillageLayout.WELL_POS.x, 0.0, VillageLayout.WELL_POS.y))
	npc(Vector3(-6.4, 0.0, 14.5), 5, 0.45)
	npc(Vector3(23.5, 0.0, 2.2), 6, -1.2)
	# 5. 가로등 · 상자 · 통 · 울타리
	for lp: Vector3 in [
		Vector3(-6.0, 0, 2.0), Vector3(6.0, 0, 2.0),
		Vector3(-12.2, 0, -5.8), Vector3(12.2, 0, -5.8),
		Vector3(-12.0, 0, 14.0), Vector3(12.0, 0, 14.0),
		Vector3(24.0, 0, -12.0), Vector3(33.5, 0, 5.5),
	]:
		g.at(lp, 0.0, 1.0, false)
		var l_body := g.solid(Vector3(0.0, 1.2, 0.0), Vector3(0.28, 2.4, 0.28))
		l_body.set_meta("boundary_wall", true)
		l_body.set_meta("village_prop", "lantern")
		_place_glb("res://assets/models/village/village_lantern_post.glb", lp, 0.0, Vector3.ONE, false, false, false)
	village_crate(Vector3(-19.5, 0, -1.0), 0.2, 0.75)
	village_crate(Vector3(-19.0, 0, -1.7), -0.35, 0.58)
	village_barrel(Vector3(-19.2, 0, 6.2), 0.1, 0.95)
	village_barrel(Vector3(19.5, 0, -5.2), -0.2, 0.92)
	village_crate(Vector3(20.1, 0, -4.8), 0.35, 0.70)
	fence(Vector3(-34.0, 0, -24.0), Vector3(-24.0, 0, -24.0), 4)
	fence(Vector3(-28.0, 0, 26.0), Vector3(-14.0, 0, 26.0), 5)
	fence(Vector3(16.0, 0, 25.0), Vector3(24.0, 0, 25.0), 3)
	fence(Vector3(36.0, 0, -19.0), Vector3(44.0, 0, -19.0), 3)
	# 6. 마을 외곽 및 공원 활엽수 · 침엽수 숲
	for pos: Vector3 in [
		Vector3(-24.0, 0, -10.5), Vector3(-9.5, 0, -16.5), Vector3(9.5, 0, -16.5),
		Vector3(23.5, 0, -19.5), Vector3(-30.5, 0, 8.5), Vector3(-31.0, 0, -4.0),
		Vector3(-29.0, 0, 22.0), Vector3(18.0, 0, 21.0), Vector3(41.5, 0, -6.5),
		Vector3(41.5, 0, 14.5), Vector3(-15.5, 0, 29.0), Vector3(6.5, 0, 30.0),
		Vector3(35.0, 0, -24.0), Vector3(-36.5, 0, -18.0),
	]:
		village_tree(pos, g.rng.randf_range(0.92, 1.24))
	var conifer_positions: Array[Vector2] = []
	for j in 36:
		var pos := Vector3.ZERO
		var valid := false
		for _attempt in 16:
			var cand := Vector3(g.rng.randf_range(-46.0, 46.0), 0, g.rng.randf_range(-37.5, -29.0))
			if absf(cand.x - VillageLayout.brook_center_x(cand.z)) >= VillageLayout.BROOK_HALF_W + 1.8:
				pos = cand
				valid = true
				break
		if not valid:
			continue
		var sc := g.rng.randf_range(0.95, 1.55)
		var yaw := g.rng.randf() * TAU
		if absf(pos.x) < 46.5 and absf(pos.z) < 38.5:
			g.at(pos, yaw, 1.0, true)
			var c_body := g.solid(Vector3(0.0, 0.9, 0.0), Vector3(0.42, 1.8, 0.42))
			c_body.set_meta("village_prop", "conifer")
		conifer_positions.append(Vector2(pos.x, pos.z))
		if _place_glb("res://assets/models/field/field_conifer.glb", pos, yaw, Vector3.ONE * sc, true, false, false) == null:
			conifer(pos, sc)
	for pos: Vector3 in [Vector3(-42.0, 0, -12.0), Vector3(-42.0, 0, 16.0), Vector3(-42.0, 0, 28.0), Vector3(44.0, 0, 22.0), Vector3(44.0, 0, -24.0)]:
		var sc := g.rng.randf_range(1.0, 1.35)
		var yaw := g.rng.randf() * TAU
		if absf(pos.x) < 46.5 and absf(pos.z) < 38.5:
			g.at(pos, yaw, 1.0, true)
			var c_body := g.solid(Vector3(0.0, 0.9, 0.0), Vector3(0.42, 1.8, 0.42))
			c_body.set_meta("village_prop", "conifer")
		conifer_positions.append(Vector2(pos.x, pos.z))
		_place_glb("res://assets/models/field/field_conifer.glb", pos, yaw, Vector3.ONE * sc, true, false, false)
	g.node.set_meta("village_conifers", conifer_positions)
	for pos: Vector3 in [
		Vector3(-5.8, 0, -3.5), Vector3(5.8, 0, -3.5), Vector3(-9.5, 0, 11.2),
		Vector3(9.5, 0, 12.2), Vector3(-20.0, 0, 11.5), Vector3(23.5, 0, 8.5),
		Vector3(34.5, 0, -9.5), Vector3(35.5, 0, 10.5),
	]:
		flowers(pos, 1.15, ["f4da7e", "fbecbb", "df9b8e"][g.rng.randi_range(0, 2)])
	for p: Vector3 in [Vector3(-12.5, 0, 10.5), Vector3(-18.5, 0, 9.2), Vector3(8.5, 0, 14.5), Vector3(24.0, 0, -6.5), Vector3(34.8, 0, 12.2)]:
		grasses(p, g.rng.randf_range(0.85, 1.2), "849b58")


func build_traveler() -> void:
	var tp: Vector2 = VillageLayout.OUTDOOR_SERVICES.traveler
	npc(Vector3(tp.x - 0.6, 0.0, tp.y + 0.1), 2, 0.92)
