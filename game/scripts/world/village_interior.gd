extends RefCounted
## 독립 실내 8곳(상점·여관·촌장 회관·창고 작업실·가정집 4채) 컷어웨이 스테이지 생성기.

const Painter = preload("res://scripts/world/scenery_mesh.gd")
const VillageLayout = preload("res://scripts/world/village_layout.gd")
const Village = preload("res://scripts/world/village.gd")
const VillageInk = preload("res://scripts/world/village_ink.gd")

const PROP_PATHS := {
	"counter": "res://assets/models/village/int_counter.glb",
	"bed": "res://assets/models/village/int_bed.glb",
	"table": "res://assets/models/village/int_table.glb",
	"chair": "res://assets/models/village/int_chair.glb",
	"bookshelf": "res://assets/models/village/int_bookshelf.glb",
	"fireplace": "res://assets/models/village/int_fireplace.glb",
	"weapon_rack": "res://assets/models/village/int_weapon_rack.glb",
	"workbench": "res://assets/models/village/int_workbench.glb",
	"rug": "res://assets/models/village/int_rug.glb",
	"keg_rack": "res://assets/models/village/int_keg_rack.glb",
	"wardrobe": "res://assets/models/village/int_wardrobe.glb",
	"plant": "res://assets/models/village/int_potted_plant.glb",
}


static func build(painter: Painter, id: String) -> Dictionary:
	var spec: Dictionary = VillageLayout.INTERIORS.get(id, {})
	if spec.is_empty():
		return {}
	var sz: Vector2 = spec.size
	var w := sz.x
	var d := sz.y
	var half_w := w * 0.5
	var half_d := d * 0.5
	var wall_h := 3.45
	var props := Village.new(painter)

	# 바닥 목재/석재 널빤지 + 단단한 물리 바닥
	painter.at(Vector3.ZERO)
	var base_hex: String = spec.floor_hex
	var alt_hex: String = spec.floor_alt
	painter.block(Vector3(0, -0.20, 0), Vector3(w + 0.6, 0.40, d + 0.6), alt_hex)
	var plank_n := maxi(6, roundi(d / 0.9))
	var plank_d := d / float(plank_n)
	for i in plank_n:
		var pz := -half_d + (float(i) + 0.5) * plank_d
		painter.block(Vector3(0, 0.006, pz), Vector3(w - 0.1, 0.02, plank_d - 0.03), base_hex if i % 2 == 0 else alt_hex)
	painter.solid(Vector3(0, -0.25, 0), Vector3(w + 1.0, 0.5, d + 1.0)).set_meta("boundary_wall", true)

	# 경계 충돌 벽(boundary_wall 메타로 지도 _footprints 제외)
	for side: float in [-1.0, 1.0]:
		painter.solid(Vector3(side * (half_w + 0.35), 1.8, 0), Vector3(0.7, 3.6, d + 1.4)).set_meta("boundary_wall", true)
		painter.solid(Vector3(0, 1.8, side * (half_d + 0.35)), Vector3(w + 1.4, 3.6, 0.7)).set_meta("boundary_wall", true)

	# 시각 벽체(컷어웨이: 뒷벽 -Z는 전체 높이, 옆벽 ±X는 중간~전높이, 앞벽 +Z는 0.32m 낮은 턱)
	painter.block(Vector3(0, wall_h * 0.5, -half_d - 0.14), Vector3(w + 0.56, wall_h, 0.28), "e9d9b4")
	painter.block(Vector3(0, 0.36, -half_d - 0.11), Vector3(w + 0.44, 0.72, 0.32), "7a5539")
	painter.block(Vector3(0, wall_h + 0.08, -half_d - 0.14), Vector3(w + 0.66, 0.22, 0.36), "5b3a29")
	# 뒷벽 기둥 & 따뜻한 채광 창문
	for px: float in [-half_w, -half_w * 0.35, half_w * 0.35, half_w]:
		painter.block(Vector3(px, wall_h * 0.5, -half_d - 0.02), Vector3(0.28, wall_h, 0.22), "5b3a29")
	for wx: float in [-half_w * 0.62, half_w * 0.62]:
		painter.block(Vector3(wx, 2.05, -half_d + 0.01), Vector3(1.42, 1.32, 0.14), "5b3a29")
		painter.block(Vector3(wx, 2.05, -half_d + 0.03), Vector3(1.18, 1.06, 0.08), "ffdf96")
		painter.block(Vector3(wx, 2.05, -half_d + 0.05), Vector3(0.08, 1.12, 0.10), "5b3a29")
		painter.block(Vector3(wx, 2.05, -half_d + 0.05), Vector3(1.24, 0.08, 0.10), "5b3a29")
	# 좌/우 컷어웨이 벽
	for side: float in [-1.0, 1.0]:
		var side_h := 2.65 if side < 0 else 1.55
		painter.block(Vector3(side * (half_w + 0.14), side_h * 0.5, 0), Vector3(0.28, side_h, d + 0.28), "e2cfa8")
		painter.block(Vector3(side * (half_w + 0.14), side_h + 0.07, 0), Vector3(0.36, 0.16, d + 0.36), "5b3a29")
	# 카메라 쪽(+Z) 낮은 컷어웨이 턱 + 출구 발판
	var ex: Vector2 = spec.exit
	painter.block(Vector3((-half_w + ex.x - 1.2) * 0.5, 0.16, half_d + 0.12), Vector3(maxf(0.4, (ex.x - 1.2) - (-half_w)), 0.32, 0.24), "5b3a29")
	painter.block(Vector3((half_w + ex.x + 1.2) * 0.5, 0.16, half_d + 0.12), Vector3(maxf(0.4, half_w - (ex.x + 1.2)), 0.32, 0.24), "5b3a29")
	painter.block(Vector3(ex.x, 0.04, ex.y + 0.35), Vector3(2.3, 0.08, 1.1), "d9a95e")
	painter.block(Vector3(ex.x, 0.05, ex.y + 0.85), Vector3(2.5, 0.10, 0.20), "6b4832")

	var anchors := {"exit": _to_world(ex)}
	var lights: Array[Dictionary] = []

	var place := func(key: String, pos: Vector2, yaw := 0.0, sc := 1.0, solid_size := Vector3.ZERO) -> void:
		var path: String = PROP_PATHS.get(key, "")
		if path.is_empty():
			return
		var p3 := Vector3(pos.x, 0.0, pos.y)
		if solid_size != Vector3.ZERO:
			painter.at(p3, yaw, sc, true)
			painter.solid(Vector3(0, solid_size.y * 0.5, 0), solid_size)
		props._place_glb(path, p3, yaw, Vector3.ONE * sc, false, false, false)

	match id:
		"shop":
			place.call("rug", Vector2(0.0, 0.6), 0.0, 1.35)
			place.call("counter", Vector2(0.0, -2.5), 0.0, 1.1, Vector3(2.9, 1.05, 0.9))
			props.npc(Vector3(0.0, 0.0, -3.55), 1, 0.0)
			place.call("weapon_rack", Vector2(-3.8, -3.6), 0.0, 1.05, Vector3(1.5, 1.8, 0.6))
			place.call("weapon_rack", Vector2(3.8, -3.6), 0.0, 1.05, Vector3(1.5, 1.8, 0.6))
			place.call("workbench", Vector2(-4.4, 0.4), PI * 0.5, 0.95, Vector3(1.7, 0.95, 0.78))
			place.call("bookshelf", Vector2(4.9, 0.2), -PI * 0.5, 1.0, Vector3(1.45, 2.0, 0.5))
			props.village_barrel(Vector3(4.5, 0.0, 2.8), 0.2, 0.95)
			props.village_crate(Vector3(-4.5, 0.0, 2.8), 0.35, 0.85)
			anchors["shop"] = _to_world(spec.service_pos)
			lights.append({"pos": Vector3(0.0, 2.6, -2.2), "color": Color("#ffdfb0"), "energy": 2.2, "range": 10.5})
		"inn":
			place.call("rug", Vector2(-1.6, 1.0), 0.0, 1.3)
			place.call("counter", Vector2(-1.6, -2.8), 0.0, 1.08, Vector3(2.85, 1.05, 0.9))
			props.npc(Vector3(-1.6, 0.0, -3.85), 4, 0.0)
			place.call("keg_rack", Vector2(-4.8, -3.8), 0.0, 1.05, Vector3(1.5, 1.25, 0.78))
			place.call("fireplace", Vector2(4.2, -4.55), 0.0, 1.05, Vector3(2.0, 2.2, 0.9))
			place.call("table", Vector2(-4.2, 0.8), 0.0, 0.96, Vector3(1.6, 0.8, 1.0))
			place.call("chair", Vector2(-4.2, 1.95), PI, 1.0)
			place.call("chair", Vector2(-4.2, -0.35), 0.0, 1.0)
			place.call("bed", Vector2(5.45, -0.6), -PI * 0.5, 1.0, Vector3(1.25, 0.9, 2.1))
			place.call("bed", Vector2(5.45, 2.1), -PI * 0.5, 1.0, Vector3(1.25, 0.9, 2.1))
			place.call("plant", Vector2(-5.7, 3.8), 0.0, 1.0)
			anchors["inn"] = _to_world(spec.service_pos)
			lights.append({"pos": Vector3(4.2, 1.35, -3.6), "color": Color("#ffaa5c"), "energy": 3.0, "range": 10.5})
			lights.append({"pos": Vector3(-1.6, 2.8, -2.2), "color": Color("#ffe3b2"), "energy": 2.0, "range": 11.0})
		"elder":
			place.call("rug", Vector2(0.0, 0.5), 0.0, 1.65)
			place.call("table", Vector2(0.0, -3.2), 0.0, 1.15, Vector3(1.85, 0.85, 1.1))
			props.npc(Vector3(0.0, 0.0, -2.1), 0, 0.0)
			place.call("bookshelf", Vector2(-4.6, -4.4), 0.0, 1.05, Vector3(1.5, 2.1, 0.5))
			place.call("bookshelf", Vector2(4.6, -4.4), 0.0, 1.05, Vector3(1.5, 2.1, 0.5))
			place.call("chair", Vector2(-2.2, 0.6), PI * 0.5, 1.0)
			place.call("chair", Vector2(2.2, 0.6), -PI * 0.5, 1.0)
			place.call("plant", Vector2(-5.5, 3.4), 0.0, 1.1)
			place.call("plant", Vector2(5.5, 3.4), 0.0, 1.1)
			anchors["elder"] = _to_world(spec.service_pos)
			lights.append({"pos": Vector3(0.0, 3.0, -1.8), "color": Color("#ffeac2"), "energy": 2.4, "range": 12.0})
		"chest":
			place.call("rug", Vector2(0.0, 0.6), 0.0, 1.2)
			props.treasure(Vector3(0.0, 0.0, -2.5))
			place.call("workbench", Vector2(-3.4, -2.8), 0.0, 1.0, Vector3(1.8, 0.9, 0.8))
			place.call("weapon_rack", Vector2(3.5, -3.2), 0.0, 1.0, Vector3(1.4, 1.75, 0.5))
			props.village_crate(Vector3(-4.0, 0.0, 1.4), 0.25, 0.9)
			props.village_crate(Vector3(-3.3, 0.0, 2.1), -0.35, 0.7)
			props.village_barrel(Vector3(3.9, 0.0, 1.6), 0.1, 0.95)
			props.village_barrel(Vector3(3.9, 0.0, 2.5), 0.4, 0.85)
			anchors["chest"] = _to_world(spec.service_pos)
			lights.append({"pos": Vector3(0.0, 2.6, -1.5), "color": Color("#ffdca6"), "energy": 2.1, "range": 10.0})
		"house_1":
			place.call("rug", Vector2(0.0, 0.5), 0.0, 1.1)
			place.call("bed", Vector2(3.4, -2.1), -PI * 0.5, 1.0, Vector3(1.25, 0.9, 2.1))
			place.call("wardrobe", Vector2(-3.8, -3.5), 0.0, 1.0, Vector3(1.2, 1.9, 0.6))
			place.call("table", Vector2(-1.4, -2.3), 0.0, 0.9, Vector3(1.45, 0.78, 0.9))
			place.call("plant", Vector2(3.9, 2.8), 0.0, 1.0)
			props.npc(Vector3(-1.4, 0.0, -1.1), 5, 0.25)
			anchors["villager_1"] = _to_world(spec.service_pos)
			lights.append({"pos": Vector3(0.0, 2.6, -1.0), "color": Color("#ffe2b3"), "energy": 1.9, "range": 9.5})
		"house_2":
			place.call("rug", Vector2(0.0, 0.4), 0.0, 1.1)
			place.call("bookshelf", Vector2(-3.3, -3.6), 0.0, 1.0, Vector3(1.45, 2.0, 0.5))
			place.call("bookshelf", Vector2(-1.6, -3.6), 0.0, 1.0, Vector3(1.45, 2.0, 0.5))
			place.call("bed", Vector2(3.5, -2.1), -PI * 0.5, 1.0, Vector3(1.25, 0.9, 2.1))
			place.call("table", Vector2(-2.2, 0.8), 0.0, 0.92, Vector3(1.45, 0.78, 0.9))
			place.call("chair", Vector2(-2.2, 1.8), PI, 1.0)
			props.npc(Vector3(1.4, 0.0, -1.0), 6, -0.35)
			anchors["villager_2"] = _to_world(spec.service_pos)
			lights.append({"pos": Vector3(0.0, 2.6, -1.0), "color": Color("#ffe3bd"), "energy": 1.9, "range": 9.5})
		"house_3":
			place.call("rug", Vector2(0.0, 0.4), 0.0, 1.1)
			place.call("workbench", Vector2(2.8, -3.1), 0.0, 0.95, Vector3(1.75, 0.9, 0.78))
			place.call("bed", Vector2(-3.5, -2.0), PI * 0.5, 1.0, Vector3(1.25, 0.9, 2.1))
			place.call("wardrobe", Vector2(3.8, 1.2), -PI * 0.5, 1.0, Vector3(1.2, 1.9, 0.6))
			props.village_crate(Vector3(-3.8, 0.0, 2.2), 0.4, 0.75)
			props.npc(Vector3(-1.2, 0.0, -1.2), 5, 0.15)
			anchors["villager_3"] = _to_world(spec.service_pos)
			lights.append({"pos": Vector3(0.0, 2.6, -1.0), "color": Color("#ffe0b0"), "energy": 1.9, "range": 9.5})
		"house_4":
			place.call("rug", Vector2(0.0, 0.4), 0.0, 1.15)
			place.call("fireplace", Vector2(-2.8, -3.85), 0.0, 0.96, Vector3(1.9, 2.1, 0.85))
			place.call("table", Vector2(2.2, 0.6), 0.0, 0.95, Vector3(1.5, 0.78, 0.95))
			place.call("bed", Vector2(3.4, -2.1), -PI * 0.5, 1.0, Vector3(1.25, 0.9, 2.1))
			place.call("plant", Vector2(-4.0, 2.6), 0.0, 1.05)
			props.npc(Vector3(1.3, 0.0, -1.1), 6, -0.25)
			anchors["villager_4"] = _to_world(spec.service_pos)
			lights.append({"pos": Vector3(-2.6, 1.3, -2.9), "color": Color("#ffaa5c"), "energy": 2.4, "range": 9.5})

	# 256×256 FORMAT_L8 실내 평면도 마스크(내부 보행면 255, 출입구 문턱 255)
	var mask := Image.create_empty(256, 256, false, Image.FORMAT_L8)
	mask.fill(Color(0.92, 0.92, 0.92))
	for y in 16:
		for x in 256:
			mask.set_pixel(x, y, Color(0.18, 0.18, 0.18))
			if absi(x - 128) > 22:
				mask.set_pixel(x, 255 - y, Color(0.18, 0.18, 0.18))
	for y in 256:
		for x in 14:
			mask.set_pixel(x, y, Color(0.18, 0.18, 0.18))
			mask.set_pixel(255 - x, y, Color(0.18, 0.18, 0.18))
	var tex := ImageTexture.create_from_image(mask)
	var bounds := Rect2(-half_w, -half_d, w, d)
	return {
		"bounds": bounds,
		"texture_bounds": bounds,
		"roads": tex,
		"road_image": mask,
		"anchors": anchors,
		"lights": lights,
	}


static func _to_world(uv: Vector2) -> Vector3:
	return Vector3(uv.x, 0.0, uv.y).rotated(Vector3.UP, PI * 0.25)
