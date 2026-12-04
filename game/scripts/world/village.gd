extends "res://scripts/world/props.gd"

const CharacterInk = preload("res://scripts/character_ink.gd")
const VillageInk = preload("res://scripts/world/village_ink.gd")

const TEAL_ROOF = ["376767","4c827a","528b81","447c77","5d9084","60958b"]
const RED_ROOF = ["9e5446","be7057","cc805e","ba6955","c57659","d18a67"]
const BLUE_ROOF = ["536782","637a91","778ca0","6f829c","5e788f"]
const LEAVES = ["658351","739448","8fa653","a5b85b"]

const NPC_MODELS := [
	"res://assets/models/village/npc_elder.glb",
	"res://assets/models/village/npc_shop.glb",
	"res://assets/models/village/npc_traveler.glb",
	"res://assets/models/village/npc_coach.glb",
]
const HOUSE_MODELS := {
	"red":        "res://assets/models/village/village_house_red.glb",
	"teal":       "res://assets/models/village/village_house_teal.glb",
	"teal_plain": "res://assets/models/village/village_house_teal_plain.glb",
	"blue":       "res://assets/models/village/village_house_blue.glb",
	"wheel":      "res://assets/models/village/village_house_wheel.glb",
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
	if _place_glb(path, pos, yaw, Vector3(w / 4.0, h / 3.0, d / 3.4), true, false, false) == null:
		house(pos, yaw, w, d, h, wall, tiles, kind)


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
	if absf(pos.x) < 17.2 and absf(pos.z) < 15.5:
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
	village_house(Vector3(-8, 0, -6.2), .21, 4.1, 3.65, 2.93, "wheel", "e6c691", RED_ROOF, 2)
	village_house(Vector3(-2.35, 0, -7.75), -.08, 4.7, 3.6, 3.32, "teal", "efddb4", TEAL_ROOF, 1)
	village_house(Vector3(3.35, 0, -9.65), -.22, 3.62, 3.5, 2.83, "red", "e4c79c", RED_ROOF, 0)
	village_house(Vector3(9, 0, -7), -.43, 3.57, 3.1, 2.78, "blue", "e7d0a3", BLUE_ROOF, 0)
	village_house(Vector3(-13, 0, -1.3), .71, 3.5, 3.0, 2.63, "teal_plain", "dbba91", TEAL_ROOF, 0)
	village_house(Vector3(13, 0, 2.3), -.7, 3.5, 3.2, 2.62, "red", "edc69b", RED_ROOF, 0)
	carriage(Vector3(4.06, 0, -3.20))
	pack_animal(Vector3(7.02, 0, -2.87))
	shop_stall(Vector3(-6.9, 0, -2.13), .16, false)
	npc(Vector3(-7.10, 0, -1.43), 1, .26)
	npc(Vector3(-2.67, 0, -2.45), 0, .25)
	npc(Vector3(2.62, 0, -1.95), 3, -.13)
	shop_stall(Vector3(-7.25, 0, 3.77), 1.02, true)
	treasure(Vector3(7.41, 0, 1.45))
	village_crate(Vector3(8.31, 0, 1.70), -.38, .77)
	village_crate(Vector3(8.31, .73, 1.70), -.22, .57)
	village_barrel(Vector3(8.31, 0, 1.70) + Basis(Vector3.UP, -.38) * Vector3(.30, 0, -.72), -.38, .87)
	fence(Vector3(-12, 0, -4.1), Vector3(-10.3, 0, 4.5), 5)
	fence(Vector3(8.6, 0, 4.3), Vector3(12, 0, 3.9), 3)
	fence(Vector3(-3.9, 0, -4.65), Vector3(-.75, 0, -4.85), 3)
	for j in 2:
		var x: float = -4.45 + 8.72 * j
		g.at(Vector3(x, 0, -4.29))
		g.column(0, 0, 0, 3.18, .095, .073, EDGE, 8)
		g.column(0, 0, 2.98, .29, .095, .033, BRASS, 6)
	g.at(Vector3.ZERO)
	pennants(Vector3(-4.45, 3.04, -4.29), Vector3(4.27, 3.04, -4.29), 14, ["e8ba6a", "d87b5b", "6f9f92", "f2dda8"])
	for j in 2:
		var x: float = -4.25 + j * 12.7
		_place_glb("res://assets/models/village/village_lantern_post.glb", Vector3(x, 0, .2 + j * 2), 0.0, Vector3.ONE, false, false, false)
	for pos: Vector3 in [Vector3(-5.0, 0, -5.8), Vector3(.76, 0, -6.5), Vector3(7.1, 0, -8.8),
			Vector3(-10.7, 0, 1.6), Vector3(10.15, 0, -.50), Vector3(-9.6, 0, 6.8), Vector3(11.7, 0, 7.9)]:
		village_tree(pos, g.rng.randf_range(.85, 1.16))
	for j in 23:
		var pos := Vector3(g.rng.randf_range(-19, 19), 0, g.rng.randf_range(-15, -12.1))
		var sc := g.rng.randf_range(.85, 1.46)
		var yaw := g.rng.randf() * TAU
		if _place_glb("res://assets/models/field/field_conifer.glb", pos, yaw, Vector3.ONE * sc, true, false, false) == null:
			conifer(pos, sc)
	for pos: Vector3 in [Vector3(-4.1, 0, -2.8), Vector3(-3.6, 0, -3.4), Vector3(1.70, 0, -3.2),
			Vector3(2.0, 0, -4.1), Vector3(8.7, 0, .80), Vector3(-5.1, 0, 4.6), Vector3(4.6, 0, 4.7),
			Vector3(5.2, 0, 5.0), Vector3(-3.7, 0, 5.1), Vector3(.90, 0, -5)]:
		flowers(pos, 1.05, ["f4da7e", "fbecbb", "df9b8e"][g.rng.randi_range(0, 2)])
	town_crest()


func build_traveler() -> void:
	npc(Vector3(-6.54, 0, 3.77), 2, 1.02)
