extends "res://scripts/world/props.gd"

const Terrain = preload("res://scripts/world/terrain.gd")
const HeightMap = preload("res://scripts/world/height.gd")
const Layout = preload("res://scripts/world/field_layout.gd")
const VillageInk = preload("res://scripts/world/village_ink.gd")
const FOREST := ["508358", "719555", "91ac67", "a8b572"]
const SWAMP := ["4b7766", "5f8973", "84a77a", "9caf82"]
const AUTUMN := ["946f51", "ad875c", "c3a16e", "d1ac72"]
const ROCKS := ["89917a", "c2916c", "8a8c8d", "71897e", "8dabad", "695956"]
const ROCK_TINTS := ["f5f6ee", "ffd5b4", "e6eae8", "cfe6d8", "d8f0f2", "bfa8a0"]
const BIOME_PROPS := [
	["prop_forest_log_wagon", "prop_forest_stone_wall", "prop_forest_giant_shroom"],
	["prop_desert_caravan_wreck", "prop_desert_obelisk", "prop_desert_pots"],
	["prop_grave_hearse_wreck", "prop_grave_chapel_ruin", "prop_grave_crypt"],
	["prop_swamp_sunken_boat", "prop_swamp_jetty", "prop_swamp_mangrove"],
	["prop_snow_sled_wreck", "prop_snow_cabin_ruin", "prop_snow_ice_arch"],
	["prop_volcano_minecart", "prop_volcano_forge_ruin", "prop_volcano_lava_rock"],
]
# GLB 실측 AABB 기반 18종 바이옴 프롭 충돌체 [중심 오프셋, 박스 크기] (아치 2종은 중앙 개방 2-기둥)
const BIOME_COLLIDERS := {
	"prop_forest_log_wagon": [[Vector3(0.12, 0.85, 0.18), Vector3(3.40, 1.70, 2.15)]],
	"prop_forest_stone_wall": [[Vector3(0.02, 0.78, 0.08), Vector3(3.15, 1.56, 0.70)]],
	"prop_forest_giant_shroom": [[Vector3(0.12, 0.95, 0.04), Vector3(1.85, 1.90, 1.35)]],
	"prop_desert_caravan_wreck": [[Vector3(0.02, 1.15, 0.06), Vector3(3.60, 2.30, 2.20)]],
	"prop_desert_obelisk": [[Vector3(0.0, 1.15, 0.0), Vector3(1.40, 2.30, 1.40)], [Vector3(0.82, 0.32, 0.92), Vector3(0.85, 0.64, 1.05)]],
	"prop_desert_pots": [[Vector3(0.05, 0.42, 0.0), Vector3(1.55, 0.84, 1.18)]],
	"prop_grave_hearse_wreck": [[Vector3(0.05, 1.30, 0.15), Vector3(3.05, 2.60, 2.35)]],
	"prop_grave_chapel_ruin": [[Vector3(-1.26, 1.40, 0.0), Vector3(0.92, 2.80, 0.78)], [Vector3(1.26, 1.40, 0.0), Vector3(0.92, 2.80, 0.78)]],
	"prop_grave_crypt": [[Vector3(0.05, 0.53, 0.0), Vector3(1.80, 1.06, 2.42)]],
	"prop_swamp_sunken_boat": [[Vector3(0.16, 0.50, 0.07), Vector3(1.82, 1.00, 3.45)]],
	"prop_swamp_jetty": [[Vector3(0.01, 0.72, -0.07), Vector3(1.98, 1.44, 2.28)]],
	"prop_swamp_mangrove": [[Vector3(0.0, 1.25, 0.0), Vector3(1.90, 2.50, 1.78)]],
	"prop_snow_sled_wreck": [[Vector3(0.06, 0.60, 0.10), Vector3(3.00, 1.20, 1.95)]],
	"prop_snow_cabin_ruin": [[Vector3(-0.20, 1.30, -0.12), Vector3(3.00, 2.60, 2.52)]],
	"prop_snow_ice_arch": [[Vector3(-1.46, 1.30, 0.04), Vector3(1.06, 2.60, 1.08)], [Vector3(1.46, 1.30, 0.04), Vector3(1.06, 2.60, 1.08)]],
	"prop_volcano_minecart": [[Vector3(0.0, 0.82, 0.26), Vector3(2.55, 1.64, 1.72)]],
	"prop_volcano_forge_ruin": [[Vector3(0.01, 1.35, -0.03), Vector3(3.50, 2.70, 1.90)]],
	"prop_volcano_lava_rock": [[Vector3(0.08, 0.58, -0.04), Vector3(1.92, 1.16, 1.26)]],
}
var area: int
var terrain: Terrain
var cache_lids: Dictionary = {}
var waypoint_rings: Dictionary = {}
var _setpiece_footprints: Array[Vector3] = []
var setpiece_props: Array[Dictionary] = []
var grove_samples: Array[Dictionary] = []


func _init(painter: Painter, id: int, ground: Terrain) -> void:
	super(painter)
	area = id
	terrain = ground


func _place_glb_mesh(path: String, pos: Vector3, yaw := 0.0, sc := 1.0, can_occlude := true, tint := Color.WHITE) -> bool:
	var mesh := VillageInk.get_instanced_mesh(path, can_occlude, g.extra_fade, tint)
	if mesh == null:
		return false
	g.at(pos, yaw, sc, can_occlude)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.transform = g.frame
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	mi.visibility_range_end = 68.0
	mi.visibility_range_end_margin = 8.0
	g.node.add_child(mi)
	return true


func _place_solid_glb(slug: String, pos: Vector3, yaw: float, sc: float, col_pos: Vector3, col_size: Vector3, can_occlude := true, tint := Color.WHITE) -> bool:
	g.at(pos, yaw, sc, can_occlude)
	g.shadow(0.0, 0.0, col_size.x * 0.56, col_size.z * 0.56, 0.30)
	if col_size.x > 0.01 and Layout.BOUNDS.has_point(Vector2(pos.x, pos.z)):
		g.solid(col_pos, col_size)
	return _place_glb_mesh("res://assets/models/field/%s.glb" % slug, pos, yaw, sc, can_occlude, tint)


# ---- v0.6.0 공용 12종 + 바이옴 18종 + 웨이포인트 1종 ----

func wrecked_wagon(pos: Vector3, yaw := 0.0, sc := 1.0) -> void:
	_place_solid_glb("prop_wrecked_wagon", pos, yaw, sc, Vector3(0, 0.85, 0), Vector3(3.1, 1.7, 1.85))

func broken_cart(pos: Vector3, yaw := 0.0, sc := 1.0) -> void:
	_place_solid_glb("prop_broken_cart", pos, yaw, sc, Vector3(0, 0.5, 0), Vector3(1.5, 1.0, 1.15))

func ruined_house_wall(pos: Vector3, yaw := 0.0, sc := 1.0) -> void:
	_place_solid_glb("prop_ruined_house_wall", pos, yaw, sc, Vector3(-0.2, 1.15, -0.3), Vector3(3.2, 2.3, 2.5))

func ruined_roof_frame(pos: Vector3, yaw := 0.0, sc := 1.0) -> void:
	_place_solid_glb("prop_ruined_roof_frame", pos, yaw, sc, Vector3(0, 0.75, 0), Vector3(2.8, 1.5, 2.2))

func boulder_tall(pos: Vector3, sc := 1.0) -> void:
	var yaw := g.rng.randf() * TAU
	var tint := Color(ROCK_TINTS[clampi(area, 0, ROCK_TINTS.size() - 1)])
	_place_solid_glb("prop_boulder_tall", pos, yaw, sc, Vector3(0, 1.1, 0), Vector3(1.35, 2.2, 1.25), true, tint)

func boulder_moss(pos: Vector3, sc := 1.0) -> void:
	var yaw := g.rng.randf() * TAU
	var tint := Color(ROCK_TINTS[clampi(area, 0, ROCK_TINTS.size() - 1)])
	_place_glb_mesh("res://assets/models/field/prop_boulder_moss.glb", pos, yaw, sc, false, tint)

func dead_tree(pos: Vector3, sc := 1.0) -> void:
	var yaw := g.rng.randf() * TAU
	_place_solid_glb("prop_dead_tree", pos, yaw, sc, Vector3(0, 1.0, 0), Vector3(0.55, 2.0, 0.55))

func tree_stump(pos: Vector3, sc := 1.0) -> void:
	var yaw := g.rng.randf() * TAU
	_place_glb_mesh("res://assets/models/field/prop_tree_stump.glb", pos, yaw, sc, false)

func camp_tent(pos: Vector3, yaw := 0.0, sc := 1.0) -> void:
	_place_solid_glb("prop_camp_tent", pos, yaw, sc, Vector3(0, 0.75, 0), Vector3(2.0, 1.5, 1.9))

func campfire(pos: Vector3, sc := 1.0) -> void:
	_place_glb_mesh("res://assets/models/field/prop_campfire.glb", pos, g.rng.randf() * TAU, sc, false)

func wooden_signpost(pos: Vector3, yaw := 0.0, sc := 1.0) -> void:
	_place_solid_glb("prop_wooden_signpost", pos, yaw, sc, Vector3(0, 0.9, 0), Vector3(0.32, 1.8, 0.32))

func barricade(pos: Vector3, yaw := 0.0, sc := 1.0) -> void:
	_place_solid_glb("prop_barricade", pos, yaw, sc, Vector3(0, 0.6, 0), Vector3(2.2, 1.2, 0.8))

func biome_prop(slot: int, pos: Vector3, yaw := 0.0, sc := 1.0, with_solid := true) -> void:
	var slug: String = BIOME_PROPS[clampi(area, 0, 5)][clampi(slot, 0, 2)]
	var boxes: Array = BIOME_COLLIDERS.get(slug, [])
	g.at(pos, yaw, sc, true)
	if not boxes.is_empty():
		var min_x := INF
		var max_x := -INF
		var min_z := INF
		var max_z := -INF
		for b: Array in boxes:
			var bp: Vector3 = b[0]
			var bs: Vector3 = b[1]
			min_x = minf(min_x, bp.x - bs.x * 0.5)
			max_x = maxf(max_x, bp.x + bs.x * 0.5)
			min_z = minf(min_z, bp.z - bs.z * 0.5)
			max_z = maxf(max_z, bp.z + bs.z * 0.5)
		g.shadow((min_x + max_x) * 0.5, (min_z + max_z) * 0.5, (max_x - min_x) * 0.56, (max_z - min_z) * 0.56, 0.30)
		if with_solid and Layout.BOUNDS.has_point(Vector2(pos.x, pos.z)):
			for b: Array in boxes:
				var solid_body: StaticBody3D = g.solid(b[0], b[1])
				solid_body.set_meta("prop_slug", slug)
	_place_glb_mesh("res://assets/models/field/%s.glb" % slug, pos, yaw, sc, true)


# ---- 기존 필드 프롭 ----

func conifer(pos: Vector3, scale: float, snow := false) -> void:
	var yaw := g.rng.randf() * TAU
	g.at(pos, yaw, scale, true)
	g.shadow(0.16, 0.14, 1.62, 1.47, 0.31)
	if Layout.BOUNDS.has_point(Vector2(pos.x, pos.z)):
		g.solid(Vector3(0, 0.82, 0), Vector3(0.38, 1.64, 0.38))
	var path := "res://assets/models/field/field_conifer_snow.glb" if snow else "res://assets/models/field/field_conifer.glb"
	if not _place_glb_mesh(path, pos, yaw, scale, true):
		super.conifer(pos, scale, snow)


func broadleaf(pos: Vector3, scale: float, colors: Array) -> void:
	var yaw := g.rng.randf() * TAU
	g.at(pos, yaw, scale, true)
	g.shadow(0.18, 0.13, 1.91, 1.57, 0.33)
	if Layout.BOUNDS.has_point(Vector2(pos.x, pos.z)):
		g.solid(Vector3(0.02, 0.90, 0), Vector3(0.45, 1.80, 0.43))
	var path := "res://assets/models/field/field_broadleaf_forest.glb"
	if colors == AUTUMN:
		path = "res://assets/models/field/field_broadleaf_autumn.glb"
	elif colors == SWAMP:
		path = "res://assets/models/field/field_broadleaf_swamp.glb"
	if not _place_glb_mesh(path, pos, yaw, scale, true):
		super.broadleaf(pos, scale, colors)


func rocks(pos: Vector3, sc: float, color: String, count := 4) -> void:
	var yaw := g.rng.randf() * TAU
	g.at(pos, yaw, sc, true)
	g.shadow(0, 0.06, 1.13, 0.91, 0.24)
	if sc >= 1.15 and Layout.BOUNDS.has_point(Vector2(pos.x, pos.z)):
		g.solid(Vector3(0, 0.42, 0), Vector3(0.95, 0.84, 0.82))
	var tint := Color(ROCK_TINTS[clampi(area, 0, ROCK_TINTS.size() - 1)])
	if _place_glb_mesh("res://assets/models/field/field_rock.glb", pos, yaw, sc, false, tint):
		return
	for i in count:
		var r := g.rng.randf_range(0.23, 0.75)
		var x := g.rng.randf_range(-0.78, 0.78)
		var z := g.rng.randf_range(-0.55, 0.55)
		g.blob(Vector3(x, r * 0.36, z), Vector3(r * 1.26, r * 0.72, r), color, 6, 0.15)


func crystal(pos: Vector3, sc: float, colors: Array) -> void:
	var yaw := g.rng.randf() * TAU
	g.at(pos, yaw, sc, true)
	g.shadow(0, 0, 0.80, 0.70, 0.28)
	if Layout.BOUNDS.has_point(Vector2(pos.x, pos.z)):
		g.solid(Vector3(0, 0.75, 0), Vector3(0.72, 1.50, 0.72))
	var path := "res://assets/models/field/field_crystal_teal.glb"
	if area == 4:
		path = "res://assets/models/field/field_crystal_ice.glb"
	elif area == 5:
		path = "res://assets/models/field/field_crystal_ember.glb"
	if _place_glb_mesh(path, pos, yaw, sc, true):
		return
	for j in 5:
		var a := TAU * j / 5
		var bottom := Vector3(cos(a) * 0.35, 0, sin(a) * 0.32)
		var r := g.rng.randf_range(0.12, 0.32)
		var mid := bottom + Vector3(cos(a) * 0.19, g.rng.randf_range(0.58, 1.52), sin(a) * 0.21)
		g.tube(bottom, mid, r * 0.85, r, colors[j % colors.size()], 5, 0.12)
		g.tube(mid, mid + Vector3(cos(a) * 0.11, r * 1.83, sin(a) * 0.11), r, 0, colors[(j + 1) % colors.size()], 5)


func fungus(pos: Vector3, sc: float) -> void:
	var yaw := g.rng.randf() * TAU
	g.at(pos, yaw, sc, true)
	g.shadow(0, 0, 0.86, 0.81, 0.25)
	if _place_glb_mesh("res://assets/models/field/field_fungus.glb", pos, yaw, sc, true):
		return
	for j in 4:
		var x := cos(TAU * j / 4) * 0.50
		var z := sin(TAU * j / 4) * 0.57
		var s := g.rng.randf_range(0.49, 1.22)
		g.column(x, z, 0, s * 0.57, s * 0.14, s * 0.11, "e4c59b", 7)
		g.blob(Vector3(x, s * 0.63, z), Vector3(s * 0.4, s * 0.22, s * 0.4), ["c06e55", "c98b65"][j % 2], 9)


func cactus(pos: Vector3, sc: float) -> void:
	var yaw := g.rng.randf() * TAU
	g.at(pos, yaw, sc, true)
	g.shadow(0.03, 0, 0.63, 0.55, 0.28)
	if _place_glb_mesh("res://assets/models/field/field_cactus.glb", pos, yaw, sc, true):
		return
	g.column(0, 0, 0, 1.56, 0.26, 0.235, "669779", 8)


func headstone(pos: Vector3, sc: float) -> void:
	var yaw := g.rng.randf_range(-0.37, 0.37)
	g.at(pos, yaw, sc, true)
	g.shadow(0.06, 0.01, 0.57, 0.44, 0.32)
	if _place_glb_mesh("res://assets/models/field/field_headstone.glb", pos, yaw, sc, true):
		return
	g.block(Vector3(0, 0.10, 0), Vector3(0.85, 0.20, 0.52), "727d78")


func reeds(pos: Vector3, sc: float) -> void:
	g.at(pos, 0, sc)
	for j in 9:
		var root := Vector3(g.rng.randf_range(-0.42, 0.42), 0, g.rng.randf_range(-0.34, 0.34))
		var tip := root + Vector3(0.10, g.rng.randf_range(0.46, 1.13), 0.05)
		g.tube(root, tip, 0.019, 0.013, "86935f", 4)
		if j % 2 == 0:
			g.tube(tip, tip + Vector3(0.022, 0.18, 0.014), 0.044, 0.043, "8d7251", 5)
		var offset := Vector3(g.rng.randf_range(-0.28, 0.28), 0.48, 0.06)
		g.tri(root - Vector3.RIGHT * 0.032, root + Vector3.RIGHT * 0.032, root + offset, Vector3.BACK, g.clr("a0aa73"))


func basalt(pos: Vector3, sc: float) -> void:
	var yaw := g.rng.randf() * TAU
	g.at(pos, yaw, sc, true)
	g.shadow(0.10, 0.09, 1.01, 0.95, 0.33)
	if Layout.BOUNDS.has_point(Vector2(pos.x, pos.z)):
		g.solid(Vector3(0, 0.75, 0), Vector3(0.88, 1.50, 0.88))
	if _place_glb_mesh("res://assets/models/field/field_basalt.glb", pos, yaw, sc, true):
		return
	for j in 7:
		var a := TAU * j / 7
		var x := cos(a) * 0.55
		var z := sin(a) * 0.52
		var h := g.rng.randf_range(0.5, 1.97)
		g.column(x, z, 0, h, 0.33, 0.29, ["665657", "76615e", "84706a"][j % 3], 6)


func return_shrine() -> void:
	g.at(Vector3(-1.25, 0, 10.05), 0.17, 1.0, true)
	g.solid(Vector3(0, 0.75, 0), Vector3(0.66, 1.5, 0.62))
	if not _place_glb_mesh("res://assets/models/field/field_return_shrine.glb", Vector3(-1.25, 0, 10.05), 0.17, 1.0, true):
		g.block(Vector3(0, 0.09, 0), Vector3(1.12, 0.18, 0.88), "9b9b87")
	g.at(Vector3.ZERO)
	g.ring(Vector3(0, 0.039, 9.2), Vector3.UP, 1.57, 0.06, "c8d6a7", 32)


func mill() -> void:
	g.at(Vector3(-12.3, 0, -2.85), 0.19, 1.0, true)
	g.shadow(0.1, 0.25, 3.4 * 0.70, 2.87 * 0.77, 0.39)
	g.solid(Vector3(0, 2.48 * 0.5, 0), Vector3(3.4, 2.48, 2.87))
	if _place_glb_mesh("res://assets/models/field/field_mill.glb", Vector3(-12.3, 0, -2.85), 0.19, 1.0, true):
		return
	house(Vector3(-12.3, 0, -2.85), 0.19, 3.4, 2.87, 2.48, "d3bb94", ["876d55", "ac8a68", "a18768", "a98865"], 2)


func crossing(pos: Vector3) -> void:
	g.at(pos, HeightMap.BRIDGE_YAW)
	for j in 11:
		var x := -1.78 + j * 0.35
		var h := 0.075 + 0.06 * sin(PI * j / 10)
		g.block(Vector3(x, h, 0), Vector3(0.34, 0.11, 1.60), ["bb9d70", "c6a579", "b49a76"][j % 3])
	for z: float in [-0.78, 0.78]:
		for x: float in [-1.55, 1.55]:
			g.column(x, z, 0, 0.75, 0.087, 0.077, EDGE, 6)
		g.tube(Vector3(-1.55, 0.67, z), Vector3(1.55, 0.67, z), 0.042, 0.042, EDGE, 6)
	g.solid(Vector3(0, HeightMap.BRIDGE_DECK * 0.5, 0), Vector3(HeightMap.BRIDGE_HALF_LENGTH * 2, HeightMap.BRIDGE_DECK, HeightMap.BRIDGE_HALF_WIDTH * 2))
	for side: float in [-1.0, 1.0]:
		var ramp := StaticBody3D.new()
		ramp.collision_layer = 1
		ramp.collision_mask = 0
		ramp.transform = g.frame
		var collision := CollisionShape3D.new()
		var wedge := ConvexPolygonShape3D.new()
		var corners := PackedVector3Array()
		for z: float in [-HeightMap.BRIDGE_HALF_WIDTH, HeightMap.BRIDGE_HALF_WIDTH]:
			corners.append(Vector3((HeightMap.BRIDGE_HALF_LENGTH - 0.01) * side, HeightMap.BRIDGE_DECK, z))
			corners.append(Vector3((HeightMap.BRIDGE_HALF_LENGTH - 0.01) * side, -0.03, z))
			corners.append(Vector3(HeightMap.BRIDGE_RAMP_END * side, -0.03, z))
		g.quad(Vector3(1.75 * side, 0.126, -0.75), Vector3(1.75 * side, 0.126, 0.75), Vector3(2.14 * side, 0.01, 0.75), Vector3(2.14 * side, 0.01, -0.75), Vector3.UP, g.clr("b79a71"))
		wedge.points = corners
		collision.shape = wedge
		ramp.add_child(collision)
		g.node.add_child(ramp)


func belfry(pos: Vector3) -> void:
	g.at(pos, 0.11, 1.24, true)
	g.solid(Vector3(0, 1.35, 0), Vector3(1.85, 2.70, 0.72))
	_place_glb_mesh("res://assets/models/field/field_belfry.glb", pos, 0.11, 1.24, true)


func ruin(pos: Vector3, sc: float, snow := false) -> void:
	g.at(pos, -0.19, sc, true)
	g.solid(Vector3(0, 1.0, 0), Vector3(1.75, 2.0, 1.25))
	var path := "res://assets/models/field/field_ruin_snow.glb" if snow else "res://assets/models/field/field_ruin_sand.glb"
	_place_glb_mesh(path, pos, -0.19, sc, true)


func water_gate(pos: Vector3) -> void:
	g.at(pos, 0.18, 1.14, true)
	g.solid(Vector3(0, 1.25, 0), Vector3(2.30, 2.50, 0.95))
	_place_glb_mesh("res://assets/models/field/field_water_gate.glb", pos, 0.18, 1.14, true)


func furnace(pos: Vector3) -> void:
	g.at(pos, -0.20, 1.16, true)
	g.solid(Vector3(0, 1.25, 0), Vector3(1.85, 2.50, 1.65))
	_place_glb_mesh("res://assets/models/field/field_furnace.glb", pos, -0.20, 1.16, true)


func aqueduct() -> void:
	var stream := terrain.layout.stream
	var bank: String = ["a1ad80", "bc9c75", "8a9791", "8fa785", "a8c2c5", "936e62"][area]
	var water: String = ["77aba2", "c0a77d", "849599", "729f95", "aac9cf", "c87e53"][area]
	g.at(Vector3.ZERO)
	g.frame = Transform3D.IDENTITY
	terrain.ribbon(stream, 2.14, bank, 0.043, 0.17)
	terrain.ribbon(stream, 1.87, water, 0.046, 0.14)
	for j in 32:
		var t := g.rng.randf_range(0.1, 0.9)
		var idx := g.rng.randi_range(0, stream.size() - 2)
		var v := stream[idx].lerp(stream[idx + 1], t)
		g.at(Vector3(v.x, 0, v.y))
		g.patch(0, 0, g.rng.randf_range(0.12, 0.35), 0.034, ["b3cdc0", "dac097", "a4b6b0", "b1c5ae", "d2dfdc", "f5ad62"][area], 0.051, 6, 0.24)
	if area in HeightMap.BRIDGE_REGIONS:
		var bridge := Layout.bridge_at(area)
		crossing(Vector3(bridge.x, 0, bridge.y))


func fallen_log(pos: Vector3, angle: float) -> void:
	g.at(pos, angle, 1.0, true)
	g.shadow(0.1, 0.1, 1.9, 0.59, 0.32)
	if _place_glb_mesh("res://assets/models/field/field_fallen_log.glb", pos, angle, 1.0, true):
		return
	g.tube(Vector3(-1.54, 0.36, 0), Vector3(1.46, 0.28, 0), 0.41, 0.28, "8c6b49", 9, 0.12)


func rusted_rails(start: Vector2, angle: float, length: float) -> void:
	g.at(Vector3(start.x, 0, start.y), angle)
	for j in ceili(length / 0.6):
		var z := j * 0.60
		g.block(Vector3(0, 0.038, z), Vector3(1.23, 0.074, 0.13), "755a48", Vector3(0, sin(j) * 0.06, 0))
	for x: float in [-0.42, 0.42]:
		g.block(Vector3(x, 0.102, length * 0.48), Vector3(0.072, 0.077, length), IRON)


func pond(pos: Vector3, rx: float, rz: float) -> void:
	g.at(pos)
	g.patch(0, 0, rx, rz, "879c80", 0.057, 21, 0.09)
	g.patch(0.03, 0.01, rx * 0.94, rz * 0.87, "759b90", 0.063, 21, 0.08)
	for j in 12:
		var a := g.rng.randf() * TAU
		var r := g.rng.randf_range(0.12, 0.73)
		var v := Vector2(cos(a) * rx * r, sin(a) * rz * r)
		g.patch(v.x, v.y, 0.17, 0.12, "a0b58a", 0.073, 8, 0.10)
		if j % 3 == 0:
			g.blob(Vector3(v.x, 0.096, v.y), Vector3(0.083, 0.065, 0.068), "e1b1b6", 6)


func beacon_flag(pos: Vector3, _color: String, _shape := 0) -> void:
	if _place_glb_mesh("res://assets/models/field/field_beacon_flag.glb", pos, -0.25, 1.0, true):
		return
	g.at(pos, -0.25, 1.0, true)
	g.column(0, 0, 0, 2.49, 0.085, 0.055, EDGE, 7)


func trailhead() -> void:
	wooden_signpost(Vector3(2.8, 0, 12.2), -0.35, 1.0)
	match area:
		0:
			fallen_log(Vector3(-5.05, 0, 8.84), -0.45)
			fungus(Vector3(-5.89, 0, 9.57), 0.82)
			for p: Vector3 in [Vector3(-4.3, 0, 8.58), Vector3(-5.7, 0, 9.08), Vector3(3.4, 0, 10.1)]:
				flowers(p, 1.03, "ecc085")
			beacon_flag(Vector3(3.55, 0, 10.47), "639684")
		1:
			crystal(Vector3(4.7, 0, 9.1), 0.95, ["80b8b0", "9dd0c0", "75b0b1"])
			cactus(Vector3(5.65, 0, 10.48), 1.12)
			biome_prop(2, Vector3(-5.2, 0, 9.6), 0.4, 1.0, false)
			beacon_flag(Vector3(-6.4, 0, 10.2), "ba6d55", 1)
		2:
			for j in 5:
				headstone(Vector3(-4.0 - j * 0.79, 0, 8.51 + sin(j) * 0.46), 0.64 + j * 0.09)
			beacon_flag(Vector3(4.2, 0, 10.1), "84719b")
		3:
			pond(Vector3(5.10, 0, 10.3), 2.04, 1.04)
			for p: Vector3 in [Vector3(3.6, 0, 10.2), Vector3(5.6, 0, 9.50), Vector3(4.7, 0, 11.4), Vector3(-4.9, 0, 9.1)]:
				reeds(p, 0.94)
			biome_prop(0, Vector3(-5.6, 0, 9.6), -0.45, 0.85, false)
		4:
			crystal(Vector3(4.58, 0, 9.72), 1.02, ["92bdcc", "a5cbd3", "bedbe1"])
			biome_prop(0, Vector3(-5.8, 0, 9.8), 0.35, 0.95, false)
			beacon_flag(Vector3(-4.4, 0, 10.3), "b86d65", 1)
		5:
			rusted_rails(Vector2(-5.0, 8.1), -0.49, 5.65)
			biome_prop(0, Vector3(-5.6, 0, 9.4), -0.49, 1.0, false)
			basalt(Vector3(4.91, 0, 10.6), 0.78)


func arena_marks() -> void:
	var tints := ["a6a27a", "c9a27a", "989d8d", "92a688", "c3d1cd", "9c8170"]
	var arena: Vector2 = Layout.ARENAS[area]
	for j in 28:
		var a := TAU * j / 28
		var p := arena + Vector2(cos(a) * 8.2, sin(a) * 7.4)
		g.at(Vector3(p.x, 0, p.y), -a)
		g.block(Vector3(0, 0.065, 0), Vector3(0.52, 0.13, 0.28), tints[area])
	for side: float in [-1.0, 1.0]:
		beacon_flag(Vector3(arena.x + side * 5.2, 0, arena.y - 6.0), "bc7059", 1)
	var altar := Vector3(arena.x, 0, arena.y - 10.5)
	match area:
		0:
			fallen_log(altar, 0.12)
			g.at(altar)
			wheel(Vector3(0, 1.1, -0.24), 1.04, Vector3.BACK)
		1: ruin(altar, 1.48)
		2: belfry(altar)
		3: water_gate(altar)
		4: crystal(altar, 1.95, ["98bece", "bad7da", "92bbcd"])
		5: furnace(altar)


func landmarks() -> void:
	var spots := terrain.layout.landmarks
	for i in spots.size():
		var center: Vector2 = spots[i].pos
		if i == 4:
			grotto(center)
			continue
		if i >= 5:
			# 외곽 신규 랜드마크 5, 6 — 바이옴 특화 대형 세트피스 (보물함/진입로와 떨어진 외곽 측면 배치)
			var off := Vector3(center.x + (-18.0 if i == 5 else 14.0), 0, center.y + (12.0 if i == 5 else 12.0))
			var wall_pos := off + Vector3(-4.2 if i == 5 else 4.2, 0, 2.2)
			var fire_pos := off + Vector3(2.8 if i == 5 else -2.8, 0, -2.0)
			biome_prop(0 if i == 5 else 1, off, -0.35 if i == 5 else 0.42, 1.15, true)
			ruined_house_wall(wall_pos, 0.25 if i == 5 else -0.35, 0.92)
			campfire(fire_pos, 1.0)
			_register_setpiece(Vector2(off.x, off.z), 7.5, BIOME_PROPS[clampi(area, 0, 5)][0 if i == 5 else 1])
			_register_setpiece(Vector2(wall_pos.x, wall_pos.z), 6.5, "prop_ruined_house_wall")
			_register_setpiece(Vector2(fire_pos.x, fire_pos.z), 5.5, "prop_campfire")
			beacon_flag(Vector3(center.x + 2.5, 0, center.y + 2.5), "c99554")
			continue
		var side: Vector2 = [Vector2(-5.7, 0), Vector2(5.5, 0), Vector2(-5.2, -4.4), Vector2(-2.2, -5.6)][i]
		_setpiece_footprints.append(Vector3(center.x + side.x, center.y + side.y, 7.0))
		g.origin = Vector3(center.x + side.x, 0, center.y + side.y)
		match i:
			0:
				match area:
					0:
						g.origin += Vector3(12.3, 0, 2.85)
						mill()
					1: ruin(Vector3.ZERO, 1.48)
					2: belfry(Vector3.ZERO)
					3: water_gate(Vector3.ZERO)
					4: ruin(Vector3.ZERO, 1.4, true)
					5: furnace(Vector3.ZERO)
			1:
				for k in 5:
					var p := Vector3(1.55 * cos(k * 1.6), 0, k * 1.18 - 2.5)
					match area:
						0: fungus(p, 1.65 + 0.35 * (k % 2))
						1: crystal(p, 1.45 + 0.29 * k, ["7bafb1", "94c4bb", "86bcb9"])
						2: headstone(p, 1.2 + 0.18 * (k % 3))
						3:
							if k == 2:
								broadleaf(p, 1.65, SWAMP)
							else:
								reeds(p, 1.3)
						4: crystal(p, 1.1 + 0.32 * k, ["98bece", "afcfdb", "92bbcd"])
						5: basalt(p, 1.1 + 0.24 * k)
			2:
				match area:
					0:
						fallen_log(Vector3.ZERO, -0.28)
						biome_prop(0, Vector3(2.8, 0, -1.8), -0.45, 0.95)
					1:
						biome_prop(0, Vector3.ZERO, 0.35, 1.0)
						camp_tent(Vector3(-3.2, 0, 1.4), 0.7)
						campfire(Vector3(1.4, 0, 1.8), 1.0)
					2:
						for k in 4:
							g.at(Vector3(k * 0.76, 0, sin(k) * 0.3))
							lantern(Vector3.ZERO, 1.45)
						biome_prop(2, Vector3(1.5, 0, -2.0), -0.2, 1.05)
					3:
						biome_prop(1, Vector3(0.0, 0, 0.0), 0.15, 1.0)
						biome_prop(0, Vector3(3.2, 0, 1.8), -0.6, 0.9)
					4:
						camp_tent(Vector3(-1.2, 0, -0.8), 0.25, 1.05)
						campfire(Vector3(1.1, 0, 0.4), 1.0)
						biome_prop(0, Vector3(-3.6, 0, 1.2), -0.5, 0.9)
					5:
						rusted_rails(Vector2(-1.1, -2.5), -0.36, 5.5)
						biome_prop(0, Vector3(0.0, 0, 0.0), -0.36, 1.1)
			3:
				match area:
					0: broadleaf(Vector3.ZERO, 1.8, FOREST)
					1: biome_prop(1, Vector3.ZERO, 0.25, 1.35)
					2: biome_prop(1, Vector3.ZERO, 0.12, 1.05)
					3: pond(Vector3.ZERO, 3.45, 2.4)
					4: biome_prop(2, Vector3.ZERO, 0.18, 1.15)
					5:
						furnace(Vector3.ZERO)
						rusted_rails(Vector2(2.6, -2.4), 0.1, 4.3)
		g.origin = Vector3.ZERO
		beacon_flag(Vector3(center.x + 2.3, 0, center.y + 2.4), "c99554")


func grotto(center: Vector2) -> void:
	var tone: String = ROCKS[area]
	g.at(Vector3(center.x, 0, center.y), 0, 1.0, true)
	for side: float in [-1.0, 1.0]:
		g.blob(Vector3(side * 4.4, 1.7, -2.5), Vector3(1.3, 2.1, 3.0), tone, 9, 0.12)
		g.solid(Vector3(side * 4.4, 1.5, -2.5), Vector3(1.6, 3, 4.0))
	g.blob(Vector3(0, 3.65, -2.6), Vector3(4.8, 1.0, 2.1), tone, 10, 0.10)
	g.block(Vector3(0, 1.65, -5.2), Vector3(8.0, 3.3, 0.8), tone)
	g.solid(Vector3(0, 1.65, -5.2), Vector3(8.0, 3.3, 0.8))
	g.solid(Vector3(0, 3.65, -2.9), Vector3(7.6, 0.8, 3.0))
	lantern(Vector3(-3.0, 1.0, 0.6), 1.2)
	g.at(Vector3(center.x, 0, center.y + 3.0))
	g.patch(0, 0, 2.4, 1.1, "b7b393", 0.045, 12, 0.12)


func treasure_caches() -> void:
	var base_mesh := VillageInk.get_instanced_mesh("res://assets/models/field/field_cache_base.glb", false, g.extra_fade)
	var lid_mesh := VillageInk.get_instanced_mesh("res://assets/models/field/field_cache_lid.glb", false, g.extra_fade)
	for cache in terrain.layout.caches:
		var p: Vector2 = cache.pos
		var holder := Node3D.new()
		holder.name = "Cache_" + cache.id.replace(":", "_")
		holder.position = Vector3(p.x, HeightMap.altitude(p + Vector2(0, -1.4), area), p.y - 1.4)
		g.node.add_child(holder)
		var chest := Painter.new(holder, 924 + area)
		chest.at(Vector3.ZERO)
		chest.shadow(0, 0, 0.73, 0.52, 0.34)
		if base_mesh != null:
			var mi_b := MeshInstance3D.new()
			mi_b.mesh = base_mesh
			holder.add_child(mi_b)
		else:
			chest.block(Vector3(0, 0.28, 0), Vector3(1.12, 0.56, 0.68), "779281")
		chest.finish()
		var lid := Node3D.new()
		lid.position = Vector3(0, 0.57, -0.34)
		holder.add_child(lid)
		if lid_mesh != null:
			var mi_l := MeshInstance3D.new()
			mi_l.mesh = lid_mesh
			lid.add_child(mi_l)
		else:
			var top := Painter.new(lid, 824 + area)
			top.at(Vector3.ZERO)
			top.block(Vector3(0, 0.055, 0.34), Vector3(1.16, 0.11, 0.74), "a0b096")
			top.finish()
		cache_lids[cache.id] = lid
		g.at(Vector3(holder.position.x, 0, holder.position.z))
		g.solid(Vector3(0, 0.3, 0), Vector3(1.12, 0.6, 0.68))


func waypoints() -> void:
	for wp in terrain.layout.waypoints:
		var p: Vector2 = wp.pos
		var obelisk_pos := Vector3(p.x, 0, p.y - 1.55)
		_place_solid_glb("field_waypoint", obelisk_pos, 0.0, 1.0, Vector3(0, 1.15, 0), Vector3(0.95, 2.3, 0.95), true)
		var ring := MeshInstance3D.new()
		ring.name = "WaypointRing_" + wp.id.replace(":", "_")
		var torus := TorusMesh.new()
		torus.inner_radius = 1.05
		torus.outer_radius = 1.24
		torus.rings = 32
		torus.ring_segments = 6
		ring.mesh = torus
		ring.scale.y = 0.2
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color("#5ae0c8") if wp.default_active else Color("#6e7e82")
		ring.material_override = mat
		ring.position = Vector3(p.x, HeightMap.altitude(p, area) + 0.08, p.y)
		g.node.add_child(ring)
		waypoint_rings[wp.id] = ring


func outer_ruins() -> void:
	var spot: Vector2 = terrain.layout.sideareas[1].pos
	# NW↔SE 대각 도로 축을 비워 두기 위해 남서/북동 측면에 유적을 배치한다.
	ruin(Vector3(spot.x - 11.5, 0, spot.y + 6.5), 1.25, area in [2, 4])
	ruin(Vector3(spot.x + 11.5, 0, spot.y - 8.5), 1.25, area in [2, 4])
	rocks(Vector3(spot.x - 10.5, 0, spot.y + 10.5), 1.2, ROCKS[area])
	rocks(Vector3(spot.x + 12.0, 0, spot.y - 4.0), 1.2, ROCKS[area])
	_setpiece_footprints.append(Vector3(spot.x - 11.5, spot.y + 6.5, 6.5))
	_setpiece_footprints.append(Vector3(spot.x + 11.5, spot.y - 8.5, 6.5))
	_setpiece_footprints.append(Vector3(spot.x - 10.5, spot.y + 10.5, 5.0))
	_setpiece_footprints.append(Vector3(spot.x + 12.0, spot.y - 4.0, 5.0))
	var lookout: Vector2 = terrain.layout.sideareas[2].pos
	beacon_flag(Vector3(lookout.x - 4.4, 0, lookout.y - 2.2), "bc8061", 1)
	beacon_flag(Vector3(lookout.x + 4.4, 0, lookout.y - 2.2), "6c9e96")
	for district in terrain.layout.districts:
		var p: Vector2 = district.pos
		for j in 4:
			var offset := Vector2.from_angle(j * TAU / 4 + 0.3) * 9.5
			var spot_v := p + offset
			if _on_road(spot_v) or terrain.layout.surface_at(spot_v).kind != "ground":
				continue
			flora(Vector3(spot_v.x, 0, spot_v.y), 1.4, j)


func _register_setpiece(pos: Vector2, radius: float, slug: String) -> void:
	_setpiece_footprints.append(Vector3(pos.x, pos.y, radius))
	setpiece_props.append({"pos": pos, "slug": slug, "radius": radius})


func _in_setpiece_footprint(p: Vector2) -> bool:
	for fp: Vector3 in _setpiece_footprints:
		var dx := p.x - fp.x
		var dz := p.y - fp.y
		if dx * dx + dz * dz < fp.z * fp.z:
			return true
	return false


func _on_road(p: Vector2) -> bool:
	var uv := (p - terrain.texture_bounds.position) / terrain.texture_bounds.size
	var sz := terrain.tracks.get_size()
	var cell_xy := Vector2i(uv * Vector2(sz)).clamp(Vector2i.ZERO, sz - Vector2i.ONE)
	return terrain.tracks.get_pixelv(cell_xy).r > 0.015


func _near_road(p: Vector2, pad: float) -> bool:
	if _on_road(p):
		return true
	for r_scale: float in [0.35, 0.68, 1.0]:
		var r := pad * r_scale
		var d := r * 0.7071
		for off: Vector2 in [
			Vector2(r, 0), Vector2(-r, 0), Vector2(0, r), Vector2(0, -r),
			Vector2(d, d), Vector2(-d, d), Vector2(d, -d), Vector2(-d, -d),
		]:
			if _on_road(p + off):
				return true
	return false


func _cluster_clear(p: Vector2, placed: Array[Vector2]) -> bool:
	if not Layout.BOUNDS.grow(-10.0).has_point(p):
		return false
	if not terrain.layout.clear_for_body(p, 4.5):
		return false
	if terrain.layout.surface_at(p).kind != "ground":
		return false
	for k in 4:
		var sp := p + Vector2.from_angle(TAU * float(k) / 4.0) * 2.25
		if terrain.layout.surface_at(sp).kind != "ground":
			return false
	for k in 8:
		var sp := p + Vector2.from_angle(TAU * float(k) / 8.0) * 4.5
		if terrain.layout.surface_at(sp).kind != "ground":
			return false
	if p.distance_to(Layout.ENTRY) < 18.0 or p.distance_to(Layout.ARENAS[area]) < 22.0:
		return false
	for lm in terrain.layout.landmarks:
		if p.distance_to(lm.pos) < 13.0:
			return false
	for c in terrain.layout.caches:
		if p.distance_to(c.pos) < 12.0:
			return false
	for wp in terrain.layout.waypoints:
		if p.distance_to(wp.pos) < 11.0:
			return false
	for cr in terrain.layout.crossings:
		if p.distance_to(cr.pos) < (cr.half_size as Vector2).x + 8.0:
			return false
	for other in placed:
		if p.distance_to(other) < 24.0:
			return false
	# 도로 중심에서 최소 7.5m 이상 떨어져 보행·치유사·상인·스폰 포켓과 간섭하지 않게 보장한다.
	for road in terrain.layout.routes:
		for i in road.size() - 1:
			if Geometry2D.get_closest_point_to_segment(p, road[i], road[i + 1]).distance_squared_to(p) < 7.5 * 7.5:
				return false
	if _on_road(p):
		return false
	return true


func _theme_setpieces() -> void:
	# 도로 옆 여백에 18~24개의 스토리텔링 클러스터(마차 습격·폐허·야영지·바이옴 군락)를 배치한다.
	var placed: Array[Vector2] = []
	var target := 22
	var kind_cursor := 0
	for road_idx in terrain.layout.routes.size():
		if placed.size() >= target:
			break
		var road: PackedVector2Array = terrain.layout.routes[road_idx]
		for i in road.size() - 1:
			if placed.size() >= target:
				break
			var a := road[i]
			var b := road[i + 1]
			var seg := b - a
			if seg.length() < 26.0:
				continue
			var normal := seg.normalized().orthogonal()
			for side: float in [1.0, -1.0]:
				var candidate := a.lerp(b, g.rng.randf_range(0.28, 0.72)) + normal * side * g.rng.randf_range(10.5, 14.5)
				if not _cluster_clear(candidate, placed):
					continue
				var yaw := atan2(normal.x * side, normal.y * side) + g.rng.randf_range(-0.4, 0.4)
				var off1: Vector3
				var off2: Vector3
				match kind_cursor % 4:
					0:
						off1 = Vector3(3.1, 0, 1.4).rotated(Vector3.UP, yaw)
						off2 = Vector3(-2.6, 0, -1.8).rotated(Vector3.UP, yaw)
					1:
						off1 = Vector3(3.4, 0, 0.6).rotated(Vector3.UP, yaw)
						off2 = Vector3(-2.8, 0, 1.8).rotated(Vector3.UP, yaw)
					2:
						off1 = Vector3(0.4, 0, 2.5).rotated(Vector3.UP, yaw)
						off2 = Vector3(-2.5, 0, 1.8).rotated(Vector3.UP, yaw)
					_:
						off1 = Vector3(2.8, 0, 1.5).rotated(Vector3.UP, yaw)
						off2 = Vector3(-2.6, 0, -1.4).rotated(Vector3.UP, yaw)
				var p1 := candidate + Vector2(off1.x, off1.z)
				var p2 := candidate + Vector2(off2.x, off2.z)
				var subs_clear := true
				for sub: Vector2 in [candidate, p1, p2]:
					if terrain.layout.surface_at(sub).kind != "ground" or _on_road(sub) or _near_road(sub, 1.6):
						subs_clear = false
						break
					for cr in terrain.layout.crossings:
						var cpos: Vector2 = cr.pos
						var chs: Vector2 = cr.half_size
						if absf(sub.x - cpos.x) < chs.x + 3.0 and absf(sub.y - cpos.y) < chs.y + 3.0:
							subs_clear = false
							break
					if not subs_clear:
						break
				if not subs_clear:
					continue
				placed.append(candidate)
				var base := Vector3(candidate.x, 0, candidate.y)
				var s0 := ""
				var s1 := ""
				var s2 := ""
				match kind_cursor % 4:
					0:
						# 습격당한 마차 현장
						if kind_cursor % 8 == 0:
							wrecked_wagon(base, yaw, g.rng.randf_range(0.95, 1.08))
							s0 = "prop_wrecked_wagon"
						else:
							biome_prop(0, base, yaw, g.rng.randf_range(0.95, 1.08), true)
							s0 = BIOME_PROPS[clampi(area, 0, 5)][0]
						broken_cart(base + off1, yaw + 0.9, 0.95)
						barricade(base + off2, yaw - 0.5, 1.0)
						s1 = "prop_broken_cart"
						s2 = "prop_barricade"
					1:
						# 폐허 오두막 / 초소
						ruined_house_wall(base, yaw, g.rng.randf_range(0.95, 1.06))
						ruined_roof_frame(base + off1, yaw + 0.35, 0.92)
						s0 = "prop_ruined_house_wall"
						s1 = "prop_ruined_roof_frame"
						if area in [0, 3]:
							tree_stump(base + off2, 1.0)
							s2 = "prop_tree_stump"
						elif area == 2:
							dead_tree(base + off2, 0.72)
							s2 = "prop_dead_tree"
						else:
							rocks(base + off2, 0.95, ROCKS[area], 2)
							s2 = "prop_biome_rocks"
					2:
						# 버려진 탐험 야영지
						camp_tent(base, yaw, 1.0)
						campfire(base + off1, 1.0)
						wooden_signpost(base + off2, yaw + 0.4, 1.0)
						s0 = "prop_camp_tent"
						s1 = "prop_campfire"
						s2 = "prop_wooden_signpost"
					_:
						# 바이옴 특화 유적·지형 군락
						biome_prop(1, base, yaw, g.rng.randf_range(0.95, 1.15), true)
						biome_prop(2, base + off1, yaw + 0.8, 1.05, true)
						s0 = BIOME_PROPS[clampi(area, 0, 5)][1]
						s1 = BIOME_PROPS[clampi(area, 0, 5)][2]
						if area in [0, 3]:
							boulder_moss(base + off2, 1.1)
							s2 = "prop_boulder_moss"
						else:
							rocks(base + off2, 1.10, ROCKS[area], 3)
							s2 = "prop_biome_rocks"
				_register_setpiece(candidate, 6.5, s0)
				_register_setpiece(p1, 5.5, s1)
				_register_setpiece(p2, 5.5, s2)
				kind_cursor += 1
				break


func flora(pos: Vector3, sc: float, index: int) -> void:
	match area:
		0:
			if index % 4 == 1:
				broadleaf(pos, sc, FOREST)
			else:
				conifer(pos, sc)
		1:
			if index % 3 == 0:
				crystal(pos, sc, ["76aaa9", "a6c5b5", "9cbab0"])
			else:
				cactus(pos, sc)
		2:
			if index % 4 == 0:
				broadleaf(pos, sc * 0.89, AUTUMN)
			elif index % 4 == 1:
				conifer(pos, sc * 0.85)
			else:
				headstone(pos, sc)
		3:
			if index % 4 == 0:
				broadleaf(pos, sc, SWAMP)
			else:
				reeds(pos, sc * 1.35)
		4:
			if index % 4 == 0:
				crystal(pos, sc, ["a1c7d2", "b5d4db", "9cbdc9"])
			else:
				conifer(pos, sc, true)
		5:
			if index % 4 == 0:
				crystal(pos, sc, ["cc875e", "d39767", "ac795d"])
			else:
				basalt(pos, sc)


func _prototypes() -> Array:
	var ground_painter := g
	var results := []
	for i in 16:
		var holder := Node3D.new()
		g = Painter.new(holder, 701 + area * 100 + i)
		g.fade = ground_painter.fade
		g.opaque = ground_painter.opaque
		g.contact = ground_painter.contact
		g.extra_fade = ground_painter.extra_fade
		match i:
			0, 1, 2, 3: flora(Vector3.ZERO, 1.0, i)
			4: dead_tree(Vector3.ZERO, 1.0)
			5:
				if area in [0, 3]:
					tree_stump(Vector3.ZERO, 1.0)
				elif area == 2:
					dead_tree(Vector3.ZERO, 0.62)
				else:
					rocks(Vector3.ZERO, 0.85, ROCKS[area], 2)
			6: rocks(Vector3.ZERO, 1.0, ROCKS[area], 3)
			7:
				if area in [0, 3]:
					boulder_moss(Vector3.ZERO, 1.0)
				else:
					rocks(Vector3.ZERO, 1.10, ROCKS[area], 3)
			8: boulder_tall(Vector3.ZERO, 1.0)
			9:
				match area:
					0: fungus(Vector3.ZERO, 1.0)
					1: biome_prop(2, Vector3.ZERO, 0.0, 1.0, true)
					2: biome_prop(2, Vector3.ZERO, 0.0, 0.9, true)
					3: reeds(Vector3.ZERO, 1.3)
					4: biome_prop(2, Vector3.ZERO, 0.0, 0.95, true)
					5: biome_prop(2, Vector3.ZERO, 0.0, 1.05, true)
			10:
				match area:
					0: biome_prop(2, Vector3.ZERO, 0.0, 0.9, true)
					1: biome_prop(1, Vector3.ZERO, 0.0, 0.85, true)
					2: headstone(Vector3.ZERO, 1.15)
					3: biome_prop(2, Vector3.ZERO, 0.0, 0.95, true)
					4: conifer(Vector3.ZERO, 1.1, true)
					5: basalt(Vector3.ZERO, 1.15)
			11, 12:
				if area in [0, 3, 4]:
					flowers(Vector3.ZERO, 1.0, "e6cc88" if area == 0 else ("d4a9bf" if area == 3 else "c8e6ee"))
				else:
					grasses(Vector3.ZERO, 1.0, ["89a260", "b8a771", "81917b", "8da279", "a0b1ab", "9a826c"][area])
			_:
				grasses(Vector3.ZERO, 1.0, ["89a260", "b8a771", "81917b", "8da279", "a0b1ab", "9a826c"][area])
		g.finish()
		var parts := []
		var solids := []
		for child in holder.get_children():
			if child is MeshInstance3D:
				parts.append([child.mesh, child.cast_shadow])
			elif child is StaticBody3D:
				solids.append([child.transform, child.get_child(0).shape])
		results.append({"parts": parts, "solids": solids})
		holder.free()
	g = ground_painter
	return results


func _groves() -> void:
	var shapes := _prototypes()
	var cells := {}
	var cell_bodies: Dictionary = {}
	var banks := PackedVector2Array()
	var water := terrain.layout.stream
	for i in water.size() - 1:
		var steps := maxi(1, ceili(water[i].distance_to(water[i + 1]) / 2.2))
		for k in steps:
			banks.append(water[i].lerp(water[i + 1], float(k) / float(steps)))
	var bank_grid: Dictionary = {}
	for bank in banks:
		var bkey := Vector2i(floori(bank.x / 8.0), floori(bank.y / 8.0))
		if not bank_grid.has(bkey):
			bank_grid[bkey] = []
		bank_grid[bkey].append(bank)
	for z in range(-226, 227, 9):
		for x in range(-258, 259, 9):
			var center := Vector2(x + g.rng.randf_range(-3.6, 3.6), z + g.rng.randf_range(-3.6, 3.6))
			var grove := g.rng.randi_range(0, 4)
			for j in 3:
				var p := center + Vector2(g.rng.randf_range(-3.4, 3.4), g.rng.randf_range(-3.4, 3.4))
				var surface: Dictionary = terrain.layout.surface_at(p)
				if not surface.walkable or surface.kind == "bridge":
					continue
				if _on_road(p):
					continue
				if _in_setpiece_footprint(p):
					continue
				var tall := j == 0 or (j == 1 and sin(center.x * 0.14) + cos(center.y * 0.19) > 0.48)
				var variation: int
				if tall:
					var r := g.rng.randf()
					if r < 0.72:
						variation = grove
					elif r < 0.84:
						variation = 8
					else:
						variation = 10
				else:
					variation = [5, 6, 7, 9, 11, 12, 13, 14, 15][g.rng.randi_range(0, 8)]
				var has_solid: bool = not shapes[variation].solids.is_empty()
				# 수면/늪 위 육상 프롭 전면 배제 (늪지 갈대 슬롯 9만 예외 허용)
				if surface.kind != "ground" and not (area == 3 and variation == 9 and surface.kind == "swamp"):
					continue
				var road_pad := 4.0 if variation in [9, 10] else 3.2
				if (tall or has_solid) and _near_road(p, road_pad):
					continue
				if (tall or has_solid) and (p.distance_to(Layout.ENTRY) < 12.0 or p.distance_to(Layout.ARENAS[area]) < 15.0):
					continue
				var sc := g.rng.randf_range(0.84, 1.38) if tall else g.rng.randf_range(0.68, 1.25)
				if (tall or has_solid) and (absf(p.x) < 3.0 or _beside_landmark(p) or p.distance_squared_to(Layout.bridge_at(area)) < 25):
					continue
				if not tall and not has_solid:
					var near_anchor := false
					for spot in terrain.layout.waypoints:
						if p.distance_squared_to(spot.pos) < 4.5 * 4.5:
							near_anchor = true
							break
					if not near_anchor:
						for spot in terrain.layout.caches:
							if p.distance_squared_to(spot.pos) < 4.0 * 4.0:
								near_anchor = true
								break
					if near_anchor:
						continue
				var blocks_crossing := false
				var cx_pad := 5.0 if (tall or has_solid) else 2.0
				var cy_pad := 3.0 if (tall or has_solid) else 1.5
				for cr in terrain.layout.crossings:
					var cpos: Vector2 = cr.pos
					var chs: Vector2 = cr.half_size
					if absf(p.x - cpos.x) < chs.x + cx_pad and absf(p.y - cpos.y) < chs.y + cy_pad:
						blocks_crossing = true
						break
				if blocks_crossing:
					continue
				var on_bank := false
				var p_bkey := Vector2i(floori(p.x / 8.0), floori(p.y / 8.0))
				for bz in range(p_bkey.y - 1, p_bkey.y + 2):
					for bx in range(p_bkey.x - 1, p_bkey.x + 2):
						var bucket: Array = bank_grid.get(Vector2i(bx, bz), [])
						for bank: Vector2 in bucket:
							if p.distance_squared_to(bank) < 5.2:
								on_bank = true
								break
						if on_bank:
							break
					if on_bank:
						break
				if on_bank:
					continue
				var pose := Transform3D(Basis(Vector3.UP, g.rng.randf() * TAU).scaled(Vector3.ONE * sc),
					Vector3(p.x, HeightMap.altitude(p, area), p.y))
				var key := Vector3i(floori(p.x / 64.0), floori(p.y / 64.0), variation)
				if not cells.has(key):
					cells[key] = []
				cells[key].append(pose)
				grove_samples.append({"pos": p, "variation": variation})
				if not shapes[variation].solids.is_empty() and Layout.BOUNDS.has_point(p):
					var solids: Array = shapes[variation].solids
					var ckey := Vector2i(key.x, key.y)
					var cbody: StaticBody3D = cell_bodies.get(ckey)
					if cbody == null:
						cbody = StaticBody3D.new()
						cbody.collision_mask = 0
						g.node.add_child(cbody)
						cell_bodies[ckey] = cbody
					for solid in solids:
						var collision := CollisionShape3D.new()
						collision.shape = solid[1]
						collision.transform = pose * solid[0]
						cbody.add_child(collision)
	for key: Vector3i in cells:
		var poses: Array = cells[key]
		for part in shapes[key.z].parts:
			var instances := MultiMesh.new()
			instances.transform_format = MultiMesh.TRANSFORM_3D
			instances.mesh = part[0]
			instances.instance_count = poses.size()
			for i in poses.size():
				instances.set_instance_transform(i, poses[i])
			var grove := MultiMeshInstance3D.new()
			grove.multimesh = instances
			grove.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if key.z in [5, 6, 7, 11, 12, 13, 14, 15] else part[1]
			grove.visibility_range_end = 100.0
			grove.visibility_range_end_margin = 8.0
			grove.set_meta("grove_variation", key.z)
			g.node.add_child(grove)
	g.node.set_meta("grove_samples", grove_samples)


func _beside_landmark(point: Vector2) -> bool:
	for spot in terrain.layout.landmarks:
		if point.distance_squared_to(spot.pos) < 81:
			return true
	for spot in terrain.layout.caches:
		if point.distance_squared_to(spot.pos) < 64:
			return true
	for spot in terrain.layout.waypoints:
		if point.distance_squared_to(spot.pos) < 49:
			return true
	return false


func _boundary_posts() -> void:
	var color: String = ["896b4d", "bd946c", "747d78", "8d8568", "95a4a2", "846b61"][area]
	var cord: String = ["a2885a", "bc9863", "475652", "968964", "a88f76", "665758"][area]
	var bounds := Layout.BOUNDS
	var corners := [bounds.position, Vector2(bounds.end.x, bounds.position.y), bounds.end, Vector2(bounds.position.x, bounds.end.y)]
	for side in 4:
		var a: Vector2 = corners[side]
		var b: Vector2 = corners[(side + 1) % 4]
		var count := ceili(a.distance_to(b) / 8.0)
		for k in count:
			var p := a.lerp(b, float(k) / count)
			var q := a.lerp(b, float(k + 1) / count)
			g.at(Vector3(p.x, 0, p.y))
			var h := 0.78 + 0.14 * (k % 3)
			g.column(0, 0, 0, h, 0.15, 0.11, color, 5)
			var far := Vector3(q.x - p.x, HeightMap.altitude(q, area) - g.frame.origin.y + 0.68, q.y - p.y)
			var middle := (Vector3.UP * 0.68 + far) * 0.5 - Vector3.UP * 0.18
			g.tube(Vector3.UP * 0.68, middle, 0.028, 0.028, cord, 4)
			g.tube(middle, far, 0.028, 0.028, cord, 4)


func generate() -> void:
	aqueduct()
	landmarks()
	g.origin = Vector3(Layout.ENTRY.x, 0, Layout.ENTRY.y - 9.2)
	return_shrine()
	trailhead()
	g.origin = Vector3.ZERO
	arena_marks()
	outer_ruins()
	treasure_caches()
	waypoints()
	_boundary_posts()
	_theme_setpieces()
	_groves()
